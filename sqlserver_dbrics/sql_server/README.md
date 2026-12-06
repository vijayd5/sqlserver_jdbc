# sql_server/ — T-SQL Scripts for the car_insurance SQL Server Project

These scripts build and exercise the `car_insurance` database on the local SQL Server 2025 instance that Databricks reads over the Pinggy JDBC tunnel. They are organized by topic; run order is roughly: `db creation demo.sql` / `server_version.sql` → `Claims.sql` → `EDA_orders.sql` → `Increme_load.sql` → the analysis/pattern scripts.

## Purpose of Each Script

### `db creation demo.sql`
Sanity check for a fresh SQL Server install: confirms the version (`@@VERSION`), creates a demo database `LocalDevDB`, builds a small `PipelineRuns` audit table, inserts one row, and queries it back.

### `server_version.sql`
Returns SQL Server product version, level, edition, and update level via `SERVERPROPERTY` — used to confirm SQL Server 2025 is the active instance.

### `Claims.sql`
Foundational DDL + DML for `dbo.emps` and `dbo.dept`: inserts employees and departments, adds primary keys, foreign keys (`emp_dept_fk`, self-referencing `mgr_id`), a salary CHECK constraint, and an auto-generated `id_card_number` default. Then practices joins, correlated subqueries (above-dept-average salaries, departments with zero employees), HAVING-based performance checks, and an EXCEPT query for non-performers. Also probes `dbo.customers` / `dbo.claims` / `dbo.policies` row counts.

### `EDA_orders.sql`
Core order-fact setup: creates `dbo.orders` with typed CHECK constraints (status, segment, region, positive value, discount range) and a region-to-city alignment constraint. Seeds 48 orders (Jan 2026) across 4 regions x 4 cities. Then runs EDA: per-region/city aggregation, unassigned-order checks with `COALESCE`, conditional aggregation (completed/pending/cancelled/returned by region), auto-timestamp default column add/drop, and net-revenue analysis by product category.

### `Increme_load.sql`
Incremental ETL pattern: creates the `dbo.etl_watermark` state table and empty `dbo.fact_orders` (with computed `net_revenue`), then the `usp_RunIncrementalOrdersETL` stored procedure — reads the watermark with `UPDLOCK`, extracts only new rows into `#Batch`, MERGEs idempotently into the fact table, advances the watermark atomically inside a transaction, and exits cleanly when nothing is new.

### `Insert_Feb.sql`
Synthetic-data generator: derives February orders from January by shifting dates (+1 month), bumping order numbers (+50), jittering values with `CRYPT_GEN_RANDOM`, and adding a GST column. Includes the `DATEADD/DATEDIFF` month-boundary pattern with explanatory comments.

### `json_file.sql`
Ingests a JSON file from disk (`OPENROWSET BULK`) into `dbo.orders` via `OPENJSON` with a `WITH` schema, applying defensive cleaning (invalid status/segment/region defaults, city-to-region fallback), skipping existing order numbers, then runs the incremental ETL procedure and verifies the watermark.

### `json_orders.sql`
Same OPENJSON ingestion but from an inline API payload (two simulated orders). Also contains the **server administration section**: creates the `dbricks_etl` SQL login + `db_datareader` user used by Databricks JDBC, plus verification queries (mixed-mode auth, login status, role membership) and notes on TCP/IP port 1433, the Pinggy tunnel, and the required JDBC URL update. (⚠️ password redacted in this repo copy.)

### `lag lead.sql`
Window-function practice: `ROW_NUMBER`/`RANK`/`DENSE_RANK` differences, partitioned per-region ranking, employee running totals and moving averages (`ROWS BETWEEN 1 PRECEDING AND CURRENT ROW`), and `LAG`/`LEAD` for order-to-order comparison — ending with a per-city rank + city total exercise for Jan 2026.

### `mom.sql`
Month-over-month revenue growth via CTEs + `LAG`, region rollups (`GROUP BY ROLLUP` with `ISNULL` labels), and a category-performance exam query computing average discount and completed revenue with `NULLIF` guards.

### `pivot.sql`
`PIVOT` examples (region x product-category revenue; manager x department sales), `OUTER APPLY` to fetch each employee's best order, and the `vw_OrderSummary` view joining orders→emps→dept with net-value and unassigned-rep labels.

### `Rank.sql`
Ranking functions side by side (`RANK` vs `DENSE_RANK` on tied values), employee running totals, and previous-order differences via `LAG` — a compact reference for window-ranking behavior.

### `SCD2.sql`
Slowly Changing Dimension Type 2: builds `dim_emps_scd2` with surrogate key + `valid_from`/`valid_to`/`is_current`, loads from `emps`, simulates a manager change, then syncs with a `MERGE` using `OUTPUT $action` to close the old row and insert the new version. Verifies history and shows the point-in-time join (`orderdate BETWEEN valid_from AND valid_to`).

### `Upsert_merge.sql`
Minimal `MERGE` upsert pattern: stage department rows that either update an existing `deptno` or insert a new one — the same pattern the incremental ETL procedure uses.

### `window.sql`
More window-function patterns: filtering on a window rank (CTE wrapper because WHERE runs before window functions), department-average benchmarking with a performance flag, a recursive CTE that walks the `mgr_id` org chart building `ReportingPath`, and top-2 performers per department. Ends with a connection-details query (`sys.dm_exec_connections`).

### `Data_Engg_patterns.sql`
Scratch snippet: inspects a specific check constraint (`sys.check_constraints`) on `dbo.orders`; placeholder for scenario 6.2 / capstone notes.

## Related Data Files

Large seed CSVs live in a Unity Catalog volume (`claims.csv`, `customers.csv`, `policies.csv`) — see the parent [README.md](../README.md) for the full project architecture (Pinggy tunnel → JDBC → Databricks).
