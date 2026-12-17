# Data — provenance and fields

## What is included

**No raw booking data is included in this repository.** The source file is booking-level accommodation data with country, agent, and company fields, so it is intentionally excluded. This folder documents the dataset and how it was used so the analysis can be understood and reproduced without redistributing the raw records.

## Source

- **Dataset:** Hotel Booking Demand dataset (Nuno Antonio, Ana de Almeida, Luis Nunes, 2019, *Data in Brief* 22:41–49, DOI `10.1016/j.dib.2018.11.126`), widely mirrored on Kaggle as "Hotel Booking Demand".
- **Rows:** 119,390 booking records.
- **Columns:** 32 fields.
- **Grain:** one row per booking record (not a unique customer; the dataset has no customer ID).
- **Period:** arrivals from 1 July 2015 to 31 August 2017. **2017 covers January–August only.**
- **Properties:** two hotel types in Portugal — City Hotel and Resort Hotel.
- **Currency:** room rate (`adr`) is in euros (€), matching the original report. Revenue in this project is **room revenue only**: `adr × (stays_in_weekend_nights + stays_in_week_nights)`.
- **Access:** obtain the dataset from its public distribution and confirm the current licence and terms of use before downloading or reusing it. This repository does not grant any rights to the raw data.

## Verified data-quality notes

These checks were run in Python/pandas on the full 119,390-row file:

| Check | Result |
|---|---|
| Rows × columns | 119,390 × 32 |
| Canceled bookings (`is_canceled = 1`) | 44,224 (37.04%) |
| Completed bookings (`is_canceled = 0`) | 75,166 (all have `reservation_status = 'Check-Out'`) |
| Reservation status | Check-Out 75,166 · Canceled 43,017 · No-Show 1,207 |
| No-show handling | Every No-Show row (1,207) is also flagged `is_canceled = 1` |
| Non-null countries | **177** distinct values, plus 488 rows with a missing country |
| Missing values | `country` 488 · `agent` 16,340 · `company` 112,593 · `children` 4 |
| `adr = 0` rows | 1,959 in total; 1,746 among completed stays |
| Completed stays with 0 nights | 680 |
| Exact duplicate rows | 31,994 |
| Realized room revenue (`is_canceled = 0`) | €25,996,260.41 |
| Gross value of canceled bookings (`is_canceled = 1`) | €16,727,237.12 |
| Year coverage | 2015: 13,854 completed bookings · 2016: 36,370 · 2017 Jan–Aug: 24,942 |

Notes:

- **Duplicates:** 31,994 rows repeat every column of an earlier row. They may be genuine group bookings or data-entry duplicates; the dataset cannot distinguish them. All figures in this repository use all rows, as the original analysis did. Deduplicating would change booking counts and revenue.
- **Zero-rate bookings:** ADR = 0 rows contribute €0 to revenue but stay in the denominators of `AVG(adr)` and `COUNT(*)` in Q1–Q6. This pulls simple average ADR down in markets with many complimentary/zero-rate bookings, notably PRT (1,363 of 21,071 completed bookings, 6.47%, vs 71 of 9,676 in GBR, 0.73%). Only Q7 filters `adr > 0`.
- **Country codes:** both `CN` and `CHN` appear as separate values, and `country` has 488 missing rows. Country-level findings describe the coded values as-is.
- **Extreme values:** the maximum ADR is €5,400 on a single row; no rows were removed as outliers. Its effect on total revenue is small (a few thousand euros).
- **No cost data:** the file has no channel commission, operating cost, margin, or ancillary-spend fields. Commission figures in this project are illustrative assumptions, not observed costs.

## Fields used in the analysis

| Field | Role in the analysis |
|---|---|
| `hotel` | City Hotel vs Resort Hotel; hotel-type comparisons in Q3 and Q7 |
| `is_canceled` | Outcome flag: 1 = canceled/no-show, 0 = completed stay (`Check-Out`) |
| `reservation_status` | Completed stays filter in Q6/Q7 (`Check-Out`); Cancelled vs No-Show split |
| `lead_time` | Days between booking and arrival; average lead time in Q5; lead-time buckets in Q6 |
| `arrival_date_year`, `arrival_date_month`, `arrival_date_week_number`, `arrival_date_day_of_month` | Time dimensions; monthly seasonality in Q6 |
| `stays_in_weekend_nights`, `stays_in_week_nights` | Room nights; revenue = `adr × (weekend + weekday nights)`; stay-length categories in Q7 |
| `adr` | Average daily rate; pricing and revenue calculations |
| `country` | Market dimension in Q1–Q5; 177 non-null values + 488 missing |
| `market_segment` | Channel split in Q3/Q4/Q7: Online TA, Offline TA/TO, Direct, Corporate, Groups, Aviation, Complementary |
| `distribution_channel` | Booking distribution route in Q4 (`contract_corporate`) and Q5 (TA/TO third-party cancellations) |
| `customer_type` | Segment split in Q4/Q7: Transient, Transient-Party, Contract, Group |
| `deposit_type` | Profile grain in Q7: No Deposit, Non Refund, Refundable |
| `agent`, `company` | Present in the raw file but not used in the published SQL; both have substantial missingness |
| `is_repeated_guest`, `previous_cancellations`, `previous_bookings_not_canceled` | Not central to the published queries; could support repeat-guest analysis with caveats |
| `adults`, `children`, `babies`, `meal`, `required_car_parking_spaces`, `total_of_special_requests` | Guest/stay attributes not used in the headline queries |
| `reserved_room_type`, `assigned_room_type`, `booking_changes`, `days_in_waiting_list` | Operational fields not used in the headline queries |
| `reservation_status_date` | Date of the final status; not used in the headline queries |

## Power BI source extracts

The Power BI report was built from seven **aggregated** SQL-exported CSV files (`bquxjob_*.csv`) that were stored locally in the author's Power Query setup. They are not included in this repository. In the PBIX, six of the seven query tables carry their `bquxjob_*` job-ID names; the Seasonality page references its table as `123`, loaded from the Q6 export. To refresh the report, run the SQL files in [`sql/`](../sql/) against your own warehouse, export the seven result sets, and update the Power Query source paths.

Each extract is a top-N or grouped view, not the full dataset. See the scope map in the [metric audit](../docs/metric_audit.md#2-scope-map-dashboard-extracts-vs-full-dataset) before comparing a dashboard KPI with a full-dataset figure in the README.
