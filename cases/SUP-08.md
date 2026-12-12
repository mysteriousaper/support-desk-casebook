# SUP-8: Customer charged twice for the same visit

**Type:** data problem (duplicate card payment)
**Script:** `sql/SUP-08_double_charge.sql`

## What the client reported
A Phoenix customer shows two identical card charges for invoice 71207, about a minute apart.

## How I investigated
1. Invoice 71207 has two card payments of $205.25, 28 seconds apart (payments 91124 and 91839).
2. Searched for the same pattern everywhere: same invoice, same amount, same method, within 5 minutes. 5 invoices have it.

## Root cause
The card payment was submitted twice (most likely a double click or a retry after a slow response), and nothing stopped the second identical charge.

## Fix
Did not delete anything, because payments are financial records. Put the second payment of each pair in a refund queue with the reason, for the office to refund through the card processor.
Rows changed: 5 payments added to `refund_queue`, $932.51 in total.
Checked with: 5 refunds queued; the list is in `refund_queue.csv`.

## Reply to the client
Hi, I've confirmed the customer was charged twice for invoice 71207, $205.25 each, 28 seconds apart. I've added the second charge to your refund list. Once you refund it through your card processor, it will be back on his card within a few business days. Four other customers were double charged the same way, so the list has 5 refunds totalling $932.51.

## Knowledge base article
**Title:** Customer charged twice for one invoice
**Symptoms:** two identical card charges seconds apart.
**Cause:** the same payment submitted twice.
**How to fix:** find payments on the same invoice with the same amount and method within 5 minutes; refund the second one; never delete payment records.
**How to prevent:** development could block an identical payment on the same invoice within a few minutes.
