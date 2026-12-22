--Identify the actual quartile thresholds used for customer segmentation.
WITH balanced_rfm_score_percentiles AS (
    SELECT
        PERCENTILE_DISC(0.25)
        WITHIN GROUP(
            ORDER BY balanced_rfm_score
        ) AS p25,
        
        PERCENTILE_DISC(0.50)
        WITHIN GROUP(
            ORDER BY balanced_rfm_score
        ) AS p50,
        
        PERCENTILE_DISC(0.75)
        WITHIN GROUP(
            ORDER BY balanced_rfm_score
        ) AS p75
    FROM analytics.customer_rfm_scored
)
SELECT * FROM balanced_rfm_score_percentiles;

--Examine the customer distribution and score boundaries across the four customer tiers.
WITH segment_info AS (
    SELECT
        customer_tier,
        COUNT(DISTINCT customer_id) AS customer_count,
        MIN(balanced_rfm_score) AS min_balanced_score,
        MAX(balanced_rfm_score) AS max_balanced_score
    FROM analytics.customer_segments
    GROUP BY customer_tier
),
total_customer_num AS (
    SELECT COUNT(DISTINCT customer_id) AS customer_count
    FROM analytics.customer_rfm_scored
)
SELECT
    a.customer_tier,
    a.customer_count,
    ROUND(
        100.0 *
        a.customer_count / NULLIF(b.customer_count, 0),
        2
    ) AS customer_pct,
    a.min_balanced_score,
    a.max_balanced_score
FROM segment_info AS a
CROSS JOIN total_customer_num AS b
ORDER BY min_balanced_score;

/*
Profile customer segments using original RFM metrics
and evaluate their relative purchase value contribution.
*/

SELECT
    customer_tier,

    COUNT(*) AS customer_count,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS customer_pct,

    ROUND(AVG(recency_days), 2) AS avg_recency,

    ROUND(AVG(frequency), 2) AS avg_frequency,

    ROUND(AVG(monetary), 2) AS avg_monetary,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY monetary)::NUMERIC,
        2
    ) AS median_monetary,

    ROUND(SUM(monetary), 2) AS total_monetary,

    ROUND(
        100.0 * SUM(monetary) /
        NULLIF(SUM(SUM(monetary)) OVER (), 0),
        2
    ) AS monetary_pct,

    ROUND(
        (
            SUM(monetary) /
            NULLIF(SUM(SUM(monetary)) OVER (), 0)
        )
        /
        NULLIF(
            COUNT(*)::NUMERIC /
            SUM(COUNT(*)) OVER (),
            0
        ),
        2
    ) AS value_concentration_ratio

FROM analytics.customer_segments
GROUP BY customer_tier
ORDER BY MIN(balanced_rfm_score);