-- ============================================================
-- Q7 - Which booking profiles generate the highest value?
-- Business question: Which booking profile combinations
-- generate the highest revenue per night, and is the business
-- actively acquiring more of them or losing them to
-- lower-value alternatives?
--
-- Source: reconstructed from the original project SQL.pdf
-- (pages 17-19). Line wrapping and formatting cleaned; logic unchanged.
-- Table path sanitized to a placeholder.
-- Scope: completed stays only (is_canceled = 0 and
-- reservation_status = 'Check-Out'), adr > 0, nights > 0.
-- Profiles require more than 50 bookings. The adr > 0 filter
-- matters: without it the top profile has 1,058 bookings instead
-- of 1,052.
-- deposit_type and arrival_date_year are selected but only
-- deposit_type is part of the output grain.
-- ============================================================

WITH booking_profile AS (
  SELECT
    hotel,
    customer_type,
    market_segment,
    deposit_type,
    (stays_in_weekend_nights + stays_in_week_nights) AS total_nights,
    adr,
    CASE
      WHEN (stays_in_weekend_nights + stays_in_week_nights) BETWEEN 1 AND 2 THEN 'Short (1-2 nights)'
      WHEN (stays_in_weekend_nights + stays_in_week_nights) BETWEEN 3 AND 5 THEN 'Medium (3-5 nights)'
      WHEN (stays_in_weekend_nights + stays_in_week_nights) > 5 THEN 'Long (6+ nights)'
      ELSE 'Same Day'
    END AS stay_category,
    arrival_date_year AS year
  FROM `your_project.your_dataset.hotel_bookings`
  WHERE is_canceled = 0
    AND reservation_status = 'Check-Out'
    AND adr > 0
    AND (stays_in_weekend_nights + stays_in_week_nights) > 0
),
profile_summary AS (
  SELECT
    hotel,
    customer_type,
    market_segment,
    deposit_type,
    stay_category,
    COUNT(*) AS total_bookings,
    ROUND(AVG(adr), 2) AS avg_adr,
    ROUND(AVG(total_nights), 2) AS avg_nights,
    ROUND(SUM(adr * total_nights), 2) AS total_revenue,
    ROUND(SUM(adr * total_nights) / COUNT(*), 2) AS revenue_per_booking,
    RANK() OVER (ORDER BY AVG(adr) DESC) AS adr_rank
  FROM booking_profile
  GROUP BY hotel, customer_type, market_segment, deposit_type, stay_category
  HAVING COUNT(*) > 50
)
SELECT *
FROM profile_summary
ORDER BY avg_adr DESC
LIMIT 20;
