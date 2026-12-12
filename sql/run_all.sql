-- Runs every case in order on a fresh database.
-- From the project folder: duckdb casebook.duckdb, then .read sql/run_all.sql
.read setup.sql
.read sql/SUP-01_duplicate_customers.sql
.read sql/SUP-02_invoice_total_mismatch.sql
.read sql/SUP-03_route_report_timezone.sql
.read sql/SUP-04_customer_import.sql
.read sql/SUP-05_paid_but_open.sql
.read sql/SUP-06_inactive_technician.sql
.read sql/SUP-08_double_charge.sql
.read sql/SUP-09_dallas_tax_rate.sql
.read sql/SUP-10_name_search.sql
.read sql/SUP-07_revenue_by_service.sql
COPY (SELECT * FROM corrections_log ORDER BY ticket, table_name, record_id) TO 'output/corrections_log.csv' (HEADER);
COPY refund_queue TO 'output/refund_queue.csv' (HEADER);
COPY (SELECT row_num, first_name, last_name, email, zip, state, result FROM import_check WHERE result LIKE 'reject%' ORDER BY row_num) TO 'output/import_rejects_for_office.csv' (HEADER);
