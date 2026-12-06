SELECT 
    @@SERVERNAME AS ServerName,
    DB_NAME() AS CurrentDatabase,
    SUSER_SNAME() AS LoggedInUser,
    @@VERSION AS SQLVersion;

    SELECT 
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES

select count(*), 'customers' from dbo.customers
union all
select count(*), 'claims' from dbo.claims
union all
select count(*), 'policies' from dbo.policies

select * from dbo.claims 

INSERT INTO dbo.emps (empno, empname, salary, dob, title)
VALUES (10002, 'priya vijaya kumar dhayualan', 125000, '1980-01-08', ' associated engineer');

ALTER TABLE dbo.emps
ALTER COLUMN empno INT NOT NULL;

alter table dbo.emps add primary key (empno)

create table dept (deptno int, deptname varchar(25))

insert into dept (deptno, deptname) values (20, 'Sales')

alter table dept alter column deptno int not null;

alter table dbo.dept add primary key (deptno)

select * from dbo.emps

alter table emps add constraint emp_dept_fk 
foreign key (deptno) references dbo.dept(deptno)

update dbo.emps set deptno = 10

insert into dbo.emps(10001, 'vijaya kumar dhayualan', 125000, '10/06/1977', 'engineer')

select * from dbo.dept

INSERT INTO dbo.dept (deptno, deptname)
VALUES
    (40, 'Analytics'),
    (30, 'Management');
    

    INSERT INTO dbo.emps (empno, empname, salary, dob, title)
VALUES 
    (10003, 'priya ramanathan',    142000.50, '1983-11-22', 'senior engineer'),
    (10004, 'aravind narayanan',   78000.00,  '1995-07-09', 'analyst'),
    (10005, 'divya venkatesh',     165000.00, '1980-01-30', 'manager'),
    (10006, 'suresh balaji',       112500.75, '1986-09-18', 'engineer'),
    (10007, 'meena sundaram',      84000.00, '1993-04-25', 'analyst'),
    (10008, 'ramesh krishnamurthy',190000.00, '1975-12-03', 'architect'),
    (10009, 'anitha padmanabhan',  135000.00, '1985-08-12', 'senior engineer'),
    (10010, 'vignesh murugan',     72500.00,  '1997-02-19', 'associate'),
    (10011, 'lakshmi natarajan',   155000.00, '1981-06-28', 'manager');

select * from dbo.emps

/* setting dept */
UPDATE dbo.emps
SET deptno = 30
WHERE empno IN (10003, 10005, 10007);

update dbo.emps set deptno = 40 where deptno is null

/* equ join */
select * from dbo.emps, dbo.dept where emps.deptno = dept.deptno

/* table structure */
exec sp_help 'dbo.emps'

/* not null */
ALTER TABLE dbo.emps ADD mgr_id INT NULL;

/* add foreign key */
ALTER TABLE dbo.emps
ADD CONSTRAINT FK_emps_mgr_id
FOREIGN KEY (mgr_id) REFERENCES dbo.emps(empno);

/* add salary check constraint */
ALTER TABLE dbo.emps
ADD CONSTRAINT CK_emps_salary_min CHECK (salary > 2500);

/* alter table to generate id-card from checksum() m*/
ALTER TABLE dbo.emps
ADD id_card_number INT NOT NULL 
CONSTRAINT DF_emps_id_card 
DEFAULT (ABS(CHECKSUM(NEWID())) % 900000 + 100000);

update dbo.emps set mgr_id = 10002
where empno >= 10005 and empno <> 10002

select * from dbo.emps

/* simple join */
select a.empno, a.empname, b.empno, b.empname , c.deptname
from dbo.emps a left join  dbo.emps b 
on a.mgr_id = b.empno join dbo.dept c
on a.deptno = c.deptno

/* query all rows */
select * from dbo.dept

/* simple sub query */
select e.empname  from dbo.emps e
where e.deptno IN  (select d.deptno 
from dbo.dept d where d.deptname = 'IT')

USE car_insurance; 

/* simple update */
update dept set deptname = 'admin' where deptname ='IT'


/* getting age */
SELECT 
    empno,
    empname,
    dob,
    DATEDIFF(YEAR, dob, GETDATE()) AS ApproxAge
FROM dbo.emps
ORDER BY dob ASC;


/* corr sub query */
/* 1.those getting salary more than their depts avg salary */

SELECT e.empname, e.deptno, e.salary
FROM dbo.emps e
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM dbo.emps e2
    WHERE e2.deptno = e.deptno
);

/* 2. dept with zero emps */

select * from dbo.dept

insert into dept values (50, 'reserarch')

SELECT d.deptno, d.deptname
FROM dbo.dept d
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.emps e
    WHERE e.deptno = d.deptno
);

/* having clause, to check empl performance */
SELECT 
    e.empno,
    e.empname,
    d.deptname,
    COUNT(o.orderno) AS CompletedOrders,
    SUM(o.ordervalue) AS GrossSales,
    CAST(AVG(o.ordervalue) AS DECIMAL(10, 2)) AS AvgDealSize
FROM dbo.emps e
INNER JOIN dbo.dept d 
    ON e.deptno = d.deptno
INNER JOIN dbo.orders o 
    ON e.empno = o.empid
WHERE o.order_status = 'Completed'
GROUP BY e.empno, e.empname, d.deptname
HAVING COUNT(o.orderno) >= 10
ORDER BY GrossSales DESC;

use car_insurance

/* to get non performerws */
with nonperformers as 
    (
    select empno from emps 
    except
    select distinct empid from orders
    )
select count(empno) from nonperformers
