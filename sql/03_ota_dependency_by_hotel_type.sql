-- ============================================================
-- Q3 - OTA dependency by market and hotel type
-- Business question: To what extent do City and Resort hotels
-- differ in their dependency on third-party channels in
-- high-revenue markets, and how does this affect revenue
-- efficiency?
--
-- Source: reconstructed from the original project SQL.pdf
-- (pages 4-5). Line wrapping and formatting cleaned; logic unchanged.
-- Table path sanitized to a placeholder.
-- Scope: completed stays only (is_canceled = 0), limited to the
-- 10 countries with the most bookings in the full table.
-- Channel splits use market_segment (Direct, Online TA,
-- Offline TA/TO), not distribution_channel.
-- ============================================================

SELECT
  country,
  hotel,
  COUNT(*) AS total_bookings,
  ROUND(SUM(adr * (stays_in_weekend_nights + stays_in_week_nights)), 2) AS total_revenue,

  COUNT(CASE WHEN market_segment = 'Direct' THEN 1 END) AS direct_bookings,
  COUNT(CASE WHEN market_segment = 'Online TA' THEN 1 END) AS online_ta_bookings,
  COUNT(CASE WHEN market_segment = 'Offline TA/TO' THEN 1 END) AS offline_ta_bookings,

  ROUND(COUNT(CASE WHEN market_segment = 'Direct' THEN 1 END) * 100.0 / COUNT(*), 2) AS direct_share_pct,
  ROUND(COUNT(CASE WHEN market_segment = 'Online TA' THEN 1 END) * 100.0 / COUNT(*), 2) AS online_ta_share_pct,

  ROUND(SUM(CASE WHEN market_segment = 'Direct'
    THEN adr * (stays_in_weekend_nights + stays_in_week_nights) END), 2) AS direct_revenue,
  ROUND(SUM(CASE WHEN market_segment = 'Online TA'
    THEN adr * (stays_in_weekend_nights + stays_in_week_nights) END), 2) AS online_ta_revenue,
  ROUND(SUM(CASE WHEN market_segment = 'Offline TA/TO'
    THEN adr * (stays_in_weekend_nights + stays_in_week_nights) END), 2) AS offline_ta_revenue
FROM `your_project.your_dataset.hotel_bookings`
WHERE is_canceled = 0
  AND country IN (
    SELECT country FROM `your_project.your_dataset.hotel_bookings`
    GROUP BY country ORDER BY COUNT(*) DESC LIMIT 10
  )
GROUP BY country, hotel
ORDER BY total_revenue DESC
LIMIT 20;
