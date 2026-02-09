-- Data quality analysis for trip data
-- Run with: dbt compile -s analyses/trips_data_quality.sql
-- Then execute the compiled SQL against your warehouse

-- Check for null vendor IDs in raw data (these should be filtered by staging)
select
    'green_tripdata' as source_table,
    count(*) as total_records,
    count(case when vendorid is null then 1 end) as null_vendor_records,
    round(100.0 * count(case when vendorid is null then 1 end) / count(*), 2) as null_vendor_pct
from {{ source('raw', 'green_tripdata') }}

union all

select
    'yellow_tripdata' as source_table,
    count(*) as total_records,
    count(case when vendorid is null then 1 end) as null_vendor_records,
    round(100.0 * count(case when vendorid is null then 1 end) / count(*), 2) as null_vendor_pct
from {{ source('raw', 'yellow_tripdata') }}
