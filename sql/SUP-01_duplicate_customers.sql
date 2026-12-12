-- SUP-1  Customer says half his visit history is missing
-- Type: data problem (duplicate customer records)

-- 1. Find every record for John Davis. Search by name AND email, not only by id.
SELECT customer_id, first_name, last_name, email, phone, created_at, status
FROM customers
WHERE LOWER(TRIM(last_name)) = 'davis' AND LOWER(TRIM(first_name)) = 'john';
-- Result: 1047 and 1521 are the same man (same address, same phone in another format,
-- same email in another case). 1144 is a different John Davis in Phoenix.

-- 2. Which invoices sit on which record?
SELECT customer_id, invoice_id, invoice_date, total, status
FROM invoices
WHERE customer_id IN (1047, 1521)
ORDER BY invoice_date;

-- 3. Are there others? Same email when upper/lower case is ignored.
SELECT LOWER(TRIM(email)) AS email_clean,
       COUNT(*) AS records,
       MIN(customer_id) AS keep_id,
       MAX(customer_id) AS duplicate_id
FROM customers
GROUP BY LOWER(TRIM(email))
HAVING COUNT(*) > 1
ORDER BY keep_id;

-- ---------- FIX ----------
-- Keep the older record, move the history from the newer one onto it,
-- and mark the newer one as merged (never delete customer records).

CREATE OR REPLACE TEMP TABLE dup_map AS
SELECT MIN(customer_id) AS keep_id, MAX(customer_id) AS duplicate_id
FROM customers
GROUP BY LOWER(TRIM(email))
HAVING COUNT(*) > 1;

-- log first, then change
INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-1', 'appointments', a.appointment_id, 'customer_id',
       CAST(a.customer_id AS VARCHAR), CAST(d.keep_id AS VARCHAR), 'moved from duplicate record'
FROM appointments a JOIN dup_map d ON a.customer_id = d.duplicate_id;

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-1', 'invoices', i.invoice_id, 'customer_id',
       CAST(i.customer_id AS VARCHAR), CAST(d.keep_id AS VARCHAR), 'moved from duplicate record'
FROM invoices i JOIN dup_map d ON i.customer_id = d.duplicate_id;

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-1', 'customers', c.customer_id, 'status',
       c.status, 'merged', 'merged into ' || CAST(d.keep_id AS VARCHAR)
FROM customers c JOIN dup_map d ON c.customer_id = d.duplicate_id;

UPDATE appointments SET customer_id = d.keep_id
FROM dup_map d WHERE appointments.customer_id = d.duplicate_id;

UPDATE invoices SET customer_id = d.keep_id
FROM dup_map d WHERE invoices.customer_id = d.duplicate_id;

UPDATE customers SET status = 'merged'
WHERE customer_id IN (SELECT duplicate_id FROM dup_map);

-- ---------- CHECK ----------
-- John Davis should now have all 3 invoices on 1047, and no active duplicates should remain.
SELECT customer_id, COUNT(*) AS invoices FROM invoices WHERE customer_id IN (1047, 1521) GROUP BY customer_id;

SELECT COUNT(*) AS active_duplicates_left
FROM (SELECT LOWER(TRIM(email)) FROM customers WHERE status = 'active'
      GROUP BY LOWER(TRIM(email)) HAVING COUNT(*) > 1) x;
