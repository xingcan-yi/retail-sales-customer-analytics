# RFM Scoring and Customer Segmentation

## 1. Executive Summary

This report establishes a hybrid RFM scoring framework and a customer segmentation methodology based on weighted composite scores.

The analysis covers 397,884 eligible purchase lines across 4,338 customers, representing approximately £8.91 million in total eligible purchase value.

The key findings are as follows:

- Customers are distributed across four approximately balanced tiers using dynamic percentile thresholds while preserving consistent classification for identical scores.
- The VERY_HIGH tier accounts for 23.56% of customers but contributes 69.48% of total eligible purchase value.
- Customers in the VERY_HIGH tier spend approximately 2.95 times the overall customer average.
- Higher customer tiers exhibit lower average recency, higher purchase frequency, and greater monetary values.
- Substantial variation in spending remains within the highest customer tier.

These findings provide a foundation for customer value analysis, retention prioritisation, and further evaluation of alternative scoring strategies.

## 2. Hybrid RFM Scoring Methodology

A hybrid scoring methodology is adopted to accommodate differences in the statistical characteristics of Recency, Frequency, and Monetary.

Each metric is mapped to an individual score ranging from 1 to 4, with higher scores representing stronger purchasing behaviour in the corresponding dimension.

A primary design principle is to ensure that customers with identical metric values receive identical scores, even when this results in unequal group sizes.

### 2.1 Recency Scoring

Recency is scored using the cumulative distribution function, implemented through `CUME_DIST()` with descending recency values.

Since lower recency indicates more recent purchasing activity, descending ordering ensures that customers with more recent purchases receive higher cumulative distribution values.

The scoring rules are defined as follows:

| Cumulative Distribution | R Score |
|---|---:|
| ≤ 0.25 | 1 |
| > 0.25 and ≤ 0.50 | 2 |
| > 0.50 and ≤ 0.75 | 3 |
| > 0.75 | 4 |

This approach adapts to the observed distribution of recency while preserving consistent treatment of tied values.

### 2.2 Frequency Scoring

Frequency requires particular attention because purchase counts are discrete and highly concentrated at low values.

As established in the previous analysis, 1,493 customers, representing 34.42% of the customer population, made only one eligible purchase.

Applying `NTILE(4)` directly to Frequency would split customers with identical purchase counts across different scoring groups.

To address this issue, discrete percentile thresholds are calculated using `PERCENTILE_DISC()`.

The observed thresholds are:

| Percentile | Frequency |
|---|---:|
| P25 | 1 |
| P50 | 2 |
| P75 | 5 |

The resulting scoring rules are:

| Purchase Frequency | F Score |
|---|---:|
| 1 | 1 |
| 2 | 2 |
| 3–5 | 3 |
| ≥ 6 | 4 |

This approach prioritises scoring consistency over equal-sized customer groups.

### 2.3 Monetary Scoring

Monetary is scored using continuous percentile thresholds calculated through `PERCENTILE_CONT()`.

Given the strongly right-skewed distribution of customer purchase values, percentile-based scoring reduces the direct influence of extreme monetary observations on the scoring scale.

| Percentile | Monetary (£) |
|---|---:|
| P25 | 307.42 |
| P50 | 674.49 |
| P75 | 1,661.74 |

Customers are assigned scores from 1 to 4 according to their position relative to these thresholds.

The displayed thresholds are rounded for presentation purposes, while the SQL implementation uses dynamically calculated values without intermediate rounding.

### 2.4 Individual Score Distribution

The resulting individual score distributions are presented below.

| Score | Recency | Frequency | Monetary |
|---:|---:|---:|---:|
| 1 | 1,079 | 1,493 | 1,085 |
| 2 | 1,083 | 835 | 1,084 |
| 3 | 1,073 | 1,138 | 1,084 |
| 4 | 1,103 | 872 | 1,085 |
| **Total** | **4,338** | **4,338** | **4,338** |

Recency and Monetary produce approximately balanced scoring groups, whereas Frequency exhibits greater variation in group sizes.

This outcome is consistent with the intended scoring methodology. In particular, all customers with a frequency of one receive the same score rather than being artificially divided across multiple groups.

