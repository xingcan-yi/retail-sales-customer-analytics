WITH revenue_info AS (
    SELECT
        SUM(quantity * unit_price) FILTER(
            WHERE NOT is_cancellation 
        ) AS gross_sales_value,

        SUM(quantity * unit_price) FILTER(
            WHERE is_cancellation
        ) AS cancellation_value
    FROM analytics.revenue_transactions
)

SELECT
    gross_sales_value,

    cancellation_value,

    gross_sales_value + cancellation_value AS net_transaction_value,

    ROUND(
        100.0 *
        ABS(cancellation_value) / NULLIF(gross_sales_value, 0),
        2
    ) AS cancellation_impact_pct
FROM revenue_info;