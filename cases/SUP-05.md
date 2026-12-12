# SUP-5: Customer got a late notice for an invoice he already paid

**Type:** data problem (payment saved, invoice status not updated)
**Script:** `sql/SUP-05_paid_but_open.sql`

## What the client reported
A Phoenix customer got an overdue reminder for invoice 70134, which he paid by card.

## How I investigated
1. Invoice 70134 has a total of $103.17 and a card payment of $103.17, but its status is still `open`.
2. Looked for every open invoice whose payments cover the total. There are 7: 5 in Phoenix and 2 in San Diego.

## Root cause
The payment was recorded, but the step that should mark the invoice as paid didn't run, so the reminder system still treated these invoices as unpaid.

## Fix
Set the 7 invoices to `paid`.
Rows changed: 7 invoices.
Checked with: no open invoice is paid in full.

## Reply to the client
Hi, the customer did pay in full, and I'm sorry about the reminder. His payment was saved, but the invoice wasn't marked as paid, so it went out by mistake. I've corrected it. Six other customers (four in Phoenix, two in San Diego) were in the same situation, and their invoices are now marked paid too. You may want to send those customers a short apology in case they also got a reminder.

## Knowledge base article
**Title:** Paid invoice still shows as open
**Symptoms:** a customer gets a late notice for a paid invoice.
**Cause:** the invoice status was not updated after the payment was saved.
**How to fix:** compare the sum of payments with the total; set fully paid open invoices to paid.
**How to prevent:** report this to development if it happens again, with the invoice ids.
