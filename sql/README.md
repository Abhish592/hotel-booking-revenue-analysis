# SQL queries

Seven BigQuery Standard SQL queries, one per business question. Each file is a **clean reconstruction from the original `reports/SQL.pdf`**, not the originally saved query file, and uses a placeholder table path:

```sql
`your_project.your_dataset.hotel_bookings`
```

Replace that placeholder with your fully qualified BigQuery table before running. The original SQL.pdf keeps the personal project path used at the time; it has been replaced everywhere in the runnable files. Column names are lowercase with underscores and match the public hotel-bookings dataset.

All seven files parse as BigQuery dialect with `sqlglot` (see the repository README for validation details).

## Query index

| File | Question | Grain / scope | Verified headline (full dataset unless noted) |
|---|---|---|---|
| [01_market_revenue_vs_volume.sql](01_market_revenue_vs_volume.sql) | Are high-booking markets also high-revenue markets? | Completed stays; top 10 countries by realized revenue | Top 10: 61,551 bookings / €21,115,242.48; PRT leads revenue (€5.54M) but earns least per booking (€263.07) |
| [02_pricing_vs_demand.sql](02_pricing_vs_demand.sql) | Which markets are underpricing relative to demand? | Completed stays; top 15 countries by booking volume | Top 15: 67,396 bookings / €23,174,914.17; GBR earns €425.00/booking at ADR €90.47 |
| [03_ota_dependency_by_hotel_type.sql](03_ota_dependency_by_hotel_type.sql) | How dependent are City vs Resort hotels on third-party channels? | Completed stays; top 10 countries (all bookings) × hotel type, 20 rows | 61,643 bookings / €21,041,878.46; Online TA 45.21%, Direct 14.57%; City OTA 50.01% vs Resort 38.17% |
| [04_customer_segments_vs_channels.sql](04_customer_segments_vs_channels.sql) | Which segments drive demand across channels? | Completed stays; top 15 countries (all bookings); one row per country | 67,396 bookings / €23,174,914.17; Contract Direct count is 12 in the top-15 extract (933 Online TA, 19 Corporate) |
| [05_cancellation_risk_by_market.sql](05_cancellation_risk_by_market.sql) | Which markets and segments carry the highest cancellation risk? | Top 20 countries by total bookings (all statuses) | 112,015 bookings / 42,059 canceled; €24,078,944.48 generated; €15,444,613.94 gross value of canceled bookings |
| [06_seasonality_monthly_revenue.sql](06_seasonality_monthly_revenue.sql) | Which months drive peak revenue and booking demand? | Completed Check-Out stays; year × month, plus a full-year "Total" row | Aug 2016: 3,238 bookings / €1,809,324.75 / ADR €144.16; Jan 2016: 1,691 / €264,521.38 / ADR €61.75 (6.84×) |
| [07_value_vs_volume_profiles.sql](07_value_vs_volume_profiles.sql) | Which booking profiles generate the highest value? | Completed Check-Out stays, `adr > 0`, nights > 0; profile = hotel × customer type × market segment × deposit type × stay category; >50 bookings; top 20 by ADR | Top profile: Resort / Transient / Direct / No Deposit / Long, 1,052 bookings, ADR €147.86, €1,169.41/booking |

## Before you run

1. Run the queries in numeric order in BigQuery Standard SQL.
2. Export the outputs as CSV (or write them to tables) for Power BI. The published report uses aggregated local CSV exports named `bquxjob_*.csv`; update the Power Query source paths and refresh.
3. Do not publish raw booking-level rows. The published analysis only uses aggregated outputs.

## Reconciliation notes and known caveats

- **Field choice for channels:** Q3, Q4, and Q7 use `market_segment` for Online TA / Offline TA/TO / Direct splits. `market_segment` also includes Corporate, Groups, Aviation, and Complementary. Q4's `contract_corporate` and Q5's `third_party_cancelled` also reference `distribution_channel`, which has different values (TA/TO, Direct, Corporate, GDS). Do not treat these two fields as interchangeable.
- **Q1/Q2 ADR definition:** `AVG(adr)` is a simple per-booking average that includes ADR = 0 rows. Revenue-weighted ADR (`SUM(adr × nights) / SUM(nights)`) is higher where zero-rate bookings are common (e.g., PRT €104.87 vs simple €90.34). Use weighted ADR when comparing nightly pricing, and state which definition you use.
- **Q3/Q4 top-N subquery:** the country list in the `IN` subquery is ranked on **all bookings**, including cancellations, while the outer query filters `is_canceled = 0`. The resulting top-10/top-15 country sets can differ slightly from rankings on completed stays only. For example, Q1's top 10 (ranked by realized revenue on completed stays) includes CHE, while Q3's top 10 includes BRA instead. Q1, Q2, and Q5 do not use that subquery pattern: Q1 and Q2 rank completed stays only; Q5 ranks all statuses by design.
- **Q5 scope and definitions:** only the top 20 countries by total bookings are returned. `revenue_lost` is the gross room value of canceled bookings (`adr × nights`), not confirmed lost profit, and includes 1,207 no-show rows that are flagged `is_canceled = 1`. `cancellation_rate_pct` is per country; the dashboard's "Avg Cancellation Rate" card averages those 20 country rates unweighted (27.25%), while the pooled rate is 37.55%.
- **Q6 month labels in the Power BI extract:** the Q6 SQL is correct, but the aggregated `bquxjob_30a46280_19db6937b92.csv` export used by the Power BI seasonality table (referenced as table `123` on page 7) has **month labels misaligned with the values** (e.g., the row labelled "2016 January" is true April 2016; "2016 February" is true August 2016). Re-run this SQL and rebuild the Power BI table before using page 7 for decisions. The verified monthly figures are in the README and the metric audit. Also, the per-year "Total" row's `avg_daily_rate` is `AVG` of monthly averages, not a weighted annual ADR, and total rows must be excluded when summing months.
- **Q7 filters matter:** `adr > 0` is part of the runnable query. Without it, the top profile has 1,058 bookings instead of 1,052 because 6 zero-ADR long-stay bookings are included. `reservation_status = 'Check-Out'` and `nights > 0` also apply. `arrival_date_year` is selected but not part of the output grain. The `HAVING COUNT(*) > 50` rule applies to profile combinations, not to countries.
- **No commission field:** no query calculates commission. The 15% commission figures in the README are explicitly labelled scenario arithmetic.
