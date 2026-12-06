-- 1. Confirm SQL Server 2025 is active
SELECT @@VERSION;

-- 2. Create a database and switch to it
CREATE DATABASE LocalDevDB;
GO
USE LocalDevDB;
GO

-- 3. Create a table, insert a row, and query it
CREATE TABLE PipelineRuns (
    RunID INT IDENTITY(1,1) PRIMARY KEY,
    PipelineName NVARCHAR(100),
    Status NVARCHAR(20),
    RunTimestamp DATETIME2 DEFAULT SYSDATETIME()
);

INSERT INTO PipelineRuns (PipelineName, Status)
VALUES ('Ingest_Sales_Bronze', 'Succeeded');

SELECT * FROM PipelineRuns;
