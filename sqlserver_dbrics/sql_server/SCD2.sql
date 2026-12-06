USE car_insurance;

DROP TABLE IF EXISTS dbo.dim_emps_scd2;

CREATE TABLE dbo.dim_emps_scd2 (
    emp_sk         INT IDENTITY(1,1) PRIMARY KEY, -- Surrogate Key
    empno          INT NOT NULL,                  -- Natural Key
    empname        VARCHAR(200),
    title          VARCHAR(25),
    deptno         INT,
    mgr_id         INT,
    salary         DECIMAL(10, 2),
    id_card_number INT,
    valid_from     DATETIME2 NOT NULL,
    valid_to       DATETIME2 NOT NULL,
    is_current     BIT NOT NULL
);

-- 1. Initial load from dbo.emps
INSERT INTO dbo.dim_emps_scd2 (
    empno, empname, title, deptno, mgr_id, salary, id_card_number, 
    valid_from, valid_to, is_current
)
SELECT 
    empno, empname, title, deptno, mgr_id, salary, id_card_number,
    '2026-01-01', '9999-12-31', 1
FROM dbo.emps;


-- 2. Simulate a manager reassignment in source table dbo.emps
UPDATE dbo.emps 
SET mgr_id = 10005 
WHERE empno = 10002;


-- 3. SCD Type 2 Sync (Tracks title, deptno, mgr_id, and salary changes)
DECLARE @Now DATETIME2 = SYSDATETIME();
INSERT INTO dbo.dim_emps_scd2 (
    empno, empname, title, deptno, mgr_id, salary, id_card_number, 
    valid_from, valid_to, is_current
)
SELECT 
    empno, empname, title, deptno, mgr_id, salary, id_card_number, 
    @Now AS valid_from, 
    '9999-12-31' AS valid_to, 
    1 AS is_current
FROM (
    MERGE INTO dbo.dim_emps_scd2 AS Target
    USING dbo.emps AS Source
    ON Target.empno = Source.empno AND Target.is_current = 1
    WHEN MATCHED AND (
        ISNULL(Target.title, '')   <> ISNULL(Source.title, '') OR 
        ISNULL(Target.deptno, -1)  <> ISNULL(Source.deptno, -1) OR 
        ISNULL(Target.mgr_id, -1)  <> ISNULL(Source.mgr_id, -1) OR 
        ISNULL(Target.salary, -1)  <> ISNULL(Source.salary, -1)
    ) THEN
        UPDATE SET 
            Target.valid_to   = @Now,
            Target.is_current = 0
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (
            empno, empname, title, deptno, mgr_id, salary, id_card_number,
            valid_from, valid_to, is_current
        )
        VALUES (
            Source.empno, Source.empname, Source.title, Source.deptno, Source.mgr_id, 
            Source.salary, Source.id_card_number,
            @Now, '9999-12-31', 1
        )
    OUTPUT $action AS MergeAction, Source.*
) AS Changes
WHERE MergeAction = 'UPDATE';

-- 4. Verify historical + current versions for empno 10002
SELECT * 
FROM dbo.dim_emps_scd2 
WHERE empno = 10016 
ORDER BY valid_from;

SELECT 
    emp_sk,
    empno,
    empname,
    mgr_id,
    valid_from,
    valid_to,
    is_current
FROM dbo.dim_emps_scd2
WHERE empno = 10002
ORDER BY valid_from;

/* insert test */

INSERT INTO dbo.emps
(
    empno,
    empname,
    title,
    deptno,
    mgr_id,
    salary,
    id_card_number
)
VALUES
(
    10016,
    'Alex Johnson',
    'Analyst',
    10,
    10002,
    65000.00,
    123456789
);

--RUN STEP 3 & VERIFY THE INSERT 
SELECT * FROM dbo.dim_emps_scd2 where empno = '10016'

/* join scd2 table and source table emp */

SELECT 
    o.orderno,
    o.orderdate,
    o.ordervalue,
    d.empno, d.empname,
    d.mgr_id AS ManagerAtTimeOfOrder,
    d.is_current
FROM dbo.orders o
INNER JOIN dbo.dim_emps_scd2 d
    ON o.empid = d.empno
   AND o.orderdate >= d.valid_from
   AND o.orderdate <  d.valid_to
WHERE o.empid = 10002 


