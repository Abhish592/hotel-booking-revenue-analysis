# Hotel Booking Revenue & Cancellation Intelligence

**Business Analyst case study | SQL + Power BI | Abhishek Kumar**

[github.com/Abhish592](https://github.com/Abhish592) · [Repository](https://github.com/Abhish592/hotel-booking-revenue-analysis)

---

## Project snapshot

A two-property hotel business (City Hotel and Resort Hotel, Portugal) needs to know where room revenue comes from, where it leaks, and which markets, channels, and booking profiles deserve investment. I analysed **119,390 booking records** in SQL, built an **8-page Power BI report**, and independently recomputed the headline figures in Python. The result is a verified set of findings, a transcript of what was corrected from the original submission, and a prioritised action list with explicit assumptions.

| Verified headline (full dataset unless stated) | Result |
|---|---|
| Booking records × fields | 119,390 × 32 (arrivals July 2015 – August 2017; **2017 covers January–August only**) |
| Completed stays / canceled | **75,166** / **44,224** (37.04% cancellation rate) |
| Realized room revenue | **€25,996,260.41** (room revenue only) |
| Gross value of canceled bookings | **€16,727,237.12** (not confirmed lost profit; includes 1,207 no-shows flagged canceled) |
| Revenue-weighted realized ADR / revenue per completed booking | **€101.93** / **€345.85** |
| Market concentration | PRT: 40.70% of all bookings, 62.23% of cancellations, **56.64%** cancellation rate, **€8,586,002.05** canceled gross value |
| Channel mix (completed stays) | Online TA **47.55%** of bookings and **52.76%** of realized room revenue; Direct 14.20% / 15.77% |
| Seasonality (2016, verified monthly) | August **€1,809,324.75** vs January **€264,521.38** — **6.84×** |
| Top value profile | Resort / Transient / Direct / No Deposit / Long stay: **1,052** bookings, ADR €147.86, **€1,169.41** per booking |
| OTA commission sensitivity | 15% of realized Online TA revenue = **€2,057,160.21** *(illustrative assumption — the dataset has no commission field)* |

> **Read this first — dashboard scope vs verified totals.** The Power BI report was built from seven aggregated SQL exports, most of them top-N extracts rather than the full 119,390-row table, and several KPI cards average row-level percentages. Cover figures such as **€21.12M revenue**, **62K bookings**, **€378.51 revenue per booking**, and **€105.38 ADR** describe top-N extracts or unweighted means — the full-dataset equivalents are **€26.00M**, **75,166**, **€345.85**, and **€101.93** (weighted). The [metric audit](docs/metric_audit.md) maps every card to its scope and formula. Unless stated otherwise, this README uses full-dataset verified figures.
>
> The original submission PDFs are included unmodified for provenance; their narrative contains several errors that are corrected here and documented in [reports/README.md](reports/README.md) and the [metric audit](docs/metric_audit.md).

## KPI, stakeholder and product lens

The [KPI reference](kpi/README.md) catalogues every verified metric with its definition, scope, evidence type, primary stakeholder, and source query. The [stakeholder map](stakeholders/README.md) shows who is accountable for each decision and what they need from the analysis. The [product analysis lens](product-analysis/README.md) separates genuine product hypotheses and experiments from what this dataset cannot prove.

---

## 1. Introduction

Hotel revenue analysis often stops at total bookings and headline ADR. This project asks the next questions a commercial team needs answered: **which markets and channels actually convert demand into room revenue, where is cancellation risk concentrated, when does seasonality peak, and which booking profiles create the most value per night?**

I used a public hotel booking dataset, wrote seven SQL analyses for Google BigQuery, and designed an eight-page Power BI report (cover plus one page per question). Before publishing, I recomputed the metrics from the raw booking-level file in Python, reconciled them against the aggregated exports behind the dashboard, and corrected claims in the original report that did not reconcile with the data.

The result is a technical portfolio piece and a worked example of commercial framing, SQL, dashboard storytelling, and metric QA.

---

## 2. Business problem

Two hotels in Portugal generate room revenue through a mix of direct, OTA, group, and corporate channels. Demand is strongly seasonal and a large share of bookings cancel before arrival. The business needs a single view of five decisions:

1. **Where is revenue concentrated, and is volume the same as value?** Which markets bring bookings, and which bring revenue per booking.
2. **How dependent are City and Resort hotels on third-party channels?** And where is the evidence on channel mix weakest because costs are not recorded.
3. **Where does cancellation risk sit?** Which markets and lead-time windows cancel most, and what is the gross room value attached to those cancellations.
4. **When does demand peak, and how do booking lead times behave?** How should pricing and capacity planning follow the seasonal curve.
5. **Which booking profiles generate the highest value per night and per booking?** And are pricing and acquisition focused on them.

---

## 3. Objectives

- Measure realized room revenue, bookings, ADR, and revenue per booking across markets, hotel types, channels, customer segments, and months.
- Quantify cancellation rates and the gross room value of canceled bookings at market and lead-time level.
- Separate City Hotel and Resort Hotel channel mix and evaluate how robust the "OTA dependency" claim is.
- Identify high-value booking profiles (hotel × customer type × channel × deposit × stay length) and compare them with volume-leading profiles.
- Size commercial scenarios (commission, OTA-to-direct shift, ADR, demand growth, non-refundable tier) with explicit assumptions and guardrails.
- Publish a recruiter-friendly, reproducible case study with a transparent audit of the original report and dashboard build.

---

## 4. Dataset overview

| Item | Detail |
|---|---|
| Dataset | Hotel Booking Demand public dataset (Antonio, Almeida & Nunes, 2019, *Data in Brief* 22:41–49, DOI `10.1016/j.dib.2018.11.126`) |
| Grain | One row per booking record (not a unique customer; no customer ID) |
| Rows × columns | 119,390 × 32 |
| Period | Arrival dates 1 July 2015 – 31 August 2017; **2017 only January–August** |
| Properties | Two hotels in Portugal: City Hotel and Resort Hotel |
| Outcome | `is_canceled`: 1 = canceled (44,224, including 1,207 No-Show rows), 0 = completed (75,166, all Check-Out) |
| Financial fields | `adr` (average daily rate) and room nights; **no cost, margin, or commission fields** |
| Revenue definition | `adr × (stays_in_weekend_nights + stays_in_week_nights)` for `is_canceled = 0` — room revenue only |
| Raw data | **Not redistributed** — booking-level records with country/agent/company fields. See [data/README.md](data/README.md) |

**Data-quality checks performed (Python/pandas on all 119,390 rows):**

- **Completeness:** 177 distinct non-null country codes plus 488 rows with missing country; missing `agent` 16,340, `company` 112,593, `children` 4. (The original report's "178 countries" is wrong.)
- **Status consistency:** all 75,166 `is_canceled = 0` rows are `Check-Out`; the 44,224 canceled rows split into 43,017 `Canceled` and 1,207 `No-Show`, with every No-Show row flagged `is_canceled = 1`.
- **Zero rates:** 1,959 rows have `adr = 0`, of which 1,746 are completed stays. They add €0 to revenue but stay in the denominators of simple `AVG(adr)` and `COUNT(*)` in Q1–Q6; only Q7 filters `adr > 0`.
- **Zero nights:** 680 completed stays have 0 nights and contribute €0 room revenue.
- **Duplicates:** 31,994 exact duplicate rows were retained because the dataset cannot distinguish group bookings from data-entry duplicates; all figures use all rows, as the original analysis did.
- **Extreme values:** the maximum ADR is €5,400 on one row; it was not removed as an outlier (its effect on total revenue is a few thousand euros).

---

## 5. Tools

| Layer | Tool | Use |
|---|---|---|
| Analysis | Google BigQuery / SQL | Seven business-question queries, aggregations, profiles, scenario arithmetic |
| Visualisation | Power BI Desktop | 8-page PBIR-format report built from aggregated query exports |
| Documentation | Markdown | Case study, data dictionary, methodology, metric audit |
| Independent QA | Python + pandas + `sqlglot` | Recalculation of headline counts, rates, sums, and scenarios; SQL parse checks |
| PDF extraction | `pypdf` | Comparing original report and SQL PDF text with recomputed figures |

---

## 6. Methodology

1. **Frame the commercial decision first.** Each SQL query maps to one decision area: market value vs volume, pricing vs demand, channel mix by hotel type, customer segments across channels, cancellation risk, seasonality/lead time, and value-vs-volume profiles.
2. **Define revenue explicitly.** Room revenue = `adr × nights`; completed stays = `is_canceled = 0`. Cancellations are measured as the **gross room value attached to canceled bookings**, not as lost profit, because the dataset has no cost, recovery, or rebooking fields.
3. **Use simple ADR for SQL comparability, but report weighted ADR when comparing price levels.** Q1–Q6 use `AVG(adr)` (including ADR = 0 rows) to match the original queries. Zero-rate mix distorts simple averages, especially in PRT, so the README also reports revenue-weighted ADR (`SUM(adr × nights) ÷ SUM(nights)`).
4. **Keep dashboard scopes visible.** The PBIX loads seven aggregated query exports: Q1 top 10 countries, Q2 top 15, Q3 top 10 × hotel type, Q4 top 15 countries, Q5 top 20 countries, Q6 all months with year totals, Q7 top 20 profiles. Dashboard cards are not portfolio totals and are reconciled in the [metric audit](docs/metric_audit.md).
5. **Audit the original build.** I extracted the original `Business Report.pdf` and `SQL.pdf`, compared every headline and scenario with recomputed figures, inspected the PBIX visual definitions to confirm which table feeds each card, and scanned the PBIX/PBIT for local paths or credentials (none found).
6. **Label scenarios separately from facts.** Commission, OTA-to-direct shift, ADR growth, demand growth, and non-refundable recovery are arithmetic sensitivities with stated assumptions. They are not forecasts or observed savings.
7. **Publish runnable SQL cleanly.** The files in [`sql/`](sql/) are clean reconstructions from the original `SQL.pdf` with the author's BigQuery project path replaced by a placeholder; the logic is unchanged. The original PDFs are preserved unmodified in [`reports/`](reports/).

---

## 7. Dashboard preview

The Power BI report is the **v8** deliverable: **8 pages**, built from the seven aggregated SQL exports. All eight screenshots below are genuine v8 captures from that report, cropped to the report canvas (1328×754), not mockups. Older v5/v4-era previews were excluded so every image matches the published PBIX.

![Cover and executive overview page from the v8 Power BI report](dashboard/previews/01-cover-executive-overview.png)

| Revenue vs Demand Analysis | Pricing vs Demand Analysis |
|---|---|
| ![Revenue vs demand page from the v8 Power BI report](dashboard/previews/02-revenue-vs-demand.png) | ![Pricing vs demand page from the v8 Power BI report](dashboard/previews/03-pricing-vs-demand.png) |

| Distribution Mix vs Revenue Efficiency | Customer Segments: Demand & Channel Efficiency |
|---|---|
| ![Distribution mix vs revenue efficiency page from the v8 Power BI report](dashboard/previews/04-distribution-mix-efficiency.png) | ![Customer segments page from the v8 Power BI report](dashboard/previews/05-customer-segments.png) |

| Cancellation Risk & Revenue Impact | Seasonality & Demand Trends |
|---|---|
| ![Cancellation risk page from the v8 Power BI report](dashboard/previews/06-cancellation-risk.png) | ![Seasonality and demand trends page from the v8 Power BI report](dashboard/previews/07-seasonality-demand-trends.png) |

![Value vs volume optimization page from the v8 Power BI report](dashboard/previews/08-value-vs-volume.png)

**Reading the screenshots honestly.** The captures are the report *as built*, including defects that the README and audit correct:

- **Cover and Pricing pages:** the cover revenue card (€21.12M), bookings card (62K), revenue-per-booking card (€378.51), and ADR card (€105.38) come from the Q1 top-10 and Q2 top-15 extracts. €378.51 and €105.38 are also unweighted means of country-level rates; weighted equivalents are €343.05 (top 10) and €101.93 (full realized dataset).
- **Distribution Mix page:** the 54.04% OTA-dependency and 13.7% direct-share cards are unweighted means of the 20 row-level percentages. Pooled Q3 shares are 45.21% Online TA and 14.57% Direct.
- **Customer Segments page:** a draft narrative box says Contract guests book mostly direct or corporate and cancel least. The data contradicts this (Contract is 0.34% Direct by `market_segment` and clears 30.96% cancellation); treat the page as showing the segment charts, not that text.
- **Cancellation Risk page:** the KPI cards show €24.08M generated, €15.44M gross value of canceled bookings, and a 27.25% "Avg Cancellation Rate" (unweighted mean of 20 country rates; pooled rate 37.55%). The subtitle still says "€8.2m revenue lost", conflicting with the card. A few KPI sub-labels are clipped at the 83% capture zoom.
- **Seasonality page:** the Q6 CSV export behind this page has **month labels misaligned with the values** (for example, the row labelled "2016 January" is true April 2016). Rebuild the table from the SQL before using this page; the verified monthly figures are in section 8 (Q6).
- **Value vs Volume page:** the claim that direct bookings sit 20–25 ADR points above OTA "across every combination" is not universal; comparable pairs range from −€0.16 to +€28.14.

**Power BI files**

- [`powerbi/Hotel_Booking_Enterprise_v8.pbix`](powerbi/Hotel_Booking_Enterprise_v8.pbix) — main report (174,515 bytes; no raw records, credentials, or local paths embedded)
- [`powerbi/Hotel_Booking_Enterprise_v8.pbit`](powerbi/Hotel_Booking_Enterprise_v8.pbit) — companion template

> **Refresh note:** the report was built from seven aggregated SQL-exported CSV files stored locally on the author's machine. Opening the PBIX shows the existing visuals with embedded aggregated data; refreshing requires re-running the SQL, exporting the seven result sets, and updating the Power Query source paths. No credentials or raw booking records are included.

---

## 8. Business questions and verified answers

| # | Business question | Query | Verified answer (full dataset unless stated) |
|---|---|---|---|
| Q1 | Are high-booking markets also high-revenue markets? | [01_market_revenue_vs_volume.sql](sql/01_market_revenue_vs_volume.sql) | Top 10 completed-stay markets: 61,551 bookings / €21,115,242.48 (81.89% / 81.22%). PRT leads revenue (€5.54M) but earns least per booking (€263.07) |
| Q2 | Which markets are underpricing relative to demand? | [02_pricing_vs_demand.sql](sql/02_pricing_vs_demand.sql) | Top 15 by completed bookings: 67,396 / €23,174,914.17 (89.66% / 89.15%). Simple ADR mean €105.38; full weighted ADR €101.93 |
| Q3 | How dependent are City vs Resort hotels on third-party channels? | [03_ota_dependency_by_hotel_type.sql](sql/03_ota_dependency_by_hotel_type.sql) | Q3 extract: 61,643 bookings / €21,041,878.46. Online TA 45.21% and Direct 14.57% pooled; City OTA 50.01% vs Resort 38.17% |
| Q4 | Which segments drive demand across channels? | [04_customer_segments_vs_channels.sql](sql/04_customer_segments_vs_channels.sql) | Transient = 74.37% of realized revenue; Contract is TA/TO-heavy (0.34% Direct), cancels 30.96%; Group has lowest cancellation rate (10.23%) |
| Q5 | Which markets carry the highest cancellation risk? | [05_cancellation_risk_by_market.sql](sql/05_cancellation_risk_by_market.sql) | All data: 44,224 / 119,390 canceled (37.04%); €16,727,237.12 gross canceled value. PRT: 56.64% cancel rate, €8,586,002.05 gross value |
| Q6 | Which months drive peak revenue and demand? | [06_seasonality_monthly_revenue.sql](sql/06_seasonality_monthly_revenue.sql) | Aug 2016 €1,809,324.75 (ADR €144.16) vs Jan 2016 €264,521.38 (ADR €61.75) = 6.84×. 90+ day lead-time cancellations = 50.65% |
| Q7 | Which booking profiles generate the highest value? | [07_value_vs_volume_profiles.sql](sql/07_value_vs_volume_profiles.sql) | Top profile: Resort/Transient/Direct/No Deposit/Long, 1,052 bookings, ADR €147.86, €1,169.41/booking. Top 20 profiles = 50.13% of bookings / 63.55% of revenue |

### Q1 — High-volume markets are not always high-value markets

Top 10 countries by realized room revenue (completed stays):

| Country | Completed bookings | Realized room revenue | Simple avg ADR | Weighted ADR | Revenue per booking |
|---|---:|---:|---:|---:|---:|
| PRT | 21,071 | €5,543,136.74 | €90.34 | €104.87 | €263.07 |
| GBR | 9,676 | €4,112,295.34 | €90.47 | €85.35 | €425.00 |
| FRA | 8,481 | €3,098,696.28 | €105.75 | €105.70 | €365.37 |
| ESP | 6,391 | €2,247,108.09 | €110.30 | €118.12 | €351.61 |
| DEU | 6,069 | €2,068,219.65 | €101.26 | €97.77 | €340.78 |
| IRL | 2,543 | €1,240,002.35 | €94.69 | €92.57 | €487.61 |
| ITA | 2,433 | €866,439.42 | €110.76 | €111.99 | €356.12 |
| BEL | 1,868 | €759,145.06 | €111.48 | €110.79 | €406.39 |
| NLD | 1,717 | €631,663.15 | €105.01 | €99.99 | €367.89 |
| CHE | 1,302 | €548,536.40 | €117.02 | €119.48 | €421.30 |
| **Top 10 total** | **61,551** | **€21,115,242.48** | — | — | **€343.05 weighted** |

- PRT accounts for **21.32%** of realized room revenue and **28.03%** of completed bookings, but only **€263.07** revenue per completed booking — the lowest of the top 10. GBR earns €425.00 (+61.6%), FRA €365.37 (+38.9%), ESP €351.61 (+33.7%), IRL €487.61.
- **The "same ADR" trap:** PRT's simple ADR (€90.34) is almost identical to GBR's (€90.47), but that is partly a zero-rate mix artifact. PRT has **1,363** completed bookings with `adr = 0` (6.47% of its completed stays) versus 71 in GBR (0.73%). On a room-night-weighted basis PRT earns **€104.87** per night vs GBR **€85.35**. GBR's higher revenue per booking is driven by longer stays (4.98 vs 2.51 nights) as much as by rate. Pricing conclusions for PRT are therefore a hypothesis to test, not a proven "underpricing" finding.
- **Concentration risk is real:** PRT is **40.70%** of all bookings, **62.23%** of all cancellations, and **€8,586,002.05** of canceled gross value (51.33% of the full canceled gross value). Any PRT demand or cancellation shock hits the portfolio directly.
- **Scenario corrections:** the original report's "FRA and ESP outperform PRT by 22%" is actually **+38.9%** and **+33.7%** on revenue per booking. "GBR and FRA demand +15% adds €1.2M" is **€1,081,648.74**; "PRT +€9 ADR adds €540K" is **€475,713** (52,857 realized PRT room nights × €9, before any demand response).

### Q2 — Pricing strength should be read with weighted ADR and revenue per booking

- Scope: top 15 countries by **completed bookings** → **67,396** bookings, **€23,174,914.17** realized room revenue (89.66% of completed bookings; 89.15% of realized revenue).
- **Three different ADR numbers appear in this project:**
  - **€105.38** — the dashboard card: unweighted mean of the 15 country-level simple `AVG(adr)` values.
  - **€99.22** — those same country simple ADRs weighted by completed bookings.
  - **€101.93** — full-dataset revenue-weighted realized ADR (`SUM(adr × nights) ÷ SUM(nights)` over 255,040 room nights).
  Use the weighted figure when comparing price levels; state which definition is in use.
- Examples across the top 15: CHE simple ADR €117.02 and €421.30 per booking; USA €118.98 and €307.38; BEL €111.48 and €406.39; ESP €110.30 and €351.61; FRA €105.75 and €365.37; GBR €90.47 and €425.00. High ADR does not automatically mean high revenue per booking — stay length matters.
- **What the data can and cannot say:** the dataset has no occupancy, capacity, competitor rates, or price-elasticity data. It shows where ADR and revenue per booking differ; it cannot prove that a market is "underpriced" or that a price increase will hold demand.

### Q3 — OTA dependency is real in the mix, but the dashboard overstates its level

Q3 scope: 10 countries with the most bookings in the full table × hotel type, completed stays, 20 rows → **61,643** bookings, **€21,041,878.46** realized revenue.

| Measure | Pooled Q3 (weighted) | Dashboard card (unweighted mean of 20 rows) | Full realized dataset |
|---|---:|---:|---:|
| Online TA share of bookings | **45.21%** (27,870 ÷ 61,643) | 54.04% | 47.55% (35,738 ÷ 75,166) |
| Direct share of bookings | **14.57%** (8,980 ÷ 61,643) | 13.7% | 14.20% (10,672 ÷ 75,166) |
| Offline TA/TO share of bookings | 22.61% (13,938 ÷ 61,643) | — | 21.16% |
| Revenue per booking | €341.35 (€21,041,878.46 ÷ 61,643) | €341.35 | €345.85 |

| Hotel type (Q3 scope) | Completed bookings | Online TA share | Direct share | Offline TA/TO share |
|---|---:|---:|---:|---:|
| City Hotel | 36,676 | **50.01%** | 10.94% | 22.71% |
| Resort Hotel | 24,967 | **38.17%** | 19.90% | 22.47% |

- City Hotel's Online TA share is higher than Resort's in **6 of 10** markets (GBR, FRA, DEU, IRL, BEL, NLD); Resort is higher in PRT, ESP, ITA, and BRA. City Hotel has both the higher OTA share and the lower direct share overall — a sensible priority for direct-booking tests.
- Market examples: in **PRT**, Resort Online TA 33.00% and Direct 30.68% (10,192 bookings, €3,315,151.04), City Online TA 29.34% and Direct 13.94% (10,879 bookings, €2,227,985.70). In **GBR**, City Online TA 68.72% vs Resort 29.29%.
- **Commission is not in the data.** Online TA realized room revenue is **€13,714,401.42** (52.76% of realized room revenue). At an assumed **15% commission**, that is **€2,057,160.21** — a sizing assumption, not an observed cost and not proven "avoidable".

### Q4 — Transient dominates revenue; the "Contract books direct" story is wrong

**Realized stays by customer type (full dataset, `is_canceled = 0`):**

| Customer type | Completed bookings | Realized room revenue | Share of realized revenue | Simple avg ADR | Revenue per booking |
|---|---:|---:|---:|---:|---:|
| Transient | 53,099 | €19,332,636.95 | **74.37%** | €104.78 | €364.09 |
| Transient-Party | 18,735 | €5,055,351.23 | 19.45% | €88.18 | €269.83 |
| Contract | 2,814 | €1,484,917.13 | 5.71% | €91.47 | **€527.69** |
| Group | 518 | €123,355.10 | 0.47% | €82.45 | €238.14 |
| **Total** | **75,166** | **€25,996,260.41** | **100%** | — | **€345.85** |

**Channel and cancellation behaviour by customer type (all bookings, including canceled):**

| Customer type | Rows | `market_segment = Direct` share | Cancellation rate |
|---|---:|---:|---:|
| Transient | 89,613 | 12.65% | 40.75% |
| Transient-Party | 25,124 | 4.47% | 25.43% |
| Contract | 4,076 | **0.34%** (14 rows) | **30.96%** |
| Group | 577 | 23.22% | **10.23%** |

- **Correction — Contract:** Contract is not a direct/corporate segment that "cancels rarely". By `distribution_channel`, contract rows are **98.87% TA/TO** (4,030 of 4,076), 0.66% Corporate, 0.47% Direct; by `market_segment`, 1,817 Offline TA/TO, 1,486 Online TA, 735 Groups, 22 Corporate, 14 Direct, 2 Complementary. Its 30.96% cancellation rate is second-highest after Transient, not low. In the Q4 top-15 completed-stay extract, Contract columns total just 12 Direct vs 933 Online TA and 19 Corporate. The only supported positive is high revenue per realized booking (€527.69), on just 5.71% of realized revenue.
- **Correction — Group:** Group has the **lowest** cancellation rate (10.23%) and the highest Direct share (23.22%), not "medium risk".
- **Corporate growth arithmetic:** 20% × Corporate market-segment realized revenue (€577,912.19) = **€115,582.44** — this matches the report's "€115K", but it applies to the Corporate channel, not Contract. "Commission-free" is unverified because no commission field exists.

### Q5 — Cancellation risk is concentrated in PRT and long lead times

**Full dataset:** 44,224 of 119,390 bookings canceled (**37.04%**). Realized room revenue €25,996,260.41; canceled gross room value **€16,727,237.12**. By arrival year, canceled gross value: 2015 €2,306,557.45; 2016 €7,197,099.77; 2017 Jan–Aug €7,223,579.90.

**Q5 top-20-country extract:** 112,015 rows (93.82% of all rows); 42,059 canceled; pooled cancellation rate **37.55%**; revenue generated €24,078,944.48; canceled gross value **€15,444,613.94** (92.33% of full). The dashboard's 27.25% "Avg Cancellation Rate" is the unweighted mean of the 20 country rates, not the pooled rate.

| Country | All bookings | Canceled | Cancellation rate | Realized room revenue | Canceled gross value |
|---|---:|---:|---:|---:|---:|
| PRT | 48,590 | 27,519 | **56.64%** | €5,543,136.74 | **€8,586,002.05** |
| GBR | 12,129 | 2,453 | 20.22% | €4,112,295.34 | €1,172,172.19 |
| FRA | 10,415 | 1,934 | 18.57% | €3,098,696.28 | €927,816.76 |
| ESP | 8,568 | 2,177 | 25.41% | €2,247,108.09 | €1,057,328.77 |
| DEU | 7,287 | 1,218 | 16.71% | €2,068,219.65 | €556,243.10 |
| ITA | 3,766 | 1,333 | 35.40% | €866,439.42 | €550,431.90 |
| IRL | 3,375 | 832 | 24.65% | €1,240,002.35 | €412,097.62 |

**Cancellation rate by lead time (all countries, all bookings):**

| Lead time | Bookings | Cancellation rate |
|---|---:|---:|
| 0–7 days | 19,746 | 9.63% |
| 8–30 days | 18,960 | 27.86% |
| 31–90 days | 29,553 | 37.70% |
| 90+ days | 51,131 | **50.65%** |

- PRT's average lead time is 115.6 days; GBR's is slightly longer (127.4) and FRA's shorter (82.3). Long lead time is associated with cancellation, but it does not by itself explain PRT's much higher rate — market mix and channel/policy differences are likely contributors that this dataset cannot separate.
- **Corrections:** "€8.2M+ revenue at risk" is not reproducible; the gross value of all canceled bookings is **€16.73M** (€15.44M in the top-20 extract). PRT's "Est. €4.2M+" lost revenue is **€8,586,002.05**. Both are gross room value, not lost profit.
- **Non-refundable tier scenario (modelled):** if PRT's cancellation rate fell from 56.64% to 45.00% (11.64 points), 48,590 × 11.64% ≈ **5,656 bookings** converting at the current average canceled-booking value of €312.00 gives **≈ €1,764,649 gross** — before the 5–8% rate discount and any demand response (~€1.68M net of a 5% discount, ~€1.62M at 8%). The report's "€800K+/yr" is not reproducible from these inputs, and this scenario is a sizing exercise, not a forecast.

### Q6 — Seasonality is steep; the dashboard's monthly labels are not trustworthy

**Verified monthly realized revenue, 2016 completed stays (recomputed from raw data):**

| Month (2016) | Completed bookings | Realized room revenue | Simple avg ADR | Lead time >90 days |
|---|---:|---:|---:|---:|
| January | 1,691 | €264,521.38 | €61.75 | 89 |
| February | 2,554 | €484,170.72 | €68.79 | 252 |
| March | 3,347 | €767,337.42 | €74.34 | 468 |
| April | 3,367 | €896,591.38 | €86.48 | 964 |
| May | 3,563 | €1,073,277.63 | €94.88 | 1,555 |
| June | 3,196 | €1,144,800.38 | €104.25 | 1,618 |
| July | 3,073 | €1,525,019.05 | €126.81 | 1,719 |
| August | 3,238 | **€1,809,324.75** | **€144.16** | 1,654 |
| September | 3,372 | €1,289,642.69 | €115.29 | 1,578 |
| October | 3,689 | €1,072,101.84 | €93.25 | 1,513 |
| November | 2,818 | €688,843.47 | €78.24 | 403 |
| December | 2,462 | €657,870.72 | €84.98 | 492 |
| **2016 total** | **36,370** | **€11,673,501.43** | — | **12,305 (33.83%)** |

- August 2016 realized room revenue is **6.84×** January 2016 (€1,809,324.75 vs €264,521.38). August also has the highest simple ADR (€144.16) while bookings peak in October (3,689) — revenue and volume do not peak in the same month.
- **Year totals (completed stays, Check-Out):** 2015: 13,854 bookings / €4,511,559.11 / weighted ADR €93.40; 2016: 36,370 / €11,673,501.43 / €97.44; 2017 Jan–Aug: 24,942 / €9,811,199.87 / €112.85. In 2017, August revenue is €1,970,181.60 (ADR €160.41) and July €1,817,038.23 (ADR €140.46).
- **Important defect:** the Q6 CSV export that feeds the Power BI seasonality table has **month labels misaligned with the values**. Matching rows by year, bookings, and revenue shows, for example, that the row labelled "2016 January" is true April 2016 (3,367 / €896,591.38) and "2016 February" is true August 2016 (3,238 / €1,809,324.75). The SQL in [`sql/06_seasonality_monthly_revenue.sql`](sql/06_seasonality_monthly_revenue.sql) is correct; the export/PBIX page 7 must be rebuilt before it is used for decisions. The table above is the verified replacement.

### Q7 — A few high-ADR profiles carry a disproportionate share of revenue

Scope: completed Check-Out stays, `adr > 0`, nights > 0, profiles with >50 bookings; grain = hotel × customer type × market segment × deposit type × stay category; top 20 by average ADR. Top 20 total: **37,681 bookings (50.13% of completed stays)** and **€16,521,143.42 (63.55% of realized room revenue)**.

| Rank | Hotel | Customer type | Channel | Deposit | Stay | Bookings | Avg ADR | Avg nights | Revenue / booking | Total revenue |
|---:|---|---|---|---|---|---:|---:|---:|---:|---:|
| 1 | Resort | Transient | Direct | No Deposit | Long (6+) | **1,052** | **€147.86** | 8.11 | **€1,169.41** | €1,230,217.57 |
| 2 | Resort | Transient-Party | Direct | No Deposit | Long (6+) | 120 | €135.34 | 7.88 | €1,084.30 | €130,115.86 |
| 3 | Resort | Transient | Direct | No Deposit | Medium (3–5) | 1,273 | €129.85 | 3.85 | €509.90 | €649,108.46 |
| 4 | City | Transient | Direct | No Deposit | Long (6+) | 336 | €124.94 | 7.37 | €913.07 | €306,792.22 |
| 5 | City | Transient | Direct | No Deposit | Medium (3–5) | 1,739 | €124.28 | 3.69 | €455.85 | €792,730.75 |
| 6 | City | Transient | Online TA | No Deposit | Short (1–2) | 8,105 | €122.28 | 1.50 | €184.82 | €1,497,992.76 |
| 7 | City | Transient | Direct | No Deposit | Short (1–2) | 2,345 | €122.12 | 1.37 | €167.03 | €391,677.96 |
| 8 | Resort | Transient | Online TA | No Deposit | Long (6+) | 2,461 | €119.72 | 7.86 | €921.68 | €2,268,245.53 |
| 9 | City | Transient | Online TA | No Deposit | Medium (3–5) | **11,435** | €117.79 | 3.70 | €432.83 | **€4,949,420.02** |

- **Correction — 1,052 vs 1,058:** rank 1 has **1,052** bookings under the published SQL filters (`adr > 0`, Check-Out, nights > 0). Without `adr > 0` it becomes 1,058 because six zero-ADR long-stay bookings fall into the same profile. The report's 1,058 is a filter difference.
- Rank 1 generates **4.73%** of realized room revenue (€1,230,217.57) from 1.40% of completed bookings; rank 9 is the volume leader with **11,435** bookings (10.87× rank 1) and **19.04%** of realized room revenue — but earns €432.83 per booking, 2.7× less than rank 1.
- **Direct premium is not universal:** comparable Transient / No Deposit pairs show Direct minus Online TA ADR of +€28.14 at Resort Long (€147.86 vs €119.72), +€15.78 at Resort Medium (€129.85 vs €114.07), +€9.84 at City Long (€124.94 vs €115.10), +€6.49 at City Medium (€124.28 vs €117.79), but **−€0.16** at City Short (€122.12 vs €122.28). The original report's "20–25 ADR points across every combination" claim is not supported.
- All 20 top profiles are **No Deposit**; a non-refundable/deposit tier would target rank 1's profile, not the profiles actually in the top 20. The dataset has no occupancy or capacity data, so "grow rank 9 volume" vs "grow rank 1 value" remains a commercial trade-off, not a data answer.

---

## 9. Recommendations

| Priority | Recommendation | Evidence from analysis | Next step / guardrail |
|---|---|---|---|
| 1 | **Pilot a non-refundable or partial-deposit tier in PRT, segmented by lead time** | PRT: 56.64% cancellation, €8.59M gross canceled value; 90+ day lead-time bookings cancel at 50.65% overall vs 9.63% at 0–7 days | Run a controlled pilot (withhold/offer design, measure net revenue after the 5–8% discount and any demand drop); the €1.76M gross scenario is illustrative, not a target |
| 2 | **Test direct-booking conversion where OTA dependency is highest** | Online TA = 47.55% of completed bookings / 52.76% of realized room revenue; City Hotel Online TA 50.01% and Direct 10.94% vs Resort 38.17% / 19.90%; 15% commission assumption = €2.06M | Target City Hotel and high-OTA markets first; measure incremental direct bookings net of incentives; obtain actual commission rates before quoting savings |
| 3 | **Grow value in GBR, FRA, and ESP while protecting PRT volume** | Revenue per booking: GBR €425.00, FRA €365.37, ESP €351.61 vs PRT €263.07; GBR longer stays (4.98 nights); +15% GBR+FRA demand = €1.08M arithmetic | Validate price elasticity and capacity first; pilot rate and length-of-stay offers by market; do not assume demand growth without a control |
| 4 | **Build a value-profile playbook around direct long-stay transient guests** | Rank 1 profile: 1,052 bookings, ADR €147.86, €1,169.41/booking; top 20 profiles = 63.55% of realized revenue; direct premium is positive for Long/Medium stays, not Short | Test direct-booking benefits (flexible checkout, upgrades, loyalty) for Resort/City long-stay segments; track ADR, length of stay, and net revenue, not just bookings |
| 5 | **Plan capacity and rate fences around the summer peak and long-lead bookings** | Aug 2016 revenue 6.84× Jan 2016; 90+ day lead time carries 42.83% of bookings and a 50.65% cancellation rate; 2017 is partial (Jan–Aug) | Use the verified monthly table; rebuild the Q6 Power BI export before using page 7; test stricter terms for 90+ day bookings in peak months |
| 6 | **Fix the reporting layer before scaling any decision** | Unweighted row-mean cards (378.51, 105.38, 54.04%, 13.7%, 27.25%) and draft narrative boxes on pages 3, 5, 6, 8; misaligned Q6 months; no commission/cost fields | Replace row means with ratio-of-sums measures or rename them; remove/update draft narrative; add commission, cost, occupancy, and capacity fields to the data pipeline |

---

## 10. What was corrected from the original report and dashboard

The original submission is preserved unmodified in [`reports/`](reports/), and the full 23-item audit is in [docs/metric_audit.md](docs/metric_audit.md). The main corrections:

| Original claim | Verified result | Status |
|---|---|---|
| "€8.2M+ revenue at risk from cancellations" | Gross value of all 44,224 canceled bookings = **€16,727,237.12**; top-20 extract €15,444,613.94 | Not reproducible; understated and mislabelled as "at risk" |
| "€2.1M OTA commission drain — avoidable annually" | 15% × €13,714,401.42 Online TA revenue = €2,057,160.21; no commission field exists | Reclassified as an illustrative assumption |
| PRT "Est. €4.2M+" lost revenue (also GBR/ FRA/ESP/DEU "Est." values) | PRT **€8,586,002.05**; GBR €1,172,172.19; FRA €927,816.76; ESP €1,057,328.77; DEU €556,243.10 | Not reproducible; replaced with SQL-verified gross values |
| "178 countries" | **177** distinct non-null codes + 488 missing | Corrected |
| "PRT and GBR charge almost the same ADR" | Simple ADRs €90.34 vs €90.47 include zero-ADR mix; weighted ADR PRT €104.87 vs GBR €85.35; GBR stays longer (4.98 vs 2.51 nights) | Qualified |
| "FRA and ESP outperform PRT by 22%" | Revenue per booking +38.9% and +33.7% | Corrected |
| "Contract books mostly direct, cancels rarely, low risk" | Contract: 0.34% Direct by `market_segment`, 98.87% TA/TO by `distribution_channel`, 30.96% cancellation rate; Group lowest at 10.23% | Rejected |
| "Top profile has 1,058 bookings" | **1,052** with `adr > 0`; 1,058 includes 6 zero-ADR long stays | Corrected |
| "10% OTA-to-direct shift saves €307K; 20% saves €615K" | At 15% commission: 10% = **€205,716.02**; 20% = **€411,432.04**; €308,574.03 is the 15% shift | Corrected; labelled as assumption |
| "PRT non-refundable tier recovers €800K+/yr" | Modelled: 56.64% → 45.00% cancellations gives ≈ **€1.76M gross** before 5–8% discount and demand response | Not reproducible; replaced with transparent scenario |
| "GBR + FRA demand +15% adds €1.2M"; "PRT +€9 ADR adds €540K" | €1,081,648.74; €475,713 | Arithmetic corrected |
| "Every number is a direct SQL output / no assumptions"; "actual revenue may be 15–30% higher" | Report mixes facts, top-N extracts, unweighted row means, and assumptions; no ancillary-spend field exists | Separated and labelled; estimate not repeated |
| Dashboard: Q6 seasonality month labels | Q6 CSV export rows labelled with wrong months (e.g., "2016 January" = true April 2016) | PBIX page defect; verified monthly table in README |
| Dashboard: unweighted KPI cards (378.51, 105.38, 54.04%, 13.7%, 27.25%) and the page 6 "€8.2m" subtitle vs €15.44M card | Weighted/pooled values: €343.05, €101.93, 45.21%, 14.57%, 37.55% | Documented in the audit; report rebuild recommended |

---

## 11. Limitations and responsible use

- **Observational historical sample, not a live business.** Two hotels in Portugal, arrivals July 2015 – August 2017; **2017 ends in August**, so year comparisons are directional and 2017 full-year figures cannot be inferred.
- **Room revenue only.** No food and beverage, spa, parking, taxes, fees, or ancillary spend. The report's "actual revenue may be 15–30% higher" is an unverified estimate and is not repeated.
- **No cost, margin, commission, occupancy, capacity, or price-elasticity data.** "Revenue at risk" is gross canceled booking value, not lost profit; commission and recovery scenarios are assumption-based sizing, not realised savings.
- **No customer identifier.** Repeat-guest analysis is limited to the `is_repeated_guest` flag (3.19% of all rows; 4.33% of completed stays); no cohort lifetime-value analysis is possible.
- **Duplicates and zero-rate rows are retained.** 31,994 exact duplicate rows and 1,959 ADR = 0 rows remain in all calculations (only Q7 filters `adr > 0`); deduplicating would change totals and cannot be justified from the available fields.
- **Country codes are as recorded.** 488 rows lack a country and both `CN` and `CHN` appear; country-level comparisons use the recorded values.
- **Dashboard vs full data.** The PBIX uses top-N extracts and unweighted row means for several cards. Check the [scope map](docs/metric_audit.md#2-scope-map-dashboard-extracts-vs-full-dataset) before quoting a dashboard number as a portfolio total.
- **Original PDFs are unmodified.** `reports/SQL.pdf` exposes the original cloud project path (not a credential; placeholders used in runnable SQL) and `reports/Business Report.pdf` contains the author's contact details. Their narrative is not the authoritative source.

More detail: [docs/methodology_and_caveats.md](docs/methodology_and_caveats.md) · [docs/metric_audit.md](docs/metric_audit.md) · [reports/README.md](reports/README.md)

---

## 12. Repository guide

```text
hotel-booking-revenue-analysis/
├── README.md
├── .gitignore
├── .gitattributes                         # Keeps PDF, PBIX, PBIT, PNG files byte-for-byte
├── kpi/
│   ├── README.md                          # KPI catalogue: definitions, scope, owners, sources
│   └── kpi_summary.csv                    # Machine-readable KPI register
├── stakeholders/
│   └── README.md                          # Accountability map, decision rights, stakeholder briefs
├── product-analysis/
│   └── README.md                          # Product hypotheses, instrumentation, experiment backlog
├── dashboard/
│   └── previews/                          # 8 genuine screenshots from the v8 PBIX
│       ├── 01-cover-executive-overview.png
│       ├── 02-revenue-vs-demand.png
│       ├── 03-pricing-vs-demand.png
│       ├── 04-distribution-mix-efficiency.png
│       ├── 05-customer-segments.png
│       ├── 06-cancellation-risk.png
│       ├── 07-seasonality-demand-trends.png
│       └── 08-value-vs-volume.png
├── powerbi/
│   ├── Hotel_Booking_Enterprise_v8.pbix
│   └── Hotel_Booking_Enterprise_v8.pbit
├── reports/
│   ├── README.md                          # Provenance and QA notice for the PDFs
│   ├── Business Report.pdf                # Original submission, unmodified (has known errors)
│   └── SQL.pdf                            # Original query document, unmodified (contains project path)
├── sql/
│   ├── README.md
│   ├── 01_market_revenue_vs_volume.sql
│   ├── 02_pricing_vs_demand.sql
│   ├── 03_ota_dependency_by_hotel_type.sql
│   ├── 04_customer_segments_vs_channels.sql
│   ├── 05_cancellation_risk_by_market.sql
│   ├── 06_seasonality_monthly_revenue.sql
│   └── 07_value_vs_volume_profiles.sql
├── docs/
│   ├── data_dictionary.md
│   ├── methodology_and_caveats.md
│   └── metric_audit.md
└── data/
    └── README.md                          # Dataset provenance and fields; raw data excluded
```

- New to the project? Read the [methodology and caveats](docs/methodology_and_caveats.md), then open the [PBIX](powerbi/Hotel_Booking_Enterprise_v8.pbix).
- Reviewing the analysis? Start with the [SQL guide](sql/README.md).
- Checking a number? See the [metric audit](docs/metric_audit.md), [data dictionary](docs/data_dictionary.md), and [KPI reference](kpi/README.md).
- Mapping the decision? See the [stakeholder map](stakeholders/README.md).
- Looking for product opportunities? See the [product analysis lens](product-analysis/README.md).
- Reviewing the original submission? Read [reports/README.md](reports/README.md) first.

---

## 13. Reproducibility

1. Obtain the Hotel Booking Demand dataset from its public distribution and confirm the current licence and terms before use. Raw records are not included in this repository.
2. Load the data into a BigQuery table named `hotel_bookings` with the 32 original column names (lowercase with underscores as used in the SQL).
3. Replace `` `your_project.your_dataset.hotel_bookings` `` in each SQL file with your fully qualified table path. The published files use a placeholder and do not contain the author's original project ID.
4. Run [`sql/01_market_revenue_vs_volume.sql`](sql/01_market_revenue_vs_volume.sql) through [`07_value_vs_volume_profiles.sql`](sql/07_value_vs_volume_profiles.sql) in numeric order. Export each result set.
5. Open [`powerbi/Hotel_Booking_Enterprise_v8.pbix`](powerbi/Hotel_Booking_Enterprise_v8.pbix). The report references local CSV exports in Power Query (six of the seven query tables by their `bquxjob_*` job IDs and the seasonality table as `123`); update those paths to your exports and refresh. **Re-run Q6 and rebuild the seasonality table** — the original Q6 export has misaligned month labels. No credentials are embedded.
6. Reconcile your outputs with the verified figures in the [metric audit](docs/metric_audit.md) before drawing conclusions.
7. If you change assumptions (commission rate, discount, demand response, filters), label the outputs as a new scenario rather than mixing them with the figures above.

---

## Author

**Abhishek Kumar** — Business Analyst portfolio project

I am targeting Business Analyst roles with adjacent interests in Data, BI, Product, Business Operations, Customer Insights, and Analytics. This project demonstrates SQL analysis, commercial framing, dashboard storytelling, metric QA, and honest communication of data limits.

- GitHub: [@Abhish592](https://github.com/Abhish592)
- Project repository: [hotel-booking-revenue-analysis](https://github.com/Abhish592/hotel-booking-revenue-analysis)
