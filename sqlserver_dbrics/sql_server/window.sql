/* Because SQL executes WHERE before DENSE_RANK(), wrap your window calculation 
inside a CTE first, then filter in the outer SELECT:*/

WITH CityRankedOrders AS (
    SELECT 
        region,
        customer_city,
        orderno,
        orderdate,
        ordervalue,
        DENSE_RANK() OVER (
            PARTITION BY customer_city 
            ORDER BY ordervalue DESC
        ) AS CityRank
    FROM dbo.orders
    WHERE order_status = 'Completed'
      AND orderdate BETWEEN '2026-01-01' AND '2026-01-31'
)
SELECT 
    region,
    customer_city,
    orderno,
    ordervalue, cityrank
FROM CityRankedOrders
WHERE CityRank = 1
ORDER BY region, ordervalue DESC;


/* joining emp and dept performances, against completed orders only  */

WITH EmpSales AS (
    SELECT -- employee wise completed orders total value
        e.empno,
        e.empname,
        e.deptno,
        d.deptname,
        COALESCE(SUM(o.ordervalue), 0) AS TotalSales
    FROM dbo.emps e
    INNER JOIN dbo.dept d ON e.deptno = d.deptno
    LEFT JOIN dbo.orders o 
        ON e.empno = o.empid AND o.order_status = 'Completed'
    GROUP BY e.empno, e.empname, e.deptno, d.deptname
),
DeptBenchmark AS (
    SELECT -- using emp performance dept performance is calculted here
        empno,
        empname,
        deptname,
        TotalSales,
        CAST(AVG(TotalSales) OVER (PARTITION BY deptno) AS DECIMAL(12, 2)) AS DeptAvgSales
    FROM EmpSales
)
SELECT 
    empname,
    deptname,
    TotalSales,
    DeptAvgSales,
    TotalSales - DeptAvgSales AS DiffFromDeptAvg,
    CASE 
        WHEN TotalSales > DeptAvgSales THEN 'Above Avg'
        ELSE 'Below Avg'
    END AS PerformanceFlag
FROM DeptBenchmark
ORDER BY deptname, TotalSales DESC;


/* 
Recursive CTE (Full Multi-Level Org Chart from mgr_id)
Remember your mgr_id hierarchy in dbo.emps (Ramesh -> Divya / Lakshmi -> Engineers & Analysts)? 
A Recursive CTE walks down that tree automatically regardless of how many management levels exist:
*/

WITH OrgHierarchy AS (
    -- 1. Anchor Member: Top-level boss (mgr_id IS NULL)
    SELECT 
        empno,
        empname,
        title,
        mgr_id,
        1 AS OrgLevel,
        CAST(empname AS VARCHAR(500)) AS ReportingPath
    FROM dbo.emps
    WHERE mgr_id IS NULL

    UNION ALL

    -- 2. Recursive Member: Join employees whose mgr_id matches the previous level
    SELECT 
        e.empno,
        e.empname,
        e.title,
        e.mgr_id,
        h.OrgLevel + 1,
        CAST(h.ReportingPath + ' -> ' + e.empname AS VARCHAR(500))
    FROM dbo.emps e
    INNER JOIN OrgHierarchy h       -- recursive calling itself 
        ON e.mgr_id = h.empno
)
SELECT 
    OrgLevel,
    empno,
    empname,
    title,
    ReportingPath
FROM OrgHierarchy
ORDER BY OrgLevel, ReportingPath;

/* GOAL : top2 performing employees in each dept*/

WITH   emptotal
AS     (SELECT   empid,
                 sum(ordervalue) totalval
        FROM     orders
        -- where order_status = 'Completed'
        GROUP BY empid),
 empranks as ( SELECT d.deptname,
       e.empno,e.empname, 
       emptotal.totalval as emptotalval,
       rank() over (partition by d.deptname order by emptotal.totalval DESC) as emprank
FROM   dept AS d
       INNER JOIN
       emps AS e
       ON d.deptno = e.deptno
       INNER JOIN
       emptotal
       ON emptotal.empid = e.empno) 
       select deptname, empname, emptotalval, emprank , empno from empranks 
       where emprank <= 2



/* server details */
       SELECT
    local_net_address AS ServerIPAddress,
    local_tcp_port AS SqlServerPort,
    client_net_address AS ClientIPAddress
FROM sys.dm_exec_connections
WHERE session_id = @@SPID;

/* postgres dvk_prem dvk_prem port 5432 */

