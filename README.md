# dbt Analytics Transformation - NYC Taxi Data

> Transform raw NYC taxi trip data into analysis-ready reporting tables using dbt's layered transformation approach (staging, intermediate, marts).

## Overview

### What is this?

A complete dbt (data build tool) project that takes raw NYC green and yellow taxi trip data and transforms it through multiple layers into clean, tested, documented tables ready for dashboards and analysis. It demonstrates analytics engineering best practices including layered modeling, incremental materialization, cross-database macros, and comprehensive testing.

### Why use this?

Raw taxi trip data comes in two separate datasets (green and yellow taxis) with different column names, inconsistent types, duplicate records, and no enrichment. Manually writing SQL transformations to clean, unify, deduplicate, and aggregate this data is error-prone and hard to maintain. This dbt project automates the entire transformation pipeline with version-controlled SQL, built-in testing, and generated documentation.

### When to use this?

Use this after raw taxi data has been loaded into your data warehouse (DuckDB for local development or BigQuery for production). This project sits between data ingestion and data consumption -- it turns raw data into the tables that analysts and dashboards query directly.

**Example use cases:**
- Building monthly revenue reports by taxi zone and service type
- Analyzing trip patterns across NYC boroughs
- Creating a star schema data model for BI tools (Looker, Metabase, Tableau)
- Learning dbt patterns: staging/intermediate/marts layers, incremental models, custom macros, seed data

---

## Quick Start

### Prerequisites

- Python 3.10+
- Raw taxi data loaded into DuckDB or BigQuery (green_tripdata and yellow_tripdata tables)

### Installation

```bash
git clone https://github.com/leeroopedia/workflow-datatalksclub-data-engineering-zoomcamp-dbt-analytics-transformation.git
cd workflow-datatalksclub-data-engineering-zoomcamp-dbt-analytics-transformation

# Option A: Automated setup
chmod +x scripts/setup.sh
./scripts/setup.sh

# Option B: Manual setup
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
dbt deps
```

### Configure Your Profile

```bash
# Copy the example profile and edit it
mkdir -p ~/.dbt
cp profiles/profiles.example.yml ~/.dbt/profiles.yml
# Edit ~/.dbt/profiles.yml with your database settings
```

### Basic Usage

```bash
# Load seed data (taxi zones, payment types)
dbt seed

# Build all models (staging -> intermediate -> marts)
dbt build

# Run tests to validate data quality
dbt test

# Generate and serve documentation
dbt docs generate
dbt docs serve
```

Or run the full pipeline in one command:

```bash
./scripts/run_pipeline.sh dev    # Development target
./scripts/run_pipeline.sh prod   # Production target
```

---

## Project Structure

```
.
├── README.md
├── dbt_project.yml              # Project configuration and materialization settings
├── packages.yml                 # External dbt packages (dbt_utils, codegen)
├── requirements.txt             # Python dependencies
├── profiles/
│   └── profiles.example.yml     # Example dbt profile for DuckDB and BigQuery
├── models/
│   ├── staging/                 # Layer 1: Clean and standardize raw data
│   │   ├── sources.yml          #   Raw source declarations with freshness checks
│   │   ├── schema.yml           #   Staging model tests and column docs
│   │   ├── stg_green_tripdata.sql
│   │   └── stg_yellow_tripdata.sql
│   ├── intermediate/            # Layer 2: Business logic, unions, deduplication
│   │   ├── schema.yml           #   Intermediate model tests and column docs
│   │   ├── int_trips_unioned.sql
│   │   └── int_trips.sql
│   └── marts/                   # Layer 3: Final tables for consumption
│       ├── schema.yml           #   Mart model tests, contracts, relationships
│       ├── dim_zones.sql        #   Zone dimension table
│       ├── dim_vendors.sql      #   Vendor dimension table
│       ├── fct_trips.sql        #   Trip fact table (incremental)
│       └── reporting/
│           ├── schema.yml
│           └── fct_monthly_zone_revenue.sql  # Monthly revenue aggregation
├── macros/                      # Reusable SQL generation logic
│   ├── macros_properties.yml    #   Macro documentation
│   ├── get_trip_duration_minutes.sql  # Cross-DB duration calculation
│   ├── get_vendor_data.sql      #   Vendor ID to name mapping
│   └── safe_cast.sql            #   BigQuery-safe type casting
├── seeds/                       # Static reference data loaded via dbt seed
│   ├── seeds_properties.yml     #   Seed documentation and tests
│   ├── taxi_zone_lookup.csv     #   265 NYC taxi zones
│   └── payment_type_lookup.csv  #   Payment type code descriptions
├── analyses/                    # Ad-hoc analytical queries
│   └── trips_data_quality.sql
├── tests/                       # Custom data tests (placeholder)
├── snapshots/                   # SCD Type 2 snapshots (placeholder)
└── scripts/
    ├── setup.sh                 # One-command project setup
    └── run_pipeline.sh          # Full pipeline execution script
```

