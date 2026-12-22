/*
Validate customer-level granularity, scoring completeness,
score boundaries, and segmentation labels.
*/

SELECT
    COUNT(*) AS total_customer_rows,

    COUNT(DISTINCT customer_id) AS distinct_customers,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_ids,

    COUNT(*) FILTER (
        WHERE r_score IS NULL
           OR f_score IS NULL
           OR m_score IS NULL
           OR balanced_rfm_score IS NULL
           OR activity_score IS NULL
           OR repeat_purchase_score IS NULL
           OR historical_value_score IS NULL
    ) AS missing_scores,

    COUNT(*) FILTER (
        WHERE r_score NOT BETWEEN 1 AND 4
           OR f_score NOT BETWEEN 1 AND 4
           OR m_score NOT BETWEEN 1 AND 4
    ) AS invalid_individual_scores,

    COUNT(*) FILTER (
        WHERE balanced_rfm_score NOT BETWEEN 1 AND 4
           OR activity_score NOT BETWEEN 1 AND 4
           OR repeat_purchase_score NOT BETWEEN 1 AND 4
           OR historical_value_score NOT BETWEEN 1 AND 4
    ) AS invalid_composite_scores,

    COUNT(*) FILTER (
        WHERE customer_tier IS NULL
           OR customer_tier NOT IN (
               'LOW',
               'MODERATE',
               'HIGH',
               'VERY_HIGH'
           )
    ) AS invalid_customer_tiers,

    COUNT(DISTINCT customer_tier) AS distinct_tiers

FROM analytics.customer_segments;

/*
Verify that identical metric values receive identical
scores and identical composite scores receive
identical customer tiers.
*/

SELECT
    'Recency' AS metric,
    COUNT(*) AS inconsistent_groups
FROM (
    SELECT recency_days
    FROM analytics.customer_segments
    GROUP BY recency_days
    HAVING COUNT(DISTINCT r_score) > 1
) AS r

UNION ALL

SELECT
    'Frequency',
    COUNT(*)
FROM (
    SELECT frequency
    FROM analytics.customer_segments
    GROUP BY frequency
    HAVING COUNT(DISTINCT f_score) > 1
) AS f

UNION ALL

SELECT
    'Monetary',
    COUNT(*)
FROM (
    SELECT monetary
    FROM analytics.customer_segments
    GROUP BY monetary
    HAVING COUNT(DISTINCT m_score) > 1
) AS m

UNION ALL

SELECT
    'Customer Tier',
    COUNT(*)
FROM (
    SELECT balanced_rfm_score
    FROM analytics.customer_segments
    GROUP BY balanced_rfm_score
    HAVING COUNT(DISTINCT customer_tier) > 1
) AS t;

/*
Reconcile customer counts, purchase frequency,
and monetary values across analytical views.
*/

SELECT
    'Customer RFM' AS dataset,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS customer_count,
    SUM(frequency) AS total_frequency,
    SUM(monetary) AS total_monetary
FROM analytics.customer_rfm

UNION ALL

SELECT
    'Customer RFM Scored',
    COUNT(*),
    COUNT(DISTINCT customer_id),
    SUM(frequency),
    SUM(monetary)
FROM analytics.customer_rfm_scored

UNION ALL

SELECT
    'Customer Segments',
    COUNT(*),
    COUNT(DISTINCT customer_id),
    SUM(frequency),
    SUM(monetary)
FROM analytics.customer_segments;