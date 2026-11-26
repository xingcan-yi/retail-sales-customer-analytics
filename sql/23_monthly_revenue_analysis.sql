WITH month_info AS (
    SELECT
        DATE_TRUNC('month', invoice_date) AS revenue_month,
        
        SUM(quantity * unit_price) FILTER(
            WHERE NOT is_cancellation
        ) AS gross_sales_value,

        SUM(quantity * unit_price) FILTER(
            WHERE is_cancellation
        ) AS cancellation_value,

        COUNT(*) AS transaction_lines
    FROM analytics.revenue_transactions
    GROUP BY revenue_month
),

month_info_2 AS (
    SELECT
        revenue_month,

        gross_sales_value,

        cancellation_value,

        gross_sales_value + cancellation_value AS net_transaction_value,

        ROUND(
            100.0 *
            ABS(cancellation_value) / NULLIF(gross_sales_value, 0),
            2
        ) AS cancellation_impact_pct,

        transaction_lines,

        LAG(gross_sales_value + cancellation_value) OVER(
            ORDER BY revenue_month
        ) AS previous_month_value
    FROM month_info
)

SELECT
    revenue_month,

    net_transaction_value,

    previous_month_value,

    ROUND(
        100.0 * (net_transaction_value - previous_month_value) /
        NULLIF(previous_month_value, 0),
        2
    ) AS mom_growth_pct
FROM month_info_2
ORDER BY revenue_month;