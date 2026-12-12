# SUP-3: Evening appointments show on the next day's route

**Type:** bug (the report uses the UTC date, not the office's local date)
**Script:** `sql/SUP-03_route_report_timezone.sql`
**Jira bug:** see the linked Bug issue

## What the client reported
San Diego's Daily Route Report puts late afternoon and evening jobs on the next day. Phoenix sees the same after 5 PM.

## How I investigated
1. Read the `route_report` view. It takes the date with `CAST(scheduled_at_utc AS DATE)`, which is the date in UTC.
2. Converted each appointment to local time with the office's UTC offset and compared dates.
3. 537 appointments land on the wrong day: San Diego 253 (from 4 PM local), Phoenix 182 (from 5 PM), Dallas 102 (from 6 PM). The appointment itself is stored correctly, which is why the customer's account looks fine.

## Root cause
Appointments are stored in UTC. San Diego is 8 hours behind UTC, so a 4 PM job is midnight UTC, the next calendar day. The report never converts to local time.

## Fix
No data is wrong, so there is nothing to correct. I added a workaround view, `route_report_local`, that converts to local time first, and raised a bug for development to fix the report itself.

Checked with: for San Diego on 15 Dec, the old report shows 3 jobs and the corrected view shows 4.

## Jira bug report
**Summary:** Daily Route Report shows evening appointments on the next day
**Steps to reproduce:**
1. Book a San Diego appointment for 4:30 PM local time.
2. Open the Daily Route Report for that day and for the next day.
**Expected result:** the job appears on the day it is booked.
**Actual result:** the job appears on the next day's route.
**Data involved:** `route_report` uses `CAST(scheduled_at_utc AS DATE)`. Example: appointment 51863, 26 Dec 4:30 PM local, shows on 27 Dec.
**Impact:** 537 appointments across all 3 offices; techs print the wrong routes. Worst in San Diego (from 4 PM).
**Suggested fix:** convert to the branch time zone before taking the date (named time zones, so daylight saving is handled).

## Reply to the client
Hi, thanks for the clear description. The report was using the wrong clock: appointments are saved in universal time, and the report forgot to convert them to San Diego time, so anything from 4 PM onward slipped to the next day. Your appointments themselves are correct. Until our developers fix the report, please use the corrected version I've set up, which shows each job on the right day. I'll let you know as soon as the fix is live.

## Knowledge base article
**Title:** Route report shows evening jobs on the next day
**Symptoms:** late jobs appear on tomorrow's route; earlier offices see it later in the day.
**Cause:** the report takes the date from the UTC timestamp.
**How to fix:** use `route_report_local` until the report is fixed.
**How to prevent:** always convert to the office's time zone before taking a date.
