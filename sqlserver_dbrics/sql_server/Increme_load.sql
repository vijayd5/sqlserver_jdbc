/* incremental ingestion*/

-- 1. Watermark table to track pipeline state
CREATE TABLE dbo.etl_watermark (
    pipeline_name   VARCHAR(100) PRIMARY KEY,
    last_loaded_id  INT NOT NULL,
    last_run_time   DATETIME2 DEFAULT SYSDATETIME()
);

INSERT INTO dbo.etl_watermark (pipeline_name, last_loaded_id)
VALUES ('orders_incremental_load', 6024)

SELECT TOP 0 
    orderno, orderdate, ordervalue, discount_pct,
    CAST(ordervalue * (1 - discount_pct / 100.0) AS DECIMAL(12, 2)) AS net_revenue,
    product_category, order_status, region, customer_city, empid,
    SYSDATETIME() AS dw_updated_at
INTO dbo.fact_orders
FROM dbo.orders;

ALTER TABLE dbo.fact_orders ADD CONSTRAINT PK_fact_orders PRIMARY KEY (orderno);

select * from fact_orders -- will rerturn no rows

/* incremental load procedure */
CREATE OR ALTER PROCEDURE dbo.usp_RunIncrementalOrdersETL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Watermark INT;
    DECLARE @MaxLoadedID INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Read current watermark
        SELECT @Watermark = last_loaded_id 
        FROM dbo.etl_watermark WITH (UPDLOCK)
        WHERE pipeline_name = 'orders_incremental_load';

        -- 2. Extract only new/changed rows into a Temp Table (#Batch)
        SELECT 
            orderno, orderdate, ordervalue, discount_pct,
            CAST(ordervalue * (1 - discount_pct / 100.0) AS DECIMAL(12, 2)) AS net_revenue,
            product_category, order_status, region, customer_city, empid
        INTO #Batch
        FROM dbo.orders
        WHERE orderno > @Watermark;

        -- Exit cleanly if no new data arrived
        IF NOT EXISTS (SELECT 1 FROM #Batch)
        BEGIN
            COMMIT TRANSACTION;
            PRINT 'No new rows to process.';
            RETURN;
        END;

        -- 3. Idempotent Upsert (MERGE) into Target Fact Table
        MERGE INTO dbo.fact_orders AS Target
        USING #Batch AS Source
        ON Target.orderno = Source.orderno
        WHEN MATCHED THEN
            UPDATE SET
                Target.order_status  = Source.order_status,
                Target.ordervalue    = Source.ordervalue,
                Target.net_revenue   = Source.net_revenue,
                Target.dw_updated_at = SYSDATETIME()
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (orderno, orderdate, ordervalue, discount_pct, net_revenue, product_category, order_status, region, customer_city, empid)
            VALUES (Source.orderno, Source.orderdate, Source.ordervalue, Source.discount_pct, Source.net_revenue, Source.product_category, Source.order_status, Source.region, Source.customer_city, Source.empid);

        -- 4. Advance Watermark atomically
        SELECT @MaxLoadedID = MAX(orderno) FROM #Batch;

        UPDATE dbo.etl_watermark
        SET last_loaded_id = @MaxLoadedID,
            last_run_time  = SYSDATETIME()
        WHERE pipeline_name = 'orders_incremental_load';

        COMMIT TRANSACTION;
        PRINT 'Batch loaded successfully up to orderno: ' + CAST(@MaxLoadedID AS VARCHAR(20));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


ALTER TABLE dbo.fact_orders
ADD CONSTRAINT DF_fact_orders_dw_updated_at 
DEFAULT SYSDATETIME() FOR dw_updated_at;

-- Execute your incremental pipeline to load the 48 January 2026 orders (6001-6048)!
EXEC dbo.usp_RunIncrementalOrdersETL;

SELECT * FROM dbo.etl_watermark;

use car_insurance

SELECT TOP 10 * FROM dbo.fact_orders;

-- Verify watermark moved to 6048 and fact_orders populated
SELECT * FROM dbo.etl_watermark;
SELECT COUNT(*) AS LoadedFactRows FROM dbo.fact_orders;
