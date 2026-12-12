-- SUP-7  How do I see revenue by service type for November?
-- Type: how-to question (no data is wrong)

-- Revenue = invoiced amount before tax, for invoices dated in November, void invoices excluded.
SELECT s.service_name,
       COUNT(*) AS invoices,
       ROUND(SUM(i.subtotal), 2) AS revenue_before_tax
FROM invoices i
JOIN appointments a  ON a.appointment_id = i.appointment_id
JOIN service_types s ON s.service_type_id = a.service_type_id
WHERE i.invoice_date >= DATE '2026-11-01'
  AND i.invoice_date <  DATE '2026-12-01'
  AND i.status <> 'void'
GROUP BY s.service_name
ORDER BY revenue_before_tax DESC;

-- Same thing split by office, for the owner's meeting.
SELECT b.branch_name, s.service_name, ROUND(SUM(i.subtotal), 2) AS revenue_before_tax
FROM invoices i
JOIN appointments a  ON a.appointment_id = i.appointment_id
JOIN service_types s ON s.service_type_id = a.service_type_id
JOIN customers c     ON c.customer_id = i.customer_id
JOIN branches b      ON b.branch_id = c.branch_id
WHERE i.invoice_date >= DATE '2026-11-01'
  AND i.invoice_date <  DATE '2026-12-01'
  AND i.status <> 'void'
GROUP BY b.branch_name, s.service_name
ORDER BY b.branch_name, revenue_before_tax DESC;
