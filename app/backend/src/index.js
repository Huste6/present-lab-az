const express = require('express');
const sql = require('mssql');
const fs = require('fs');
const {
    BlobServiceClient
} = require('@azure/storage-blob');
const {
    DefaultAzureCredential
} = require('@azure/identity');
const path = require('path');

const app = express();
app.use(express.json());

const frontendBuildPath = path.join(__dirname, '../../frontend/build');
const frontendIndexPath = path.join(frontendBuildPath, 'index.html');
const storageContainerName = process.env.STORAGE_CONTAINER || 'photos';

function parseBoolean(value, defaultValue) {
    if (value === undefined || value === null || value === '') return defaultValue;
    return String(value).toLowerCase() === 'true';
}

function parseAdoSqlConnectionString(raw) {
    const parts = raw.split(';').map(part => part.trim()).filter(Boolean);
    const map = {};

    for (const part of parts) {
        const separatorIndex = part.indexOf('=');
        if (separatorIndex <= 0) continue;

        const key = part.slice(0, separatorIndex).trim().toLowerCase();
        const value = part.slice(separatorIndex + 1).trim();
        map[key] = value;
    }

    let server = map.server || map['data source'] || '';
    if (server.toLowerCase().startsWith('tcp:')) {
        server = server.slice(4);
    }

    let port = 1433;
    if (server.includes(',')) {
        const [host, portText] = server.split(',');
        server = host;
        const parsedPort = Number(portText);
        if (!Number.isNaN(parsedPort) && parsedPort > 0) {
            port = parsedPort;
        }
    }

    const database = map['initial catalog'] || map.database;
    const user = map['user id'] || map.uid || map.user;
    const password = map.password || map.pwd;

    return {
        server,
        port,
        database,
        user,
        password,
        options: {
            encrypt: parseBoolean(map.encrypt, true),
            trustServerCertificate: parseBoolean(map.trustservercertificate, false)
        },
        connectionTimeout: (Number(map['connection timeout']) || 30) * 1000
    };
}

function buildDbConfig() {
    const raw = process.env.DB_CONNECTION_STRING;
    if (!raw) {
        throw new Error('DB_CONNECTION_STRING is missing');
    }

    // Terraform currently sets SQL connection string in ADO format.
    if (raw.includes('Server=') || raw.includes('Data Source=')) {
        const cfg = parseAdoSqlConnectionString(raw);
        if (!cfg.server) {
            throw new Error('DB connection string does not contain a valid server');
        }
        return cfg;
    }

    // Fallback for URL-like connection strings if format changes later.
    return {
        connectionString: raw,
        options: {
            encrypt: true,
            trustServerCertificate: false
        }
    };
}

// Serve React build when available
if (fs.existsSync(frontendBuildPath)) {
    app.use(express.static(frontendBuildPath));
}

// DB config from Key Vault (injected as env var by App Service)
const dbConfig = buildDbConfig();

const healthState = {
    dbReady: false,
    lastDbError: null,
    lastDbAttemptAt: null
};

async function ensureDatabaseReady() {
    const pool = await sql.connect(dbConfig);
    await pool.request().query(`
        IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
        BEGIN
            CREATE TABLE dbo.Users
            (
                id INT IDENTITY(1,1) PRIMARY KEY,
                name NVARCHAR(100) NOT NULL,
                age INT,
                phone NVARCHAR(20),
                address NVARCHAR(255)
            );
        END
    `);

    const countResult = await pool.request().query('SELECT COUNT(1) AS total FROM dbo.Users');
    const totalUsers = countResult.recordset?. [0]?.total || 0;

    if (totalUsers === 0) {
        await pool.request().query(`
            INSERT INTO dbo.Users (name, age, phone, address)
            VALUES
                (N'Nguyen Van A', 28, '0901234567', N'123 Le Loi, Ha Noi'),
                (N'Tran Thi B', 32, '0912345678', N'456 Nguyen Hue, TP HCM'),
                (N'Le Van C', 25, '0923456789', N'789 Tran Phu, Da Nang')
        `);
    }
}

async function bootstrapDatabaseWithRetry(retryDelayMs = 30000) {
    healthState.lastDbAttemptAt = new Date().toISOString();
    try {
        await ensureDatabaseReady();
        healthState.dbReady = true;
        healthState.lastDbError = null;
        console.log('Database bootstrap completed successfully.');
    } catch (err) {
        healthState.dbReady = false;
        healthState.lastDbError = err.message;
        console.error('Database bootstrap failed. Retrying in 30s:', err.message);
        setTimeout(() => {
            bootstrapDatabaseWithRetry(retryDelayMs).catch(() => {
                // Errors are already handled in the function body.
            });
        }, retryDelayMs);
    }
}

// Health check
app.get('/health', (req, res) => res.json({
    status: 'ok',
    dbReady: healthState.dbReady,
    lastDbAttemptAt: healthState.lastDbAttemptAt
}));

// Get user info
app.get('/api/user/:id', async (req, res) => {
    try {
        const pool = await sql.connect(dbConfig);
        const result = await pool.request()
            .input('id', sql.Int, req.params.id)
            .query('SELECT name, age, phone, address FROM Users WHERE id = @id');

        if (!result.recordset.length) {
            return res.status(404).json({
                error: 'User not found'
            });
        }
        res.json(result.recordset[0]);
    } catch (err) {
        console.error('DB Error:', err);
        res.status(500).json({
            error: 'Database error'
        });
    }
});

// Get user photos - generate SAS or stream via managed identity
app.get('/api/user/:id/photos', async (req, res) => {
    try {
        const credential = new DefaultAzureCredential();
        const blobServiceClient = new BlobServiceClient(
            `https://${process.env.STORAGE_ACCOUNT_NAME}.blob.core.windows.net`,
            credential
        );

        const containerClient = blobServiceClient.getContainerClient(
            storageContainerName
        );

        const photos = [];
        const prefix = `user-${req.params.id}/`;

        for await (const blob of containerClient.listBlobsFlat({
            prefix
        })) {
            photos.push({
                name: blob.name,
                url: `/api/user/${req.params.id}/photos/${encodeURIComponent(blob.name)}`
            });
        }

        res.json({
            photos
        });
    } catch (err) {
        console.error('Storage Error:', err);
        res.status(500).json({
            error: 'Storage error'
        });
    }
});

// Stream a single photo
app.get('/api/user/:id/photos/:blobName', async (req, res) => {
    try {
        const credential = new DefaultAzureCredential();
        const blobServiceClient = new BlobServiceClient(
            `https://${process.env.STORAGE_ACCOUNT_NAME}.blob.core.windows.net`,
            credential
        );

        const containerClient = blobServiceClient.getContainerClient(storageContainerName);
        const blobClient = containerClient.getBlobClient(
            decodeURIComponent(req.params.blobName)
        );

        const downloadResponse = await blobClient.download();
        res.set('Content-Type', downloadResponse.contentType || 'image/jpeg');
        downloadResponse.readableStreamBody.pipe(res);
    } catch (err) {
        console.error('Photo fetch error:', err);
        res.status(500).json({
            error: 'Cannot fetch photo'
        });
    }
});

// Fallback to React app
app.get('*', (req, res) => {
    if (fs.existsSync(frontendIndexPath)) {
        return res.sendFile(frontendIndexPath);
    }

    return res.status(200).json({
        status: 'ok',
        message: 'Backend is running. Frontend build is not deployed in this package.'
    });
});

const PORT = process.env.PORT || 8080;
app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
    bootstrapDatabaseWithRetry().catch(() => {
        // Errors are already handled in the function body.
    });
});