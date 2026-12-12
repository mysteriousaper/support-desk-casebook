-- SUP-6  Next week's jobs still assigned to a technician who left
-- Type: data problem (deactivating a tech does not move his future jobs)

-- 1. The technician and his status.
SELECT * FROM technicians WHERE status = 'inactive';

-- 2. Upcoming jobs still on inactive technicians.
SELECT a.appointment_id, a.scheduled_at_utc, t.tech_name, t.inactive_since, a.customer_id
FROM appointments a
JOIN technicians t ON t.tech_id = a.tech_id
WHERE t.status = 'inactive' AND a.status = 'scheduled'
ORDER BY a.scheduled_at_utc;

-- ---------- FIX ----------
-- Share the jobs evenly between the active technicians of the same office.
-- (Confirm the names with the office manager before running in real life.)
CREATE OR REPLACE TEMP TABLE reassign AS
WITH jobs AS (
    SELECT a.appointment_id, a.tech_id AS old_tech, t.branch_id,
           ROW_NUMBER() OVER (ORDER BY a.scheduled_at_utc) AS job_no
    FROM appointments a
    JOIN technicians t ON t.tech_id = a.tech_id
    WHERE t.status = 'inactive' AND a.status = 'scheduled'
),
active AS (
    SELECT tech_id, branch_id,
           ROW_NUMBER() OVER (PARTITION BY branch_id ORDER BY tech_id) AS tech_no,
           COUNT(*) OVER (PARTITION BY branch_id) AS techs_in_branch
    FROM technicians
    WHERE status = 'active'
)
SELECT j.appointment_id, j.old_tech, a.tech_id AS new_tech
FROM jobs j
JOIN active a ON a.branch_id = j.branch_id
             AND a.tech_no = (j.job_no - 1) % a.techs_in_branch + 1;

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-6', 'appointments', appointment_id, 'tech_id',
       CAST(old_tech AS VARCHAR), CAST(new_tech AS VARCHAR), 'technician inactive since 2026-11-20'
FROM reassign;

UPDATE appointments SET tech_id = r.new_tech
FROM reassign r WHERE appointments.appointment_id = r.appointment_id;

-- ---------- CHECK ----------
SELECT COUNT(*) AS jobs_on_inactive_left
FROM appointments a JOIN technicians t ON t.tech_id = a.tech_id
WHERE t.status = 'inactive' AND a.status = 'scheduled';

SELECT new_tech, COUNT(*) AS jobs_given FROM reassign GROUP BY new_tech ORDER BY new_tech;
