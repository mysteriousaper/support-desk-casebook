-- SUP-4  Customer import failed for some rows
-- Type: data problem (bad rows in the client's file)

-- 1. Look at the file first.
SELECT COUNT(*) AS rows_in_file FROM import_batch_1121;

-- 2. Check each row against the rules and give every bad row a reason.
CREATE OR REPLACE TEMP TABLE import_check AS
SELECT r.*,
       CASE
           WHEN r.zip IS NULL OR TRIM(r.zip) = '' THEN 'reject: missing zip'
           WHEN r.email NOT LIKE '%_@_%._%' THEN 'reject: invalid email'
           WHEN EXISTS (SELECT 1 FROM customers c WHERE LOWER(TRIM(c.email)) = LOWER(TRIM(r.email)))
                THEN 'reject: already a customer'
           WHEN UPPER(TRIM(r.state)) = 'TEXAS' THEN 'fix: state Texas -> TX'
           WHEN LENGTH(TRIM(r.state)) <> 2 THEN 'reject: unknown state'
           ELSE 'ok'
       END AS result
FROM import_batch_1121 r;

SELECT result, COUNT(*) AS n_rows FROM import_check GROUP BY result ORDER BY result;

-- rows to send back to the office
SELECT row_num, first_name, last_name, email, zip, result
FROM import_check WHERE result LIKE 'reject%' ORDER BY row_num;

-- ---------- FIX ----------
-- Load the good rows and the fixable rows. New ids continue after the highest existing id.
CREATE OR REPLACE TEMP TABLE to_load AS
SELECT (SELECT MAX(customer_id) FROM customers) + ROW_NUMBER() OVER (ORDER BY row_num) AS new_id,
       row_num, first_name, last_name,
       CASE WHEN TRIM(company_name) = '' THEN NULL ELSE company_name END AS company_name,
       LOWER(TRIM(email)) AS email, phone, address, city,
       CASE WHEN UPPER(TRIM(state)) = 'TEXAS' THEN 'TX' ELSE UPPER(TRIM(state)) END AS state,
       zip, result
FROM import_check
WHERE result = 'ok' OR result LIKE 'fix%';

INSERT INTO customers
SELECT new_id, first_name, last_name, company_name, email, phone, address, city, state, zip,
       2, 'active', '2026-12-12'
FROM to_load;

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-4', 'customers', new_id, 'all',
       NULL, 'inserted from import_batch_1121 row ' || CAST(row_num AS VARCHAR),
       CASE WHEN result LIKE 'fix%' THEN 'state corrected to TX' ELSE 'clean row' END
FROM to_load;

-- ---------- CHECK ----------
SELECT COUNT(*) AS loaded FROM to_load;
SELECT COUNT(*) AS duplicate_emails_after_load
FROM (SELECT LOWER(TRIM(email)) FROM customers WHERE status = 'active'
      GROUP BY LOWER(TRIM(email)) HAVING COUNT(*) > 1) x;
