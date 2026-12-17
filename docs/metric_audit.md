# Metric audit — verified figures and corrections

All figures below were recomputed from the booking-level dataset (119,390 rows) in Python/pandas and/or reconciled against the seven aggregated SQL exports used in the Power BI report. Amounts are in euros (€), matching the source `adr` field. **Realized** means `is_canceled = 0` (all 75,166 such rows are `Check-Out`). **Canceled gross value** means `adr × nights` for `is_canceled = 1`; it is the gross room value attached to canceled bookings, not confirmed lost profit.

## 1. Base counts

| Metric | Verified value |
|---|---:|
| Rows × columns | 119,390 × 32 |
| Completed bookings (`is_canceled = 0`) | 75,166 |
| Canceled bookings (`is_canceled = 1`) | 44,224 (37.04%) |
| — of which `reservation_status = 'Canceled'` | 43,017 |
| — of which `reservation_status = 'No-Show'` | 1,207 (all flagged `is_canceled = 1`) |
| Realized room revenue | €25,996,260.41 |
| Realized room nights | 255,040 |
| Revenue-weighted realized ADR | €101.93 |
| Realized revenue per booking | €345.85 |
| Gross value of canceled bookings | €16,727,237.12 |
| Realized + canceled gross value | €42,723,497.53 |
| Realized ADR = 0 rows / all ADR = 0 rows | 1,746 / 1,959 |
| Realized zero-night rows | 680 |
| Distinct non-null countries / rows with missing country | 177 / 488 |
| Exact duplicate rows | 31,994 |

Realized revenue by arrival year: **2015** 13,854 bookings / €4,511,559.11; **2016** 36,370 / €11,673,501.43; **2017 (Jan–Aug only)** 24,942 / €9,811,199.87. Realized weighted ADR by year: €93.40 / €97.44 / €112.85. Share of realized bookings with lead time >90 days: 22.69% / 33.83% / 39.23%.

## 2. Scope map: dashboard extracts vs full dataset

The PBIX was loaded from seven aggregated CSV exports: six query tables carry their `bquxjob_*` job-ID names, and the seasonality table is referenced as `123` in the page 7 visuals. They are not the full table:

| Export / SQL | PBIX page(s) | Scope | Completed bookings | Realized room revenue | Share of full realized bookings / revenue |
|---|---|---|---:|---:|---:|
| Q1 `bquxjob_67773079_19daa68d3f9` | Cover, Revenue vs Demand | Top 10 countries by realized revenue | 61,551 | €21,115,242.48 | 81.89% / 81.22% |
| Q2 `bquxjob_46c9458_19daaa24f3b` | Pricing vs Demand (and cover ADR card) | Top 15 countries by realized bookings | 67,396 | €23,174,914.17 | 89.66% / 89.15% |
| Q3 `bquxjob_473c21cc_19dab14800b` | Distribution Mix | Top 10 countries (all bookings) × hotel type; completed stays; 20 rows | 61,643 | €21,041,878.46 | 82.01% / 80.94% |
| Q4 `bquxjob_2444acec_19dac25cff2` | Customer Segments | Top 15 countries (all bookings); completed stays; 15 rows | 67,396 | €23,174,914.17 | 89.66% / 89.15% |
| Q5 `bquxjob_b1e18ea_19db64559a2` | Cancellation Risk | Top 20 countries by total bookings; all statuses | 112,015 all-status rows (93.82% of 119,390); €24,078,944.48 generated; €15,444,613.94 canceled gross value | — | 92.62% of realized revenue; 92.33% of canceled gross value |
| Q6 `bquxjob_30a46280_19db6937b92` (PBIX table `123`) | Seasonality & Demand Trends | All completed Check-Out stays, year × month + Total rows (29 rows) | 75,166 (full period) | €25,996,260.41 | 100% / 100% — **month labels misaligned** |
| Q7 `bquxjob_67365aff_19db6c47c40` | Value vs Volume | Top 20 profiles by ADR; `adr > 0`, nights > 0, >50 bookings per profile | 37,681 | €16,521,143.42 | 50.13% / 63.55% |