**Why this structure?** This follows standard dbt project conventions with the three-layer modeling pattern (staging/intermediate/marts) recommended by dbt Labs. Staging models are materialized as views (cheap to compute, always up-to-date), while intermediate and mart models are materialized as tables (faster queries for downstream consumers). The `fct_trips` mart uses incremental materialization to efficiently handle large datasets.

---

## Configuration

### dbt_project.yml Settings

| Setting | Description | Default |
|---------|-------------|---------|
| `profile` | dbt profile name (must match `~/.dbt/profiles.yml`) | `taxi_rides_ny` |
| `vars.dev_start_date` | Start date filter for dev environment | `2019-01-01` |
| `vars.dev_end_date` | End date filter for dev environment | `2019-02-01` |
| `staging.materialized` | How staging models are materialized | `view` |
| `intermediate.materialized` | How intermediate models are materialized | `table` |
| `marts.materialized` | How mart models are materialized | `table` |

### Supported Targets

| Target | Adapter | Use Case |
|--------|---------|----------|
| DuckDB | `dbt-duckdb` | Local development, testing, small datasets |
| BigQuery | `dbt-bigquery` | Production, large-scale processing |

### Environment Variables (BigQuery only)

| Variable | Description |
|----------|-------------|
| `GCP_PROJECT_ID` | Google Cloud project ID for BigQuery |

---

## Detailed Usage

### Step-by-Step Guide

**1. Project Configuration** - The `dbt_project.yml` defines project structure, materialization strategies, and development variables. No changes needed for DuckDB local development.

**2. Source Declaration** - Raw data sources (green_tripdata, yellow_tripdata) are declared in `models/staging/sources.yml` with Jinja conditionals for cross-database support and freshness monitoring.

**3. Staging Layer** - Two staging models clean and standardize raw data:
- `stg_green_tripdata`: Renames `lpep_*` columns, casts types, filters nulls
- `stg_yellow_tripdata`: Renames `tpep_*` columns, casts types, filters nulls

**4. Intermediate Layer** - Two intermediate models apply business logic:
- `int_trips_unioned`: UNION ALL of green + yellow with service_type discriminator
- `int_trips`: Surrogate key generation, payment type enrichment, deduplication via QUALIFY

**5. Marts Layer** - Four final models for consumption:
- `fct_trips`: Star schema fact table with zone enrichment (incremental)
- `dim_zones`: Zone dimension from seed data
- `dim_vendors`: Vendor dimension derived from trip data
- `fct_monthly_zone_revenue`: Pre-aggregated monthly revenue by zone

**6. Testing and Documentation** - Schema tests validate not_null, unique, accepted_values, and relationships. Run `dbt test` after building models.

### Model DAG (Dependency Graph)

```
sources.yml (raw.green_tripdata, raw.yellow_tripdata)
    │
    ├── stg_green_tripdata (view)
    │       │
    └── stg_yellow_tripdata (view)
            │
            ├── int_trips_unioned (table)
            │       │
            │       └── int_trips (table)
            │               │
seeds ──────┤               ├── fct_trips (incremental)
            │               │       │
            │               │       ├── dim_vendors (table)
            │               │       │
            │               │       └── fct_monthly_zone_revenue (table)
            │               │
            └───────────────└── dim_zones (table)
```

### Advanced Options

```bash
# Run only staging models
dbt build --select staging.*

# Run a specific model and its dependencies
dbt build --select +fct_trips

# Full refresh (rebuild incremental models from scratch)
dbt build --full-refresh

# Run only tests
dbt test

# Check source freshness
dbt source freshness

# Generate and browse documentation
dbt docs generate
dbt docs serve --port 8080
```

---

## Development

### Running Tests

```bash
# All tests
dbt test

# Tests for a specific model
dbt test --select fct_trips

# Tests for a specific layer
dbt test --select staging.*
```

### Key Tests Included

| Model | Test Types |
|-------|-----------|
| `stg_*` | `not_null` on vendor_id, pickup_datetime |
| `int_trips` | `unique`/`not_null` on trip_id, `accepted_values` on service_type |
| `fct_trips` | Contract enforcement, `relationships` to dim_zones, `not_null` on key fields |
| `fct_monthly_zone_revenue` | `unique_combination_of_columns` on (zone, month, service_type) |

### Adding Custom Tests

Place custom SQL test files in the `tests/` directory. Any SQL that returns rows is a failing test:

```sql
-- tests/assert_no_negative_fares.sql
select *
from {{ ref('fct_trips') }}
where fare_amount < 0
```

---

## References

- [DataTalksClub Data Engineering Zoomcamp](https://github.com/DataTalksClub/data-engineering-zoomcamp) - Source course material
- [dbt Documentation](https://docs.getdbt.com) - Official dbt docs
- [dbt Best Practices](https://docs.getdbt.com/best-practices) - Modeling best practices
- [DuckDB Documentation](https://duckdb.org/docs/) - Local development database
- [NYC TLC Trip Record Data](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page) - Original data source

---

## License

This project is for educational purposes, based on the [DataTalksClub Data Engineering Zoomcamp](https://github.com/DataTalksClub/data-engineering-zoomcamp).
