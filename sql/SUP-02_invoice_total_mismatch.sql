-- SUP-2  Invoice total higher than the lines on it
-- Type: data problem (invoice header not recalculated after a line was edited)

-- 1. Compare the header subtotal with the sum of the lines for the disputed invoice.
SELECT i.invoice_id, i.subtotal AS header_subtotal, SUM(l.line_total) AS lines_subtotal
FROM invoices i
JOIN invoice_lines l ON l.invoice_id = i.invoice_id
WHERE i.invoice_id = 70114
GROUP BY i.invoice_id, i.subtotal;

-- 2. Every invoice where the header and the lines disagree.
SELECT i.invoice_id, i.customer_id, i.status,
       i.subtotal AS header_subtotal,
       SUM(l.line_total) AS lines_subtotal,
       i.subtotal - SUM(l.line_total) AS difference
FROM invoices i
JOIN invoice_lines l ON l.invoice_id = i.invoice_id
GROUP BY i.invoice_id, i.customer_id, i.status, i.subtotal
HAVING ABS(i.subtotal - SUM(l.line_total)) > 0.005
ORDER BY i.invoice_id;

-- ---------- FIX ----------
-- The lines are the source of truth (they show what was actually done).
-- Recalculate subtotal, tax and total from the lines.
-- Paid invoices in this list were overcharged: the office must refund the difference.

CREATE OR REPLACE TEMP TABLE inv_fix AS
SELECT i.invoice_id,
       i.total AS old_total,
       SUM(l.line_total) AS new_subtotal,
       ROUND(SUM(l.line_total) * i.tax_rate, 2) AS new_tax,
       SUM(l.line_total) + ROUND(SUM(l.line_total) * i.tax_rate, 2) AS new_total,
       i.status
FROM invoices i
JOIN invoice_lines l ON l.invoice_id = i.invoice_id
GROUP BY i.invoice_id, i.subtotal, i.total, i.tax_rate, i.status
HAVING ABS(i.subtotal - SUM(l.line_total)) > 0.005;

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-2', 'invoices', invoice_id, 'total',
       CAST(old_total AS VARCHAR), CAST(new_total AS VARCHAR),
       CASE WHEN status = 'paid' THEN 'recalculated from lines - customer overpaid, refund ' || CAST(ROUND(old_total - new_total, 2) AS VARCHAR)
            ELSE 'recalculated from lines' END
FROM inv_fix;

UPDATE invoices
SET subtotal = f.new_subtotal, tax_amount = f.new_tax, total = f.new_total
FROM inv_fix f
WHERE invoices.invoice_id = f.invoice_id;

-- ---------- CHECK ----------
SELECT COUNT(*) AS mismatches_left
FROM (SELECT i.invoice_id FROM invoices i JOIN invoice_lines l ON l.invoice_id = i.invoice_id
      GROUP BY i.invoice_id, i.subtotal HAVING ABS(i.subtotal - SUM(l.line_total)) > 0.005) x;

-- refunds the office needs to make
SELECT invoice_id, ROUND(old_total - new_total, 2) AS refund_amount
FROM inv_fix WHERE status = 'paid' ORDER BY invoice_id;