## 3. Dashboard KPI reconciliation

| Page | KPI card (as displayed) | Displayed | What it actually is | Full-dataset / weighted equivalent |
|---|---|---:|---|---|
| Cover, P2 | Total revenue generated (€) | 21.12M | `SUM(total_revenue)` over the Q1 top-10 extract = €21,115,242.48 | €25,996,260.41 realized room revenue |
| Cover, P2 | Total bookings | 62K | `SUM(total_bookings)` over Q1 top-10 = 61,551 completed stays | 75,166 completed stays (119,390 all statuses) |
| Cover, P2 | Avg revenue per booking (€) | 378.51 | Unweighted mean of the 10 country-level revenue-per-booking values (`SUM(revenue_per_booking)` = 3,785.10 ÷ 10) | Top-10 weighted: €343.05; full dataset: €345.85 |
| Cover, P2, P3 | Average daily rate (€) | 105.38 | Unweighted mean of the 15 country-level `AVG(adr)` values in the Q2 extract (sum 1,580.72 ÷ 15, as reported by the card) | Q2 booking-weighted: €99.22; full realized revenue-weighted: €101.93 |
| P3 | Total bookings | 67K | Q2 top-15 completed bookings = 67,396 | 75,166 |
| P4 | OTA dependency (%) | 54.04 | Unweighted mean of the 20 row-level `online_ta_share_pct` values | Q3 aggregate: 27,870 ÷ 61,643 = 45.21%; full realized Online TA: 35,738 ÷ 75,166 = 47.55% |
| P4 | Direct booking share (%) | 13.7 | Unweighted mean of the 20 row-level `direct_share_pct` values | Q3 aggregate: 8,980 ÷ 61,643 = 14.57%; full realized Direct: 10,672 ÷ 75,166 = 14.20% |
| P4 | Revenue per booking (€) | 341.35 | Q3 total revenue ÷ total bookings = 21,041,878.46 ÷ 61,643 | Full realized: €345.85 |
| P6 | Revenue Generated | 24.08M | `SUM(revenue_generated)` over Q5 top-20 = €24,078,944.48 | €25,996,260.41 |
| P6 | Revenue at Risk | 15.44M | `SUM(revenue_lost)` over Q5 top-20 = €15,444,613.94 (gross value of canceled bookings) | €16,727,237.12 all canceled bookings |
| P6 | Avg Cancellation Rate | 27.25 | Unweighted mean of the 20 country `cancellation_rate_pct` values | Q5 pooled: 42,059 ÷ 112,015 = 37.55%; full dataset: 44,224 ÷ 119,390 = 37.04% |

P6 also carries the subtitle "€8.2m revenue lost (SQL Q5)", which is hard-coded text from the original report and contradicts the page's own €15.44M card.

## 4. Claim-by-claim corrections to the original report and dashboard narrative

