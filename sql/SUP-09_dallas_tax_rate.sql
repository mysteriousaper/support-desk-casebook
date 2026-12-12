-- SUP-9  Huge tax on Dallas invoices since November
-- Type: bug + data problem (tax rate entered as 8.25 instead of 0.0825)

-- 1. Tax rates in use, per office.
SELECT b.branch_name, i.tax_rate, COUNT(*) AS invoices,
       MIN(i.invoice_date) AS first_date, MAX(i.invoice_date) AS last_date
FROM invoices i
JOIN customers c ON c.customer_id = i.customer_id
JOIN branches b  ON b.branch_id = c.branch_id
GROUP BY b.branch_name, i.tax_rate
ORDER BY b.branch_name, first_date;

-- 2. The office setting is right, so the wrong rate came from the invoices themselves.
SELECT * FROM branches WHERE branch_name = 'Dallas';

-- 3. Example from the ticket: a $129 service.
SELECT invoice_id, invoice_date, subtotal, tax_rate, tax_amount, total, status
FROM invoices WHERE tax_rate > 1 ORDER BY invoice_date LIMIT 5;

-- ---------- FIX ----------
CREATE OR REPLACE TEMP TABLE tax_fix AS
SELECT invoice_id, total AS old_total,
       ROUND(subtotal * 0.0825, 2) AS new_tax,
       subtotal + ROUND(subtotal * 0.0825, 2) AS new_total
FROM invoices
WHERE tax_rate = 8.25;

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-9', 'invoices', invoice_id, 'tax_rate / total',
       '8.25 / ' || CAST(old_total AS VARCHAR), '0.0825 / ' || CAST(new_total AS VARCHAR),
       'tax rate entered as a percent'
FROM tax_fix;

UPDATE invoices
SET tax_rate = 0.0825, tax_amount = f.new_tax, total = f.new_total
FROM tax_fix f
WHERE invoices.invoice_id = f.invoice_id;

-- ---------- CHECK ----------
SELECT COUNT(*) AS invoices_fixed FROM tax_fix;
SELECT COUNT(*) AS rates_over_one_left FROM invoices WHERE tax_rate > 1;
