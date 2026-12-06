use car_insurance

/* rownumber, rank desnse rank*/
SELECT 
    orderno,
    region,
    customer_city,
    ordervalue,
    ROW_NUMBER() OVER (ORDER BY ordervalue DESC) AS RowNum,     -- 1, 2, 3, 4 (no ties, arbitrary tie-breaker)
    RANK()       OVER (ORDER BY ordervalue DESC) AS StandardRank, -- 1, 2, 2, 4 (skips 3 after a tie)
    DENSE_RANK() OVER (ORDER BY ordervalue DESC) AS DenseRank     -- 1, 2, 2, 3 (no gaps after a tie)
FROM dbo.orders
WHERE order_status = 'Completed';

/* partition */
/* Find the single highest-value order within each region*/
/* every region the rank counter again restarts from 1 */
SELECT 
    region,
    customer_city,
    orderno,
    ordervalue,
    DENSE_RANK() OVER (PARTITION BY region ORDER BY ordervalue DESC) AS RegionRank
FROM dbo.orders
WHERE order_status = 'Completed'
ORDER BY region, RegionRank;


/* empl moving avg for completed orders */
SELECT 
    e.empname,
    o.orderno,
    o.orderdate,
    o.ordervalue,
    -- Cumulative running total per employee
    SUM(o.ordervalue) OVER (
        PARTITION BY o.empid ORDER BY o.orderdate, o.orderno
    ) AS RunningEmpTotal,
    -- Moving average of the current order + 1 preceding order
    CAST(AVG(o.ordervalue) OVER (
        PARTITION BY o.empid ORDER BY o.orderdate, o.orderno
        ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
    ) AS DECIMAL(10, 2)) AS MovingAvg2Orders
FROM dbo.orders o
INNER JOIN dbo.emps e ON o.empid = e.empno
WHERE o.order_status = 'Completed'
ORDER BY e.empname, o.orderdate;

/* row to row comparision */
/* Compare an employee's current order against their previous order (LAG) and next order (LEAD) 
without doing a self-join:*/

SELECT 
    e.empname,
    o.orderdate,
    o.ordervalue AS CurrentOrder,
    LAG(o.ordervalue)  OVER (PARTITION BY o.empid ORDER BY o.orderdate, o.orderno) AS PrevOrder,
    LEAD(o.ordervalue) OVER (PARTITION BY o.empid ORDER BY o.orderdate, o.orderno) AS NextOrder,
    o.ordervalue - LAG(o.ordervalue) OVER (PARTITION BY o.empid ORDER BY o.orderdate, o.orderno) AS ChangeFromPrev
FROM dbo.orders o
INNER JOIN dbo.emps e ON o.empid = e.empno
WHERE o.order_status = 'Completed'
ORDER BY e.empname, o.orderdate;


/* running average and lead, trail */
SELECT e.empname,
       o.orderdate,
       o.orderno,
       o.ordervalue currentOrder,
       lag(o.ordervalue) OVER (PARTITION BY o.empid ORDER BY o.orderdate) AS prevOrder,
       lead(o.ordervalue) OVER (PARTITION BY o.empid ORDER BY o.orderdate) AS nextOrder,
       avg(o.ordervalue) OVER (PARTITION BY o.empid ORDER BY o.orderdate ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS runningAvg
FROM   orders AS o
       INNER JOIN
       emps AS e
       ON o.empid = e.empno;

/* goal : : For all 'Completed' orders in January 2026, 
show customer_city, orderno, ordervalue, 
and each order's rank within its customer_city
 (PARTITION BY customer_city ORDER BY ordervalue DESC) 
 plus 
 the total city sales next to every row (SUM(ordervalue) OVER (PARTITION BY customer_city)).
*/

-- note : order by is required for ranking for aggreation partition is enough 
SELECT customer_city,
       orderno,
       ordervalue,
       rank() OVER (PARTITION BY customer_city ORDER BY ordervalue DESC) citylevelrank,
       dense_rank() OVER (PARTITION BY customer_city ORDER BY ordervalue DESC) citylevelrank2,
       sum(ordervalue) OVER (PARTITION BY customer_city) cityleveltotal
FROM   orders
WHERE  order_status = 'Completed'
       AND orderdate >= '2026-01-01'
       AND orderdate < '2026-02-01'