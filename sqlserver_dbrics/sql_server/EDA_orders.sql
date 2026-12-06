USE car_insurance; 

--DROP TABLE IF EXISTS dbo.orders;

CREATE TABLE dbo.orders (
    orderno          INT NOT NULL PRIMARY KEY,
    orderdate        DATE NOT NULL,
    ordervalue       DECIMAL(10, 2) NOT NULL CHECK (ordervalue > 0),
    discount_pct     DECIMAL(5, 2) NOT NULL DEFAULT 0.00 CHECK (discount_pct BETWEEN 0 AND 100),
    product_category VARCHAR(50) NOT NULL,
    order_status     VARCHAR(20) NOT NULL CHECK (order_status IN ('Completed', 'Pending', 'Cancelled', 'Returned')),
    customer_segment VARCHAR(30) NOT NULL CHECK (customer_segment IN ('Retail', 'Corporate', 'Fleet')),
    region           VARCHAR(10) NOT NULL CHECK (region IN ('North', 'West', 'South', 'East')),
    customer_city    VARCHAR(50) NOT NULL,
    empid            INT NULL CONSTRAINT FK_orders_emps REFERENCES dbo.emps(empno),

    -- Enforce valid city-to-region alignment
    CONSTRAINT CK_orders_region_city CHECK (
        (region = 'South' AND customer_city IN ('Chennai', 'Bengaluru', 'Hyderabad', 'Kochi')) OR
        (region = 'West'  AND customer_city IN ('Mumbai', 'Pune', 'Ahmedabad', 'Surat')) OR
        (region = 'North' AND customer_city IN ('Delhi', 'Gurugram', 'Noida', 'Jaipur')) OR
        (region = 'East'  AND customer_city IN ('Kolkata', 'Bhubaneswar', 'Patna', 'Guwahati'))
    )
);

/* list of tables */
SELECT 
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
  AND TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME;


