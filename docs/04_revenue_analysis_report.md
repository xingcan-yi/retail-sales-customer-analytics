# Revenue Analysis Report

## 1. Executive Summary

This report evaluates revenue performance using the validated Online Retail transaction dataset, focusing on overall transaction value, monthly revenue trends, cancellation activity, and the impact of unusually large transactions.

The analysis identifies the following key findings:

- **Net Transaction Value:** £9,769,872.054, after accounting for £896,812.49 in cancellation transactions.
- **Overall Cancellation Impact:** 8.41% of gross sales value.
- **Peak Monthly Net Transaction Value:** £1,461,756.25 in November 2011.
- **December 2011 Cancellation Impact:** 32.11%, largely driven by a single cancellation line worth £168,469.60.

A sensitivity analysis demonstrates that excluding this single cancellation line reduces December's cancellation impact from 32.11% to 5.74%.

However, the underlying transaction has not been established as erroneous and remains included in the official analysis. Additionally, December 2011 represents an incomplete reporting period, limiting direct comparisons with previous months.

## 2. Revenue KPI Overview

Revenue performance is evaluated using four key metrics:

- **Gross Sales Value:** The total value of eligible positive sales transactions before cancellation adjustments.
- **Cancellation Value:** The total value of eligible cancellation transactions, represented as a negative amount.
- **Net Transaction Value:** Gross sales value plus cancellation value, reflecting the net amount recorded in eligible transactions.
- **Cancellation Impact Percentage:** The absolute cancellation value expressed as a percentage of gross sales value.

The calculated KPIs are summarised below:

| Metric | Value |
|---|---:|
| Gross Sales Value | £10,666,684.544 |
| Cancellation Value | -£896,812.49 |
| Net Transaction Value | £9,769,872.054 |
| Cancellation Impact Percentage | 8.41% |

Cancellation transactions represent approximately **8.41% of gross sales value**, indicating a material reduction in the net value of recorded transactions.

These metrics are based on the revenue eligibility rules established during the transaction classification stage. They represent transaction-based analytical measures rather than formally recognised accounting revenue.

## 3. Monthly Revenue Analysis

Monthly net transaction values and month-over-month (MoM) growth rates were calculated to examine changes in revenue performance over time.

| Revenue Month | Net Transaction Value (£) | MoM Growth |
|---|---:|---:|
| 2010-12 | 748,957.02 | N/A |
| 2011-01 | 560,000.26 | -25.23% |
| 2011-02 | 498,062.65 | -11.06% |
| 2011-03 | 683,267.08 | +37.18% |
| 2011-04 | 493,207.121 | -27.82% |
| 2011-05 | 723,333.51 | +46.66% |
| 2011-06 | 691,123.12 | -4.45% |
| 2011-07 | 681,300.111 | -1.42% |
| 2011-08 | 704,804.63 | +3.45% |
| 2011-09 | 1,019,687.622 | +44.68% |
| 2011-10 | 1,070,704.67 | +5.00% |
| 2011-11 | 1,461,756.25 | +36.52% |
| 2011-12 | 433,668.01 | -70.33% |

![Monthly Net Transaction Value](../figures/monthly_revenue.png)

*Figure 1. Monthly net transaction value from December 2010 to December 2011. The first and last months represent incomplete reporting periods.*

### Key Observations

Net transaction value increased substantially between September and November 2011, reaching its highest observed monthly value of approximately **£1.46 million in November 2011**.

September recorded a MoM increase of 44.68%, followed by further increases of 5.00% in October and 36.52% in November.

Although December 2011 shows a 70.33% decline relative to November, this result requires careful interpretation.

The dataset does not cover the full month of December 2011. Consequently, the observed decline cannot be interpreted as an equivalent deterioration in full-month business performance.

The unusually high cancellation impact recorded during December also warrants further investigation.

## 4. Monthly Cancellation Analysis

Cancellation transactions were analysed by month to evaluate their frequency, total value, and concentration.

| Month | Cancellation Lines | Distinct Invoices | Cancellation Value (£) | Largest Cancellation (£) |
|---|---:|---:|---:|---:|
| 2010-12 | 728 | 326 | -74,789.12 | 13,541.33 |
| 2011-01 | 701 | 260 | -131,364.30 | 77,183.60 |
| 2011-02 | 475 | 219 | -25,569.24 | 5,575.28 |
| 2011-03 | 699 | 318 | -34,372.28 | 5,693.05 |
| 2011-04 | 559 | 240 | -44,601.50 | 6,539.40 |
| 2011-05 | 621 | 314 | -47,202.51 | 8,142.75 |
| 2011-06 | 711 | 329 | -70,616.78 | 38,970.00 |
| 2011-07 | 685 | 270 | -37,921.08 | 6,497.47 |
| 2011-08 | 668 | 278 | -54,333.75 | 6,721.37 |
| 2011-09 | 805 | 333 | -38,902.55 | 7,427.97 |
| 2011-10 | 1,200 | 362 | -84,274.63 | 8,322.12 |
| 2011-11 | 1,076 | 441 | -47,740.08 | 8,286.22 |
| 2011-12 | 360 | 146 | -205,124.67 | 168,469.60 |

### 4.1 December 2011 Cancellation Investigation

December 2011 recorded a total cancellation value of **-£205,124.67**, despite containing only 360 cancellation lines across 146 distinct invoices.

This contrasts with November 2011, which contained 1,076 cancellation lines but recorded a considerably smaller cancellation value of -£47,740.08.

The discrepancy suggests that December's unusually high cancellation value was driven more by the magnitude of individual transactions than by the overall number of cancellations.

To investigate this pattern, the ten largest cancellation lines in December 2011 were identified.

