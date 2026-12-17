# Methodology and caveats

This document explains how the hotel analysis was built and how to read each layer responsibly.

## 1. Analytical flow

```text
Raw Hotel Booking Demand dataset (119,390 bookings, 32 fields, 2015 – Aug 2017)
        │
        ▼
BigQuery SQL: 7 business questions
        ├── Q1  Market revenue vs volume (top 10 by realized revenue)
        ├── Q2  Pricing vs demand (top 15 by booking volume)
        ├── Q3  OTA dependency by market and hotel type (top 10 × hotel)
        ├── Q4  Customer segments vs channels (top 15 countries)
        ├── Q5  Cancellation risk by market (top 20 countries)
        ├── Q6  Monthly seasonality and lead times (2015–2017)
        └── Q7  Value vs volume booking profiles (top 20 by ADR)
        │
        ▼
Seven aggregated CSV exports (query results only, bquxjob_*.csv)
        │
        ▼
Power BI report: 8 pages (cover + 7 decision areas)
        │
        ▼
Independent QA in Python/pandas → README, metric audit, corrections
```

## 2. What was verified independently

I loaded the raw booking-level CSV (119,390 rows) into Python/pandas and recomputed the headline counts, rates, sums, averages, and scenario outputs, then compared them with the seven aggregated SQL exports that feed the Power BI report. This caught a number of claims in the original report and dashboard narrative that would be misleading if repeated. The main ones:

| Original claim | What the data actually shows | How it is handled here |
|---|---|---|
| "€8.2M+ revenue at risk from cancellations" | Gross value of all 44,224 canceled bookings is **€16,727,237.12**; the Q5 top-20 extract is €15,444,613.94; PRT alone is €8,586,002.05 | €8.2M is not repeated. The README reports canceled gross value with its scope and notes it is not lost profit |
| "€2.1M OTA commission drain, avoidable annually" | 15% of Online TA room revenue (€13,714,401.42) is €2,057,160.21; the dataset has no commission field | Labelled as an **illustrative 15% assumption**, not an observed or avoidable cost |
| "Contract books mostly direct, cancels rarely, low risk" | Contract: 0.34% Direct by `market_segment`, 98.87% TA/TO by `distribution_channel`, 30.96% cancellation rate (vs Group 10.23%) | Claim rejected; only higher revenue per realized booking (€527.69) is supported |
| "Top profile has 1,058 bookings" | 1,052 with the SQL filters (`adr > 0`); 1,058 only if six zero-ADR bookings are included | README uses 1,052 and explains the difference |
| "10% OTA-to-direct shift saves €307K; 20% saves €615K" | At 15% commission: 10% = €205,716.02; 20% = €411,432.04. €308,574.03 corresponds to a 15% shift | Corrected arithmetic shown; label mismatch documented |
| "Seasonality: August 2016 €1.81M vs January 2016 €264K (6.8×)" | Correct: €1,809,324.75 (3,238 bookings, ADR €144.16) vs €264,521.38 (1,691 bookings, ADR €61.75), 6.84× | Headline repeated; however, the Power BI Q6 extract has mislabelled months and is flagged as unreliable |
| "PRT and GBR charge the same ADR (€90.34 vs €90.47)" | Those are simple per-booking averages including ADR = 0 rows. PRT has 1,363 zero-ADR completed bookings (6.47%) vs GBR 71 (0.73%). Revenue-weighted ADR: PRT €104.87 vs GBR €85.35; GBR stays longer (4.98 vs 2.51 nights) | The "same ADR" framing is qualified as a zero-rate mix artifact; stay length is the clearer driver of the revenue-per-booking gap |
| "Every number is a direct SQL output / no assumptions" | The report includes 15% commission, demand growth, discount, and cancellation-response assumptions, and the dashboard uses top-N extracts and unweighted row averages for several KPI cards | Facts, extracts, and scenarios are labelled separately; see the [metric audit](metric_audit.md) |

The full list is in [metric_audit.md](metric_audit.md).

## 3. Metric definitions

- **Realized stay / completed stay:** `is_canceled = 0`. In this dataset all 75,166 such rows have `reservation_status = 'Check-Out'`.
- **Room revenue:** `adr × (stays_in_weekend_nights + stays_in_week_nights)`. This excludes food and beverage, spa, parking, taxes, and other ancillary spend. It is a room-revenue proxy, not total guest spend or profit.
- **Cancelled gross value ("revenue lost"):** `adr × nights` for `is_canceled = 1`. This is the gross room value attached to canceled bookings, including 1,207 `No-Show` rows that are flagged as canceled. It is **not** confirmed lost profit: no cost, rebooking, or recovery data exists.
- **Simple ADR (SQL Q1–Q6):** `AVG(adr)` per booking, including ADR = 0 rows. It is comparable to the original SQL output but sensitive to zero-rate mix.
- **Revenue-weighted ADR:** `SUM(adr × nights) ÷ SUM(nights)`. Used in this README when comparing nightly pricing across markets. Full realized dataset = €101.93 over 255,040 room nights.
- **Revenue per booking:** `SUM(adr × nights) ÷ COUNT(*)`. Full realized dataset = €345.85.
- **Cancellation rate:** canceled rows ÷ all rows (or all rows in the stated scope). Pooled rate vs unweighted mean of country rates are both reported where relevant, because they answer different questions.

