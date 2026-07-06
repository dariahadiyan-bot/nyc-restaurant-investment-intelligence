# NYC Restaurant Investment Intelligence
### An end-to-end analytics pipeline built on Snowflake + SQL

> **Business Question:** Where should a restaurant group open their next location in NYC?

---

## Project Overview

This project analyzes 400,000+ NYC Department of Health restaurant inspection records to identify optimal restaurant expansion opportunities across New York City's five boroughs. Using a structured raw → staging → mart pipeline in Snowflake, the analysis surfaces neighborhood-level health trends, cuisine performance benchmarks, and a composite location opportunity score to support data-driven site selection decisions.

---

## Tech Stack

| Tool | Purpose |
|------|---------|
| Snowflake | Cloud data warehouse, pipeline architecture, time travel |
| SQL | Data transformation, window functions, CTEs |
| SnowSQL | CLI-based data ingestion via internal stage |
| NYC Open Data (DOHMH) | Primary data source |

---

## Pipeline Architecture

```
Raw Layer          →      Staging Layer         →      Mart Layer
─────────────────────────────────────────────────────────────────
restaurant_         →   stg_restaurant_         →   mart_restaurant_
inspections              inspections                 scores
(400K raw rows,          (cleaned, typed,            (aggregated, ranked,
 VARCHAR only)            engineered features)        window functions)
                                                  
                                                →   mart_location_
                                                    opportunity
                                                    (opportunity score
                                                     by zip code)
```

---

## Key SQL Techniques

- **Window Functions** — `RANK()`, `PERCENT_RANK()`, `PARTITION BY` to rank restaurants within borough, zip code, and cuisine type
- **CTEs** — multi-step transformation logic for the location opportunity scoring model
- **Data Type Casting** — `TRY_TO_DATE`, `TRY_TO_NUMBER` for safe type conversion
- **Feature Engineering** — `is_critical` flag, `grade_rank`, `inspection_year/month` derived columns
- **Snowflake Time Travel** — `AT (OFFSET => -60)` to query historical table state
- **Internal Stage** — CSV ingestion via `PUT` + `COPY INTO` from SnowSQL CLI

---

## Business Insights

### Borough Health Rankings
| Borough | Avg Inspection Score | Restaurant Count |
|---------|---------------------|-----------------|
| Bronx | 15.35 | 2,323 |
| Manhattan | 15.73 | 10,167 |
| Queens | 15.78 | 5,742 |
| Brooklyn | 16.34 | 6,223 |
| Staten Island | 16.78 | 914 |

> In NYC's inspection system, **lower scores = better health compliance**. The Bronx ranks #1 in health compliance despite common assumptions about the borough.

### Top Opportunity Zip Codes
The location opportunity score combines low competition density with strong area health standards to recommend optimal expansion markets.

| Rank | Zip Code | Borough | Restaurants | Avg Score | % Grade A |
|------|----------|---------|-------------|-----------|-----------|
| 1 | 10282 | Manhattan | 18 | 10.54 | 66.67% |
| 2 | 10112 | Manhattan | 18 | 10.86 | 72.22% |
| 3 | 11363 | Queens | 12 | 12.57 | 58.33% |
| 4 | 10169 | Manhattan | 22 | 9.86 | 90.91% |
| 5 | 10119 | Manhattan | 19 | 13.02 | 52.63% |

---

## Repository Structure

```
nyc-restaurant-intelligence/
├── data/
│   └── DOHMH_New_York_City_Restaurant_Inspection_Results.csv
├── sql/
│   ├── 01_setup.sql               # Database, schema, warehouse setup
│   ├── 02_staging.sql             # Stage creation & data cleaning
│   ├── 03_mart_scores.sql         # Mart layer with window functions
│   ├── 04_time_travel.sql         # Snowflake time travel demo
│   └── 05_location_opportunity.sql # Location opportunity scoring model
└── README.md
```

---

## How to Reproduce

1. Create a free Snowflake account at [snowflake.com](https://snowflake.com)
2. Download the dataset from [NYC Open Data](https://data.cityofnewyork.us/Health/DOHMH-New-York-City-Restaurant-Inspection-Results/43nn-pn8j)
3. Run SQL scripts in order (`01` → `05`) in a Snowflake worksheet
4. For data ingestion, use SnowSQL CLI:
```bash
snowsql -a <your-account-id> -u <your-username>
PUT file:///path/to/DOHMH_New_York_City_Restaurant_Inspection_Results.csv @nyc_restaurants.raw.restaurant_stage;
```

---

## Data Source

**DOHMH New York City Restaurant Inspection Results**  
NYC Department of Health and Mental Hygiene  
[data.cityofnewyork.us](https://data.cityofnewyork.us)  
400,000+ inspection records across all five NYC boroughs
