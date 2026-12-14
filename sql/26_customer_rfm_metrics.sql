/*
Identify the latest eligible purchase date to establish a consistent reference date for customer-level RFM analysis.
*/
SELECT MAX(invoice_date)::DATE AS reference_date
FROM analytics.rfm_base;

/*
Create a reusable customer-level RFM view containing each customer's first purchase date, 
last purchase date, recency, purchase frequency, and total eligible purchase value.
*/
CREATE OR REPLACE VIEW analytics.customer_rfm AS

WITH reference_info AS (
    SELECT MAX(invoice_date)::DATE AS reference_date
    FROM analytics.rfm_base
),

customer_purchase_info AS (
    SELECT
        customer_id,
        MIN(invoice_date)::DATE AS first_purchase_date,
        MAX(invoice_date)::DATE AS last_purchase_date,
        COUNT(DISTINCT invoice_number) AS frequency,
        SUM(line_amount) AS monetary
    FROM analytics.rfm_base
    GROUP BY customer_id
)

SELECT
    c.customer_id,
    r.reference_date,
    c.first_purchase_date,
    c.last_purchase_date,
    r.reference_date - c.last_purchase_date AS recency_days,
    c.frequency,
    c.monetary
FROM customer_purchase_info AS c
CROSS JOIN reference_info AS r;