| # | Original claim (where) | Verified result | Verdict / handling in this repo |
|---|---|---|---|
| 1 | "€8.2M+ revenue at risk from cancellations" (report cover, exec summary, prioritisation, Q5) | Gross value of all 44,224 canceled bookings = **€16,727,237.12**; Q5 top-20 scope = €15,444,613.94; PRT alone = €8,586,002.05 | Not reproducible from the data; it understates the SQL's own `revenue_lost`. Not used |
| 2 | "€2.1M OTA commission drain — avoidable annually" (report cover, exec summary, Q3, framework) | 15% × Online TA realized revenue €13,714,401.42 = **€2,057,160.21**. The dataset has no commission field | Assumption-based scenario, not an observed or proven "avoidable" cost. Reported only as illustrative 15% |
| 3 | PRT "Est. €4.2M+" lost revenue (report Q5 table; GBR €1.0M, FRA €700K, ESP €765K, DEU €415K) | PRT **€8,586,002.05**; GBR €1,172,172.19; FRA €927,816.76; ESP €1,057,328.77; DEU €556,243.10 (canceled gross value) | Not reproducible; all five "Est." values understate the SQL output. Replaced with verified values |
| 4 | "178 countries" (report exec summary, page 1) | **177** distinct non-null countries, plus 488 rows with missing country | Corrected to 177 |
| 5 | "PRT and GBR charge almost the same ADR (€90.34 vs €90.47)" (report Q2; dashboard page 3) | Those are simple `AVG(adr)` values including ADR = 0 rows. PRT has **1,363 zero-ADR completed bookings (6.47%)** vs GBR 71 (0.73%). Revenue-weighted realized ADR: **PRT €104.87 vs GBR €85.35**. GBR stays longer (4.98 vs 2.51 nights), which explains GBR's €425.00 vs €263.07 revenue per booking | Simple averages are arithmetically correct, but "same price" is an artifact of zero-rate mix. Qualified in README; weighted ADR and stay length shown |
| 6 | "FRA and ESP outperform PRT by 22% without any pricing change" (report Q2) | Revenue per booking: FRA €365.37 = **+38.9%** vs PRT €263.07; ESP €351.61 = **+33.6%** | 22% not reproducible; corrected percentages given |
| 7 | "GBR and FRA demand +15% adds €1.2M" (report Q1) | 15% × (€4,112,295.34 + €3,098,696.28) = **€1,081,648.74** | Arithmetic error; corrected |
| 8 | "A €9 ADR increase in PRT adds €540K" (report Q1) | 52,857 realized PRT room nights × €9 = **€475,713** before any demand response | Not reproducible; corrected and labelled arithmetic sensitivity |
| 9 | "Contract books mostly direct, cancels rarely, low risk" (report Q4, exec summary; dashboard page 5) | Contract rows = 4,076: `market_segment` Direct = **14 (0.34%)**; `distribution_channel` TA/TO = **4,030 (98.87%)**, Corporate 27 (0.66%), Direct 19 (0.47%); cancellation rate = **30.96%** (Transient 40.75%, Transient-Party 25.43%, Group 10.23%) | Rejected. Only the higher revenue per realized booking (€527.69) is supported; Contract is not direct-booked or low-cancellation |
| 10 | Segment table: Transient Direct ~15%, Transient-Party ~18%, Contract ~70%, Group ~25%; Group medium risk (report Q4) | Whole-base Direct shares: Transient **12.65%**, Transient-Party **4.47%**, Contract **0.34%**, Group **23.22%**. Cancellation rates: Transient 40.75%, Transient-Party 25.43%, Contract 30.96%, **Group 10.23% (lowest)** | Corrected; Group is the lowest-cancellation segment, not medium risk |
| 11 | "20% growth in Corporate/Contract adds ~€115K commission-free" (report Q4) | 20% × Corporate market-segment realized revenue €577,912.19 = **€115,582.44**. Contract is a different segment and is mostly TA/TO. "Commission-free" is unverified (no commission field; Corporate is a market segment, not a commission indicator) | Amount matches Corporate channel arithmetic; "commission-free" is an assumption, not a data fact |
| 12 | "August 2016 €1.81M at ADR €144 vs January 2016 €264K at ADR €62 — 6.8× swing" (report Q6, exec summary) | Aug 2016: 3,238 bookings, **€1,809,324.75**, ADR €144.16. Jan 2016: 1,691 bookings, **€264,521.38**, ADR €61.75. Ratio **6.84×** | Verified and repeated with rounding to exact values |
| 13 | Seasonality table and chart month labels (report Q6; PBIX page 7) | **The Q6 CSV export has month labels misaligned with the values.** Row labelled "2016 January" = true April 2016 (3,367 / €896,591.38 / ADR €86.48); "2016 February" = true August 2016 (3,238 / €1,809,324.75 / ADR €144.16); "2016 June" = true January 2016 (1,691 / €264,521.38 / ADR €61.75). Report's "Long-Term Bookings" values also do not match the SQL output (e.g., true Aug 2016 = 1,654 long-lead bookings vs 2,109 in the report) | **Unreliable in the PBIX/report.** The README uses a verified monthly table recomputed from raw data; rebuild the Power BI table from Q6 before use |
| 14 | "Top profile Resort Direct Transient Long Stay has 1,058 bookings" (report exec summary, Q7) | **1,052 bookings** with the SQL filters (`adr > 0`, `Check-Out`, nights > 0). **1,058** only when zero-ADR bookings are included (6 extra) | Corrected to 1,052; 11,435 ÷ 1,052 = 10.87× (report 10.8× is fine) |
| 15 | "Direct bookings sit 20–25 ADR points above OTA equivalents across every combination" (report Q7; dashboard page 8) | Comparable Transient/No Deposit pairs: Resort Long +€28.14 (147.86 vs 119.72); Resort Medium +€15.78 (129.85 vs 114.07); City Long +€9.84 (124.94 vs 115.10); City Medium +€6.49 (124.28 vs 117.79); City Short **−€0.16** (122.12 vs 122.28) | Not universal; direct premium depends on hotel type and stay length |
| 16 | "10% OTA→Direct shift saves €307K; 20% saves €615K" (report page 4) | At 15% commission: 5% = €102,858.01; **10% = €205,716.02**; 15% = €308,574.03; **20% = €411,432.04**. The report's €307K/€615K match a 15%/30% shift | Labels off by a factor of 1.5; corrected and labelled as 15% commission assumption |
| 17 | "PRT non-refundable tier recovers €800K+/yr" (report prioritisation, Q5, scenario 2) | Modelled: cancellation rate 56.64% → 45.00% = 11.64 points × 48,590 PRT bookings = 5,656 bookings × €312.00 average canceled-booking value = **€1,764,648.53** gross before the 5–8% discount and any demand response (~€1.68M at 5% discount; ~€1.62M at 8%) | €800K is not reproducible from these inputs; replaced with a transparent, assumption-labelled scenario |
| 18 | "Corporate 20% growth adds €115K" / "20% growth target in Corporate and Contract" (report Q4) | 20% × €577,912.19 Corporate market-segment realized revenue = €115,582.44 | Amount is Corporate-specific; do not attribute to Contract |
| 19 | Scenario table ADR +5% / +10% / PRT +5% / PRT +8% (report page 4) | €1,299,813.02 / €2,599,626.04 / €277,156.84 / €443,450.94 | Arithmetic checks out (rounded to nearest euro in report). Pure price × volume arithmetic with no demand response — labelled sensitivity, not forecast |
| 20 | "Every number is a direct output of a verified SQL query" / "no assumptions about demand growth" (report pages 4, 12) | The report mixes full-dataset SQL outputs, top-N extracts, scenario assumptions (15% commission, price and demand changes, cancellation-response assumption), and unweighted row averages | Facts, extracts, and assumptions are separated throughout this repository |
| 21 | "ADR = 0 records excluded from all revenue calculations" (report page 12) | Q1–Q6 include ADR = 0 rows in `COUNT(*)`, `AVG(adr)`, and `SUM(adr × nights)` (they add €0 to revenue but stay in denominators). Only Q7 filters `adr > 0` | Corrected in methodology; explains the 1,058 vs 1,052 discrepancy |
| 22 | "Actual revenue per booking may be 15–30% higher due to ancillary spend" (report page 12) | No ancillary-spend field exists in the dataset | Unverifiable estimate; not repeated |
| 23 | "Countries with fewer than 50 bookings excluded from segment-level analysis" (report page 12) | The `HAVING COUNT(*) > 50` rule in Q7 applies to booking-profile combinations, not countries; no country filter exists in Q7 | Corrected in documentation |