## 3. Multi-objective Weighted Scoring

Different business objectives may require different interpretations of customer purchasing behaviour.

For example, recent purchasing activity is particularly relevant when evaluating customer engagement, while historical purchase value may be more relevant when identifying high-spending customers.

Four weighted composite scores are therefore introduced.

| Composite Score | Recency | Frequency | Monetary | Primary Objective |
|---|---:|---:|---:|---|
| Balanced RFM | 40% | 35% | 25% | Overall purchasing behaviour |
| Customer Activity | 50% | 30% | 20% | Recent purchasing activity |
| Repeat Purchasing | 30% | 50% | 20% | Historical repeat purchasing |
| Historical Customer Value | 20% | 30% | 50% | Historical purchase value |

Each composite score is calculated as a weighted sum of the three individual RFM scores:

`Composite Score = w_R × R_score + w_F × F_score + w_M × M_score`

All weights are non-negative and sum to one. Consequently, each composite score falls within the inclusive numerical range of 1 to 4.

The Balanced RFM Score is selected as the primary customer segmentation metric, while the remaining three scores are retained for supplementary analysis and customer prioritisation.

The weights represent business assumptions rather than empirically optimised parameters. Their predictive effectiveness has not yet been established.

## 4. Customer Segmentation Design

A composite score segmentation approach is selected to provide a transparent, consistent, and easily interpretable classification framework.

Rather than introducing additional complex behavioural rules, customers are classified according to their Balanced RFM Scores.

Dynamic quartile thresholds are calculated using `PERCENTILE_DISC()`.

Although composite scores contain decimal values, they are derived from a finite number of integer score combinations. Discrete percentiles are therefore used to ensure that segmentation thresholds correspond to observed composite scores.

The calculated thresholds are:

| Percentile | Balanced RFM Score |
|---|---:|
| P25 | 1.65 |
| P50 | 2.40 |
| P75 | 3.25 |

The segmentation rules are defined as follows:

| Customer Tier | Classification Rule |
|---|---|
| LOW | Score ≤ 1.65 |
| MODERATE | 1.65 < Score ≤ 2.40 |
| HIGH | 2.40 < Score ≤ 3.25 |
| VERY_HIGH | Score > 3.25 |

The thresholds are calculated dynamically rather than hard-coded into the analytical view.

This approach ensures that customers with identical composite scores receive identical classifications, although the resulting customer tiers may differ in size.

The segmentation represents a relative classification within the observed customer population rather than an absolute measure of customer value.

### 4.1 Analytical View Design

Two reusable analytical views are created:

| View | Purpose |
|---|---|
| `analytics.customer_rfm_scored` | Stores original RFM metrics, individual scores, and four weighted composite scores |
| `analytics.customer_segments` | Extends the scoring view with the overall customer tier |

Both views preserve the customer-level granularity of one row per customer.

Separating scoring from segmentation improves maintainability and allows classification rules to be modified without changing the underlying RFM calculations.

## 5. Customer Segment Analysis

### 5.1 Customer Distribution

| Customer Tier | Customer Count | Customer Percentage | Min Score | Max Score |
|---|---:|---:|---:|---:|
| LOW | 1,212 | 27.94% | 1.00 | 1.65 |
| MODERATE | 1,017 | 23.44% | 1.70 | 2.40 |
| HIGH | 1,087 | 25.06% | 2.45 | 3.25 |
| VERY_HIGH | 1,022 | 23.56% | 3.30 | 4.00 |
| **Total** | **4,338** | **100.00%** | | |

All four customer tiers are represented, with customer shares ranging from 23.44% to 27.94%.

The LOW tier contains slightly more than one-quarter of the customer population because customers sharing the lower quartile boundary are assigned to the same tier.

This reflects the deliberate trade-off between approximately balanced group sizes and consistent treatment of identical scores.

The observed score intervals also have relatively similar widths. However, these summary statistics alone are insufficient to establish the underlying probability distribution of the Balanced RFM Score.

Given its bounded and discrete nature, further distributional analysis would be required to assess the suitability of a continuous distributional approximation.

