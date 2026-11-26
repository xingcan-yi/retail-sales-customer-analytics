CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.transactions_classified AS
SELECT
    *,
    CASE
        WHEN is_cancellation THEN 'CANCELLATION'
        WHEN NOT is_cancellation AND quantity < 0 THEN 'ADJUSTMENT_CANDIDATE'
        WHEN NOT is_cancellation AND quantity > 0 THEN 'SALE_CANDIDATE'
        ELSE 'REVIEW_REQUIRED'
    END AS transaction_type
FROM staging.transactions;

SELECT
    transaction_type,
    COUNT(*) AS record_count
FROM analytics.transactions_classified
GROUP BY transaction_type
ORDER BY transaction_type;
