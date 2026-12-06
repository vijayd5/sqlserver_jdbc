/* rank over, dense rank over */
USE car_insurance; 

/* simple rankig */
select o.orderno, o.orderdate , o.ordervalue, d.deptno, e.empno , 
rank() over (order by ordervalue desc) 
from dept d join emps e on e.deptno = d.deptno join orders o on o.empid = e.empno

/* when same ranking is given watch subsequent rank how handled between these two functions */
select e.empno, o.ordervalue, o.orderno,
rank() over (order by ordervalue desc) valuetank ,
dense_rank() over (order by ordervalue desc) valuetank 
from orders o join emps e on o.empid = e.empno 
where o.order_status = 'Completed'

/* employee performance */
select e.empno, e.empname, 
sum (o.ordervalue) over (partition by o.empid  order by orderdate) as emprunning_total
from emps e join orders o on e.empno = o.empid


/* current order previous order difference */
select e.empno, e.empname, o.ordervalue, 
lag(o.ordervalue) over (partition by o.empid  order by orderdate) as prrevorder,
o.ordervalue - lag(o.ordervalue) over (partition by o.empid  order by orderdate) as diff
from emps e join orders o on e.empno = o.empid

/* rank of the order with the employee performance and difference from previous order */
SELECT  e.empname, o.orderno, o.orderdate, o.ordervalue,
    -- Compare RANK vs DENSE_RANK on tied order values
    RANK() OVER (ORDER BY o.ordervalue DESC) AS ValueRank,
    DENSE_RANK() OVER (ORDER BY o.ordervalue DESC) AS DenseValueRank,
    -- Running cumulative revenue per employee over time
    SUM(o.ordervalue) OVER (PARTITION BY o.empid ORDER BY o.orderdate) AS EmpRunningTotal,
    -- Difference from the employee's previous order
    o.ordervalue - LAG(o.ordervalue) OVER (PARTITION BY o.empid ORDER BY o.orderdate) AS DiffFromPrevOrder
FROM dbo.orders o
INNER JOIN dbo.emps e ON o.empid = e.empno
WHERE o.order_status = 'Completed'


select top 2 * from emps


