CREATE OR REPLACE VIEW analytics.customer_rfm_scored AS
    WITH percentile_thresholds AS (
        SELECT
            PERCENTILE_DISC(0.25)
            WITHIN GROUP(
                ORDER BY frequency
            ) AS f_p25,

            PERCENTILE_DISC(0.50)
            WITHIN GROUP(
                ORDER BY frequency
            ) AS f_p50,
            
            PERCENTILE_DISC(0.75)
            WITHIN GROUP(
                ORDER BY frequency
            ) AS f_p75,

            PERCENTILE_CONT(0.25)
            WITHIN GROUP(
                ORDER BY monetary
            ) AS m_p25,

            PERCENTILE_CONT(0.50)
            WITHIN GROUP(
                ORDER BY monetary
            ) AS m_p50,
            
            PERCENTILE_CONT(0.75)
            WITHIN GROUP(
                ORDER BY monetary
            ) AS m_p75
        FROM analytics.customer_rfm
    ),

    recency_distribution AS (
        SELECT
            *,
            CUME_DIST() OVER(
                ORDER BY recency_days DESC
            ) AS recency_cdf
        FROM analytics.customer_rfm
    ),

    individual_scores AS (
        SELECT
            r.*,

            CASE
                WHEN recency_cdf <= 0.25 THEN 1
                WHEN recency_cdf <= 0.50 THEN 2
                WHEN recency_cdf <= 0.75 THEN 3
                ELSE 4
            END AS r_score,

            CASE
                WHEN frequency <= f_p25 THEN 1
                WHEN frequency <= f_p50 THEN 2
                WHEN frequency <= f_p75 THEN 3
                ELSE 4
            END AS f_score,

            CASE
                WHEN monetary <= m_p25 THEN 1
                WHEN monetary <= m_p50 THEN 2
                WHEN monetary <= m_p75 THEN 3
                ELSE 4
            END AS m_score
        FROM recency_distribution AS r
        CROSS JOIN percentile_thresholds AS p
    )

    SELECT
        *,

        0.4 * r_score + 0.35 * f_score + 0.25 * m_score
        AS balanced_rfm_score,

        0.5 * r_score + 0.30 * f_score + 0.20 * m_score
        AS activity_score,

        0.3 * r_score + 0.50 * f_score + 0.20 * m_score
        AS repeat_purchase_score,

        0.2 * r_score + 0.30 * f_score + 0.50 * m_score
        AS historical_value_score
    FROM individual_scores;
