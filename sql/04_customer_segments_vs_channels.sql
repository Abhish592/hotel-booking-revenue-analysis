-- ============================================================
-- Q4 - Which customer segments drive demand across channels?
-- Business question: Which customer segments are driving booking
-- demand across channels, and where is the biggest opportunity
-- to reduce third-party dependency?
--
-- Source: reconstructed from the original project SQL.pdf
-- (pages 6-8). Line wrapping and formatting cleaned; logic unchanged.
-- Table path sanitized to a placeholder.
-- Scope: completed stays only (is_canceled = 0), limited to the
-- 15 countries with the most bookings in the full table.
-- Channel splits use market_segment; contract_corporate uses
-- distribution_channel = 'Corporate', as in the original query.
-- ============================================================

SELECT
  country,
  COUNT(*) AS total_bookings,
  ROUND(SUM(adr * (stays_in_weekend_nights + stays_in_week_nights)), 2) AS total_revenue,
  ROUND(AVG(adr), 2) AS avg_adr,

  COUNT(CASE WHEN customer_type = 'Transient' AND market_segment = 'Direct' THEN 1 END) AS trans_direct,
  COUNT(CASE WHEN customer_type = 'Transient' AND market_segment = 'Online TA' THEN 1 END) AS trans_online_ta,
  COUNT(CASE WHEN customer_type = 'Transient' AND market_segment = 'Offline TA/TO' THEN 1 END) AS trans_offline_ta,

  COUNT(CASE WHEN customer_type = 'Transient-Party' AND market_segment = 'Direct' THEN 1 END) AS party_direct,
  COUNT(CASE WHEN customer_type = 'Transient-Party' AND market_segment = 'Online TA' THEN 1 END) AS party_online_ta,

  COUNT(CASE WHEN customer_type = 'Contract' AND market_segment = 'Direct' THEN 1 END) AS contract_direct,
  COUNT(CASE WHEN customer_type = 'Contract' AND market_segment = 'Online TA' THEN 1 END) AS contract_online_ta,
  COUNT(CASE WHEN customer_type = 'Contract' AND distribution_channel = 'Corporate' THEN 1 END) AS contract_corporate,

  COUNT(CASE WHEN customer_type = 'Group' AND market_segment = 'Direct' THEN 1 END) AS group_direct,
  COUNT(CASE WHEN customer_type = 'Group' AND market_segment = 'Online TA' THEN 1 END) AS group_online_ta
FROM `your_project.your_dataset.hotel_bookings`
WHERE is_canceled = 0
  AND country IN (
    SELECT country FROM `your_project.your_dataset.hotel_bookings`
    GROUP BY country ORDER BY COUNT(*) DESC LIMIT 15
  )
GROUP BY country
ORDER BY total_bookings DESC;