## 5. Verified query outputs

### Q1 — Top 10 countries by realized revenue

| Country | Completed bookings | Realized room revenue | Simple avg ADR | Revenue per booking | Revenue-weighted ADR |
|---|---:|---:|---:|---:|---:|
| PRT | 21,071 | €5,543,136.74 | €90.34 | €263.07 | €104.87 |
| GBR | 9,676 | €4,112,295.34 | €90.47 | €425.00 | €85.35 |
| FRA | 8,481 | €3,098,696.28 | €105.75 | €365.37 | €105.70 |
| ESP | 6,391 | €2,247,108.09 | €110.30 | €351.61 | €118.12 |
| DEU | 6,069 | €2,068,219.65 | €101.26 | €340.78 | €97.77 |
| IRL | 2,543 | €1,240,002.35 | €94.69 | €487.61 | €92.57 |
| ITA | 2,433 | €866,439.42 | €110.76 | €356.12 | €111.99 |
| BEL | 1,868 | €759,145.06 | €111.48 | €406.39 | €110.79 |
| NLD | 1,717 | €631,663.15 | €105.01 | €367.89 | €99.99 |
| CHE | 1,302 | €548,536.40 | €117.02 | €421.30 | €119.48 |
| **Top 10 total** | **61,551** | **€21,115,242.48** | — | **Weighted €343.05** | — |

