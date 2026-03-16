-- Run this once after infrastructure is provisioned
CREATE TABLE Users
(
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    age INT,
    phone NVARCHAR(20),
    address NVARCHAR(255)
);

INSERT INTO Users
    (name, age, phone, address)
VALUES
    (N'Nguyen Van A', 28, '0901234567', N'123 Le Loi, Ha Noi'),
    (N'Tran Thi B', 32, '0912345678', N'456 Nguyen Hue, TP HCM'),
    (N'Le Van C', 25, '0923456789', N'789 Tran Phu, Da Nang');