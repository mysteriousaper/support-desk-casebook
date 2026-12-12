# Support Desk Casebook

I wanted to see what Tier 2 support work actually feels like, so I set up a small support desk for a made-up pest-control company with offices in Phoenix, Dallas and San Diego, and worked through ten tickets the way a support engineer would. Every case starts as a complaint from a customer or an office. It ends with the data fixed, a reply the client can understand, and a short help article so the next person can solve it faster.

The company, the data and the tickets are invented. I planted the problems on purpose, so each case has a right answer I could check my work against.

![Jira board](docs/jira_board.jpg)

## How I went about it

I started in Jira. I made a Support Desk space, imported the ten tickets and sorted them by how much they hurt the client. Double charges and wrong tax went to the top. A search problem and a "how do I" question went to the bottom.

Then I loaded the data into DuckDB with `setup.sql`. Before changing anything I created a corrections log, so every fix would leave a trail with the old value, the new value and the reason.

For each ticket I did roughly the same thing:

1. Found the record from the complaint and looked at the problem in the data myself, not just in the ticket text.
2. Wrote a query that finds every record with the same problem. Almost every time, the customer who called wasn't the only one affected.
3. Decided what kind of problem it was. A data problem I can fix myself. A bug goes to the developers. A how-to question just needs a good answer.
4. Fixed it carefully: log the change, make the change, then run a check that shows nothing is left. I didn't delete any financial records. Duplicate payments went to a refund queue and duplicate customers were marked as merged.
5. Wrote the reply to the client, a help article, and a Jira comment with what I found, then closed the ticket.

Two of the cases turned out to be real software bugs, so I raised them for the developers (SUP-11 and SUP-12). SUP-3 stays in review until the developers fix the report, because the workaround isn't the real fix.

## The ten cases

| Ticket | What the client said | What was really going on | Type | Records fixed |
|---|---|---|---|---|
| SUP-1 | Half of a customer's visit history is missing | He had two customer records, so his visits were split between them. 7 customers had the same problem | Data | 20 |
| SUP-2 | Invoice total is higher than the lines on it | A line was lowered after the invoice was made and the total never updated. 9 paid invoices, $97.26 to refund | Data | 9 |
| SUP-3 | Evening jobs show up on the next day's route | The report takes the date from UTC time, so San Diego jobs from 4 PM slip to the next day. 537 appointments | Bug | workaround only |
| SUP-4 | Customer import failed | 9 of the 60 rows had no zip, a broken email or a person who was already a customer | Data | 51 loaded |
| SUP-5 | Late notice for an invoice that was already paid | The payment was saved but the invoice stayed open. 7 invoices | Data | 7 |
| SUP-6 | Jobs still assigned to a technician who left | Making him inactive didn't move his 14 upcoming jobs | Data | 14 |
| SUP-7 | How do I see revenue by service type? | Nothing was wrong. November came to $54,017 before tax | How-to | 0 |
| SUP-8 | Customer charged twice | The same card payment was saved twice within 2 minutes. 5 customers, $932.51 to refund | Data | 5 queued |
| SUP-9 | Huge tax on Dallas invoices | On 1 November the tax rate was entered as 8.25 instead of 0.0825. 137 invoices held back | Bug and data | 137 |
| SUP-10 | Can't find a customer by last name | 11 names had extra spaces and search only matches exactly | Data | 11 |

Every change is in [`output/corrections_log.csv`](output/corrections_log.csv), 254 rows in total. The full story of each case, with the client reply and the help article, is in [`cases/`](cases/).

## Notes for the developers

The two bugs are written up in Jira with steps to reproduce, what should happen, what actually happens, the data involved and how many clients it hits.

- SUP-11: the route report should convert to the office's time zone before it takes the date. Named time zones would also take care of daylight saving.
- SUP-12: the tax rate setting should refuse anything above 0.2 and show the rate as a percent, so nobody types 8.25 again.

![Bug report in Jira](docs/jira_bug_report.jpg)

A few smaller things the data pointed to: the invoice total should recalculate when a line changes (SUP-2), the same payment shouldn't go through twice on one invoice within a few minutes (SUP-8), a technician's future jobs should be moved before he can be made inactive (SUP-6), and names should be trimmed when they're saved (SUP-10).

## Running it

You'll need the [DuckDB command line tool](https://duckdb.org/docs/installation/). From the project folder:

```
duckdb casebook.duckdb
.read sql/run_all.sql
```

That loads the data, runs all ten cases in order and writes the files in `output/`. Each script in [`sql/`](sql/) has the same three parts: the queries I used to investigate, the fix, and the check. You can also run just the investigation part of one script if you only want to look around.

I wrote the SQL for DuckDB but kept it close to standard SQL. Most of it would run on MySQL or SQL Server with small changes, mainly date intervals and time zone functions.

## What's in here

```
data/      customers, appointments, invoices, payments, technicians and the import file (CSV)
tickets/   the ten tickets as they came in, and the file I used to import them into Jira
sql/       one script per case, plus run_all.sql
cases/     my write-up for each case: investigation, root cause, fix, client reply, help article
output/    corrections log, refund queue, and the import rows sent back to the Dallas office
docs/      Jira screenshots
setup.sql  loads the data and creates the route report, corrections log and refund queue
```
