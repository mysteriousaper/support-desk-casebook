# SUP-6: Next week's jobs still assigned to a technician who left

**Type:** data problem (deactivating a technician does not move his jobs)
**Script:** `sql/SUP-06_inactive_technician.sql`

## What the client reported
Derek Shaw left San Diego on 20 November. Some upcoming jobs still show him and don't appear on anyone's route.

## How I investigated
1. Derek Shaw (tech 9) is the only inactive technician.
2. 14 scheduled appointments, from 12 to 31 December, are still assigned to him.

## Root cause
Setting a technician to inactive does not reassign his future jobs. There is no warning either.

## Fix
Shared the 14 jobs evenly among the three active San Diego technicians, in date order: Andre Wallace 5, Ryan Patel 5, Nate Rivera 4. In real life I would confirm the names with the office manager first.
Rows changed: 14 appointments.
Checked with: no scheduled job is assigned to an inactive technician.

## Reply to the client
Hi, you were right. 14 upcoming jobs between 12 and 31 December were still under Derek's name. I've moved them to Andre, Ryan and Nate (5, 5 and 4 jobs) so they show on active routes; let me know if you'd like them split differently. Next time someone leaves, please reassign their upcoming jobs before setting them to inactive, and I'll share a checklist for that.

## Knowledge base article
**Title:** Jobs missing from routes after a technician leaves
**Symptoms:** future jobs show an inactive technician and appear on no active route.
**Cause:** deactivating a technician does not move his scheduled jobs.
**How to fix:** find scheduled appointments on inactive techs and reassign them to active techs in the same office.
**How to prevent:** reassign first, deactivate second. Development could also block deactivation while future jobs exist.
