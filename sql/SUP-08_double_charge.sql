-- SUP-8  Customer charged twice for the same visit
-- Type: data problem (duplicate card payment)

-- 1. Payments on the invoice from the ticket.
SELECT * FROM payments WHERE invoice_id = 71207 ORDER BY paid_at;

-- 2. Every case: same invoice, same amount, same method, within 5 minutes.
SELECT p1.invoice_id,
       p1.payment_id AS first_payment,
       p2.payment_id AS second_payment,
       p1.amount,
       p1.paid_at AS first_time,
       p2.paid_at AS second_time
FROM payments p1
JOIN payments p2
  ON  p2.invoice_id = p1.invoice_id
  AND p2.amount = p1.amount
  AND p2.method = p1.method
  AND p2.payment_id > p1.payment_id
  AND p2.paid_at <= p1.paid_at + INTERVAL 5 MINUTE
ORDER BY p1.invoice_id;

-- ---------- FIX ----------
-- Payments are financial records: never delete them.
-- Put the second charge in the refund queue (created in setup.sql) for the office, with the reason.
INSERT INTO refund_queue
SELECT p2.payment_id, p2.invoice_id, p2.amount,
       'duplicate of payment ' || CAST(p1.payment_id AS VARCHAR), CURRENT_TIMESTAMP
FROM payments p1
JOIN payments p2
  ON  p2.invoice_id = p1.invoice_id
  AND p2.amount = p1.amount
  AND p2.method = p1.method
  AND p2.payment_id > p1.payment_id
  AND p2.paid_at <= p1.paid_at + INTERVAL 5 MINUTE;

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-8', 'payments', payment_id, 'refund_queue',
       NULL, CAST(amount AS VARCHAR), reason
FROM refund_queue;

-- ---------- CHECK ----------
SELECT COUNT(*) AS refunds_queued, SUM(amount) AS total_to_refund FROM refund_queue;