- Top 10 = 81.89% of completed bookings and 81.22% of realized room revenue.
- PRT share of all bookings = 48,590 ÷ 119,390 = 40.70%; of all cancellations = 27,519 ÷ 44,224 = 62.23%; of realized revenue = 21.32%; of completed bookings = 28.03%.
- PRT average stay = 2.51 nights; GBR = 4.98; FRA = 3.46.

### Q2 — Top 15 countries by realized booking volume

Top 15 = 67,396 completed bookings, €23,174,914.17 realized revenue, unweighted mean ADR **€105.38** (the dashboard card), booking-weighted mean ADR **€99.22**. Selected rows:

| Country | Completed bookings | Realized revenue | Simple avg ADR | Revenue per booking | Revenue-weighted ADR |
|---|---:|---:|---:|---:|---:|
| PRT | 21,071 | €5,543,136.74 | €90.34 | €263.07 | €104.87 |
| GBR | 9,676 | €4,112,295.34 | €90.47 | €425.00 | €85.35 |
| FRA | 8,481 | €3,098,696.28 | €105.75 | €365.37 | €105.70 |
| ESP | 6,391 | €2,247,108.09 | €110.30 | €351.61 | €118.12 |
| DEU | 6,069 | €2,068,219.65 | €101.26 | €340.78 | €97.77 |
| USA | 1,596 | €490,583.56 | €118.98 | €307.38 | — |
| CHE | 1,302 | €548,536.40 | €117.02 | €421.30 | €119.48 |
| BEL | 1,868 | €759,145.06 | €111.48 | €406.39 | €110.79 |

(The other top-15 countries are IRL, ITA, NLD, BRA, AUT, CN, SWE. The Q2 CSV includes total revenue; the table above adds weighted ADR from the raw data for context.)

### Q3 — Channel mix by hotel type (top 10 countries × hotel type, completed stays)

- Scope totals: 20 rows, 61,643 completed bookings, €21,041,878.46 realized revenue.
- Online TA: 27,870 bookings (**45.21%** pooled; 54.04% unweighted row mean); Direct: 8,980 (**14.57%** pooled; 13.7% unweighted row mean); Offline TA/TO: 13,938 (22.61% pooled).
- By hotel type: **City** 36,676 bookings, Online TA **50.01%**, Direct **10.94%**; **Resort** 24,967 bookings, Online TA **38.17%**, Direct **19.90%**.
- City Online TA share is higher than Resort in **6 of 10** markets (GBR, FRA, DEU, IRL, BEL, NLD); Resort is higher in 4 (PRT, ESP, ITA, BRA).
- PRT: Resort Online TA 33.00% and Direct 30.68% (10,192 bookings, €3,315,151.04); City Online TA 29.34% and Direct 13.94% (10,879 bookings, €2,227,985.70).
- GBR: Resort Online TA 29.29% and Direct 6.77% (5,923 bookings); City Online TA 68.72% and Direct 10.34% (3,753 bookings).

### Q4 — Customer segments and channels

**Realized stays by customer type (full dataset, `is_canceled = 0`):**

| Customer type | Completed bookings | Realized revenue | Share of realized revenue | Simple avg ADR | Revenue per booking |
|---|---:|---:|---:|---:|---:|
| Transient | 53,099 | €19,332,636.95 | 74.37% | €104.78 | €364.09 |
| Transient-Party | 18,735 | €5,055,351.23 | 19.45% | €88.18 | €269.83 |
| Contract | 2,814 | €1,484,917.13 | 5.71% | €91.47 | €527.69 |
| Group | 518 | €123,355.10 | 0.47% | €82.45 | €238.14 |
| **Total** | **75,166** | **€25,996,260.41** | **100%** | — | **€345.85** |

