-- ============================================================
-- Q5 - Which markets carry the highest cancellation risk?
-- Business question: Which markets and customer segments carry
-- the highest cancellation risk, and what is the financial
-- impact on realized revenue?
--
-- Source: reconstructed from the original project SQL.pdf
-- (pages 8-11). Line wrapping and formatting cleaned; logic unchanged.
-- Table path sanitized to a placeholder.
-- Scope: top 20 countries by total bookings (cancelled and
-- completed bookings combined), not the full dataset.
-- Revenue generated = adr x nights for is_canceled = 0 rows.
-- Revenue lost = adr x nights for is_canceled = 1 rows: the gross
-- value of cancelled bookings, not confirmed lost profit.
-- No-show rows (1,207) are included in is_canceled = 1.
-- ============================================================

WITH top_countries AS (
    SELECT
        country,
        COUNT(*) AS total_bookings
    FROM `your_project.your_dataset.hotel_bookings`
    GROUP BY country
    ORDER BY total_bookings DESC
    LIMIT 20
)

SELECT
    b.country,

    COUNT(*) AS total_bookings,

    SUM(CASE WHEN b.is_canceled = 1 THEN 1 ELSE 0 END) AS overall_cancelled,

    ROUND(AVG(b.lead_time), 2) AS avg_lead_time,

    -- Transient cancellations
    SUM(CASE
        WHEN b.is_canceled = 1 AND b.customer_type = 'Transient'
        THEN 1 ELSE 0 END
    ) AS transient_cancelled,

    -- Third-party cancellations (TA/TO)
    SUM(CASE
        WHEN b.is_canceled = 1 AND b.distribution_channel = 'TA/TO'
        THEN 1 ELSE 0 END
    ) AS third_party_cancelled,

    -- Contract cancellations
    SUM(CASE
        WHEN b.is_canceled = 1 AND b.customer_type = 'Contract'
        THEN 1 ELSE 0 END
    ) AS contract_cancelled,

    -- Cancellation rate
    ROUND(
        SUM(CASE WHEN b.is_canceled = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS cancellation_rate_pct,

    -- Revenue generated
    ROUND(
        SUM(
            CASE
                WHEN b.is_canceled = 0
                THEN b.adr * (b.stays_in_weekend_nights + b.stays_in_week_nights)
                ELSE 0
            END
        ),
        2
    ) AS revenue_generated,

    -- Revenue lost
    ROUND(
        SUM(
            CASE
                WHEN b.is_canceled = 1
                THEN b.adr * (b.stays_in_weekend_nights + b.stays_in_week_nights)
                ELSE 0
            END
        ),
        2
    ) AS revenue_lost

FROM `your_project.your_dataset.hotel_bookings` b

INNER JOIN top_countries tc
    ON b.country = tc.country

GROUP BY b.country

ORDER BY total_bookings DESC;
