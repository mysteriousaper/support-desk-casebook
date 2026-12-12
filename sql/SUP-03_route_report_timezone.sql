-- SUP-3  Evening appointments show on the next day's route
-- Type: bug (the report uses the UTC date instead of the office's local date)

-- 1. The report takes the date straight from scheduled_at_utc.
--    Show a few San Diego evening jobs: UTC date vs local date.
SELECT a.appointment_id,
       a.scheduled_at_utc,
       a.scheduled_at_utc + INTERVAL (b.utc_offset_hours) HOUR AS local_time,
       CAST(a.scheduled_at_utc AS DATE) AS date_on_report,
       CAST(a.scheduled_at_utc + INTERVAL (b.utc_offset_hours) HOUR AS DATE) AS real_date
FROM appointments a
JOIN customers c ON c.customer_id = a.customer_id
JOIN branches b  ON b.branch_id = c.branch_id
WHERE b.branch_name = 'San Diego'
  AND CAST(a.scheduled_at_utc AS DATE) <> CAST(a.scheduled_at_utc + INTERVAL (b.utc_offset_hours) HOUR AS DATE)
ORDER BY a.scheduled_at_utc DESC
LIMIT 10;

-- 2. How many appointments land on the wrong day, per office?
SELECT b.branch_name,
       COUNT(*) AS wrong_day,
       MIN(EXTRACT(HOUR FROM a.scheduled_at_utc + INTERVAL (b.utc_offset_hours) HOUR)) AS earliest_local_hour_affected
FROM appointments a
JOIN customers c ON c.customer_id = a.customer_id
JOIN branches b  ON b.branch_id = c.branch_id
WHERE CAST(a.scheduled_at_utc AS DATE) <> CAST(a.scheduled_at_utc + INTERVAL (b.utc_offset_hours) HOUR AS DATE)
GROUP BY b.branch_name
ORDER BY wrong_day DESC;

-- ---------- WORKAROUND ----------
-- The real fix is in the application code (Jira bug for developers).
-- Until then, offices can use this corrected view.
-- Note: fixed offsets ignore daylight saving time. In MySQL the proper version is
-- CONVERT_TZ(scheduled_at_utc, 'UTC', 'America/Los_Angeles') with named time zones.
CREATE OR REPLACE VIEW route_report_local AS
SELECT
    CAST(a.scheduled_at_utc + INTERVAL (b.utc_offset_hours) HOUR AS DATE) AS route_date,
    b.branch_name,
    t.tech_name,
    a.appointment_id,
    a.scheduled_at_utc + INTERVAL (b.utc_offset_hours) HOUR AS local_time,
    c.first_name || ' ' || c.last_name AS customer,
    s.service_name,
    a.status
FROM appointments a
JOIN customers c     ON c.customer_id = a.customer_id
JOIN branches b      ON b.branch_id = c.branch_id
JOIN technicians t   ON t.tech_id = a.tech_id
JOIN service_types s ON s.service_type_id = a.service_type_id;

-- ---------- CHECK ----------
-- Old report vs corrected view for San Diego on one day: the counts should differ.
SELECT 'old report' AS version, COUNT(*) AS jobs FROM route_report
WHERE branch_name = 'San Diego' AND route_date = DATE '2026-12-15'
UNION ALL
SELECT 'corrected', COUNT(*) FROM route_report_local
WHERE branch_name = 'San Diego' AND route_date = DATE '2026-12-15';
