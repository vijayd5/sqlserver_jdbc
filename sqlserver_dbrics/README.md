# jdbc_sqlserver — SQL Server → Databricks JDBC Connectivity Project

## Overview

This project demonstrates and debugs reading data from a **local Microsoft SQL Server** instance into **Databricks** using Spark's JDBC data source. The SQL Server runs on a laptop (port 1433) and is exposed to the internet through a **Pinggy free TCP tunnel**, since the local machine has no public IP.

The working proof of concept reads `dbo.fact_orders` from the `car_insurance` database into a Spark DataFrame.

## Project Scope

| Item | Details |
| --- | --- |
| Workspace folder | `/Workspace/Users/vijaykumar.oracle@gmail.com/jdbc_sqlserver` |
| Notebook | `New Notebook 2026-12-05 20:15:48` (only asset in folder) |
| Source system | SQL Server (local, port `1433`) |
| Source database | `car_insurance` |
| Source table | `dbo.fact_orders` |
| SQL login user | `dbricks_etl` |
| Access method | Pinggy TCP tunnel (SSH reverse tunnel to `a.pinggy.io`) |
| Compute | Databricks Spark (serverless/cluster) with built-in MSSQL JDBC driver |
| Status | ✅ JDBC read working (2026-12-05, latest tunnel session) |

## Architecture

```
┌─────────────────────┐         ┌──────────────────┐         ┌───────────────────────┐
│  Local SQL Server   │  TCP    │  Pinggy Tunnel   │   TCP   │  Databricks Spark     │
│  car_insurance DB   │◄───────►│  a.pinggy.io     │◄────────►│  spark.read.jdbc()    │
│  127.0.0.1:1433     │         │  :443 (SSH)      │         │  (JDBC MSSQL dialect) │
└─────────────────────┘         └──────────────────┘         └───────────────────────┘
```

## Technical Details

### 1. Tunnel Setup (Pinggy)

The local SQL Server is published via an SSH reverse tunnel:

```
ssh -p 443 -R0:127.0.0.1:1433 tcp@a.pinggy.io
```

Pinggy prints a public TCP address, e.g.:

```
tcp://htmit-2401-4900-88e4-f1d6-5ded-b253-6358-a7ad.run.pinggy-free.link:37449
```

**Important:** on the free plan the tunnel host and port are **ephemeral** — they change every time the tunnel restarts. The `jdbc_host` / `jdbc_port` variables in the notebook must be updated to the currently active tunnel URL before running.

### 2. JDBC Connection (working configuration)

```
jdbc:sqlserver://<tunnel-host>:<tunnel-port>;databaseName=car_insurance;encrypt=false;trustServerCertificate=true
```

Read pattern:

- `spark.read.format("jdbc")` with options `url`, `dbtable = dbo.fact_orders`, `user = dbricks_etl`, `password` (see note below)
- Row count verified via `.count()`, previewed with `display(df)`

### 3. Debugging Journey (cells 1–3)

| Attempt | Config | Result |
| --- | --- | --- |
| Cell 1 | `encrypt=true` | ❌ `FAILED_JDBC.CONNECTION` / SQLSTATE `HV000` — TLS handshake failure through the tunnel |
| Cell 2 | `encrypt=false`, first tunnel (`wsjbu-…:41487`) | ❌ `Login failed for user 'dbricks_etl'` — tunnel connected but stale/expired session rejected the login |
| Cell 3 | `encrypt=false`, fresh tunnel (`htmit-…:37449`) | ✅ Success — `dbo.fact_orders` read into Spark |

Key learnings:

- `encrypt=false;trustServerCertificate=true` is required for this tunnel setup; TLS (`encrypt=true`) fails through Pinggy.
- A reused/stale tunnel URL can connect at TCP level yet still fail login — restarting the tunnel (new host/port) resolved it.

## Related Unity Catalog Assets

Two catalogs were created alongside this project as (currently empty) landing targets:

- `sqlserver_06dec_catalog`
- `sqlserver_destination_catalog_06dec` → schema `sqlserver_landing` (empty)

## Security Notes / Recommendations

- ⚠️ Credentials are redacted in this repo copy. In the Databricks workspace the SQL password is hardcoded in the notebook — recommended: move it to a Databricks **secret scope** and read via `dbutils.secrets.get()`, or use a Unity Catalog **connection** object.
- ⚠️ Free Pinggy tunnels expose SQL Server to the public internet (unauthenticated TCP). Use only for demos; prefer a fixed-tail or token-protected tunnel for anything longer-lived.
- `encrypt=false` means credentials cross the tunnel in cleartext — acceptable only because of the demo context above.

## Next Steps (suggested)
- Persist `dbo.fact_orders` into `sqlserver_destination_catalog_06dec.sqlserver_landing` (or `sqlserver_06dec_catalog`) as a Delta table.
- Replace hardcoded credentials with a secret scope.
- Add the remaining `car_insurance` tables (dimensions) to the read pipeline.
