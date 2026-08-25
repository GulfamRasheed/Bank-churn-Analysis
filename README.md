# Bank Customer Churn — Data Engineering Pipeline

A data engineering project that ingests bank customer data, loads it into a cloud
Postgres database with an incremental pipeline, runs advanced SQL analytics, and
visualizes churn patterns in a Tableau dashboard.

## Overview

| Requirement | How it's met |
|---|---|
| API + CSV ingestion | Kaggle API downloads the raw CSV dataset |
| Cloud storage | Raw CSV is stored in a Supabase Storage bucket (`churn-data`) |
| Incremental SQL pipeline | New rows are detected by comparing `customerid`, appended only |
| Advanced SQL analytics | Window functions, CTEs, and percentile ranking on the `churn` table |
| Dashboard | Tableau dashboard summarizing churn rate by geography, products, and activity status |

## Architecture

```
Kaggle API  →  Supabase Storage  →  Supabase Postgres  →  SQL Analytics  →  Tableau Dashboard
                  (churn-data)         (churn table)         (marts)
                                            │
                                            ▼
                                     ingestion_log
                                     (run audit trail)
```

See `architecture_diagram.png` for the visual version.

## Project structure

```
bank-churn-project/
├── .env                  # Local secrets (never committed — see Setup below)
├── .gitignore
├── bank_churn.ipynb       # Main pipeline notebook
├── sql/
│   ├── incremental/
│   │   └── create_ingestion_log.sql
│   ├── intermediate/
│   │   ├── running_churned_total.sql
│   │   └── top_balance_percentile_cte.sql
│   ├── marts/
│   │   ├── churn_rate_overall.sql
│   │   ├── churn_rate_by_geography.sql
│   │   ├── churn_rate_by_age.sql
│   │   ├── churn_rate_by_products.sql
│   │   ├── churn_rate_by_credit_score.sql
│   │   ├── churn_rate_by_tenure.sql
│   │   └── churn_rate_combined_breakdown.sql
│   └── tests/
│       ├── check_null_customerid.sql
│       └── check_duplicate_customerid.sql
├── dashboard/
│   └── bank_churn_dashboard.twbx
├── architecture_diagram.png
└── README.md
```

## Setup

1. Clone the repo:
   ```
   git clone <your-repo-url>
   cd bank-churn-project
   ```

2. Install dependencies:
   ```
   pip install kaggle python-dotenv supabase sqlalchemy pandas psycopg2-binary
   ```

3. Create a `.env` file in the project root (this file is git-ignored and must
   never be committed):
   ```
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_KEY=your_secret_api_key
   DB_URL=postgresql://postgres.your_project:your_password@your-pooler-host:6543/postgres
   ```

4. In Supabase, create the audit table used by the pipeline:
   ```sql
   CREATE TABLE IF NOT EXISTS ingestion_log (
       id SERIAL PRIMARY KEY,
       run_at TIMESTAMP DEFAULT now(),
       rows_inserted INT,
       last_customerid INT,
       status TEXT
   );
   ```

5. Open and run `bank_churn.ipynb` top to bottom.

## Pipeline logic

- **First run**: loads the full dataset into the `churn` table (`if_exists='replace'`).
- **Later runs**: compares the incoming data's `customerid` against
  `MAX(customerid)` already in the table, and appends only new rows.
- **Every run**: writes a row to `ingestion_log` recording how many rows were
  inserted and the status of the run.

## SQL analytics

The `sql/marts/` queries compute churn rate broken down by geography, age
group, credit score band, tenure band, and number of products.

The `sql/intermediate/` queries go further:
- `running_churned_total.sql` — a cumulative count of churned customers as
  tenure increases, using a window function.
- `top_balance_percentile_cte.sql` — identifies the top 5% highest-balance
  customers within each country, using a CTE and `PERCENT_RANK()`.

## Security note

Credentials are loaded from environment variables via `python-dotenv` and are
never hardcoded in the notebook. `.gitignore` excludes `.env` from version
control. If credentials are ever accidentally exposed, rotate the Supabase
secret key and database password immediately from Project Settings.

## Dashboard

The Tableau dashboard (`dashboard/bank_churn_dashboard.twbx`) shows:
- Overall churn rate
- Churn rate by number of products
- Churn rate by geography
- Churn rate: active vs inactive members
