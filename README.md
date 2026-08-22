# Olist E-Commerce Data Analysis

## Project Overview

This project analyzes the Olist Brazilian E-Commerce dataset to explore sales performance, customer behavior, product performance, seller performance, and overall business trends.

The analysis was conducted using **SQL in Google BigQuery**, followed by **Tableau dashboards** to present selected findings through interactive visualizations.

The project demonstrates an end-to-end data analytics workflow:

**Data Exploration → SQL Analysis → Dashboard Queries → Tableau Visualization**

---

## Objective

The objective of this project is to explore the Olist e-commerce dataset and identify meaningful patterns across different areas of the business, including:

* Order trends
* Sales performance
* Customer behavior
* Product performance
* Seller performance

The analysis was then used to develop Tableau dashboards that provide a visual overview of selected business metrics and findings.

---

## Dataset

The project uses the **Olist Brazilian E-Commerce Public Dataset**, which contains information about orders placed on the Olist e-commerce platform in Brazil.

The dataset includes information related to:

* Customers
* Orders
* Order items
* Payments
* Reviews
* Products
* Sellers
* Product categories

The dataset was loaded into **Google BigQuery** for SQL-based exploration and analysis.

---

## Tools & Technologies

* **SQL** — Data exploration, transformation, aggregation, and analysis
* **Google BigQuery** — Data storage and SQL analysis
* **Tableau Desktop** — Data visualization and dashboard development
* **VS Code** — SQL query organization and project file management

---

## Analysis Workflow

The SQL analysis was organized into the following stages:

```text
DATASET
   ↓
01 Data Exploration
   ↓
02 Order Trends
   ↓
03 Sales Analysis
   ↓
04 Customer Analysis
   ↓
05 Product Analysis
   ↓
06 Seller Analysis
   ↓
07 Dashboard Queries
   ↓
TABLEAU DASHBOARD
```

### 01 — Data Exploration

Initial exploration of the available tables, records, fields, data types, and overall dataset structure.

### 02 — Order Trends

Analysis of order activity and trends over time.

### 03 — Sales Analysis

Analysis of sales and revenue performance across relevant dimensions.

### 04 — Customer Analysis

Analysis of customer-related patterns and purchasing behavior.

### 05 — Product Analysis

Analysis of product categories and product-level performance.

### 06 — Seller Analysis

Analysis of seller performance and seller-level patterns.

### 07 — Dashboard Queries

SQL queries were created to generate the specific datasets required for the Tableau dashboards.

---

## Tableau Dashboard

The Tableau dashboards were built using selected datasets generated from the BigQuery analysis.

### Executive Overview

Provides a high-level view of overall business performance through:

* KPI metrics
* Monthly revenue trends
* Category revenue
* State-level performance

### Customer Analysis

Focuses on customer-related performance through:

* Customer type
* Customer revenue
* State and city analysis

### Product Analysis

Focuses on product and category performance through:

* Category revenue
* Category efficiency

### Seller Analysis

Examines seller performance through:

* Seller segmentation
* Top seller performance
* Seller concentration

---

## Dashboard Preview

### Executive Overview

![Executive Overview](Screenshots/executive_overview.png)

### Customer Analysis

![Customer Analysis](Screenshots/customer_analysis.png)

### Product Analysis

![Product Analysis](Screenshots/product_analysis.png)

### Seller Analysis

![Seller Analysis](Screenshots/seller_analysis.png)

---

## Project Structure

```text
Olist_Ecommerce_Data_Analysis
│
├── README.md
│
├── SQL
│   ├── 01 Data Exploration
│   ├── 02 Order Trends
│   ├── 03 Sales Analysis
│   ├── 04 Customer Analysis
│   ├── 05 Product Analysis
│   ├── 06 Seller Analysis
│   └── 07 dashboard_queries
│
├── Tableau
│   └── Olist_Ecommerce_Analysis.twbx
│
├── Data
│   └── Tableau data files
│
└── Screenshots
    ├── executive_overview.png
    ├── customer_analysis.png
    ├── product_analysis.png
    └── seller_analysis.png
```

---

## Key Skills Demonstrated

This project demonstrates practical experience with:

* SQL querying
* Data exploration
* Data aggregation
* Joins
* Filtering and grouping
* Business analysis
* KPI development
* Data visualization
* Dashboard design
* Translating analytical results into business insights

---

## How to Reproduce the Analysis

1. Load the Olist dataset into Google BigQuery.
2. Use the SQL queries provided in the `SQL` folder to reproduce the analysis.
3. Run the queries according to the analysis workflow.
4. Use the queries in `07 dashboard_queries` to generate the datasets used for Tableau.
5. Open the Tableau workbook in the `Tableau` folder to explore the dashboards.

---

## Author

**Rit Sanchita**

Data Analytics Portfolio Project
