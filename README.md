# E-Commerce SQL Analysis | Olist Brazilian Marketplace

## Project Overview
This portfolio project analyzes Brazilian e-commerce transactions using MySQL 8.0. It explores sales performance, customer purchasing behavior, payment preferences, seller performance, delivery efficiency and customer satisfaction through 16 business analyses.

## Tools and SQL Skills
- MySQL 8.0 and MySQL Workbench
- Database design, primary keys and foreign keys
- CSV import, data quality auditing and data cleaning
- Joins, aggregate functions, CASE expressions and subqueries
- Common table expressions (CTEs), window functions and date functions

## Dataset
Source: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

The source dataset contains nine tables with 1,550,921 imported records. Two additional tables were created for backup and cleaned geolocation data.

| Table | Records |
|---|---:|
| orders | 99,441 |
| customers | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| products | 32,951 |
| sellers | 3,095 |
| order_reviews | 99,224 |
| geolocation | 1,000,162 |
| product_category_translation | 71 |
| geolocation_cleaned | 720,463 |
| orders_backup | 99,441 |

## Database Design
The database contains eight primary key constraints and six foreign key constraints. Geolocation, translation and backup relationships are not enforced as foreign keys.

![Entity relationship diagram](ER_Diagram.png)

## Data Preparation
- Checked record counts, missing values, duplicates and invalid values.
- Converted order timestamps to DATETIME and blank dates to NULL.
- Preserved original orders in a backup table.
- Labeled 610 missing product categories as `unknown`.
- Treated four zero product weights and two zero installment counts as missing values.
- Created a separate deduplicated geolocation table using approximate Brazilian coordinate bounds.
- Validated referential integrity before creating foreign keys.

## Key Performance Indicators
| Metric | Result |
|---|---:|
| Total orders (all statuses) | 99,441 |
| Unique customers (all statuses) | 96,096 |
| Delivered orders | 96,478 |
| Delivered merchandise revenue | R$ 13,221,498.11 |
| Delivered freight value | R$ 2,198,275.64 |
| Delivered merchandise plus freight | R$ 15,419,773.75 |
| Average delivered order merchandise value | R$ 137.04 |
| Delivered items sold | 110,197 |
| Repeat customer rate (delivered orders) | 3.00% |
| On-time delivery rate (eligible delivered orders) | 91.89% |
| Average review score (all review records) | 4.09 / 5 |
| Order cancellation rate (all statuses) | 0.63% |

## Business Analyses
1. Overall business KPIs
2. Financial KPIs
3. Monthly revenue trends
4. Month-over-month revenue growth
5. Yearly revenue analysis
6. Comparable-period year-over-year revenue growth
7. Top 10 product categories
8. Top 10 performing sellers
9. State-wise sales analysis
10. Customer purchase behavior
11. Repeat customer analysis
12. Payment method analysis
13. Delivery performance
14. Customer satisfaction
15. Delivery impact on customer satisfaction
16. Order cancellation analysis

## Analysis Results

### Overall Business KPIs
![Business KPIs](Screenshots/01_Business_KPIs.png)

### Financial KPIs
![Financial KPIs](Screenshots/02_Financial_KPIs.png)

### Monthly Revenue Trends
![Monthly revenue](Screenshots/03_Monthly_Revenue.png)

### Top Product Categories
![Top categories](Screenshots/04_Top_Categories.png)

### State-wise Sales
![State-wise sales](Screenshots/05_State_Wise_Sales.png)

### Repeat Customers
![Repeat customers](Screenshots/06_Repeat_Customers.png)

### Delivery Performance
![Delivery performance](Screenshots/07_Delivery_Performance.png)

### Delivery and Customer Satisfaction
![Delivery satisfaction](Screenshots/08_Delivery_Satisfaction.png)

## Key Findings and Recommendations
| Finding | Recommendation |
|---|---|
| Delivered merchandise revenue reached R$ 13.22 million. | Monitor category-level sales and availability. |
| January–August 2018 revenue grew 141.13% compared with January–August 2017. | Investigate drivers of growth and seasonality. |
| Health and beauty generated R$ 1.23 million in merchandise revenue. | Evaluate inventory availability and category demand. |
| SP, RJ and MG contributed approximately 63.38% of merchandise revenue. | Evaluate regional expansion opportunities. |
| Only 3% of delivered-order customers purchased more than once during the observed period. | Test retention and loyalty initiatives. |
| Credit cards accounted for 78.46% of analyzed payment value. | Prioritize reliable payment experiences. |
| 8.11% of eligible deliveries were late. | Investigate logistics delays and carrier performance. |
| On-time orders had an average review score of 4.29 versus 2.57 for late orders. | Prioritize delivery reliability and proactive customer updates. |
| 625 orders were canceled. | Collect cancellation reasons and monitor trends. |

## Limitations
- The dataset covers a historical period; 2016 and 2018 are incomplete calendar years.
- Revenue refers to merchandise value, not profit or platform commission.
- Payment totals and merchandise-plus-freight totals differ; reconciliation is not established.
- Some order timestamps are missing or inconsistent. Delivery metrics use eligible records.
- Geolocation import warnings were not fully diagnosed. Coordinate filtering uses an approximate bounding box, not an exact national boundary.
- Some product categories have no English translation. ZIP codes are not unique in geolocation data.
- Repeat customer rates are limited to the observed dataset period.
- Delivery timing and satisfaction are associated; causation is not established.
- Some result screenshots may display only a subset of the output rows.

## Repository Structure
```text
Ecommerce-SQL-Analysis/
├── Ecommerce_SQL_Analysis.sql
├── ER_Diagram.png
├── README.md
└── Screenshots/
    ├── 01_Business_KPIs.png
    ├── 02_Financial_KPIs.png
    ├── 03_Monthly_Revenue.png
    ├── 04_Top_Categories.png
    ├── 05_State_Wise_Sales.png
    ├── 06_Repeat_Customers.png
    ├── 07_Delivery_Performance.png
    └── 08_Delivery_Satisfaction.png
```

## Reproducing the Analysis
1. Download the Olist CSV dataset from the source link above.
2. Install MySQL 8.0 and MySQL Workbench.
3. Open `Ecommerce_SQL_Analysis.sql` and review the database setup and CSV paths. Adjust paths to your local MySQL import directory.
4. Use a separate project database and execute setup, import, cleaning and analysis sections in order, checking each result before proceeding.

The analysis queries were executed during project development. The consolidated repository script was reviewed but has not yet been tested end-to-end on a fresh database.

## Conclusion
This project demonstrates a practical SQL analytics workflow from raw data preparation and relational database design to business reporting and actionable recommendations.

---

## Author

**Shaik Dariyavali**

Aspiring Data Analyst

Skills: SQL | Excel | Python | Power BI | Tableau

[GitHub Profile](https://github.com/SkDariyavali)
