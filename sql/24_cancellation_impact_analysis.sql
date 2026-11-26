/*
Investigate the distribution of cancellation values by month 
and determine whether the unusually high cancellation impact in December 2011 
is associated with a small number of large cancellation transactions.
*/

WITH monthly_cancel_info AS (
    SELECT
        DATE_TRUNC('month', invoice_date) AS revenue_month,

        COUNT(*) FILTER(
            WHERE is_cancellation
        ) AS cancellation_lines,

        COUNT(DISTINCT invoice_number) FILTER(
            WHERE is_cancellation
        ) AS distinct_cancellation_invoices,

        SUM(line_amount) FILTER(
            WHERE is_cancellation
        ) AS total_cancellation_value,

        AVG(line_amount) FILTER(
            WHERE is_cancellation
        ) AS average_cancellation_line_value,

        MAX(ABS(line_amount)) FILTER(
            WHERE is_cancellation
        ) AS largest_cancellation_line_value
    FROM analytics.revenue_transactions
    GROUP BY revenue_month
)
SELECT * FROM monthly_cancel_info;

/*
Identify the largest cancellation transaction in December 2011 
and investigate its invoice number, stock code, quantity, unit price, and customer identifier.
*/

SELECT
    invoice_number,
    stock_code,
    description,
    quantity,
    unit_price,
    customer_id,
    invoice_date,
    line_amount
FROM analytics.revenue_transactions
WHERE
    is_cancellation
    AND DATE_TRUNC('month', invoice_date)::DATE = '2011-12-01'
ORDER BY ABS(line_amount) DESC
LIMIT 10;

/*
Evaluate the sensitivity of December 2011 cancellation impact to the largest cancellation transaction 
by comparing the original result with a scenario excluding that transaction line.
invoice_number: C581484
*/
WITH december_summary AS (
    SELECT
        SUM(line_amount) FILTER(
            WHERE is_cancellation
        ) AS original_cancellation_value,

        SUM(line_amount) FILTER(
            WHERE is_cancellation
              AND invoice_number <> 'C581484'
        ) AS adjusted_cancellation_value,

        SUM(line_amount) FILTER(
            WHERE NOT is_cancellation
        ) AS gross_sales_value
    FROM analytics.revenue_transactions
    WHERE DATE_TRUNC('month', invoice_date)::DATE = '2011-12-01'
)
SELECT
    original_cancellation_value,

    adjusted_cancellation_value,
    
    gross_sales_value,

    ROUND(
        100.0 * ABS(original_cancellation_value) /
        NULLIF(gross_sales_value, 0),
        2
    ) AS original_impact_pct,

    ROUND(
        100.0 * ABS(adjusted_cancellation_value) /
        NULLIF(gross_sales_value, 0),
        2
    ) AS adjusted_impact_pct
FROM december_summary;