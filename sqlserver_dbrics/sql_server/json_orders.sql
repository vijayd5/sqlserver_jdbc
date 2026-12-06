/* step 6.2 refering 5.1 incremental load stored procedure */

USE car_insurance;

ALTER DATABASE car_insurance SET COMPATIBILITY_LEVEL = 170;


-- 1. Simulate incoming JSON payload from an insurance policy API
DECLARE @ApiPayload NVARCHAR(MAX) = N'[
    {
        "orderno": 8020, "orderdate": "2026-12-05", "ordervalue": 34500.00, "discount_pct": 5.00,
        "product_category": "Comprehensive", "order_status": "Completed", "customer_segment": "Corporate",
        "region": "South", "customer_city": "Chennai", "empid": 10001
    },
    {
        "orderno": 8021, "orderdate": "2026-12-05", "ordervalue": 49200.00, "discount_pct": 10.00,
        "product_category": "Commercial", "order_status": "Completed", "customer_segment": "Fleet",
        "region": "West", "customer_city": "Mumbai", "empid": 10003
    }
]';


-- 2. Parse JSON with OPENJSON and insert into source table dbo.orders
INSERT INTO dbo.orders (
    orderno, orderdate, ordervalue, discount_pct, product_category, 
    order_status, customer_segment, region, customer_city, empid
)
SELECT 
    j.orderno, j.orderdate, j.ordervalue, j.discount_pct, j.product_category, 
    j.order_status, j.customer_segment, j.region, j.customer_city, j.empid
FROM OPENJSON(@ApiPayload)
WITH (
    orderno          INT            '$.orderno',
    orderdate        DATE           '$.orderdate',
    ordervalue       DECIMAL(10, 2) '$.ordervalue',
    discount_pct     DECIMAL(5, 2)  '$.discount_pct',
    product_category VARCHAR(50)    '$.product_category',
    order_status     VARCHAR(20)    '$.order_status',
    customer_segment VARCHAR(30)    '$.customer_segment',
    region           VARCHAR(10)    '$.region',
    customer_city    VARCHAR(50)    '$.customer_city',
    empid            INT            '$.empid'
) AS j;

-- 3. Run your Incremental ETL Stored Procedure to merge 8010-8011 into dbo.fact_orders
EXEC dbo.usp_RunIncrementalOrdersETL;

-- 4. Verify watermark updated to 8011 and rows exist in fact_orders
SELECT * FROM dbo.etl_watermark;

SELECT * FROM dbo.fact_orders WHERE orderno >= 8010;


use master

-- NOTE: password redacted in this repo copy. Replace <PLACEHOLDER-PASSWORD> with your real password.
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = N'dbricks_etl')
    CREATE LOGIN [dbricks_etl] WITH PASSWORD = N'<PLACEHOLDER-PASSWORD>', CHECK_EXPIRATION = OFF, CHECK_POLICY = OFF;
ELSE
    ALTER LOGIN [dbricks_etl] WITH PASSWORD = N'<PLACEHOLDER-PASSWORD>', CHECK_EXPIRATION = OFF, CHECK_POLICY = OFF;

    USE [car_insurance];

    IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = N'dbricks_etl')
    CREATE USER [dbricks_etl] FOR LOGIN [dbricks_etl];

    ALTER ROLE [db_datareader] ADD MEMBER [dbricks_etl];

/* admin has to be below things


SQL Server 2025 Setup for External JDBC Connections (Databricks)


1. Enable TCP/IP & Set Static Port 1433 (SQL Server Configuration Manager)

• Open SQL Server Configuration Manager → SQL Server Network Configuration → Protocols for MSSQLSERVER (or your named instance).
• Set TCP/IP to Enabled.
• Double-click TCP/IP → IP Addresses tab → scroll down to IPAll:
	• Clear TCP Dynamic Ports (leave it blank).
	• Set TCP Port to 1433.
• Go to SQL Server Services and Restart the SQL Server service.


2. Enable Mixed Mode Authentication (SQL Server Management Studio / SSMS)

• Open SSMS and connect to your local instance.
• Right-click the server name at the top of Object Explorer → Properties → Security.
• Under Server authentication, select SQL Server and Windows Authentication mode and click OK.
• Right-click the server name again → click Restart so the authentication mode change takes effect.

3. Create the ETL Login & Grant Read Access (SSMS New Query) (as above)
*/

-- 1. Verify Mixed Mode Authentication (1 = Mixed Mode Enabled, 0 = Windows Only)
SELECT 
    CASE SERVERPROPERTY('IsIntegratedSecurityOnly')
        WHEN 0 THEN 'PASS: Mixed Mode (SQL + Windows Auth) is Enabled'
        WHEN 1 THEN 'FAIL: Windows Authentication Only'
    END AS Auth_Mode_Status;

-- 2. Verify 'dbricks_etl' Server Login exists and is enabled
SELECT 
    name AS Server_Login,
    type_desc AS Login_Type,
    CASE is_disabled WHEN 0 THEN 'Enabled' ELSE 'Disabled' END AS Login_Status
FROM sys.server_principals
WHERE name = N'dbricks_etl';

-- 3. Verify 'dbricks_etl' Database User & 'db_datareader' Role in car_insurance
USE [car_insurance];

SELECT 
    dp.name AS Database_User,
    r.name AS Assigned_Role
FROM sys.database_principals dp
LEFT JOIN sys.database_role_members drm ON dp.principal_id = drm.member_principal_id
LEFT JOIN sys.database_principals r ON drm.role_principal_id = r.principal_id
WHERE dp.name = N'dbricks_etl';

/* 
2. Verify TCP/IP Port 1433 (Step 1) in VS Code PowerShell

Run this command in your Windows VS Code terminal to confirm SQL Server is actively listening on static port 1433:
powershell
Test-NetConnection -ComputerName 127.0.0.1 -Port 1433

ComputerName     : 127.0.0.1                                        
RemoteAddress    : 127.0.0.1                                        
RemotePort       : 1433                                             
InterfaceAlias   : Loopback Pseudo-Interface 1 
SourceAddress    : 127.0.0.1                                        
TcpTestSucceeded : True            

3, verify the tunnel

ssh -p 443 -R0:127.0.0.1:1433 tcp@a.pinggy.io)

output :
tcp://wsjbu-2401-4900-88e4-f1d6-5ded-b253-6358-a7ad.run.pinggy-free.link:41487

NOTE databricks code has to be changed with the udbc url and port shown above
*/

