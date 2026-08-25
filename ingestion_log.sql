CREATE TABLE IF NOT EXISTS ingestion_log (
    id SERIAL PRIMARY KEY,
    run_at TIMESTAMP DEFAULT now(),
    rows_inserted INT,
    last_customerid INT,
    status TEXT
);