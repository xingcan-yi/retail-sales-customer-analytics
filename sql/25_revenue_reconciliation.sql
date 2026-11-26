WITH staging_revenue AS (
    SELECT
        SUM(quantity * unit_price) AS staging_net_value
    FROM staging.transactions
    WHERE
        (invoice_number LIKE 'C%'
        AND quantity < 0
        AND unit_price > 0)
        OR
        (invoice_number NOT LIKE 'C%'
        AND quantity > 0
        AND unit_price > 0)
),
analytics_revenue AS (
    SELECT
        SUM(line_amount) AS analytics_net_value
    FROM analytics.revenue_transactions
)
SELECT
    staging_net_value,
    analytics_net_value,
    staging_net_value - analytics_net_value AS difference
FROM staging_revenue
CROSS JOIN analytics_revenue;