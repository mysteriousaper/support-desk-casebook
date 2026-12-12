# SUP-7: How do I see revenue by service type for November?

**Type:** how-to question (nothing is wrong)
**Script:** `sql/SUP-07_revenue_by_service.sql`

## What the client asked
The owner wants November revenue split by service type for his accountant.

## Answer
Revenue = invoiced amount before tax, invoices dated 1 to 30 November, void invoices left out. Figures are after the corrections in SUP-2 and SUP-9.

| Service | Invoices | Revenue before tax |
|---|---|---|
| General Pest - Quarterly | 135 | $19,185 |
| Bed Bug Treatment | 24 | $11,115 |
| Rodent Exclusion | 26 | $9,619 |
| Initial Service | 31 | $6,719 |
| Mosquito Treatment | 46 | $4,144 |
| Termite Inspection | 30 | $3,235 |
| **Total** | **292** | **$54,017** |

The script also splits the same figures by office.

## Reply to the client
Hi, here's November revenue by service type, before tax: $54,017 in total, with General Pest the biggest line at $19,185. A split by office is in the attached sheet too. To get this yourself next month, open the invoice report, filter the dates to the month, leave out void invoices and group by service type. I've written the steps up in our help center so your office staff can do it as well.

## Knowledge base article
**Title:** Revenue by service type for a month
**Steps:** filter invoices to the month by invoice date, exclude void invoices, join each invoice to its appointment and service type, and sum the subtotal (before tax) per service.
**Note:** use the subtotal for revenue. Tax is collected for the state and is not revenue.
