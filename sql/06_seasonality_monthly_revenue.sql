-- ============================================================
-- Q6 - Which months drive peak revenue and booking demand?
-- Business question: Which months drive peak revenue and booking
-- demand, and how should pricing and capacity strategy align
-- with seasonal trends?
--
-- Source: reconstructed from the original project SQL.pdf
-- (pages 12-16). Line wrapping and formatting cleaned; logic unchanged.
-- Table path sanitized to a placeholder.
-- Scope: completed stays only (is_canceled = 0 and
-- reservation_status = 'Check-Out'), grouped by year and month.
-- 2017 covers January-August only.
-- A "Total" row per year is appended with month_num = 13. The
-- total row's avg_daily_rate is AVG of monthly averages, not a
-- booking-weighted or night-weighted ADR.
-- Lead-time buckets: 0-7 (last minute), 8-30 (short term),
-- 31-90 (mid term), >90 (long term) days.
-- ============================================================

WITH month_order AS (
  SELECT 'January' AS month, 1 AS month_num UNION ALL
  SELECT 'February', 2 UNION ALL
  SELECT 'March', 3 UNION ALL
  SELECT 'April', 4 UNION ALL
  SELECT 'May', 5 UNION ALL
  SELECT 'June', 6 UNION ALL
  SELECT 'July', 7 UNION ALL
  SELECT 'August', 8 UNION ALL
  SELECT 'September', 9 UNION ALL
  SELECT 'October', 10 UNION ALL
  SELECT 'November', 11 UNION ALL
  SELECT 'December', 12
),

base AS (
  SELECT
    b.arrival_date_year AS year,
    b.arrival_date_month AS month,
    m.month_num,

    COUNT(*) AS total_bookings,

    SUM(
      b.adr * (b.stays_in_weekend_nights + b.stays_in_week_nights)
    ) AS total_revenue,

    AVG(b.adr) AS avg_daily_rate,
    AVG(b.stays_in_weekend_nights) AS avg_weekend_nights,
    AVG(b.stays_in_week_nights) AS avg_weekday_nights,

    SUM(CASE WHEN b.lead_time <= 7 THEN 1 ELSE 0 END) AS last_minute_bookings,
    SUM(CASE WHEN b.lead_time BETWEEN 8 AND 30 THEN 1 ELSE 0 END) AS short_term_bookings,
    SUM(CASE WHEN b.lead_time BETWEEN 31 AND 90 THEN 1 ELSE 0 END) AS mid_term_bookings,
    SUM(CASE WHEN b.lead_time > 90 THEN 1 ELSE 0 END) AS long_term_bookings

  FROM `your_project.your_dataset.hotel_bookings` b
  JOIN month_order m
    ON b.arrival_date_month = m.month

  WHERE b.is_canceled = 0
    AND b.reservation_status = 'Check-Out'

  GROUP BY year, month, month_num
),

final AS (

  -- Monthly rows
  SELECT * FROM base

  UNION ALL

  -- Total row per year
  SELECT
    year,
    'Total' AS month,
    13 AS month_num,

    SUM(total_bookings),
    SUM(total_revenue),

    AVG(avg_daily_rate),
    AVG(avg_weekend_nights),
    AVG(avg_weekday_nights),

    SUM(last_minute_bookings),
    SUM(short_term_bookings),
    SUM(mid_term_bookings),
    SUM(long_term_bookings)

  FROM base
  GROUP BY year
)

SELECT
  year,
  month,
  total_bookings,
  ROUND(total_revenue, 2) AS total_revenue,
  ROUND(avg_daily_rate, 2) AS avg_daily_rate,
  ROUND(avg_weekend_nights, 2) AS avg_weekend_nights,
  ROUND(avg_weekday_nights, 2) AS avg_weekday_nights,
  last_minute_bookings,
  short_term_bookings,
  mid_term_bookings,
  long_term_bookings
FROM final
ORDER BY
  year,
  month_num;
