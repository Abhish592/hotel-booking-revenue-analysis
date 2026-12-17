-- ============================================================
-- Q1 - Are high-booking markets also high-revenue markets?
-- Business question: Are high-booking markets also high-revenue
-- markets, and what does this reveal about volume dependency
-- versus pricing power?
--
-- Source: reconstructed from the original project SQL.pdf
-- (pages 1-2). Line wrapping and formatting cleaned; logic unchanged.
-- Table path sanitized to a placeholder.
-- Scope: completed stays only (is_canceled = 0); top 10 countries
-- by realized revenue.
-- Revenue = adr x (weekend nights + weekday nights). ADR and
-- ancillary spend outside the room rate are not included.
-- ADR = 0 rows are included, as in the original query.
-- ============================================================

SELECT
  country,
  COUNT(*) AS total_bookings,
  ROUND(SUM(adr * (stays_in_weekend_nights + stays_in_week_nights)), 2) AS total_revenue,
  ROUND(AVG(adr), 2) AS avg_daily_rate,
  ROUND(SUM(adr * (stays_in_weekend_nights + stays_in_week_nights)) / COUNT(*), 2) AS revenue_per_booking
FROM `your_project.your_dataset.hotel_bookings`
WHERE is_canceled = 0
GROUP BY country
ORDER BY total_revenue DESC
LIMIT 10;