**Channel and cancellation behaviour by customer type (all bookings, including canceled):**

| Customer type | Rows | `market_segment = Direct` share | Cancellation rate |
|---|---:|---:|---:|
| Transient | 89,613 | 12.65% | 40.75% |
| Transient-Party | 25,124 | 4.47% | 25.43% |
| Contract | 4,076 | 0.34% (14 rows) | 30.96% |
| Group | 577 | 23.22% | 10.23% |

**Contract rows by `distribution_channel`:** TA/TO **4,030 (98.87%)**; Corporate 27 (0.66%); Direct 19 (0.47%). By `market_segment`: Offline TA/TO 1,817; Online TA 1,486; Groups 735; Corporate 22; Direct 14; Complementary 2.

**Q4 top-15 export (completed stays):** Contract columns total `contract_direct` 12, `contract_online_ta` 933, `contract_corporate` 19 — consistent with TA/TO dominance. Overall Q4 export totals: 67,396 bookings, €23,174,914.17.

### Q5 — Cancellation risk

**Full dataset:** 44,224 canceled of 119,390 (37.04%); canceled gross value €16,727,237.12. By year (canceled gross value): 2015 €2,306,557.45; 2016 €7,197,099.77; 2017 Jan–Aug €7,223,579.90.

**Q5 top-20 export:** 112,015 rows; 42,059 canceled (pooled 37.55%; unweighted country mean 27.25%); revenue generated €24,078,944.48; canceled gross value €15,444,613.94 (92.33% of full).

| Country | All bookings | Canceled | Cancellation rate | Realized room revenue | Canceled gross value |
|---|---:|---:|---:|---:|---:|
| PRT | 48,590 | 27,519 | 56.64% | €5,543,136.74 | €8,586,002.05 |
| GBR | 12,129 | 2,453 | 20.22% | €4,112,295.34 | €1,172,172.19 |
| FRA | 10,415 | 1,934 | 18.57% | €3,098,696.28 | €927,816.76 |
| ESP | 8,568 | 2,177 | 25.41% | €2,247,108.09 | €1,057,328.77 |
| DEU | 7,287 | 1,218 | 16.71% | €2,068,219.65 | €556,243.10 |
| ITA | 3,766 | 1,333 | 35.40% | €866,439.42 | €550,431.90 |
| IRL | 3,375 | 832 | 24.65% | €1,240,002.35 | €412,097.62 |

(ITA/IRL all-booking counts and rates are from the Q5 export; canceled gross values from the raw recomputation.)

**Cancellation rate by lead time (all countries, all bookings):**

| Lead time | Bookings | Cancellation rate |
|---|---:|---:|
| 0–7 days | 19,746 | 9.63% |
| 8–30 days | 18,960 | 27.86% |
| 31–90 days | 29,553 | 37.70% |
| 90+ days | 51,131 | 50.65% |

PRT average lead time = 115.6 days; GBR 127.4; FRA 82.3. Long lead time is associated with cancellation, but it does not by itself explain PRT's much higher rate (GBR's average lead time is slightly longer).

**PRT non-refundable scenario arithmetic:** 48,590 × (56.64% − 45.00%) = 5,656 bookings; 5,656 × €312.00 (€8,586,002.05 ÷ 27,519) = **€1,764,648.53** gross. This ignores the 5–8% discount and any demand response; at 5% / 8% discount the figure is ~€1,676,416 / ~€1,623,477.

### Q6 — Monthly seasonality, 2016 completed stays (verified from raw data)

