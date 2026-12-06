SELECT 
    product_category,
    ISNULL([North], 0) AS North,
    ISNULL([South], 0) AS South,
    ISNULL([East],  0) AS East,
    ISNULL([West],  0) AS West
FROM (
    SELECT product_category, region, ordervalue
    FROM dbo.orders
    WHERE order_status = 'Completed'
) AS SourceData
PIVOT (
    SUM(ordervalue)
    FOR region IN ([North], [South], [East], [West])
) AS PivotTable
ORDER BY product_category;



/* simple version */
select * FROM (
    SELECT product_category, region, ordervalue
    FROM dbo.orders
    WHERE order_status = 'Completed'
) AS SourceData
PIVOT (
    SUM(ordervalue)
    FOR region IN ([North], [South], [East], [West])
) AS PivotTable
ORDER BY product_category;

/* dept vs manager total sales pivot */
select * from dept

SELECT   *
FROM     (SELECT   e.mgr_id,
            d.deptname,
            o.ordervalue 
    FROM     orders AS o INNER JOIN emps AS e
            ON e.empno = o.empid INNER JOIN dept AS d
            ON d.deptno = e.deptno
    WHERE    mgr_id IS NOT NULL
  ) AS sourcedata 
            PIVOT (sum (ordervalue) 
            FOR deptname IN ([Analytics], [Management], [Sales], [Customer Success], [research])) 
            AS PivotTable
ORDER BY mgr_id;

/* cross order */

SELECT 
    e.empno,
    e.empname,
    e.title,
    TopOrder.orderno AS BestOrderNo,
    TopOrder.orderdate AS BestOrderDate,
    TopOrder.ordervalue AS BestOrderValue
FROM dbo.emps e
OUTER APPLY (
    SELECT TOP 1 
        o.orderno, 
        o.orderdate, 
        o.ordervalue
    FROM dbo.orders o
    WHERE o.empid = e.empno
      AND o.order_status = 'Completed'
    ORDER BY o.ordervalue DESC, o.orderdate DESC
) AS TopOrder
ORDER BY TopOrder.ordervalue DESC;

/* views */

CREATE OR ALTER VIEW dbo.vw_OrderSummary AS
SELECT 
    o.orderno,
    o.orderdate,
    FORMAT(o.orderdate, 'yyyy-MM') AS OrderMonth,
    o.region,
    o.customer_city,
    o.product_category,
    o.order_status,
    o.ordervalue AS GrossValue,
    CAST(o.ordervalue * (1 - o.discount_pct / 100.0) AS DECIMAL(12, 2)) AS NetValue,
    COALESCE(e.empname, 'Unassigned') AS SalesRep,
    COALESCE(d.deptname, 'Unassigned') AS Department
FROM dbo.orders o
LEFT JOIN dbo.emps e ON o.empid = e.empno
LEFT JOIN dbo.dept d ON e.deptno = d.deptno;


-- Query your new view just like a table:
SELECT OrderMonth, region, SUM(NetValue) AS TotalNetSales
FROM dbo.vw_OrderSummary
WHERE order_status = 'Completed'
GROUP BY OrderMonth, region
ORDER BY OrderMonth, TotalNetSales DESC;


    