## 4. Scope of the Power BI report

The PBIX loads seven aggregated extracts, not the full 119,390-row table (six are referenced by `bquxjob_*` job ID and the seasonality table as `123`). Top-N scopes were used to keep the report readable, but they mean dashboard KPI cards are **not** full-dataset figures:

| Report page | Extract scope | Completed bookings covered | Share of full realized revenue |
|---|---|---:|---:|
| Cover & Executive Overview | Top 10 countries by realized revenue (Q1) | 61,551 (81.89% of 75,166) | €21,115,242.48 (81.22%) |
| Revenue vs Demand | Same Q1 top-10 extract | 61,551 | 81.22% |
| Pricing vs Demand | Top 15 countries by realized bookings (Q2) | 67,396 (89.66%) | €23,174,914.17 (89.15%) |
| Distribution Mix | Top 10 countries (all bookings) × hotel type, completed stays (Q3) | 61,643 (82.01%) | €21,041,878.46 (80.94%) |
| Customer Segments | Top 15 countries (all bookings), completed stays (Q4) | 67,396 | €23,174,914.17 (89.15%) |
| Cancellation Risk | Top 20 countries by total bookings, all statuses (Q5) | 112,015 all-status rows (93.82%); €24,078,944.48 generated; €15,444,613.94 canceled gross value | — |
| Seasonality & Demand Trends | All completed Check-Out stays by year × month (Q6; referenced as table `123` in the PBIX) | Full period, but **month labels in the extract are misaligned** | — |
| Value vs Volume | Top 20 booking profiles by ADR (Q7) | 37,681 (50.13%) | €16,521,143.42 (63.55%) |

Consequences:

- The cover's **21.12M** revenue and **62K** bookings describe the top-10 market extract (61,551 bookings), not the full dataset (75,166 completed bookings, €25,996,260.41).
- The cover's **378.51** "Avg revenue per booking" is the unweighted mean of the 10 country-level revenue-per-booking values; the weighted top-10 figure is €343.05 and the full-dataset figure is €345.85.
- The **105.38** "Average daily rate" card is the unweighted mean of the 15 country-level `AVG(adr)` values in the Q2 extract; the booking-weighted Q2 figure is €99.22 and the full-dataset revenue-weighted realized ADR is €101.93.
- On the Distribution Mix page, **54.04%** OTA dependency and **13.7%** direct share are unweighted means of the 20 country × hotel row percentages; the aggregated Q3 shares are 45.21% Online TA and 14.57% Direct. The €341.35 revenue-per-booking card equals Q3 total revenue ÷ total bookings.
- On the Cancellation Risk page, **27.25%** is the unweighted mean of the 20 country cancellation rates; the pooled rate for those rows is 37.55%. The **15.44M** "Revenue at Risk" card is the gross value of canceled bookings in those 20 countries (92.33% of the full €16.73M).
- The Q3/Q4 country filters rank on all bookings, not only completed stays, so Q1's top 10 (ranked by realized revenue on completed stays) differs slightly from Q3's top 10 (CHE vs BRA at the boundary). Q1 and Q2 rank completed stays only; Q5 ranks the top 20 countries on all statuses by design.

## 5. Scenario and assumption register

All scenario figures below are **modelled arithmetic, not forecasts**. They assume the stated change happens with no demand response, no change in stay length or mix, and no cost change beyond those stated.

