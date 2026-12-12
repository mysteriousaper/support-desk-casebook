-- Loads the casebook data into DuckDB.
-- Run from the project folder: duckdb casebook.duckdb, then .read setup.sql

CREATE OR REPLACE TABLE branches        AS SELECT * FROM read_csv_auto('data/branches.csv');
CREATE OR REPLACE TABLE technicians     AS SELECT * FROM read_csv_auto('data/technicians.csv');
CREATE OR REPLACE TABLE service_types   AS SELECT * FROM read_csv_auto('data/service_types.csv');
CREATE OR REPLACE TABLE customers       AS SELECT * FROM read_csv_auto('data/customers.csv', all_varchar = true);
CREATE OR REPLACE TABLE appointments    AS SELECT * FROM read_csv_auto('data/appointments.csv');
CREATE OR REPLACE TABLE invoices        AS SELECT * FROM read_csv_auto('data/invoices.csv');
CREATE OR REPLACE TABLE invoice_lines   AS SELECT * FROM read_csv_auto('data/invoice_lines.csv');
CREATE OR REPLACE TABLE payments        AS SELECT * FROM read_csv_auto('data/payments.csv');
CREATE OR REPLACE TABLE import_batch_1121 AS SELECT * FROM read_csv_auto('data/import_batch_1121.csv', all_varchar = true);

-- all_varchar keeps spaces in names, so turn the id columns back into numbers
ALTER TABLE customers ALTER customer_id TYPE INTEGER;
ALTER TABLE customers ALTER branch_id TYPE INTEGER;
ALTER TABLE import_batch_1121 ALTER row_num TYPE INTEGER;

-- The "Daily Route Report" the office staff open every morning (used in SUP-3).
CREATE OR REPLACE VIEW route_report AS
SELECT
    CAST(a.scheduled_at_utc AS DATE) AS route_date,
    b.branch_name,
    t.tech_name,
    a.appointment_id,
    c.first_name || ' ' || c.last_name AS customer,
    s.service_name,
    a.status
FROM appointments a
JOIN customers c     ON c.customer_id = a.customer_id
JOIN branches b      ON b.branch_id = c.branch_id
JOIN technicians t   ON t.tech_id = a.tech_id
JOIN service_types s ON s.service_type_id = a.service_type_id;

-- Corrections log: every data fix gets a row here.
CREATE OR REPLACE TABLE corrections_log (
    fixed_at     TIMESTAMP,
    ticket       VARCHAR,
    table_name   VARCHAR,
    record_id    INTEGER,
    column_name  VARCHAR,
    old_value    VARCHAR,
    new_value    VARCHAR,
    note         VARCHAR
);

-- Refund queue: payments the office must refund (used in SUP-8).
CREATE OR REPLACE TABLE refund_queue (
    payment_id INTEGER,
    invoice_id INTEGER,
    amount     DECIMAL(10, 2),
    reason     VARCHAR,
    added_at   TIMESTAMP
);

SELECT 'customers' AS tbl, COUNT(*) AS n_rows FROM customers
UNION ALL SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL SELECT 'invoices', COUNT(*) FROM invoices
UNION ALL SELECT 'invoice_lines', COUNT(*) FROM invoice_lines
UNION ALL SELECT 'payments', COUNT(*) FROM payments;