| Invoice Number | Description | Quantity | Unit Price (£) | Customer ID | Invoice Date | Line Amount (£) |
|---|---|---:|---:|---|---|---:|
| C581484 | PAPER CRAFT, LITTLE BIRDIE | -80,995 | 2.08 | 16446 | 2011-12-09 09:27 | -168,469.60 |
| C580605 | AMAZON FEE | -1 | 17,836.46 | NULL | 2011-12-05 11:36 | -17,836.46 |
| C580604 | AMAZON FEE | -1 | 11,586.50 | NULL | 2011-12-05 11:35 | -11,586.50 |
| C580726 | CRUK Commission | -1 | 1,100.44 | 14096 | 2011-12-05 17:17 | -1,100.44 |
| C580971 | OFFICE MUG WARMER PINK | -250 | 2.55 | 14298 | 2011-12-06 15:04 | -637.50 |
| C580702 | VINTAGE DOILY DELUXE SEWIN... | -40 | 5.95 | 17404 | 2011-12-05 16:26 | -238.00 |
| C581499 | Manual | -1 | 224.69 | 15498 | 2011-12-09 10:28 | -224.69 |
| C581228 | GUMBALL MAGAZINE RACK | -24 | 6.75 | 16019 | 2011-12-08 10:06 | -162.00 |
| C581009 | Manual | -1 | 125.00 | 16971 | 2011-12-07 09:15 | -125.00 |
| C580954 | SET3 BOOK BOX GREEN GINGH... | -25 | 3.75 | 12967 | 2011-12-06 14:19 | -93.75 |

*Table: Ten largest cancellation lines in December 2011, ranked by absolute transaction value. Some product descriptions are truncated for readability.*

The largest cancellation line is associated with invoice `C581484`, involving **80,995 units of PAPER CRAFT, LITTLE BIRDIE** at a unit price of £2.08.

The resulting cancellation value is **-£168,469.60**, representing approximately **82.13% of December's total cancellation value in absolute terms**.

This single transaction line therefore has a substantial influence on the monthly cancellation metric.

The investigation also identified records associated with `AMAZON FEE`, `CRUK Commission`, and manual adjustments. These entries suggest that cancellation-labelled transactions may include activities beyond conventional product returns.

Their exact accounting treatment remains unverified.

### 4.2 Outlier Sensitivity Analysis

A sensitivity analysis was conducted to assess how strongly December's cancellation impact depends on the largest cancellation line.

Two scenarios were compared:

- **Original Scenario:** Includes all eligible December transactions.
- **Adjusted Scenario:** Excludes the single cancellation line associated with invoice `C581484`.

The invoice was verified to contain one transaction line, ensuring that its exclusion affects only the identified record.

| Metric | Value |
|---|---:|
| Original Cancellation Value | -£205,124.67 |
| Adjusted Cancellation Value | -£36,655.07 |
| Gross Sales Value | £638,792.68 |
| Original Cancellation Impact | 32.11% |
| Adjusted Cancellation Impact | 5.74% |

Excluding the largest cancellation line reduces the cancellation impact from **32.11% to 5.74%**, a decrease of **26.37 percentage points**.

This result demonstrates that the original December cancellation impact is highly sensitive to one extreme transaction.

However, the adjusted scenario is intended only to evaluate metric sensitivity. It does not establish that the excluded transaction is invalid or should be removed from the official dataset.

The original transaction remains included in the reported net transaction value.

## 5. Validation and Limitations

### 5.1 Revenue Reconciliation

An independent revenue calculation was performed using the Staging Layer and compared with the Analytical Layer.

The Staging calculation applied the revenue eligibility rules directly to invoice numbers, quantities, and unit prices, while the Analytical Layer used the established revenue view.

| Metric | Value (£) |
|---|---:|
| Staging Net Transaction Value | 9,769,872.054 |
| Analytical Net Transaction Value | 9,769,872.054 |
| Reconciliation Difference | 0.000 |

The results confirm that the two implementations produce consistent aggregate transaction values.

However, aggregate reconciliation does not independently establish complete record-level equivalence.

### 5.2 Analytical Limitations

Several limitations should be considered when interpreting the findings.

**Incomplete Reporting Periods**

December 2010 and December 2011 represent incomplete months. Month-over-month comparisons involving these periods may therefore be misleading.

**Cancellation Interpretation**

Cancellation-labelled transactions contribute negative amounts to the analysis, but the dataset does not establish whether corresponding refunds were actually completed.

**Revenue Definition**

The reported Net Transaction Value is derived from eligible transaction records. It should not be interpreted as formally recognised financial revenue.

**Non-standard Transactions**

Some cancellation records represent fees, commissions, or manual adjustments. Their business meaning and accounting treatment require further investigation.

**Outlier Sensitivity**

The December cancellation metric is heavily influenced by one large transaction line. The sensitivity analysis quantifies this influence but does not justify removing the transaction from the official dataset.

## 6. Conclusion and Next Steps

The analysis identifies an overall net transaction value of approximately **£9.77 million**, with cancellation transactions representing 8.41% of gross sales value.

Monthly net transaction value increased substantially between September and November 2011. However, incomplete reporting periods limit comparisons involving December.

Further investigation revealed that December's unusually high cancellation impact was largely attributable to a single cancellation line worth £168,469.60.

The sensitivity analysis demonstrates the importance of examining transaction-level anomalies before interpreting aggregated business metrics.

The next stage will focus on customer-level analytics, particularly **Recency, Frequency, and Monetary (RFM) analysis**, using the validated Analytical Layer.

This will support the investigation of customer purchasing behaviour, transaction frequency, and customer value.