### 5.2 Customer Behaviour Profile

The original RFM metrics are examined to identify behavioural differences across customer tiers.

| Customer Tier | Avg Recency (Days) | Avg Frequency | Mean Monetary (£) | Median Monetary (£) |
|---|---:|---:|---:|---:|
| LOW | 206.36 | 1.13 | 297.24 | 260.83 |
| MODERATE | 82.89 | 1.87 | 671.75 | 467.66 |
| HIGH | 48.07 | 3.70 | 1,542.14 | 1,071.99 |
| VERY_HIGH | 12.41 | 10.99 | 6,058.39 | 2,613.85 |

Several consistent behavioural patterns are observed.

**Recency**

Average recency decreases as customer tiers increase. Customers in the VERY_HIGH tier made their most recent eligible purchase approximately 12 days before the reference date on average, compared with approximately 206 days for the LOW tier.

This indicates substantially higher recent purchasing activity within the highest customer tier.

**Frequency**

Average purchase frequency increases from 1.13 orders in the LOW tier to 10.99 orders in the VERY_HIGH tier.

The highest tier therefore exhibits approximately 9.73 times the average historical purchase frequency of the lowest tier.

**Monetary**

Both mean and median purchase values increase across customer tiers.

However, substantial spending variation remains within individual segments. In particular, the mean monetary value of the VERY_HIGH tier is approximately 2.32 times its median.

This suggests that high-spending observations continue to influence the segment average despite customer segmentation.

These behavioural patterns are consistent with the construction of the RFM scoring framework. They describe the characteristics of the resulting customer segments rather than providing independent evidence of predictive validity.

### 5.3 Monetary Contribution

The contribution of each customer tier to total eligible purchase value is examined below.

| Customer Tier | Customer Share | Total Monetary (£) | Monetary Share |
|---|---:|---:|---:|
| LOW | 27.94% | 360,254.21 | 4.04% |
| MODERATE | 23.44% | 683,173.34 | 7.67% |
| HIGH | 25.06% | 1,676,306.60 | 18.81% |
| VERY_HIGH | 23.56% | 6,191,673.75 | 69.48% |
| **Total** | **100.00%** | **8,911,407.90** | **100.00%** |

The results reveal substantial concentration of purchase value among higher-tier customers.

The VERY_HIGH tier accounts for only 23.56% of customers but contributes 69.48% of total eligible purchase value.

Furthermore, the HIGH and VERY_HIGH tiers collectively represent 48.62% of customers while contributing 88.29% of total purchase value.

In contrast, the remaining 51.38% of customers contribute only 11.71%.

These findings highlight the potential business importance of maintaining relationships with customers who exhibit stronger historical purchasing behaviour.

However, the observed concentration should not be interpreted as a direct confirmation of the Pareto principle, since customers are classified according to Balanced RFM Scores rather than ranked exclusively by Monetary.

### 5.4 Value Concentration Ratio

To quantify the relative purchase value of each customer segment, a descriptive metric referred to as the Value Concentration Ratio (VCR) is introduced.

The metric is defined as:

`VCR = Monetary Share / Customer Share`

Equivalently:

`VCR = Segment Mean Monetary / Overall Mean Monetary`

The interpretation is as follows:

- **VCR > 1:** The segment's average purchase value exceeds the overall customer average.
- **VCR = 1:** The segment's average purchase value equals the overall customer average.
- **VCR < 1:** The segment's average purchase value is below the overall customer average.

| Customer Tier | Customer Share | Monetary Share | VCR |
|---|---:|---:|---:|
| LOW | 27.94% | 4.04% | 0.14 |
| MODERATE | 23.44% | 7.67% | 0.33 |
| HIGH | 25.06% | 18.81% | 0.75 |
| VERY_HIGH | 23.56% | 69.48% | 2.95 |

The VERY_HIGH tier is the only segment with a VCR greater than one.

Its average purchase value is approximately 2.95 times the overall customer average, demonstrating a disproportionate contribution to total eligible purchase value.

Interestingly, the HIGH tier has a VCR below one despite its relatively strong composite scores.

