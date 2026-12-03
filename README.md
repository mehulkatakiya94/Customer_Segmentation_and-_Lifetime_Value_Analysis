# Customer Segmentation & Lifetime Value Analysis | SQL & Excel

## Project Overview

This project focuses on analyzing customer purchasing behavior, identifying valuable customer segments, and estimating Customer Lifetime Value (CLV) using MySQL and Microsoft Excel.

The primary objective is to understand customer behavior through **RFM Analysis (Recency, Frequency, Monetary)**, segment customers based on their purchasing patterns, identify customers at risk, and estimate their future value to the business.

SQL is used for data cleaning, data validation, relational database management, customer analysis, and segmentation. Microsoft Excel is used to organize the analysis results and create an interactive dashboard for visualizing customer insights.

## Project Objectives

- Analyze customer purchasing behavior.
- Perform RFM (Recency, Frequency, Monetary) analysis.
- Calculate customer purchase frequency and monetary value.
- Estimate 12-month Customer Lifetime Value (CLV).
- Identify high-value and low-value customer segments.
- Identify customers who may be at risk of churn.
- Analyze customer demographics and acquisition channels.
- Visualize customer segmentation and business performance through an Excel dashboard.

## Tools & Technologies

- **MySQL** – Database management and SQL analysis.
- **Microsoft Excel 2021** – Data analysis and dashboard development.
- SQL Queries – Data extraction and transformation.
- Window Functions – RFM scoring using NTILE().
- Joins – Combining relational tables.
- Pivot Tables – Customer data summarization.
- Pivot Charts – Data visualization.
- Excel Formulas – Calculations and analysis.

## Dataset Description

The project uses a relational database consisting of four main tables.

| Table | Records | Description |
|---|---:|---|
| Customers | 250 | Customer information and demographics |
| Products | 25 | Product details and pricing |
| Orders | 1,385 | Customer order transactions |
| OrderItems | 2,421 | Individual products purchased in orders |

### Database Schema

**1. Customers**
- customer_id
- customer_name
- email
- gender
- age
- city
- state
- signup_date
- acquisition_channel

**2. Products**
- product_id
- product_name
- category
- unit_price
- unit_cost

**3. Orders**
- order_id
- customer_id
- order_date
- order_status
- payment_method
- subtotal
- discount_amount
- shipping_cost
- total_amount

**4. OrderItems**
- order_item_id
- order_id
- product_id
- quantity
- unit_price
- line_total

## Project Workflow

### 1. Database Creation and Data Import

- Created a MySQL database named `customer_analysis`.
- Imported four relational tables into MySQL.
- Examined the structure and records of each table.
- Established relationships between tables.

### 2. Data Cleaning and Validation Using SQL

Performed data quality checks to ensure data accuracy and consistency.

- Checked total record counts in all tables.
- Identified NULL values.
- Checked duplicate primary key records.
- Identified invalid customer ages.
- Checked incorrect product prices.
- Corrected column names affected by UTF-8 BOM encoding.
- Created primary key constraints.
- Established foreign key relationships between tables.

### 3. Data Preparation

Created a `valid_orders` SQL view to exclude cancelled and returned orders from customer purchase analysis.

Created an `Analysis` table to store customer-level analytical metrics.

### 4. Customer Analysis Using SQL

Calculated the following metrics for each customer:

| Metric | Description |
|---|---|
| Recency | Days since the customer's last purchase |
| Frequency | Total number of valid orders placed |
| Monetary Value | Total amount spent by the customer |
| Average Order Value | Average spending per order |
| Tenure | Number of days since customer signup |
| Estimated 12M CLV | Estimated customer lifetime value over 12 months |

### 5. RFM Analysis

Implemented RFM analysis to understand customer purchasing behavior.

**Recency (R):**
Measures how recently a customer made a purchase. A higher score represents a more recent buyer.

**Frequency (F):**
Measures how frequently a customer places orders. A higher score represents more frequent purchases.

**Monetary (M):**
Measures how much money a customer spends. A higher score represents higher spending.

Used SQL `NTILE(5)` window functions to assign scores from 1 to 5 for each RFM metric.

Combined the three scores to generate an RFM score for every customer.

### 6. Customer Segmentation

Segmented customers using SQL CASE statements based on their RFM scores.

The project identifies the following customer segments:

| Customer Segment | Description |
|---|---|
| Champions | Recent, frequent, and high-spending customers |
| Loyal Customers | Customers with consistent purchasing behavior |
| New / Promising | Recent customers with growth potential |
| At Risk | Customers showing declining purchasing activity |
| Cannot Lose Them | Previously frequent customers who have not purchased recently |
| Lost / Hibernating | Customers with low recency and frequency scores |
| Needs Attention | Customers who do not fall into the above segments |

### 7. Excel Analysis and Dashboard Development

Exported the customer-level analysis into Microsoft Excel for further analysis and visualization.

Created Pivot Tables and an interactive dashboard to summarize customer-related metrics.

The Excel workbook includes:

- Customer-level analysis.
- Customer segmentation.
- RFM scores.
- Estimated 12-month CLV.
- Revenue and profit metrics.
- Profit margin percentage.
- Churn status and churn flag.
- Customer age groups.
- Customer signup month.
- Acquisition channel analysis.
- Pivot Table summaries.
- Interactive dashboard with charts.

## Key Business Applications

The analysis can help businesses:

- Identify their most valuable customers.
- Develop targeted marketing campaigns.
- Improve customer retention strategies.
- Identify customers who may stop purchasing.
- Understand customer purchasing patterns.
- Allocate marketing resources effectively.
- Focus on high-value customer acquisition.
- Improve long-term customer profitability.

## SQL Concepts Demonstrated

- CREATE DATABASE and CREATE TABLE
- SELECT, WHERE, GROUP BY and HAVING
- Aggregate Functions (COUNT, SUM, AVG, MIN, MAX)
- JOIN Operations
- Subqueries
- CASE Statements
- UPDATE Statements
- CREATE VIEW
- Primary Key and Foreign Key Constraints
- Data Cleaning and Validation
- DATEDIFF()
- NTILE() Window Function
- CONCAT()
- GREATEST()

## Project Files

| File Name | Description |
|---|---|
| Customer_Segmentation_Analysis_SQL.sql | SQL script containing database creation, data validation, RFM analysis, CLV calculation, and customer segmentation |
| Customer_Segmentation_and_Lifetime_Value_Analysis.xlsm | Excel workbook containing customer analysis, Pivot Tables, and dashboard |

## Conclusion

This project demonstrates how SQL and Excel can be combined to perform customer analytics and generate meaningful business insights.

By implementing RFM analysis, customer segmentation, and Customer Lifetime Value estimation, the project provides a structured approach to understanding customer behavior and identifying valuable customer groups.

Through this project, I gained practical experience in relational database management, advanced SQL queries, analytical calculations, customer segmentation, and Excel dashboard development.

---

**Project Category:** Data Analytics | Customer Analytics | Business Intelligence

**Technologies:** MySQL | Microsoft Excel

**Developed by:** Mehul Katakiya
