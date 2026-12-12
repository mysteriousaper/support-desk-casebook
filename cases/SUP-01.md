# SUP-1: Customer says half his visit history is missing

**Type:** data problem (duplicate customer record)
**Script:** `sql/SUP-01_duplicate_customers.sql`

## What the client reported
John Davis in San Diego sees one visit since September but paid for three, and he got a "new account" email even though he has been a customer since 2025.

## How I investigated
1. Searched by first and last name instead of by id. Three John Davis records came back: 1047, 1144 and 1521.
2. Compared them. 1047 and 1521 have the same address, the same phone (one written as `(619) 555-4744`, the other as `6195554744`) and the same email in a different case (`john.davis@` and `John.davis@`). 1144 is a different man in Phoenix.
3. Checked invoices. 1047 has one invoice (1 Sep). The other two (22 and 25 Sep) sit on 1521, which was created on 20 Sep.
4. Grouped all customers by lower-cased, trimmed email. 7 customers have a second record like this.

## Root cause
Someone created a new customer instead of finding the existing one, probably because search did not match the email or phone in a different format. Every visit after that went to the new record, so neither record shows the full history.

## Fix
Kept the older record in each pair, moved the newer record's appointments and invoices onto it, and set the newer record to `merged`. Nothing was deleted.

Rows changed: 7 customers, 5 appointments, 8 invoices (20 rows in `corrections_log`).
Checked with: John Davis now has all 3 invoices on 1047, and no active customers share an email.

## Reply to the client
Hi, thanks for flagging this. Mr. Davis had two customer records, and his visits from 22 and 25 September were saved on the second one, which is why his account looked incomplete and why he got a welcome email. I've merged the two records, so all three visits and payments now show on his original account. We found 6 other customers with the same issue and merged them too. Nothing was lost and no payments changed.

## Knowledge base article
**Title:** Customer history looks incomplete / customer got a "new account" email
**Symptoms:** visits or payments missing from an account, a long-time customer receives a welcome email.
**Cause:** a duplicate customer record with the same email (different capital letters) or the same phone in a different format.
**How to fix:** search by email ignoring case, compare address and phone, move appointments and invoices to the older record, mark the newer one as merged, and log every change.
**How to prevent:** before creating a customer, search by email and by phone digits only.