| Month 2016 | Bookings | Realized room revenue | Simple avg ADR | Lead time >90 days |
|---|---:|---:|---:|---:|
| January | 1,691 | €264,521.38 | €61.75 | 89 |
| February | 2,554 | €484,170.72 | €68.79 | 252 |
| March | 3,347 | €767,337.42 | €74.34 | 468 |
| April | 3,367 | €896,591.38 | €86.48 | 964 |
| May | 3,563 | €1,073,277.63 | €94.88 | 1,555 |
| June | 3,196 | €1,144,800.38 | €104.25 | 1,618 |
| July | 3,073 | €1,525,019.05 | €126.81 | 1,719 |
| August | 3,238 | €1,809,324.75 | €144.16 | 1,654 |
| September | 3,372 | €1,289,642.69 | €115.29 | 1,578 |
| October | 3,689 | €1,072,101.84 | €93.25 | 1,513 |
| November | 2,818 | €688,843.47 | €78.24 | 403 |
| December | 2,462 | €657,870.72 | €84.98 | 492 |
| **2016 total** | **36,370** | **€11,673,501.43** | — | **12,305 (33.83%)** |

August ÷ January revenue = **6.84×**. 2015 total: 13,854 bookings / €4,511,559.11; 2017 Jan–Aug: 24,942 / €9,811,199.87. In 2017, August realized revenue is €1,970,181.60 (ADR €160.41) and July €1,817,038.23 (ADR €140.46).

**Q6 CSV vs true month labels:** matching the Q6 export rows by year, bookings, and revenue to raw data gives:

| Row label in Q6 CSV | Actually |
|---|---|
| 2017 January | April 2017 |
| 2016 January | April 2016 |
| 2017 February | August 2017 |
| 2016 February | August 2016 |
| 2015 March | August 2015 |
| 2016 March | December 2016 |
| 2015 April | December 2015 |
| 2017 April | February 2017 |
| 2016 May | February 2016 |
| 2017 May | January 2017 |
| 2016 June | January 2016 |
| 2017 June | July 2017 |
| 2016 July | July 2016 |
| 2015 July | July 2015 |
| 2017 July | June 2017 |
| 2016 August | June 2016 |
| 2017 August | March 2017 |
| 2016 August | March 2016 |
| 2017 September | May 2017 |
| 2016 September | May 2016 |
| 2016 October | November 2016 |
| 2015 October | November 2015 |
| 2016 November | October 2016 |
| 2015 November | October 2015 |
| 2016 December | September 2016 |
| 2015 December | September 2015 |

The Q6 export's year totals and Total rows are correct (2015 €4,511,559.11 / 13,854; 2016 €11,673,501.43 / 36,370; 2017 €9,811,199.87 / 24,942), but the month labels attached to the monthly rows are wrong. The SQL file itself is correct; the error is in the CSV export used by the PBIX.

### Q7 — Top 20 booking profiles by ADR

Grain: hotel × customer type × market segment × deposit type × stay category; completed Check-Out stays, `adr > 0`, nights > 0, profiles with >50 bookings. Top 20 total: **37,681 bookings (50.13% of completed stays)**, **€16,521,143.42 (63.55% of realized room revenue)**.

| Rank | Hotel | Customer type | Segment | Deposit | Stay | Bookings | Avg ADR | Avg nights | Revenue per booking | Total revenue |
|---:|---|---|---|---|---|---:|---:|---:|---:|---:|
| 1 | Resort | Transient | Direct | No Deposit | Long (6+) | 1,052 | €147.86 | 8.11 | €1,169.41 | €1,230,217.57 |
| 2 | Resort | Transient-Party | Direct | No Deposit | Long (6+) | 120 | €135.34 | 7.88 | €1,084.30 | €130,115.86 |
| 3 | Resort | Transient | Direct | No Deposit | Medium (3–5) | 1,273 | €129.85 | 3.85 | €509.90 | €649,108.46 |
| 4 | City | Transient | Direct | No Deposit | Long (6+) | 336 | €124.94 | 7.37 | €913.07 | €306,792.22 |
| 5 | City | Transient | Direct | No Deposit | Medium (3–5) | 1,739 | €124.28 | 3.69 | €455.85 | €792,730.75 |
| 6 | City | Transient | Online TA | No Deposit | Short (1–2) | 8,105 | €122.28 | 1.50 | €184.82 | €1,497,992.76 |
| 7 | City | Transient | Direct | No Deposit | Short (1–2) | 2,345 | €122.12 | 1.37 | €167.03 | €391,677.96 |
| 8 | Resort | Transient | Online TA | No Deposit | Long (6+) | 2,461 | €119.72 | 7.86 | €921.68 | €2,268,245.53 |
| 9 | City | Transient | Online TA | No Deposit | Medium (3–5) | 11,435 | €117.79 | 3.70 | €432.83 | €4,949,420.02 |

