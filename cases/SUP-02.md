# SUP-2: Invoice total higher than the lines on it

**Type:** data problem (invoice header not recalculated after a line was edited)
**Script:** `sql/SUP-02_invoice_total_mismatch.sql`

## What the client reported
A Dallas commercial customer disputes invoice 70114: the lines add up to less than the total charged.

## How I investigated
1. For 70114, the header subtotal is $140.00 but the lines add up to $130.00.
2. Compared header and lines on every invoice. 9 invoices are off, every one by exactly $10, and all 9 are already paid.

## Root cause
A line (an add-on such as materials or a trip charge) was lowered after the invoice was created, and the invoice header was not recalculated. The customer was charged the old amount.

## Fix
Treated the lines as the true record of the work done and recalculated subtotal, tax and total from them.

Rows changed: 9 invoices. Each customer overpaid by $10 plus tax, between $10.77 and $10.86, $97.26 in total. The refund amount per invoice is in `corrections_log`.
Checked with: no invoice has a header that disagrees with its lines.

## Reply to the client
Hi, the customer is right. A line on invoice 70114 was lowered by $10 after the invoice was created, but the total wasn't updated, so they were charged $10.83 too much. I've corrected the invoice. 8 other paid invoices had the same problem, and I've attached the list with the refund for each ($97.26 in total), so you can refund those customers before December statements go out.

## Knowledge base article
**Title:** Invoice total does not match its lines
**Symptoms:** a customer says the lines add up to less than the total.
**Cause:** a line was edited after the invoice header was calculated.
**How to fix:** compare `subtotal` with the sum of `invoice_lines.line_total`; recalculate subtotal, tax and total from the lines; refund the difference if the invoice is paid.
**How to prevent:** the app should recalculate the header whenever a line changes (worth a ticket for development).
