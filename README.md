# Customer Support Operations Case Study

![Answered tickets by type, with the Reservation Group broken out](images/cover.png)

This was a take-home case study for an operations role. It is set at a fictional restaurant reservations software company: working from one month of its inbound support tickets, seven call recordings and three emails, I answered four questions in R and Quarto.

Grouping overbooking, missing-reservation and waitlist tickets by their shared operational effect showed one clear pain point: 44% of answered tickets, reaching 52 of 56 accounts, with repeat tickets on 88% of them. I recommended a settings-audit trigger when an account logs a second reservation ticket within 14 days, estimated at 18 to 36 fewer tickets a month. I then ranked the twelve agents in tiers using small-sample shrinkage and bootstrap stability checks, and closed with a feedback email to the top-ranked agent.

## Read it

| | Web | PDF | Source |
|:--|:--|:--|:--|
| Report: the four answers, with charts and assumptions | [index.html](index.html) | [report.pdf](report.pdf) | |
| Notes and analysis: every chart, table and the R code | [analysis.html](analysis.html) | [analysis.pdf](analysis.pdf) | [analysis.qmd](analysis.qmd) |

GitHub shows `.html` files as code. To read the web versions in a browser, open the repository's GitHub Pages site.

## Contents of the report

1. Biggest Customer Pain Point
2. Highest Effect-Size Change
3. Agent Ranking
4. Feedback Email
5. Assumptions

## Data

One month of inbound support tickets (Sep 15 to Oct 15, 2024): 500 tickets, 364 answered and 136 unanswered calls, from 56 accounts, handled by 12 agents in two teams (Support and Billing), plus 7 call recordings and 3 emails.

The ticket data and case materials are not included in this repository.

## Tools and methods

- R 4.3 with tidyverse 2.0, readxl, knitr and scales (ggrepel optional, for chart labels)
- Quarto 1.6 (HTML, and PDF through Typst)
- Ticket-type grouping, recurrence analysis, Wilson intervals, small-sample shrinkage toward team values, within-team standardization, and bootstrap rank stability (500 resamples)

## Reproduce

With the ticket export saved as `inbound_tickets.xlsx` (sheet "Inbound Tickets") next to `analysis.qmd`:

```sh
quarto render analysis.qmd
```

`table-format.lua` sets table widths and captions for the PDF.
