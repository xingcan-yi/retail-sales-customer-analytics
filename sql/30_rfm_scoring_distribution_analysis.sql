--Examine the distribution of individual RFM scores to evaluate scoring coverage, group balance, and the consistency of tie-preserving scoring methods.
WITH scoring_dist_info AS (
    SELECT
        'Recency' AS metric,
        r_score AS score,
        COUNT(DISTINCT customer_id)
    FROM analytics.customer_rfm_scored
    GROUP BY r_score

    UNION ALL

    SELECT
        'Frequency' AS metric,
        f_score,
        COUNT(DISTINCT customer_id)
    FROM analytics.customer_rfm_scored
    GROUP BY f_score

    UNION ALL

    SELECT
        'Monetary' AS metric,
        m_score,
        COUNT(DISTINCT customer_id)
    FROM analytics.customer_rfm_scored
    GROUP BY m_score
),
total_customer_num AS (
    SELECT COUNT(DISTINCT customer_id) AS customer_count
    FROM analytics.customer_rfm_scored
)
SELECT
    a.*,
    ROUND(
        100.0 * 
        a.count / NULLIF(b.customer_count, 0),
        2
    ) AS customer_pct
FROM scoring_dist_info AS a
CROSS JOIN total_customer_num AS b
ORDER BY metric, score;
