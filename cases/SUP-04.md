# SUP-4: Customer import failed for some rows

**Type:** data problem (bad rows in the client's file)
**Script:** `sql/SUP-04_customer_import.sql`

## What the client reported
Dallas sent 60 new commercial accounts. The import stopped with validation errors.

## How I investigated
Checked every row against five rules, in this order: zip present, email valid, email not already a customer, state written as a 2-letter code.

| Result | Rows |
|---|---|
| OK | 48 |
| Fixable: state written as "Texas" | 3 |
| Rejected: missing zip | 4 (rows 8, 13, 52, 53) |
| Rejected: email without @ | 3 (rows 2, 28, 46) |
| Rejected: already a customer | 2 (rows 15, 33) |

## Root cause
The file was prepared by hand. A few rows were left incomplete and two people on the list are existing customers.

## Fix
Loaded the 48 clean rows and the 3 fixable ones (state changed to TX), with new customer ids after the highest existing one. The 9 rejected rows were not loaded.

Rows changed: 51 new customers.
Checked with: 51 loaded, and no customer email appears twice afterwards.

## Reply to the client
Hi, I've loaded 51 of the 60 accounts. Three of them had the state written as "Texas", which I changed to TX. Nine rows still need your help: rows 8, 13, 52 and 53 have no zip code, rows 2, 28 and 46 have an email with no @ sign, and rows 15 and 33 are already your customers, so I skipped them to avoid duplicates. Send me the corrected rows and I'll add them the same day.

## Knowledge base article
**Title:** Customer import stops with validation errors
**Symptoms:** an import file fails part-way or is rejected.
**Cause:** missing zip codes, malformed emails, full state names, or people who already exist.
**How to fix:** check every row and give each bad one a reason; load the valid and fixable rows; send the rejected rows back with the reason.
**How to prevent:** send offices a template with the required columns and formats.