This reflects both the influence of exceptionally high-spending customers on the overall mean and the fact that Balanced RFM Scores incorporate Recency and Frequency in addition to Monetary.

The findings suggest that overall purchasing behaviour and monetary contribution should be treated as related but distinct analytical dimensions.

## 6. Validation Results

Validation queries were performed to assess customer-level granularity, score completeness, score boundaries, classification consistency, and reconciliation across analytical views.

### 6.1 Customer-Level Integrity

| Validation Check | Observed Result |
|---|---:|
| Total Customer Rows | 4,338 |
| Distinct Customers | 4,338 |
| Missing Customer Identifiers | 0 |
| Missing Scores | 0 |
| Invalid Individual Score Ranges | 0 |
| Observed Customer Tiers | 4 |

Individual scores are constructed as integers between 1 and 4, while composite scores are numerical values within the same inclusive range.

The observed customer tier distributions contain all four defined classifications, with non-overlapping composite score ranges.

Additional checks are included in the validation script to examine composite score boundaries, invalid tier labels, and consistency of scoring for tied values.

### 6.2 Source-to-Segment Reconciliation

Aggregate metrics are compared across the three customer-level analytical views.

| Dataset | Customer Rows | Distinct Customers | Total Frequency | Total Monetary (£) |
|---|---:|---:|---:|---:|
| Customer RFM | 4,338 | 4,338 | 18,532 | 8,911,407.904 |
| Customer RFM Scored | 4,338 | 4,338 | 18,532 | 8,911,407.904 |
| Customer Segments | 4,338 | 4,338 | 18,532 | 8,911,407.904 |

All aggregate metrics match across the three analytical views.

The reconciliation confirms that the scoring and segmentation processes preserve customer counts, total purchase frequency, and total eligible purchase value at the aggregate level.

These results support the structural integrity of the analytical framework but do not establish its predictive effectiveness or complete customer-level equivalence.

## 7. Limitations and Next Steps

### 7.1 Individual Score Definitions

The four-level scoring scale simplifies customer comparison but inevitably results in information loss.

Customers with substantially different original RFM values may receive identical individual scores.

Alternative scoring scales and threshold methods may produce different customer rankings and segmentation outcomes.

Further analysis is required to determine whether the selected scoring methodology is sufficiently robust for specific business objectives.

### 7.2 Composite Score Definitions

The weights assigned to individual RFM scores are based on business assumptions rather than empirical optimisation.

Different weighting schemes may substantially affect customer rankings and classifications.

Sensitivity analysis should therefore be conducted to assess the stability of customer rankings under alternative weighting configurations.

### 7.3 Composite Segmentation

Customers with identical composite scores may exhibit different underlying purchasing behaviour.

For example, a recently active customer with limited historical spending may receive a similar composite score to a historically valuable customer who has not purchased recently.

Consequently, the overall customer tier should be interpreted alongside the original RFM metrics and supplementary composite scores.

### 7.4 Dynamic Thresholds

The segmentation thresholds depend on the distribution of the observed customer population.

Changes in the underlying dataset may alter the thresholds and customer classifications, even when an individual customer's purchasing behaviour remains unchanged.

The resulting customer tiers should therefore be interpreted as relative classifications.

### 7.5 Historical Data and Monetary Definition

The analysis describes purchasing behaviour within a fixed historical observation period.

It does not establish future purchasing probabilities, customer churn, or the effectiveness of potential marketing interventions.

Furthermore, Monetary represents eligible purchase value before cancellation adjustments rather than net revenue, profitability, or customer lifetime value.

### 7.6 Next Steps

The next stage will focus on a more detailed examination of customer value concentration and the robustness of the weighted scoring framework.

The planned analysis includes:

- Ranking customers directly by Monetary to examine cumulative purchase value contribution.
- Conducting Pareto analysis to determine the proportion of purchase value generated by the highest-spending customers.
- Comparing customer rankings across alternative composite scoring objectives.
- Evaluating the sensitivity of customer prioritisation to different weighting configurations.

These analyses will provide a more comprehensive understanding of customer value concentration and the practical implications of the selected RFM scoring methodology.