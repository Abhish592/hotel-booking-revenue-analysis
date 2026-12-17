# KPI reference — verified metrics, definitions and ownership

This folder is the single catalogue of the verified KPIs used in the hotel case study. It connects each metric to its **definition**, **scope**, **evidence type**, **primary stakeholder**, and **source query**. It is a companion to the [metric audit](../docs/metric_audit.md), not a replacement for it.

> **Read this first**
> - Values are **full-dataset** figures unless the scope column says otherwise.
> - **Realized** means `is_canceled = 0` (all 75,166 such rows are `Check-Out`). **Canceled** means `is_canceled = 1` and includes 1,207 `No-Show` rows.
> - **Realized room revenue** = `adr × nights` for completed stays. **Gross canceled booking value** = `adr × nights` for canceled bookings; it is not confirmed lost profit.
> - Amounts are in euros (€), matching the source `adr` field. Revenue is **room revenue only**; no food and beverage, spa, parking, taxes, or ancillary spend.
> - **Stakeholders are target roles** in a two-property hotel business, not named people or an actual client organisation.
> - **Scenarios** are assumption-driven sizing, not forecasts or observed savings. The dataset has no commission, cost, occupancy, capacity, or price-elasticity fields.
> - **Product hypotheses** are kept in the separate [product analysis lens](../product-analysis/README.md) and are labelled as hypotheses, not findings.

## Evidence types used below

| Label | Meaning | Examples |
|---|---|---|
| **Observed / derived** | Direct count, sum, ratio, or group-by from the booking-level data | Realized room revenue, cancellation rate, ADR, lead-time cancellation |
| **Dashboard extract** | Value from one of the seven top-N or grouped SQL exports behind the PBIX; not a portfolio total | Cover revenue card, OTA dependency card, Q5 top-20 cancellation cards |
| **Modelled scenario** | Assumption-driven arithmetic; not an observed outcome or forecast | 15% commission sensitivity, OTA-to-direct shift, PRT non-refundable scenario |

## A. Revenue and volume KPIs

| ID | KPI | Definition & scope | Verified value | Evidence | Primary stakeholder | Source |
|---|---|---|---|---|---|---|
| H01 | Booking records | `COUNT(*)`; all statuses, one row per booking record | **119,390** | Observed / derived | Data / BI & Analytics | [metric audit](../docs/metric_audit.md), [data notes](../data/README.md) |
| H02 | Completed stays | `is_canceled = 0`; all rows are `Check-Out` | **75,166** | Observed / derived | GM / Commercial Director | [metric audit](../docs/metric_audit.md) |
| H03 | Canceled bookings | `is_canceled = 1`; includes 1,207 `No-Show` rows | **44,224** (**37.04%** of all bookings) | Observed / derived | Reservations / Front Office | [metric audit](../docs/metric_audit.md), [Q5 SQL](../sql/05_cancellation_risk_by_market.sql) |
| H04 | Realized room revenue | `SUM(adr × (stays_in_weekend_nights + stays_in_week_nights))` for completed stays | **€25,996,260.41** | Observed / derived | GM / Finance | [metric audit](../docs/metric_audit.md) |
| H05 | Gross canceled booking value | `SUM(adr × nights)` for canceled bookings; gross room value, not lost profit | **€16,727,237.12** | Observed / derived | Finance / FP&A | [metric audit](../docs/metric_audit.md), [Q5 SQL](../sql/05_cancellation_risk_by_market.sql) |
| H06 | Revenue per completed booking | H04 ÷ H02 | **€345.85** | Observed / derived | Revenue Manager | [metric audit](../docs/metric_audit.md) |
| H07 | Revenue-weighted realized ADR | H04 ÷ 255,040 realized room nights | **€101.93** | Observed / derived | Revenue Manager | [metric audit](../docs/metric_audit.md) |

## B. Market, channel, seasonality and value KPIs

