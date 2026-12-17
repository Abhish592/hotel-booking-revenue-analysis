# Data dictionary

The source is the public Hotel Booking Demand dataset: **119,390 booking records × 32 columns**, covering arrivals from 1 July 2015 to 31 August 2017 for a City Hotel and a Resort Hotel in Portugal. One row is a booking record, not a unique customer. Raw records are not redistributed in this repository; see [data/README.md](../data/README.md).

## Identifiers and outcome

| Column | Type | Description | Use in this project |
|---|---|---|---|
| `hotel` | text | `City Hotel` or `Resort Hotel` | Hotel-type comparisons (Q3, Q7) |
| `is_canceled` | 0/1 | 1 = canceled, 0 = not canceled. In this file, every `is_canceled = 0` row is `Check-Out`; every `No-Show` row (1,207) is also `is_canceled = 1` | Realized revenue filter (`is_canceled = 0`); cancellation rate |
| `reservation_status` | text | Final status: `Check-Out`, `Canceled`, or `No-Show` | Completed-stay filter in Q6/Q7 |
| `reservation_status_date` | date | Date the final status was set | Not used |

## Booking timing and stay

| Column | Type | Description | Use in this project |
|---|---|---|---|
| `lead_time` | integer | Days between booking date and arrival date | Average lead time (Q5); lead-time buckets (Q6) |
| `arrival_date_year` | integer | Arrival year: 2015, 2016, 2017 | Year grouping (Q6); 2017 is January–August only |
| `arrival_date_month` | text | Arrival month name | Month grouping (Q6) |
| `arrival_date_week_number` | integer | Arrival week number | Not used |
| `arrival_date_day_of_month` | integer | Arrival day of month | Not used |
| `stays_in_weekend_nights` | integer | Number of weekend nights (Saturday/Sunday) | Room nights and revenue; stay category (Q7) |
| `stays_in_week_nights` | integer | Number of week nights (Monday–Friday) | Room nights and revenue; stay category (Q7) |
| `adults`, `children`, `babies` | integer | Party size (`children` has 4 missing values) | Not used in headline queries |
| `meal` | text | Meal package booked | Not used |
| `required_car_parking_spaces` | integer | Parking spaces requested | Not used |

**Derived fields used in this project**

- `nights = stays_in_weekend_nights + stays_in_week_nights`
- `room_revenue = adr × nights`
- `stay_category` (Q7): `Short (1-2 nights)`, `Medium (3-5 nights)`, `Long (6+ nights)`, `Same Day` (0 nights)
- `realized` = `is_canceled = 0` (equivalent to `reservation_status = 'Check-Out'`)

## Market, channel, and segment

| Column | Type | Description | Use in this project |
|---|---|---|---|
| `country` | text | Guest country code (ISO-like; 177 distinct non-null values, 488 missing; `CN` and `CHN` both appear) | Market dimension (Q1–Q5) |
| `market_segment` | text | Market segment / channel: `Online TA`, `Offline TA/TO`, `Direct`, `Corporate`, `Groups`, `Aviation`, `Complementary` | Channel splits (Q3, Q4, Q7) |
| `distribution_channel` | text | Distribution route: `TA/TO`, `Direct`, `Corporate`, `GDS`, `Undefined` | Contract-corporate count (Q4); TA/TO cancellation count (Q5) |
| `customer_type` | text | `Transient`, `Transient-Party`, `Contract`, `Group` | Segment split (Q4, Q7) |
| `deposit_type` | text | `No Deposit`, `Non Refund`, `Refundable` | Profile grain (Q7) |
| `agent` | integer/ID | Travel agent ID (16,340 missing) | Not used |
| `company` | integer/ID | Company ID (112,593 missing) | Not used |
| `is_repeated_guest` | 0/1 | 1 if a repeat guest (3.19% of all rows; 4.33% of completed stays) | Not used in headline queries |

## Pricing and status

| Column | Type | Description | Use in this project |
|---|---|---|---|
| `adr` | decimal | Average Daily Rate: room revenue per night, in euros. 1,959 rows have `adr = 0` (1,746 completed) | Pricing and revenue; Q7 filters `adr > 0` |
| `previous_cancellations` | integer | Previous bookings canceled by the guest | Not used |
| `previous_bookings_not_canceled` | integer | Previous bookings not canceled by the guest | Not used |
| `booking_changes` | integer | Number of changes made to the booking | Not used |
| `days_in_waiting_list` | integer | Days on the waiting list before confirmation | Not used |
| `reserved_room_type`, `assigned_room_type` | text | Room type reserved vs assigned | Not used |
| `total_of_special_requests` | integer | Number of special requests | Not used |

## Metric definitions used in this README

| Metric | Definition | Caveat |
|---|---|---|
| Realized bookings | `COUNT(*)` where `is_canceled = 0` | All 75,166 completed rows are `Check-Out` |
| Realized room revenue | `SUM(adr × nights)` where `is_canceled = 0` | Room revenue only; excludes F&B, spa, taxes, fees; €25,996,260.41 |
| Cancelled gross value | `SUM(adr × nights)` where `is_canceled = 1` | Gross value of canceled bookings, not confirmed lost profit; €16,727,237.12; includes 1,207 no-shows |
| Cancellation rate | `canceled rows ÷ all rows` | 44,224 ÷ 119,390 = 37.04% overall; varies by market scope |
| Average daily rate (simple) | `AVG(adr)` per booking, as in the SQL (ADR = 0 rows included) | Distorted downward where zero-rate bookings are common (notably PRT) |
| Revenue-weighted ADR | `SUM(adr × nights) ÷ SUM(nights)` | Used in this README when comparing nightly pricing: full realized €101.93; PRT €104.87; GBR €85.35 |
| Revenue per booking | `SUM(adr × nights) ÷ COUNT(*)` | Full realized dataset: €345.85 |
| OTA commission scenario | `Online TA room revenue × 15%` | Assumption only; the dataset has no commission field |
| Top-N extracts | Aggregated CSVs exported from BigQuery and loaded into Power BI | Cover Q1 top-10; Q2/Q4 top-15; Q3 top-10 × hotel; Q5 top-20 countries; Q7 top-20 profiles. Not the full dataset |
