# Retail Customer Analytics with Advanced SQL (Dunnhumby)

Customer segmentation, sales and retention analysis on Dunnhumby's **The Complete Journey** dataset using PostgreSQL. The goal is to turn raw transactions into insights a grocery retailer's marketing team can act on.

## Dataset

- Household-level transactions over **two years** from **2,500 frequent-shopper households**
- Every purchase a household made in the store, not just selected categories
- Demographics and direct-marketing campaign history for a subset of households
- Tables: `transaction_data`, `hh_demographic`, `product`, `campaign_table`, `campaign_desc`, `coupon`, `coupon_redempt`, `causal_data`

## Analyses

| # | Question | SQL techniques |
|---|---|---|
| 1 | How many orders are small (<$5), medium ($5-10) or large ($10+)? | CTE, CASE |
| 2 | Which 3 stores have the highest foot traffic? | GROUP BY, ORDER BY, LIMIT |
| 3 | Customer profiling: first and last visit, visit count, average and total spend | Aggregates |
| 4 | Full 360-degree profile of the highest-spending household (demographics, favourite product and store, quantities, coupons, campaigns) | 11 chained CTEs, joins, subqueries |
| 5 | Which products are most often bought together? | Self-join |
| 6 | Weekly spend and running total per household | Window function: SUM() OVER (PARTITION BY ... ORDER BY ...) |
| 7 | Revenue per account: this week vs last week | LAG() OVER (PARTITION BY ...) |
| 8 | Returning customers per week, and as a percentage | Window functions, ratios |
| 9 | Sales by quarter | Date bucketing, aggregates |
| 10 | Sales by store and quarter | Multi-level GROUP BY |
| 11 | Churn: which customers stopped shopping, and in which quarter? | CTEs, set logic |
| 12 | Retained customers across quarters | CTEs, joins |
| 13 | Customer lifetime value (CLV) by age group | Multi-step CTE calculation |

## Tech stack

PostgreSQL, pgAdmin

## Files

- `schema.sql`: table definitions and CSV load commands (replace `/path/to/data/` with your folder)
- `queries.sql`: all 13 analysis queries, in order

## Data source

The Complete Journey dataset is published by Dunnhumby. Download it from Dunnhumby's website and load the CSVs into PostgreSQL before running the queries.