| ID | KPI | Definition & scope | Verified value | Evidence | Primary stakeholder | Source |
|---|---|---|---|---|---|---|
| H08 | PRT concentration | Portugal (PRT) share of all bookings, share of all cancellations, cancellation rate, gross canceled value, realized revenue, and revenue per completed booking | **40.70%** of bookings · **62.23%** of cancellations · **56.64%** cancellation rate · **€8,586,002.05** gross canceled value · **€5,543,136.74** realized revenue · **€263.07** per completed booking | Observed / derived | GM / Sales & Marketing | [Q1 SQL](../sql/01_market_revenue_vs_volume.sql), [Q5 SQL](../sql/05_cancellation_risk_by_market.sql), [metric audit](../docs/metric_audit.md) |
| H09 | Channel mix (completed stays) | Share of completed bookings and realized room revenue by `market_segment`: Online TA, Direct, Offline TA/TO | Online TA **47.55%** of bookings / **52.76%** of revenue · Direct **14.20%** / **15.77%** · Offline TA/TO **21.16%** of bookings | Observed / derived | Sales & Marketing | [Q3 SQL](../sql/03_ota_dependency_by_hotel_type.sql), [Q4 SQL](../sql/04_customer_segments_vs_channels.sql), [metric audit](../docs/metric_audit.md) |
| H10 | Seasonality (2016) | Monthly completed stays; August 2016 vs January 2016 revenue and simple ADR | August **€1,809,324.75** (ADR **€144.16**) vs January **€264,521.38** (ADR **€61.75**) = **6.84×** | Observed / derived | Revenue Manager | [Q6 SQL](../sql/06_seasonality_monthly_revenue.sql), [verified monthly table](../README.md#q6--seasonality-is-steep-the-dashboards-monthly-labels-are-not-trustworthy) |
| H11 | Top value profile | Completed Check-Out stays, `adr > 0`, nights > 0, >50 bookings; profile = Resort / Transient / Direct / No Deposit / Long (6+ nights) | **1,052** bookings · ADR **€147.86** · **€1,169.41** per booking · **€1,230,217.57** total · **4.73%** of realized revenue | Observed / derived | Sales & Marketing; Guest Experience | [Q7 SQL](../sql/07_value_vs_volume_profiles.sql), [metric audit](../docs/metric_audit.md) |
| H12 | Top 20 profiles | Top 20 profiles by ADR under the Q7 filters; share of completed bookings and realized room revenue | **37,681** bookings (**50.13%**) · **€16,521,143.42** (**63.55%** of realized revenue) | Observed / derived | Sales & Marketing | [Q7 SQL](../sql/07_value_vs_volume_profiles.sql), [metric audit](../docs/metric_audit.md) |
| H13 | Lead-time cancellation | Cancellation rate by `lead_time` bucket, all bookings, all countries | 0–7 days **9.63%** · 8–30 days **27.86%** · 31–90 days **37.70%** · 90+ days **50.65%** (51,131 bookings, **42.83%** of all bookings) | Observed / derived | Reservations / Front Office | [Q5 SQL](../sql/05_cancellation_risk_by_market.sql), [Q6 SQL](../sql/06_seasonality_monthly_revenue.sql), [metric audit](../docs/metric_audit.md) |
| H14 | Transient revenue concentration | Completed stays by `customer_type = Transient`: bookings, realized revenue, share of realized revenue, revenue per booking | **53,099** bookings · **€19,332,636.95** · **74.37%** of realized revenue · **€364.09** per booking | Observed / derived | GM / Sales & Marketing | [Q4 SQL](../sql/04_customer_segments_vs_channels.sql), [metric audit](../docs/metric_audit.md) |
| H15 | Contract segment | Completed stays for `customer_type = Contract`: bookings, revenue, share, revenue per booking; all-booking cancellation rate and distribution-channel mix | **2,814** completed stays · **€1,484,917.13** · **5.71%** of realized revenue · **€527.69** per booking · **30.96%** cancellation rate · **98.87%** TA/TO by `distribution_channel` (0.34% Direct by `market_segment`) | Observed / derived | Sales & Marketing | [Q4 SQL](../sql/04_customer_segments_vs_channels.sql), [metric audit](../docs/metric_audit.md) |

## C. Scenario and sensitivity KPIs

| ID | KPI | Definition & scope | Verified value | Evidence | Primary stakeholder | Source |
|---|---|---|---|---|---|---|
| H16 | OTA commission sensitivity | 15% assumed commission × realized Online TA room revenue (€13,714,401.42); no commission field exists | **€2,057,160.21** illustrative commission on realized Online TA revenue; not an observed cost and not proven avoidable | Modelled scenario | Finance / FP&A; Sales & Marketing | [Q3 SQL](../sql/03_ota_dependency_by_hotel_type.sql), [scenario math](../docs/metric_audit.md#6-scenario-math-checks) |
| H17 | OTA-to-direct 10% shift | 10% of realized Online TA revenue shifted to Direct × 15% assumed commission | **€205,716.02** illustrative saving on realized Online TA revenue before incentives and demand response | Modelled scenario | Sales & Marketing; Finance | [Q3 SQL](../sql/03_ota_dependency_by_hotel_type.sql), [scenario math](../docs/metric_audit.md#6-scenario-math-checks) |
| H18 | PRT non-refundable scenario | 48,590 PRT bookings × (56.64% − 45.00%) × €312.00 average canceled-booking value; before 5–8% discount and any demand response | **€1,764,648.53** gross; ~€1,676,416 at 5% discount; ~€1,623,477 at 8% discount | Modelled scenario | GM / Revenue Manager | [Q5 SQL](../sql/05_cancellation_risk_by_market.sql), [scenario math](../docs/metric_audit.md#6-scenario-math-checks) |

## Dashboard scope and QA

The Power BI report is the v8 deliverable, but it was built from seven aggregated SQL exports, mostly top-N extracts. The cards below are useful for reading the report; they are **not** full-dataset totals. The [metric audit](../docs/metric_audit.md#2-scope-map-dashboard-extracts-vs-full-dataset) maps every export to its page.

| Card (as displayed) | Displayed value | What it actually is | Full-dataset / weighted equivalent |
|---|---:|---|---|
| Cover: total revenue generated | €21.12M | Q1 top-10 extract = €21,115,242.48 | **€25,996,260.41** realized room revenue |
| Cover: total bookings | 62K | Q1 top-10 completed stays = 61,551 | **75,166** completed stays (119,390 all statuses) |
| Cover: revenue per booking | €378.51 | Unweighted mean of 10 country-level values | Top-10 weighted **€343.05**; full **€345.85** |
| Cover and Pricing: ADR | €105.38 | Unweighted mean of 15 country-level `AVG(adr)` values | Q2 booking-weighted **€99.22**; full revenue-weighted **€101.93** |
| Distribution Mix: OTA dependency | 54.04% | Unweighted mean of 20 row-level shares | Q3 pooled **45.21%**; full completed stays **47.55%** |
| Distribution Mix: Direct share | 13.7% | Unweighted mean of 20 row-level shares | Q3 pooled **14.57%**; full completed stays **14.20%** |
| Cancellation Risk: revenue generated | €24.08M | Q5 top-20 extract = €24,078,944.48 | **€25,996,260.41** |
| Cancellation Risk: revenue at risk | €15.44M | Q5 top-20 gross canceled value = €15,444,613.94 | **€16,727,237.12** all canceled bookings |
| Cancellation Risk: avg cancellation rate | 27.25% | Unweighted mean of 20 country rates | Q5 pooled **37.55%**; full **37.04%** |
| Cancellation Risk: subtitle | “€8.2m revenue lost” | Hard-coded draft text that contradicts the €15.44M card | **€16,727,237.12** gross canceled value |
| Seasonality: month labels | Misaligned | Q6 CSV rows are labelled with the wrong months (e.g. “2016 January” = true April 2016) | Use the [verified monthly table](../README.md#q6--seasonality-is-steep-the-dashboards-monthly-labels-are-not-trustworthy) |

**Rule for quoting a dashboard card:** name the page, the card, and its extract scope. If the card is an unweighted mean of row percentages or a top-N total, do not present it as a portfolio figure.

## Stakeholders at a glance

| Stakeholder | Decisions they own | KPIs to see first | Full brief |
|---|---|---|---|
| General Manager / Commercial Director | Portfolio revenue target, market and channel strategy, capex priorities | H01–H10, H12, H14, H15 | [Stakeholder map](../stakeholders/README.md#stakeholder-briefs) |
| Revenue Manager | Rate and inventory strategy, length-of-stay offers, booking-window fences | H04, H06, H07, H09, H10, H13, H18 | [Stakeholder map](../stakeholders/README.md#stakeholder-briefs) |
| Director of Sales & Marketing | Market and channel mix, OTA relationships, direct-booking plan | H08, H09, H11, H12, H14–H17 | [Stakeholder map](../stakeholders/README.md#stakeholder-briefs) |
| Reservations / Front Office Manager | Cancellation and no-show handling, deposit policy, overbooking | H03, H05, H13, H18 | [Stakeholder map](../stakeholders/README.md#stakeholder-briefs) |
| Finance / FP&A | Revenue recognition, gross vs net, commission assumptions, scenario sign-off | H04, H05, H12, H16–H18 | [Stakeholder map](../stakeholders/README.md#stakeholder-briefs) |
| Data / BI & Analytics | Metric definitions, QA, refresh, dashboard versioning | All H01–H18 | [Stakeholder map](../stakeholders/README.md#stakeholder-briefs) |
| Guest Experience / Operations | Stay-length and guest-type propositions, service design | H10, H11, H14 | [Stakeholder map](../stakeholders/README.md#stakeholder-briefs) |

## Product analysis lens

Product analysis is included only where the booking data can genuinely support it:

- **Long lead-time uncertainty (H13):** 90+ day bookings are 42.83% of all bookings and cancel at 50.65%, versus 9.63% for 0–7 days. A deposit or re-confirmation experiment is testable; the data cannot prove that uncertainty is the cause.
- **PRT cancellation (H08):** 56.64% cancellation and €8,586,002.05 gross canceled value make PRT the first market for a terms/policy pilot. Country is a market label, not a causal explanation.
- **Direct booking (H09, H11):** Online TA carries 52.76% of realized revenue; Resort long-stay direct guests earn ADR €147.86 vs €119.72 for the comparable Online TA profile (+€28.14), while City short-stay direct is −€0.16. The direct premium is profile-specific, not universal.
- **City Hotel direct funnel:** City Hotel Online TA share is 50.01% and Direct 10.94% (Q3 scope) vs Resort 38.17% / 19.90%. This supports a direct-funnel test, not a claim that OTA guests are lower value.
- **Contract segment (H15):** Contract earns €527.69 per completed booking but cancels at 30.96% and is 98.87% TA/TO by distribution channel. A real corporate/negotiated programme is a hypothesis; the segment is not “direct” or “commission-free”.
- **Peak season (H10):** August 2016 revenue is 6.84× January 2016. Rate fences and minimum-stay tests are plausible, but occupancy, capacity, and competitor rates are missing.
- **Value profiles (H11, H12):** The top 20 profiles carry 63.55% of realized revenue. Long-stay direct perks are a testable proposition; repeat-guest lifetime value is not measurable because there is no customer ID.
- **What is missing:** booking-funnel events, cancellation reasons, commission, cost per booking, occupancy, capacity, competitor rates, ancillary spend, and a repeat-guest identifier. The [product analysis lens](../product-analysis/README.md) lists the hypotheses, instrumentation, and experiments to run next.

## Files in this folder

- [`README.md`](README.md) — this KPI catalogue
- [`kpi_summary.csv`](kpi_summary.csv) — machine-readable version with stakeholder, decision, product lens, and source fields
- [`../stakeholders/README.md`](../stakeholders/README.md) — accountability map, stakeholder briefs, handoff rules
- [`../product-analysis/README.md`](../product-analysis/README.md) — product hypotheses, instrumentation, experiment backlog
- [`../docs/metric_audit.md`](../docs/metric_audit.md) — full verified figures, scope map, and reconciliation notes

## Maintenance rule

When a SQL file, metric definition, or model assumption changes, update the metric audit first, then this catalogue and `kpi_summary.csv`. Do not overwrite a scenario label with a fact; add a new scenario name instead.
