/*
Validate customer-level granularity and identify invalid RFM metrics or inconsistent purchase dates.
*/
SELECT
    COUNT(*) AS total_customer_rows,
    COUNT(DISTINCT customer_id) AS distinct_customers,
    
    COUNT(*) FILTER(
        WHERE customer_id IS NULL
    ) AS missing_customer_count,
    
    COUNT(DISTINCT reference_date) AS distinct_reference_date_count,

    COUNT(*) FILTER(
        WHERE recency_days < 0
    ) AS negative_recency_count,

    COUNT(*) FILTER(
        WHERE frequency <= 0
    ) AS non_positive_frequency_count,

    COUNT(*) FILTER(
        WHERE monetary <= 0
    ) AS non_positive_monetary_count,

    COUNT(*) FILTER(
        WHERE recency_days IS NULL
          OR frequency IS NULL
          OR monetary IS NULL
          OR reference_date IS NULL
          OR first_purchase_date IS NULL
          OR last_purchase_date IS NULL
    ) AS missing_rfm_metrics_count,

    COUNT(*) FILTER(
        WHERE first_purchase_date > last_purchase_date
    ) AS problematic_first_purchase_date_count,

    COUNT(*) FILTER(
        WHERE last_purchase_date > reference_date
    ) AS problematic_last_purchase_date_count
FROM analytics.customer_rfm;

/*
Reconcile customer-level RFM metrics with the underlying eligible purchase dataset 
to verify customer coverage and monetary consistency.
*/
SELECT
    COUNT(DISTINCT customer_id) AS customer_count,
    COUNT(DISTINCT(customer_id, invoice_number)) AS purchase_count,
    SUM(line_amount) AS purchase_value
FROM analytics.rfm_base;

SELECT
    COUNT(*) AS customer_count,
    SUM(frequency) AS purchase_count,
    SUM(monetary) AS purchase_value
FROM analytics.customer_rfm;

