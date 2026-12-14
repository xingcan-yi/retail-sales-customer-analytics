# Customer-Level RFM Analysis

## 1. Executive Summary

This report examines customer purchasing behaviour through Recency, Frequency, and Monetary (RFM) analysis, using the validated analytical dataset.

The analysis covers 397,884 eligible purchase lines across 4,338 customers, representing approximately £8.91 million in total purchase value.

The key findings are as follows:

- **Recency:** The median recency is 50 days, with substantial variation in customer purchasing activity.
- **Frequency:** 34.42% of customers made only one eligible purchase, highlighting a potential limitation of equal-sized quantile-based scoring.
- **Monetary:** The mean purchase value is approximately three times the median, indicating a strongly right-skewed spending distribution.

These findings provide a statistical foundation for subsequent RFM scoring and customer segmentation. Particular attention should be given to tied frequency values, extreme monetary observations, and the limitations of historical purchasing data.

## 2. RFM Metric Definitions

RFM analysis evaluates customer purchasing behaviour across three dimensions:

| Metric | Definition | Unit |
|---|---|---|
| Recency (R) | Number of days between the reference date and the customer's most recent eligible purchase | Days |
| Frequency (F) | Number of distinct eligible purchase invoices associated with each customer | Orders |
| Monetary (M) | Total value of eligible positive purchase transactions associated with each customer | GBP |

The metric definitions follow the Paid Purchase RFM eligibility rules established during the transaction classification stage.

Only non-cancellation transactions with positive quantities, positive unit prices, and valid customer identifiers are included.

### 2.1 Reference Date

The latest eligible purchase date is selected as the common reference date for all customers.

Since the dataset represents a historical observation period, using the current system date would introduce an artificial time gap between the recorded purchasing activity and the analysis date.

Selecting the latest eligible purchase date ensures that recency reflects customer activity relative to the end of the historical observation period.

This approach also supports reproducibility, provided that the underlying dataset remains unchanged.

### 2.2 Frequency Definition

Frequency is calculated using the number of distinct purchase invoices rather than the number of transaction lines or the total quantity purchased.

A single invoice may contain multiple products and transaction lines. Counting these lines individually would overstate the customer's purchasing frequency.

### 2.3 Monetary Definition

Monetary is calculated as the sum of eligible purchase-line values, where each line value is defined as quantity multiplied by unit price.

Cancellation transactions are excluded from this calculation.

Consequently, Monetary measures observed customer spending before cancellation adjustments rather than the customer's net revenue or profit contribution.

## 3. Customer-Level View Design

A reusable analytical view, `analytics.customer_rfm`, is created from `analytics.rfm_base` to transform transaction-level purchase records into customer-level metrics.

The transformation changes the data granularity from one row per eligible purchase line to one row per customer.

Two Common Table Expressions (CTEs) are used:

- `reference_info`: Calculates the latest eligible purchase date across the entire dataset.
- `customer_purchase_info`: Aggregates purchase records by customer to calculate first purchase date, last purchase date, frequency, and monetary value.

A `CROSS JOIN` combines the customer-level aggregation with the single-row reference date result, ensuring that all customers share the same reference date.

Recency is then calculated as the difference between the reference date and each customer's last eligible purchase date.

The resulting view contains the following fields:

| Column | Description |
|---|---|
| `customer_id` | Unique customer identifier |
| `reference_date` | Common historical reference date |
| `first_purchase_date` | Earliest observed eligible purchase date |
| `last_purchase_date` | Most recent eligible purchase date |
| `recency_days` | Days since the most recent eligible purchase |
| `frequency` | Number of distinct eligible purchase invoices |
| `monetary` | Total eligible purchase value |

The dataset is summarised below:

| Metric | Value |
|---|---:|
| Eligible Purchase Lines | 397,884 |
| Distinct Customers | 4,338 |
| Total Purchase Value (£) | 8,911,407.904 |
| One-time Customers | 1,493 |
| One-time Customer Percentage | 34.42% |