| Scenario | Base | Assumption | Modelled result |
|---|---|---|---|
| OTA commission cost | Online TA realized room revenue €13,714,401.42 | 15% commission on all Online TA revenue | €2,057,160.21 (illustrative; no commission data in the dataset) |
| 5% OTA-to-direct shift | Online TA revenue | 5% of Online TA revenue moves to Direct, retaining value; 15% commission avoided | €102,858.01 |
| 10% OTA-to-direct shift | Same | 10% shift | €205,716.02 |
| 15% / 20% shift | Same | 15% / 20% shift | €308,574.03 / €411,432.04 |
| PRT non-refundable tier | PRT 48,590 bookings; 27,519 canceled (56.64%); canceled gross value €8,586,002.05 (avg €312.00 per canceled booking) | Cancellation rate falls to 45.00% (11.64 points, 5,656 bookings convert at the same average value); ignore the 5–8% rate discount and any demand response | €1,764,648.53 gross before discount; ~€1,676,416 at a 5% discount, ~€1,623,477 at 8% |
| ADR +5% all markets | €25,996,260.41 realized room revenue | 5% price increase, no change in nights | +€1,299,813.02 |
| ADR +10% all markets | Same | 10% price increase, no change in nights | +€2,599,626.04 |
| ADR +5% / +8% PRT only | PRT realized room revenue €5,543,136.74 | Price increase on PRT only, no change in nights | +€277,156.84 / +€443,450.94 |
| PRT +€9 per room-night | PRT 52,857 realized room nights (revenue-weighted ADR €104.87) | +€9 on every realized room-night, no change in nights | +€475,713 (not the €540K in the report) |
| GBR + FRA demand +15% | GBR €4,112,295.34 + FRA €3,098,696.28 | 15% more room revenue at current rates, no capacity limit | +€1,081,648.74 (not €1.2M) |
| Corporate +20% | Corporate market-segment realized revenue €577,912.19 | 20% more revenue at current ADR, assumed commission-free | +€115,582.44 (matches the report's €115K; it is the Corporate channel, not Contract; commission-free is unverified) |

The dataset has **no cost, commission, capacity, or price-elasticity data**, so these outputs should be treated as sizing sensitivities. A pilot with a control group is needed before treating any of them as realised savings.

## 6. Known data-quality issues in the report and PBIX

1. **Seasonality month labels are misaligned in the Q6 CSV export.** Matching each row by year, bookings, and revenue against the raw data shows, for example, that the row labelled "2016 January" is true April 2016 (3,367 bookings, €896,591.38, ADR €86.48) and "2016 February" is true August 2016 (3,238 bookings, €1,809,324.75, ADR €144.16). The PBIX page 7 chart therefore plots values under wrong month labels in a non-chronological order. The narrative values for August and January 2016 are correct, and the README uses a verified monthly table recomputed from the raw data instead of the export. Re-run Q6 and rebuild the table before using that page.
2. **Draft narrative boxes were not removed from the PBIX.** Page 5 states that Contract guests book mainly Direct or Corporate and cancel least; 31% of Contract rows cancel and 0.34% are Direct by `market_segment`. Page 6's subtitle says "€8.2m revenue lost (SQL Q5)" while its own KPI card shows 15.44M. Pages 3 and 8 contain other claims that do not hold in every market or segment. The screenshots are genuine captures of the report as built; the README does not repeat those narrative claims as findings.
3. **Some KPI cards average row-level percentages.** 378.51, 105.38, 54.04%, 13.7%, and 27.25% are unweighted row means rather than ratio-of-sums. They are valid as "average of market-level rates" but should not be quoted as portfolio totals; weighted figures are given in the [metric audit](metric_audit.md).
4. **ADR = 0 rows are not excluded from Q1–Q6** despite the report's validation note saying they were excluded from all revenue calculations. They add €0 to revenue sums but pull simple average ADR down and affect counts. Only Q7 filters `adr > 0`.
5. **Duplicates are retained.** 31,994 exact duplicate rows remain in all calculations; deduplication would materially change totals but cannot be justified from the available fields.
6. **Original report PDFs are preserved unmodified.** `reports/Business Report.pdf` and `reports/SQL.pdf` are the author's originals, kept for provenance. They contain the claims listed in the metric audit, including the personal project path in `SQL.pdf`; the runnable SQL in `sql/` uses a placeholder instead.

## 7. Limitations and responsible use

- **Observational historical sample, not a live business.** The data covers two hotels in Portugal in 2015–2017, with 2017 ending in August. It supports descriptive and benchmarking analysis, not causal claims about pricing or policy.
- **Room revenue only.** No F&B, spa, parking, tax, fee, or ancillary revenue; the report's "actual revenue may be 15–30% higher" is an unverified estimate and is not repeated.
- **No cost, margin, or commission data.** "Revenue" is not profit; "revenue at risk" is gross canceled booking value. All commission and recovery figures are assumption-based scenarios.
- **No customer identifier.** Repeat-guest analysis is limited to the `is_repeated_guest` flag (3.19% of rows; 4.33% of completed stays). No cohort LTV or true repeat-booking analysis is possible.
- **2017 is partial.** Year-over-year comparisons (2015, 2016, 2017 Jan–Aug) are directional; 2017 full-year figures cannot be inferred.
- **No occupancy, capacity, or competitor rates.** A 6.84× August-vs-January revenue swing reflects demand and price, but the dataset cannot separate occupancy from rate or establish price elasticity.
- **Country codes are as recorded.** Missing country (488 rows), separate `CN`/`CHN` codes, and zero-rate bookings limit the precision of market-level pricing statements.
- **Top-N dashboard vs full data.** Use README figures for full-dataset statements and the audit's scope map before quoting a dashboard card.