INSERT INTO dbo.orders (orderno, orderdate, ordervalue, discount_pct, product_category, order_status, customer_segment, region, customer_city, empid)
VALUES
    -- SOUTH REGION (12 orders: 3 per city)
    -- Chennai
    (6001, '2026-01-03', 14500.00,  0.00, 'Comprehensive', 'Completed', 'Retail',    'South', 'Chennai',     10001),
    (6002, '2026-01-14', 28000.00,  5.00, 'Commercial',    'Completed', 'Corporate', 'South', 'Chennai',     10003),
    (6003, '2026-01-25',  7500.00,  0.00, 'Third-Party',   'Pending',   'Retail',    'South', 'Chennai',     10002),
    -- Bengaluru
    (6004, '2026-01-05', 32000.00,  7.50, 'Comprehensive', 'Completed', 'Corporate', 'South', 'Bengaluru',   10005),
    (6005, '2026-01-16', 11200.00,  0.00, 'Add-On Cover',  'Completed', 'Retail',    'South', 'Bengaluru',   10004),
    (6006, '2026-01-27', 48000.00, 10.00, 'Commercial',    'Cancelled', 'Fleet',     'South', 'Bengaluru',   10008),
    -- Hyderabad
    (6007, '2026-01-07', 19500.00,  2.50, 'Comprehensive', 'Completed', 'Retail',    'South', 'Hyderabad',   10006),
    (6008, '2026-01-18', 54000.00, 12.00, 'Commercial',    'Completed', 'Fleet',     'South', 'Hyderabad',   10009),
    (6009, '2026-01-28',  8900.00,  0.00, 'Third-Party',   'Returned',  'Retail',    'South', 'Hyderabad',   10007),
    -- Kochi
    (6010, '2026-01-09', 16000.00,  5.00, 'Comprehensive', 'Completed', 'Retail',    'South', 'Kochi',       10010),
    (6011, '2026-01-20', 36500.00,  8.00, 'Commercial',    'Completed', 'Corporate', 'South', 'Kochi',       10011),
    (6012, '2026-01-30', 10500.00,  0.00, 'Add-On Cover',  'Pending',   'Retail',    'South', 'Kochi',       10001),

    -- WEST REGION (12 orders: 3 per city)
    -- Mumbai
    (6013, '2026-01-04', 65000.00, 15.00, 'Commercial',    'Completed', 'Fleet',     'West',  'Mumbai',      10003),
    (6014, '2026-01-15', 24000.00,  5.00, 'Comprehensive', 'Completed', 'Corporate', 'West',  'Mumbai',      10005),
    (6015, '2026-01-24', 13500.00,  0.00, 'Comprehensive', 'Completed', 'Retail',    'West',  'Mumbai',      10002),
    -- Pune
    (6016, '2026-01-06', 29500.00,  5.00, 'Comprehensive', 'Completed', 'Corporate', 'West',  'Pune',        10006),
    (6017, '2026-01-17',  9800.00,  0.00, 'Third-Party',   'Cancelled', 'Retail',    'West',  'Pune',        10004),
    (6018, '2026-01-26', 42000.00, 10.00, 'Commercial',    'Completed', 'Fleet',     'West',  'Pune',        10008),
    -- Ahmedabad
    (6019, '2026-01-08', 38000.00,  7.50, 'Commercial',    'Completed', 'Corporate', 'West',  'Ahmedabad',   10009),
    (6020, '2026-01-19', 15500.00,  2.50, 'Comprehensive', 'Pending',   'Retail',    'West',  'Ahmedabad',   10007),
    (6021, '2026-01-29',  8200.00,  0.00, 'Add-On Cover',  'Completed', 'Retail',    'West',  'Ahmedabad',   10010),
    -- Surat
    (6022, '2026-01-10', 51000.00, 12.50, 'Commercial',    'Completed', 'Fleet',     'West',  'Surat',       10011),
    (6023, '2026-01-21', 17800.00,  5.00, 'Comprehensive', 'Returned',  'Retail',    'West',  'Surat',       10001),
    (6024, '2026-01-31', 21000.00,  5.00, 'Comprehensive', 'Completed', 'Corporate', 'West',  'Surat',       10003),

    -- NORTH REGION (12 orders: 3 per city)
    -- Delhi
    (6025, '2026-01-02', 44000.00, 10.00, 'Commercial',    'Completed', 'Fleet',     'North', 'Delhi',       10008),
    (6026, '2026-01-12', 26500.00,  5.00, 'Comprehensive', 'Completed', 'Corporate', 'North', 'Delhi',       10005),
    (6027, '2026-01-22', 11800.00,  0.00, 'Third-Party',   'Completed', 'Retail',    'North', 'Delhi',       10002),
    -- Gurugram
    (6028, '2026-01-05', 35000.00,  8.00, 'Comprehensive', 'Completed', 'Corporate', 'North', 'Gurugram',    10009),
    (6029, '2026-01-15', 14200.00,  0.00, 'Add-On Cover',  'Pending',   'Retail',    'North', 'Gurugram',    10004),
    (6030, '2026-01-25', 58000.00, 15.00, 'Commercial',    'Completed', 'Fleet',     'North', 'Gurugram',    10006),
    -- Noida
    (6031, '2026-01-08', 22500.00,  5.00, 'Comprehensive', 'Completed', 'Corporate', 'North', 'Noida',       10011),
    (6032, '2026-01-18',  9400.00,  0.00, 'Third-Party',   'Cancelled', 'Retail',    'North', 'Noida',       10007),
    (6033, '2026-01-28', 16800.00,  2.50, 'Comprehensive', 'Completed', 'Retail',    'North', 'Noida',       10010),
    -- Jaipur
    (6034, '2026-01-11', 18500.00,  5.00, 'Comprehensive', 'Completed', 'Retail',    'North', 'Jaipur',      10001),
    (6035, '2026-01-21', 31500.00,  7.50, 'Commercial',    'Completed', 'Corporate', 'North', 'Jaipur',      10003),
    (6036, '2026-01-30',  7900.00,  0.00, 'Add-On Cover',  'Returned',  'Retail',    'North', 'Jaipur',      10002),

    -- EAST REGION (12 orders: 3 per city)
    -- Kolkata
    (6037, '2026-01-03', 39000.00, 10.00, 'Commercial',    'Completed', 'Fleet',     'East',  'Kolkata',     10005),
    (6038, '2026-01-13', 21500.00,  5.00, 'Comprehensive', 'Completed', 'Corporate', 'East',  'Kolkata',     10006),
    (6039, '2026-01-23', 10200.00,  0.00, 'Third-Party',   'Completed', 'Retail',    'East',  'Kolkata',     10004),
    -- Bhubaneswar
    (6040, '2026-01-06', 15200.00,  0.00, 'Comprehensive', 'Completed', 'Retail',    'East',  'Bhubaneswar', 10007),
    (6041, '2026-01-16', 27000.00,  5.00, 'Commercial',    'Pending',   'Corporate', 'East',  'Bhubaneswar', 10009),
    (6042, '2026-01-26',  8600.00,  0.00, 'Add-On Cover',  'Completed', 'Retail',    'East',  'Bhubaneswar', 10010),
    -- Patna
    (6043, '2026-01-09', 13800.00,  2.50, 'Comprehensive', 'Completed', 'Retail',    'East',  'Patna',       10011),
    (6044, '2026-01-19', 33000.00,  7.50, 'Commercial',    'Completed', 'Fleet',     'East',  'Patna',       10008),
    (6045, '2026-01-29',  6900.00,  0.00, 'Third-Party',   'Cancelled', 'Retail',    'East',  'Patna',       10001),
    -- Guwahati
    (6046, '2026-01-11', 17400.00,  5.00, 'Comprehensive', 'Completed', 'Retail',    'East',  'Guwahati',    10003),
    (6047, '2026-01-21', 24800.00,  5.00, 'Commercial',    'Completed', 'Corporate', 'East',  'Guwahati',    10002),
    (6048, '2026-01-31', 9100.00,  0.00, 'Add-On Cover',  'Pending',   'Retail',    'East',  'Guwahati',    10004);

