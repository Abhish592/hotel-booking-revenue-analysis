-- ============================================================
-- Q2 - Which markets are underpricing relative to demand?
-- Business question: Which markets are underpricing relative to
-- their demand, and which markets have pricing strength the
-- business can build on?
--
-- Source: reconstructed from the original project SQL.pdf
-- (pages 2-3). Line wrapping and formatting cleaned; logic unchanged.
-- Table path sanitized to a placeholder.
-- Scope: completed stays only (is_canceled = 0); top 15 countries
-- by booking volume.
-- Revenue = adr x (weekend nights + weekday nights). ADR = 0
-- rows are included, as in the original query.
-- ============================================================

SELECT
  country,
  COUNT(*) AS total_bookings,
  ROUND(AVG(adr), 2) AS avg_daily_rate,
  ROUND(SUM(adr * (stays_in_weekend_nights + stays_in_week_nights)), 2) AS total_revenue,
  ROUND(SUM(adr * (stays_in_weekend_nights + stays_in_week_nights)) / COUNT(*), 2) AS revenue_per_booking
FROM `your_project.your_dataset.hotel_bookings`
WHERE is_canceled = 0
GROUP BY country
ORDER BY total_bookings DESC
LIMIT 15;
