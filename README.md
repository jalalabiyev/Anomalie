# Building Permit ELT (PostgreSQL) — Bronze → Silver

Small ELT workflow for a raw permits table.

## Dataset
- Source table: `bronze.building_permit_raw`

## What I did (Silver)
- Safe type casting (dates/numerics)
- ISO timestamp date parsing (`YYYY-MM-DDT00:00:00.000` → `DATE`)
- Deduplication by business key (`permitnum`) using window functions

## Data issues found (and fixed)
- Date format mismatch in raw (`...T00:00:00.000`)
- All columns stored as TEXT
- Duplicate business keys (`permitnum`)
- Non-standard column names (quoted identifiers)

## Scripts
- `checks.sql` — bronze + silver--- transform

API_URL = "https://data.calgary.ca/resource/c2es-76ed.json"

I have already uploaded this data to PostgreSQL as bronze.
