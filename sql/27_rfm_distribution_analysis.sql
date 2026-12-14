/*
Calculate descriptive statistics and percentile distributions for Recency, 
Frequency, and Monetary to examine customer purchasing behaviour and establish a statistical foundation for RFM segmentation.
*/
SELECT
    'Recency' AS metric,
    MIN(recency_days) AS min_value,
    MAX(recency_days) AS max_value,
    AVG(recency_days) AS mean_value,

    PERCENTILE_CONT(0.25)
    WITHIN GROUP (
        ORDER BY recency_days
    ) AS p25,

    PERCENTILE_CONT(0.50)
    WITHIN GROUP (
        ORDER BY recency_days
    ) AS p50,

    PERCENTILE_CONT(0.75)
    WITHIN GROUP (
        ORDER BY recency_days
    ) AS p75,

    PERCENTILE_CONT(0.95)
    WITHIN GROUP (
        ORDER BY recency_days
    ) AS p95
FROM analytics.customer_rfm

UNION ALL

SELECT
    'Frequency' AS metric,
    MIN(frequency) AS min_value,
    MAX(frequency) AS max_value,
    AVG(frequency) AS mean_value,

    PERCENTILE_DISC(0.25)
    WITHIN GROUP (
        ORDER BY frequency
    ) AS p25,

    PERCENTILE_DISC(0.50)
    WITHIN GROUP (
        ORDER BY frequency
    ) AS p50,

    PERCENTILE_DISC(0.75)
    WITHIN GROUP (
        ORDER BY frequency
    ) AS p75,

    PERCENTILE_DISC(0.95)
    WITHIN GROUP (
        ORDER BY frequency
    ) AS p95
FROM analytics.customer_rfm

UNION ALL 

SELECT
    'Monetary' AS metric,
    MIN(monetary) AS min_value,
    MAX(monetary) AS max_value,
    AVG(monetary) AS mean_value,

    PERCENTILE_CONT(0.25)
    WITHIN GROUP (
        ORDER BY monetary
    ) AS p25,

    PERCENTILE_CONT(0.50)
    WITHIN GROUP (
        ORDER BY monetary
    ) AS p50,

    PERCENTILE_CONT(0.75)
    WITHIN GROUP (
        ORDER BY monetary
    ) AS p75,

    PERCENTILE_CONT(0.95)
    WITHIN GROUP (
        ORDER BY monetary
    ) AS p95
FROM analytics.customer_rfm;


/*
Examine the distribution of purchase frequency to determine the proportion of one-time customers and assess 
whether tied frequency values may affect quantile-based RFM scoring.
*/
WITH frequency_info AS (
    SELECT
        frequency,
        COUNT(DISTINCT customer_id) AS customer_count
    FROM analytics.customer_rfm
    GROUP BY frequency
),
frequency_info_2 AS (
    SELECT
        frequency,
        customer_count,
        SUM(customer_count) OVER() AS total_customer_num,
        SUM(customer_count) OVER(
            ORDER BY frequency
        ) AS cumulative_count
    FROM frequency_info
)
SELECT
    frequency,
    customer_count,
    ROUND(
        100.0 * 
        customer_count / NULLIF(total_customer_num, 0),
        2
    ) AS customer_pct,
    ROUND(
        100.0 *
        cumulative_count / NULLIF(total_customer_num, 0),
        2
    ) AS cumulative_pct
FROM frequency_info_2
ORDER BY frequency;