The customer-level view provides a reusable data source for subsequent RFM scoring, customer segmentation, and customer value analysis.

## 4. RFM Distribution Analysis

Descriptive statistics and percentile distributions were calculated to examine variation in customer purchasing behaviour.

Continuous percentiles (`PERCENTILE_CONT`) were used for Recency and Monetary, while discrete percentiles (`PERCENTILE_DISC`) were used for Frequency to preserve observed integer purchase counts.

| Statistic | Recency (Days) | Frequency (Orders) | Monetary (£) |
|---|---:|---:|---:|
| Minimum | 0 | 1 | 3.75 |
| Maximum | 373 | 209 | 280,206.02 |
| Mean | 92.06 | 4.27 | 2,054.27 |
| P25 | 17 | 1 | 307.42 |
| P50 (Median) | 50 | 2 | 674.49 |
| P75 | 141.75 | 5 | 1,661.74 |
| P95 | 311 | 13 | 5,841.84 |

### 4.1 Recency

The mean recency is 92.06 days, compared with a median of 50 days.

The difference between the mean and median, together with the upper percentile values, suggests a right-skewed distribution.

Approximately one-quarter of customers made their most recent eligible purchase within 17 days of the reference date, while approximately one-quarter had not made an eligible purchase for more than 141.75 days.

The interquartile range (IQR) is:

`IQR = 141.75 - 17 = 124.75 days`

This indicates substantial variation in recent purchasing activity across the customer population.

Although customers with higher recency values have remained inactive for longer within the observed dataset, recency alone is insufficient to establish whether a customer has permanently stopped purchasing.

### 4.2 Frequency

A detailed frequency distribution was calculated to examine the concentration of customers across different purchase counts.

| Frequency | Customer Count | Customer Percentage | Cumulative Percentage |
|---:|---:|---:|---:|
| 1 | 1,493 | 34.42% | 34.42% |
| 2 | 835 | 19.25% | 53.67% |
| 3 | 508 | 11.71% | 65.38% |
| 4 | 388 | 8.94% | 74.32% |
| 5 | 242 | 5.58% | 79.90% |
| 6 | 172 | 3.96% | 83.86% |
| 7 | 143 | 3.30% | 87.16% |
| 8 | 98 | 2.26% | 89.42% |
| 9 | 68 | 1.57% | 90.99% |
| 10 | 54 | 1.24% | 92.23% |
| 11+ | 337 | 7.77% | 100.00% |

*Customers with eleven or more eligible purchases are grouped together for presentation purposes.*

Customers with only one eligible purchase constitute the largest individual frequency group, accounting for 34.42% of the customer population.

Furthermore, 53.67% of customers made no more than two eligible purchases, while 79.90% made no more than five.

These findings indicate that purchasing frequency is concentrated at relatively low values.

#### Implications for RFM Scoring

The concentration of customers with identical frequency values highlights a limitation of using `NTILE(4)` for customer scoring.

With 4,338 customers, an equal-sized quartile-based approach would allocate approximately 1,084 or 1,085 customers to each scoring group.

However, 1,493 customers share the same frequency value of one.

Consequently, applying `NTILE(4)` directly to Frequency would distribute customers with identical purchase counts across different scoring groups.

Although this approach produces approximately equal-sized groups, it does not guarantee consistent scores for identical purchasing behaviour.

The subsequent RFM scoring stage should therefore consider the trade-off between balanced group sizes and consistent treatment of tied values.

### 4.3 Monetary

Monetary values exhibit substantial dispersion, ranging from £3.75 to £280,206.02.

The mean purchase value is £2,054.27, whereas the median is only £674.49.

The mean is approximately 3.05 times the median, suggesting that relatively high-spending customers exert a substantial influence on the overall average.

Furthermore, the maximum monetary value is approximately 48 times the 95th percentile of £5,841.84.

These observations indicate a strongly right-skewed spending distribution.

