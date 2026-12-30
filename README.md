# Retail Revenue & RFM Customer Analytics

### Customer Segmentation | SQL | Power BI | Business Intelligence

An end-to-end retail analytics project focused on understanding customer purchasing behaviour, identifying valuable customer segments, and analysing revenue performance using SQL and Power BI.

---

## Project Overview

Understanding customer behaviour is essential for any retail business. However, analysing transaction data alone does not always provide meaningful insights into customer loyalty, purchasing frequency, or customer value.

In this project, I analysed retail transaction data using SQL and developed an interactive Power BI dashboard to explore customer purchasing patterns, perform RFM-based segmentation, and evaluate revenue contribution across different customer segments.

The primary objective was to transform raw transactional data into actionable business insights that could help a retail business improve customer retention, identify valuable customers, and make data-driven decisions.

## Business Problem

A retail business wants to understand:

- Which customers contribute the most to overall revenue?
- Which customers are loyal and make frequent purchases?
- Which customer segments are potentially at risk of becoming inactive?
- How is revenue distributed across different customer segments?
- Which segments should the business prioritise for retention and marketing campaigns?
- How do monthly revenue and order trends change over time?

The goal was to answer these questions through SQL analysis and an interactive Power BI dashboard.

## Project Objectives

1. Clean and prepare raw retail transaction data.
2. Analyse customer purchasing behaviour.
3. Calculate Recency, Frequency, and Monetary (RFM) metrics.
4. Segment customers based on their purchasing behaviour.
5. Analyse revenue and order contribution across customer segments.
6. Identify valuable and potentially at-risk customer groups.
7. Build an interactive Power BI dashboard to communicate business insights.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| SQL | Data cleaning, transformation and analysis |
| Power BI | Interactive dashboard and visualisation |
| DAX | Calculated measures and KPIs |
| Power Query | Data preparation and transformation |
| Excel / CSV | Dataset handling |

## RFM Analysis

RFM analysis is a customer segmentation technique based on three important metrics:

**1. Recency (R)**

Measures how recently a customer made a purchase.

**2. Frequency (F)**

Measures how frequently a customer makes purchases.

**3. Monetary (M)**

Measures how much money a customer spends.

Using these three metrics, customers were grouped into behavioural segments to understand their purchasing patterns and business value.

### Customer Segments

The analysis includes the following customer segments:

| Customer Segment | Business Meaning |
|---|---|
| Champions | Recent, frequent and high-value customers |
| Loyal Customers | Customers who purchase consistently |
| Potential Loyalists | Customers with potential to become loyal |
| Occasional | Customers with less frequent purchasing behaviour |
| At Risk | Previously valuable customers who may be becoming inactive |
| Lost | Customers who have not purchased for a significant period |

## SQL Analysis

SQL was used to prepare the data and perform the core business analysis.

Key activities included:

- Data cleaning and handling inconsistencies.
- Checking missing values and duplicate records.
- Analysing customer-level transaction behaviour.
- Calculating RFM metrics.
- Creating customer segments using RFM scores.
- Calculating total revenue and total orders.
- Analysing average order value.
- Evaluating customer segment-wise revenue contribution.
- Analysing monthly revenue trends.

## Power BI Dashboard

The Power BI report is designed to provide an interactive view of retail performance and customer behaviour.

### Page 1: Executive Overview

Provides a high-level summary of overall retail performance.

**Key KPIs:**
- Total Revenue
- Total Customers
- Total Orders
- Average Order Value
- Repeat Customers

**Visualisations:**
- Monthly Revenue Trend
- Customer Segment Distribution
- Best Performing Customer Segment
- Monthly Revenue vs Orders

### Page 2: Customer Segmentation

Focuses on understanding customer distribution and the business contribution of different RFM segments.

**Key KPIs:**
- Total Customers
- Champions
- Loyal Customers
- Potential Loyalists
- At Risk Customers
- Lost Customers

**Visualisations:**
- Customer Count by Segment
- Revenue Contribution by Segment
- Segment-wise Performance Table

**Business Purpose:**

Understand which customer segments contribute most to the customer base and revenue, and identify segments that may require targeted retention strategies.

## Key Business Insights

The analysis is designed to uncover insights such as:

- Identifying customer segments that contribute significantly to overall revenue.
- Understanding the distribution of customers across different RFM segments.
- Comparing customer count and revenue contribution to identify high-value segments.
- Identifying potentially at-risk customers for targeted retention initiatives.
- Understanding monthly revenue and order trends.

*Actual findings and recommendations should be interpreted using the final dashboard results.*

## Business Recommendations

Based on the RFM segmentation framework, the business can consider the following strategies:

| Customer Segment | Suggested Strategy |
|---|---|
| Champions | Reward loyalty and offer exclusive benefits |
| Loyal Customers | Encourage repeat purchases through loyalty programmes |
| Potential Loyalists | Use personalised offers to build stronger relationships |
| Occasional | Encourage more frequent purchases through targeted campaigns |
| At Risk | Run re-engagement campaigns and personalised promotions |
| Lost | Test win-back campaigns before investing heavily in reacquisition |

## Project Limitations

- The analysis is based on transactional data and RFM-derived customer behaviour.
- Detailed demographic information such as customer age, occupation, and income is not available.
- Customer purchase behaviour is used to identify potential retention opportunities; actual reasons for customer inactivity cannot be confirmed from transaction data alone.
- The analysis is descriptive and does not establish causal relationships.

## Project Structure

Retail-RFM-Customer-Analytics/
│
├── Dashboard/
│   └── customer_rfm_analysis.pbix

│
├── Images/
│   ├── screenshot_1.png
│   ├── screenshot_2.png
│   ├── screenshot_3.png
│   ├── screenshot_4.png
│   └── screenshot_5.png
│

├── Measures/
│   └── DAX Measures
│

├── Dataset/
│   └── raw_dataset.csv
│

├── Scripts/
│   └── customer_rfm_analysis.sql
│

└── README.md

## Conclusion

This project demonstrates how SQL and Power BI can be used together to transform retail transaction data into meaningful business insights.

By combining transaction-level analysis with RFM-based customer segmentation, the project provides a structured approach to understanding customer value, purchasing behaviour, and revenue contribution.

The ultimate goal is to help retail businesses make more informed decisions around customer retention, loyalty, and revenue growth.

---

**Author:** Akash Kumar Dahare

**Tools:** SQL | Power BI | DAX | Power Query

**Project Type:** Retail Analytics | Customer Segmentation | Business Intelligence
