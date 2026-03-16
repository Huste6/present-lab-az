# Lab Azure - Secure Private Networking Architecture

Ứng dụng mô phỏng một hệ thống Azure với **Private Networking**, **App Service**, **SQL Database**, **Key Vault**, và **Storage Account** đều không công khai trên internet.

## 🏗️ **Project Structure**

```
lab-azure-final/
├── app/                          # Application source code
│   ├── backend/                  # Node.js Express API
│   │   ├── src/
│   │   │   └── index.js         # API endpoints
│   │   ├── scripts/
│   │   │   └── init-db.sql      # Database schema + sample data
│   │   └── package.json
│   │
│   └── frontend/                 # React UI (Vite)
│       ├── src/
│       │   ├── App.jsx           # Main component
│       │   ├── App.css           # Styling
│       │   ├── main.jsx          # Entry point
│       │   └── components/
│       │       ├── UserProfile.jsx
│       │       └── PhotoGallery.jsx
│       ├── index.html
│       ├── vite.config.js
│       ├── package.json
│       └── .gitignore
│
├── terraform/                    # Infrastructure as Code
│   ├── versions.tf               # Provider versions
│   ├── providers.tf              # Azure provider config
│   │
│   ├── modules/                  # Reusable modules (NO hardcoding!)
│   │   ├── resource_group/
│   │   ├── vnet/
│   │   ├── network/
│   │   ├── sql/
│   │   ├── storage/
│   │   ├── appservice/
│   │   ├── keyvault/
│   │   ├── private_dns/
│   │   ├── private_endpoints/
│   │   └── appgateway/
│   │
│   └── layer/                    # Layered infrastructure
│       ├── foundation/           # RG, location
│       ├── network/              # VNet, subnets, DNS zones
│       ├── platform/             # SQL, Storage, App Service, KV
│       └── workloads/            # App Gateway
│
└── scripts/                      # Deployment scripts
    ├── build.sh                  # Build frontend + backend
    └── deploy-db.sh              # Database initialization
```

## 🔐 **Architecture Overview**

```
Internet
   │
   └─► Public IP (App Gateway)
       │
       └─► App Gateway (public)
           │
           └─► Private Endpoint (App Service)
               │
               └─► App Service (Linux, internal)
                   ├─► Private Endpoint (SQL Database)
                   ├─► Private Endpoint (Key Vault)
                   └─► Private Endpoint (Storage)
```

**All internal resources:**
- ✅ SQL Database: Only accessible via Private Endpoint
- ✅ Storage Account: Blocked public access, only Blob reads via managed identity
- ✅ Key Vault: Network ACL deny by default
- ✅ App Service: No public network access enabled

## 🚀 **Deployment Steps**

### 1. **Prepare Terraform**
```bash
cd terraform/

# Initialize foundation layer
cd layer/foundation
terraform init
terraform plan
terraform apply

# Initialize network layer  
cd ../network
terraform init
terraform plan
terraform apply

# Initialize platform layer
cd ../platform
terraform init
terraform plan
terraform apply

# Initialize workloads layer
cd ../workloads
terraform init
terraform plan
terraform apply
```

### 2. **Build Application**
```bash
bash scripts/build.sh
```

This will:
- Install backend dependencies
- Install frontend dependencies
- Build React app to `frontend/build/`

### 3. **Initialize Database**
After App Service is deployed:

```bash
cd app/backend/scripts
# Run init-db.sql against your SQL Server instance
sqlcmd -S <server>.database.windows.net -U sqladmin -P <password> -d userdb -i init-db.sql
```

Or via Azure Portal → SQL Database → Query Editor

### 4. **Deploy Backend to App Service**
```bash
cd app/backend

# Package backend
npm install --production

# Deploy (using Azure CLI or VS Code extension)
az webapp deployment source config-zip \
  --resource-group rg-lab-azure \
  --name app-lab-azure-001 \
  --src-path backend.zip
```

## 📝 **Configuration**

All hardcoded values are in layer `locals.tf`:

### `terraform/layer/foundation/locals.tf`
```hcl
locals {
  resource_group_name = "rg-lab-azure"
  location            = "Southeast Asia"
}
```

### `terraform/layer/network/locals.tf`
```hcl
locals {
  vnet_name     = "vnet-lab-azure"
  address_space = ["10.0.0.0/16"]
}
```

### `terraform/layer/platform/locals.tf`
```hcl
locals {
  sql_server_name      = "sql-lab-azure-001"
  storage_account_name = "stlabazure001"
  plan_name            = "plan-lab-azure"
}
```

**To customize:** Edit `locals.tf` in each layer, then re-run `terraform apply`

## 🔄 **Data Flow Between Layers**

```
foundation.outputs:
├── rg_name
└── location
         ↓
network.outputs:
├── vnet_id
├── subnet_ids
└── dns_zone_ids
         ↓
platform.outputs:
├── app_hostname
├── app_id
└── storage_account_id
         ↓
workloads (reads from all previous)
└── appgateway_public_ip
```

Each layer uses `data.terraform_remote_state` to fetch outputs from previous layers.

## 🛡️ **Security Features**

| Component | Security |
|-----------|----------|
| **App Service** | Private endpoint only, no public access |
| **SQL Database** | Private endpoint, firewall: Deny all |
| **Storage** | Public access disabled, blob access via managed identity |
| **Key Vault** | Network ACL: Deny by default, Azure Services bypass |
| **App Gateway** | Public IP only (ingress), routes to private endpoints |

## 📊 **API Endpoints**

### Health Check
```
GET /health
```

### Get User Profile
```
GET /api/user/:id
Response: { name, age, phone, address }
```

### Get User Photos
```
GET /api/user/:id/photos
Response: { photos: [{ name, url }] }
```

### Get Photo
```
GET /api/user/:id/photos/:blobName
Response: Binary image data
```

## 🐛 **Troubleshooting**

### Database Connection Error
- Ensure `DB_CONNECTION_STRING` is set in App Service → Configuration
- Check SQL Server firewall allows private endpoint

### Storage Access Denied
- Verify App Service managed identity has "Storage Blob Data Reader" role
- Check Key Vault access policy grants permissions

### Frontend Not Loading
- Verify frontend `build/` folder exists
- Check App Service WEBSITE_NODE_DEFAULT_VERSION = ~20

## 📚 **Documentation**

- [Azure App Service Private Endpoints](https://learn.microsoft.com/en-us/azure/app-service/networking/private-endpoint)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
- [Private DNS Zones](https://learn.microsoft.com/en-us/azure/dns/private-dns-overview)

---

**Created:** March 15, 2026  
**Status:** ✅ Ready for Deployment
