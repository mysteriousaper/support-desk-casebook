# SUP-9: Huge tax on Dallas invoices since November

**Type:** bug and data problem (tax rate saved as 8.25 instead of 0.0825)
**Script:** `sql/SUP-09_dallas_tax_rate.sql`
**Jira bug:** see the linked Bug issue

## What the client reported
Since early November, Dallas invoices show tax many times the invoice amount. A $129 service shows over $1,000 in tax. The office stopped sending invoices.

## How I investigated
1. Grouped invoices by office and tax rate. Dallas used 0.0825 on 512 invoices up to 31 October. All 137 Dallas invoices from 1 Nov to 11 Dec (135 open, 2 void) have a rate of **8.25**.
2. The office setting in `branches` is correct (0.0825), so the wrong rate is on the invoices, not the office.
3. Example: invoice 70328, $129 subtotal, $1,064.25 tax, $1,193.25 total.

## Root cause
On 1 November the Dallas rate was entered as a percent (8.25) instead of a decimal (0.0825), and the app accepted it. Every new Dallas invoice multiplied the subtotal by 8.25.

## Fix
Set the rate to 0.0825 on the 137 invoices and recalculated tax and total (the 2 void ones too, so the records are clean). The open invoices were never sent, so no customer was charged.
Rows changed: 137 invoices. Totals went from $229,122.50 to $26,813.63.
Checked with: no invoice has a tax rate above 1.

## Jira bug report
**Summary:** Tax rate field accepts 8.25 as a decimal rate, invoices get 825% tax
**Steps to reproduce:**
1. Edit an office's sales tax rate and enter 8.25.
2. Create an invoice for that office.
**Expected result:** the app rejects the value or treats it as 8.25%.
**Actual result:** tax is the subtotal times 8.25 ($129 → $1,064.25 tax).
**Data involved:** 137 Dallas invoices from 1 Nov to 11 Dec 2026 with `tax_rate = 8.25`.
**Impact:** Dallas could not invoice for 6 weeks; about $26,800 of billing was delayed.
**Suggested fix:** validate the rate (between 0 and 0.2) and show the rate as a percent in the settings screen.

## Reply to the client
Hi, I found it. On 1 November your tax rate was saved as 8.25 instead of 8.25%, so every invoice since then multiplied the price by eight. I've corrected all 137 invoices; a $129 service now shows $10.64 tax, as it should. Since none of them were sent, no customer was overcharged, and you can send them out now. I've also asked our developers to block this kind of entry so it can't happen again.

## Knowledge base article
**Title:** Tax on invoices is many times the price
**Symptoms:** tax far bigger than the invoice amount, usually for one office from one date.
**Cause:** the tax rate entered as a percent (8.25) instead of a decimal (0.0825).
**How to fix:** find invoices with a tax rate above 1, set the correct rate and recalculate tax and total.
**How to prevent:** validate the rate when it is saved.