/* check rows*/
SELECT TOP 10 * FROM dbo.orders

/* inspect columns */
EXEC sp_help 'dbo.orders';

/* check row count */
SELECT  s.name AS SchemaName, t.name AS TableName, p.rows AS [RowCount],
    t.create_date AS CreatedDate
FROM sys.tables t
INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
INNER JOIN sys.partitions p ON t.object_id = p.object_id
WHERE s.name = 'dbo'
  AND p.index_id IN (0, 1)
ORDER BY t.name;

/*Data Quality & Missing Value Check*/
select count(*) totalorders, count(empid) assignedorders, 
min(orderdate), max(orderdate)  from orders

/* table aggregation*/
SELECT region, customer_city,
COUNT(*) AS JanOrderCount,
sum(ordervalue) as totalvalue, 
min(ordervalue) as minorder, 
max(ordervalue) as maxorder,
count(distinct customer_city) as activecities
FROM dbo.orders o 
WHERE orderdate BETWEEN '2026-01-01' AND '2026-01-31'
GROUP BY region,   customer_city
ORDER BY region, customer_city;

/* table with join and aggregation*/
SELECT region, d.deptname empldept,  customer_city,
COUNT(*) AS JanOrderCount,
sum(ordervalue) as totalvalue, 
min(ordervalue) as minorder, 
max(ordervalue) as maxorder,
count(distinct customer_city) as activecities
FROM dbo.orders o 
inner join dbo.emps e on e.empno = o.empid
inner join dbo.dept d on d.deptno = e.deptno
WHERE orderdate BETWEEN '2026-01-01' AND '2026-01-31'
GROUP BY region,  d.deptname , customer_city
ORDER BY region, customer_city;

/* get unassigned orders */
select count(*) totalorders , 'totalorders' nature from dbo.orders
union all 
select count(distinct empid) , 'assigned_emps' from dbo.orders
union all
select count(*) , 'unassigned_orders'from dbo.orders where empid is null 

/*  unassign orders sum */
select sum(ordervalue) , count(*) from dbo.orders  where empid is null

/* same above, to avoid empty total column */
SELECT
  COALESCE(SUM(ordervalue), 0) AS total_unassigned_order_value,
  COUNT(*) AS unassigned_order_count
FROM dbo.orders
WHERE empid IS NULL;

/* simple aggregation */
select region, order_status, count(*) from orders group by order_status, region

/*conditional aggregation */
select region, 
sum(case when order_status = 'Completed' then 1 else 0 end) as completed,
sum(case when order_status = 'Pending' then 1 else 0 end) as pending,
sum(case when order_status = 'Cancelled' then 1 else 0 end) as cancelled, 
sum(case when order_status = 'Returned' then 1 else 0 end) as returns 
from dbo.orders group by region

/* time stamp auto gen column with default */
ALTER TABLE dbo.orders
ADD create_timp_stamp DATETIME2 NOT NULL
    CONSTRAINT DF_orders_create_timp_stamp 
    DEFAULT SYSDATETIME() WITH VALUES;

/* drop constraint and column */
alter table orders drop CONSTRAINT DF_orders_create_timp_stamp 
alter table orders drop column create_timp_stamp;

alter table orders add gst int not null default 8;

/* column columns */
EXEC sp_columns @table_name = 'orders', @table_owner = 'dbo';


/* case when, cast example 2*/

SELECT product_category,
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN order_status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders,
    CAST(100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS CancelRatePct,
    cast(SUM(ordervalue * (1 - discount_pct / 100.0)) as decimal(10,2)) AS NetRevenue,
    cast(AVG(ordervalue) AS decimal (10,2)) as AvgGrossOrderValue
FROM dbo.orders
GROUP BY product_category
ORDER BY NetRevenue DESC;

