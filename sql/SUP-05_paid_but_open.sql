-- SUP-5  Customer got a late notice for an invoice he already paid
-- Type: data problem (payment recorded, invoice status never updated)

-- 1. The invoice from the ticket: payments vs total.
SELECT i.invoice_id, i.total, i.status, SUM(p.amount) AS paid
FROM invoices i
LEFT JOIN payments p ON p.invoice_id = i.invoice_id
WHERE i.invoice_id = 70134
GROUP BY i.invoice_id, i.total, i.status;

-- 2. All open invoices that are already paid in full.
SELECT i.invoice_id, i.customer_id, i.total, SUM(p.amount) AS paid
FROM invoices i
JOIN payments p ON p.invoice_id = i.invoice_id
WHERE i.status = 'open'
GROUP BY i.invoice_id, i.customer_id, i.total
HAVING SUM(p.amount) >= i.total
ORDER BY i.invoice_id;

-- ---------- FIX ----------
CREATE OR REPLACE TEMP TABLE paid_open AS
SELECT i.invoice_id
FROM invoices i
JOIN payments p ON p.invoice_id = i.invoice_id
WHERE i.status = 'open'
GROUP BY i.invoice_id, i.total
HAVING SUM(p.amount) >= i.total;

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-5', 'invoices', invoice_id, 'status', 'open', 'paid',
       'paid in full but still open - customer may have received a late notice'
FROM paid_open;

UPDATE invoices SET status = 'paid'
WHERE invoice_id IN (SELECT invoice_id FROM paid_open);

-- ---------- CHECK ----------
SELECT COUNT(*) AS open_but_paid_left
FROM (SELECT i.invoice_id FROM invoices i JOIN payments p ON p.invoice_id = i.invoice_id
      WHERE i.status = 'open' GROUP BY i.invoice_id, i.total HAVING SUM(p.amount) >= i.total) x;
