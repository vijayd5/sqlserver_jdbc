select top 2 * from orders 

USE car_insurance;


INSERT INTO dbo.orders
(   orderno,
    orderdate,
    ordervalue,
    empid,
    discount_pct,
    product_category,
    order_status,
    customer_segment,
    region,
    customer_city,
    gst
)
SELECT orderno+50 neworder,
    DATEADD(MONTH, 1, o.orderdate) AS orderdate,
    CAST
    (
        o.ordervalue *
        (
            1.0 +
            ((ABS(CAST(CRYPT_GEN_RANDOM(4) AS INT)) % 5001) - 500) / 10000.0
        )
        AS decimal(18, 2)
    ) AS ordervalue ,
    o.empid,
    o.discount_pct,
    o.product_category,
    o.order_status,
    o.customer_segment,
    o.region,
    o.customer_city,
    CAST(12 AS decimal(5, 2)) AS gst
    from orders o
WHERE o.orderdate >= DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 10, 0)
  AND o.orderdate <  DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) -9,0);



/* this returns 1st of jan */  
/* getting number of months from 1900 for the currendate */
/*again further deducts -11 to get 1st day of year */
select DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 11, 0) as jan ,
DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) -10,0) as feb