use car_insurance

with monthlysales as
(
SELECT -- to get the monthly aggregation 
        FORMAT(orderdate, 'yyyy-MM') AS OrderMonth,
        SUM(ordervalue) AS MonthlyRevenue
    FROM dbo.orders
    WHERE order_status = 'Completed'
    GROUP BY FORMAT(orderdate, 'yyyy-MM')
) ,
monthlygrowth as(
    select  -- to get current month and last month
        ordermonth, 
        MonthlyRevenue as monthrevenue, 
        lag(monthlyrevenue) over (order by ordermonth) prevmonth
    from monthlysales)
select  -- to get the % of growth of loss 
    ordermonth, monthrevenue,prevmonth, 
cast((( monthrevenue - prevmonth)/ nullif(prevmonth,0) ) as decimal(10,6)) as diffnet
from monthlygrowth

select count(*) from dbo.orders

/* region performance */
SELECT 
    ISNULL(region, 'ALL REGIONS') AS Region,
    ISNULL(customer_segment, 'Region Subtotal') AS Segment,
    COUNT(*) AS OrderCount,
    SUM(ordervalue) AS TotalGrossValue
FROM dbo.orders
WHERE order_status = 'Completed'
GROUP BY ROLLUP(region, customer_segment);

SELECT * FROM ORDERS WHERE product_category = 'Third-Party'

select product_category, sum(case when order_status = 'Completed' then ordervalue else 0 end)
from orders group by product_category

/* exam */
/* Goal: Show each product_category along with its total completed revenue, 
average discount percentage, and maximum single order value, sorted by highest revenue.*/

with orderstats as 
(
select product_category, 
    count(ordervalue) as Nos_orders, 
    sum(ordervalue) as total_revenue,
    max(ordervalue) as highest_order_value,
    sum (discount_pct) as Total_pct, 
    sum(case when order_status = 'Completed' then ordervalue else 0 end) as completed_orders_revenue
    from orders group by product_category
) 
select product_category , 
CAST(
        (CAST(total_pct AS DECIMAL(18, 4)) * 1.0) / NULLIF(nos_orders, 0)
        AS DECIMAL(10, 2)
    ) AS average_discount, 
total_revenue , highest_order_value, 
completed_orders_revenue from orderstats
order by total_revenue desc

