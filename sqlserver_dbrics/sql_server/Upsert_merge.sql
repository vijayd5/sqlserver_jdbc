/* merge used in sync source and target taboes in data mart */

-- Example: Staging new/updated department names into dbo.dept
MERGE INTO dbo.dept AS Target
USING (
    VALUES 
        (60, 'Product Engineering'), -- Exists -> will UPDATE name
        (10, 'Customer Success')     -- New    -> will INSERT row
) AS Source (deptno, deptname)
ON Target.deptno = Source.deptno
WHEN MATCHED THEN
    UPDATE SET Target.deptname = Source.deptname
WHEN NOT MATCHED BY TARGET THEN
    INSERT (deptno, deptname)
    VALUES (Source.deptno, Source.deptname);

    -- select * from dept

