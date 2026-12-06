USE car_insurance;

DECLARE @ApiPayload NVARCHAR(MAX);

SELECT @ApiPayload = BulkColumn
FROM OPENROWSET(
    BULK 'C:\Temp\car_insurance_orders_batch.json',
    SINGLE_CLOB
) AS j;

WITH RawJson AS (
    SELECT 
        j.orderno, 
        j.orderdate, 
        CASE WHEN j.ordervalue > 0 THEN j.ordervalue ELSE 1000.00 END AS ordervalue, 
        CASE WHEN j.discount_pct BETWEEN 0 AND 100 THEN j.discount_pct ELSE 0.00 END AS discount_pct, 
        j.product_category, 
        CASE 
            WHEN j.order_status IN ('Returned', 'Cancelled', 'Pending', 'Completed') THEN j.order_status
            ELSE 'Completed'
        END AS order_status,
        CASE 
            WHEN j.customer_segment IN ('Fleet', 'Corporate', 'Retail') THEN j.customer_segment
            WHEN j.customer_segment = 'SME' THEN 'Corporate'
            ELSE 'Retail'
        END AS customer_segment,
        CASE 
            WHEN j.region IN ('South', 'West', 'North', 'East') THEN j.region
            ELSE 'South'
        END AS clean_region,
        j.customer_city AS raw_city,
        j.empid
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
    ) AS j
)
INSERT INTO dbo.orders (
    orderno, orderdate, ordervalue, discount_pct, product_category, 
    order_status, customer_segment, region, customer_city, empid
)
SELECT 
    r.orderno, 
    r.orderdate, 
    r.ordervalue, 
    r.discount_pct, 
    r.product_category, 
    r.order_status, 
    r.customer_segment, 
    r.clean_region AS region,
    CASE 
        WHEN r.clean_region = 'South' AND r.raw_city IN ('Kochi', 'Hyderabad', 'Bengaluru', 'Chennai') THEN r.raw_city
        WHEN r.clean_region = 'South' THEN 'Chennai'
        WHEN r.clean_region = 'West'  AND r.raw_city IN ('Surat', 'Ahmedabad', 'Pune', 'Mumbai') THEN r.raw_city
        WHEN r.clean_region = 'West'  THEN 'Mumbai'
        WHEN r.clean_region = 'North' AND r.raw_city IN ('Jaipur', 'Noida', 'Gurugram', 'Delhi') THEN r.raw_city
        WHEN r.clean_region = 'North' THEN 'Delhi'
        WHEN r.clean_region = 'East'  AND r.raw_city IN ('Guwahati', 'Patna', 'Bhubaneswar', 'Kolkata') THEN r.raw_city
        WHEN r.clean_region = 'East'  THEN 'Kolkata'
    END AS customer_city,
    r.empid
FROM RawJson r
WHERE NOT EXISTS (
    SELECT 1 
    FROM dbo.orders o 
    WHERE o.orderno = r.orderno
);

-- Merge all new rows into dbo.fact_orders
EXEC dbo.usp_RunIncrementalOrdersETL;

-- Verify watermark updated to 8063 and total count in fact_orders
SELECT * FROM dbo.etl_watermark;

SELECT COUNT(*) AS Total_Fact_Orders FROM dbo.fact_orders;


SELECT name, definition 
FROM sys.check_constraints 
WHERE parent_object_id = OBJECT_ID('dbo.orders');