Under these conditions, the median provides a more representative measure of typical customer spending than the mean, while the mean remains useful for understanding aggregate purchase value relative to the customer population.

The presence of extreme monetary values also highlights the importance of examining high-value customers separately.

However, unusually large purchase values should not automatically be classified as erroneous observations. Further transaction-level investigation would be required to determine their business validity.

## 5. Validation Results

A series of validation queries was performed to assess customer-level granularity, data completeness, metric validity, and consistency with the underlying purchase dataset.

### 5.1 Customer-Level Integrity

| Validation Check | Result |
|---|---|
| Total Customer Rows | 4,338 |
| Distinct Customers | 4,338 |
| Missing Customer Identifiers | 0 |
| Distinct Reference Dates | 1 |
| Negative Recency Records | 0 |
| Non-positive Frequency Records | 0 |
| Non-positive Monetary Records | 0 |
| Missing RFM Metrics or Dates | 0 |
| First Purchase Date Later Than Last Purchase Date | 0 |
| Last Purchase Date Later Than Reference Date | 0 |

The validation results confirm that the customer-level view contains one record per customer and that all customers share a consistent reference date.

All RFM metrics satisfy the defined business constraints:

- Recency is non-negative.
- Frequency is strictly positive.
- Monetary is strictly positive.
- The first purchase date is no later than the last purchase date.
- The last purchase date is no later than the reference date.

### 5.2 Source-to-Customer Reconciliation

Aggregate metrics were calculated independently from `analytics.rfm_base` and `analytics.customer_rfm` to verify consistency between the transaction-level and customer-level datasets.

| Metric | Validation Result |
|---|---|
| Distinct Customer Count | Matched |
| Distinct Customer-Invoice Count and Total Frequency | Matched |
| Total Eligible Purchase Value | Matched |

The reconciliation results confirm that the two analytical views produce consistent aggregate customer counts, purchase counts, and purchase values.

However, aggregate reconciliation alone does not establish complete customer-level equivalence, as individual discrepancies may offset one another.

## 6. Limitations and Next Steps

Several limitations should be considered when interpreting the findings.

### 6.1 One-time Customers and Customer Churn

Customers with a frequency of one should not automatically be classified as churned customers.

For example, a newly observed customer who made a first purchase shortly before the reference date may not have had sufficient time to make a subsequent purchase within the observation period.

Purchasing behaviour after the reference date is not observable in the current dataset.

Therefore, potential customer inactivity should be evaluated alongside recency, observed customer tenure, and other relevant behavioural metrics.

A separate churn analysis would require an explicit churn definition and an appropriate observation framework.

### 6.2 RFM Scoring and Tied Values

The concentration of customers with identical frequency values creates challenges for equal-sized quantile-based scoring methods.

Subsequent RFM scoring should consider whether maintaining approximately balanced groups or assigning consistent scores to identical metric values is more important for the intended business application.

The relative importance of Recency, Frequency, and Monetary should also be evaluated before introducing any weighted composite score.

### 6.3 Monetary Definition

Monetary represents total eligible purchase value before cancellation adjustments.

It does not account for cancellations, completed refunds, operating costs, or product-level profit margins.

Consequently, it should not be interpreted as net revenue contribution, customer profitability, or customer lifetime value.

### 6.4 Historical Observation Period

The RFM metrics are calculated within a fixed historical observation period.

Customers may have made purchases before the beginning of the dataset or after its end. As a result, the earliest observed purchase date does not necessarily represent the customer's actual acquisition date.

The findings describe observed historical purchasing behaviour rather than current customer activity.

### 6.5 Next Steps

The next stage will focus on RFM scoring and customer segmentation using the validated `analytics.customer_rfm` view.

The observed percentile distributions and frequency concentration will be used to evaluate appropriate scoring thresholds and tie-handling strategies.

The resulting customer segments will provide a foundation for further customer value, retention, and purchasing behaviour analysis.