Ranks 10–20: Resort/Transient-Party/Online TA/Long (250, €115.53); City/Transient/Online TA/Long (1,610, €115.10); Resort/Transient/Online TA/Medium (3,703, €114.07); City/Contract/Online TA/Short (434, €113.99); Resort/Transient-Party/Direct/Medium (166, €113.95); City/Contract/Online TA/Long (91, €111.12); City/Transient-Party/Direct/Medium (226, €111.10); City/Contract/Online TA/Medium (566, €110.93); City/Transient-Party/Online TA/Long (127, €110.43); City/Transient-Party/Online TA/Short (612, €110.17); City/Transient-Party/Online TA/Medium (1,030, €109.89). All 20 rows are No Deposit.

- Top profile share of realized room revenue: 4.73% (€1,230,217.57).
- Volume leader (rank 9) share of realized room revenue: 19.04% (€4,949,420.02); bookings ratio 11,435 ÷ 1,052 = 10.87×.
- With `adr > 0` removed, rank 1 becomes 1,058 bookings; the 6 extra rows are zero-ADR long stays. The report's 1,058 is therefore a filter difference, not a different profile.

## 6. Scenario math checks

| Scenario | Formula | Result |
|---|---|---:|
| Online TA commission @ 15% | €13,714,401.42 × 0.15 | €2,057,160.21 |
| Offline TA/TO commission @ 15% | €5,659,554.58 × 0.15 | €848,933.19 |
| Groups commission @ 15% | €1,869,092.76 × 0.15 | €280,363.91 |
| Corporate commission @ 15% | €577,912.19 × 0.15 | €86,686.83 |
| OTA→Direct 5% / 10% / 15% / 20% shift | Online TA revenue × shift × 15% | €102,858.01 / €205,716.02 / €308,574.03 / €411,432.04 |
| ADR +5% all markets | €25,996,260.41 × 0.05 | €1,299,813.02 |
| ADR +10% all markets | €25,996,260.41 × 0.10 | €2,599,626.04 |
| ADR +5% / +8% PRT only | €5,543,136.74 × 0.05 / 0.08 | €277,156.84 / €443,450.94 |
| PRT +€9 per room-night | 52,857 nights × €9 | €475,713.00 |
| GBR + FRA demand +15% | (€4,112,295.34 + €3,098,696.28) × 0.15 | €1,081,648.74 |
| Corporate +20% | €577,912.19 × 0.20 | €115,582.44 |
| PRT non-refundable rate to 45% | 48,590 × 11.64 pts × €312.00 | €1,764,648.53 |

## 7. How the audit was performed

- Loaded the raw CSV with pandas (119,390 rows × 32 columns) and recomputed counts, sums, means, cancellation rates, lead-time buckets, top-N rankings, and profile summaries with explicit filter definitions.
- Parsed the seven `bquxjob_*` CSV exports and recomputed card values exactly as loaded in the PBIX; inspected the PBIX PBIR `visual.json` files to identify which table and field feed each KPI card and to confirm page names and table usage (seven pages reference six distinct `bquxjob_*` tables; the Seasonality page references table `123`, loaded from the Q6 export).
- Scanned the PBIX and PBIT zip members for local file paths, credentials, and personal project identifiers (none found); the PBIX uses aggregated tables only.
- Re-ran all seven reconstructed SQL files through `sqlglot` with the BigQuery dialect to confirm they parse after removing the personal project path.
- Extracted the original `Business Report.pdf` (13 pages) and `SQL.pdf` (20 pages) with pypdf to compare each claim with recomputed figures. The original PDFs are included unmodified in [`reports/`](../reports/).
