# SUP-10: Can't find a customer by last name

**Type:** data problem (extra spaces in names), plus a small search improvement
**Script:** `sql/SUP-10_name_search.sql`

## What the client reported
The Phoenix front desk searches for "Thompson" and the caller isn't in the results, though he has visits on his account.

## How I investigated
1. Exact search on `last_name = 'Thompson'` misses one customer.
2. With spaces ignored, customer 1169 shows up: his last name is saved as `"Thompson "`, with a space at the end.
3. 11 customers have a leading or trailing space in their first or last name.

## Root cause
Names were saved with extra spaces (likely pasted from another system), and search compares the text exactly.

## Fix
Trimmed the spaces from the 11 names.
Rows changed: 11 customers.
Checked with: the exact search now finds 1169, and no names with extra spaces are left.

## Reply to the client
Hi, found him. His last name was saved with an extra space at the end, so the search didn't match it. I've fixed his record and 10 others with the same problem, so they'll all come up in search now. If it ever happens again, searching by phone or email is a good backup.

## Knowledge base article
**Title:** Customer doesn't show up in name search
**Symptoms:** a known customer is missing from search results.
**Cause:** a space before or after the name.
**How to fix:** compare `last_name` with `TRIM(last_name)`; trim the bad rows.
**How to prevent:** the app should trim names when saving and search should ignore case and spaces.
