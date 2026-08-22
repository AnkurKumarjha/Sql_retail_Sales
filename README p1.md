# Retail Sales Analysis SQL Project

## Project Overview

**Project Title:** Retail Sales Analysis
**Level:** Beginner
**Database:** `retail`

This project demonstrates SQL skills and techniques typically used by data analysts to clean, explore, and analyze retail sales data. It covers setting up a staging environment for data cleaning, performing exploratory data analysis (EDA), and answering business questions through SQL queries. It's a solid starting point for anyone building a foundation in SQL for data analysis.

## Objectives

1. **Set up a retail sales dataset** — load raw sales data into a working table.
2. **Data cleaning** — remove duplicate records, standardize column names and data types, and remove rows with missing values.
3. **Exploratory Data Analysis (EDA)** — understand the shape and structure of the dataset.
4. **Business analysis** — answer specific business questions using SQL and derive insights.

## Dataset

The raw data (`retail.csv`) contains **2,000 transaction records** across **11 columns**:

| Column | Description |
|---|---|
| `transactions_id` | Unique transaction identifier |
| `sale_date` | Date of sale |
| `sale_time` | Time of sale |
| `customer_id` | Unique customer identifier |
| `gender` | Customer gender |
| `age` | Customer age |
| `category` | Product category (Clothing, Beauty, Electronics) |
| `quantiy` *(sic)* | Quantity of items sold |
| `price_per_unit` | Price per unit |
| `cogs` | Cost of goods sold |
| `total_sale` | Total sale amount |

Sales span **01 Jan 2022 – 31 Dec 2023**, covering **155 unique customers** across **3 product categories**.

## Project Structure

### 1. Data Cleaning

The raw `retail` table is never modified directly — all cleaning happens in staging copies so the original data stays intact:

- **`retail_staging`** — an exact copy of the raw `retail` table (`CREATE TABLE ... LIKE` + `INSERT ... SELECT *`), used as a safe working copy.
- **`retail_staging2`** — a second staging table with an added `row_num` column, populated using `ROW_NUMBER() OVER (PARTITION BY ...)` across every column to flag duplicate rows.
- **Removing duplicates** — rows where `row_num > 1` are deleted.
- **Standardizing the data:**
  - Renamed the malformed `ï»¿transactions_id` column (a byte-order-mark artifact from the CSV encoding) to `transaction_id`.
  - Renamed `quantiy` to `quantity`.
  - Converted `sale_date` from text to a proper `DATE` type.
- **Handling nulls** — checked for and deleted rows with `NULL` values in any key column (`transaction_id`, `sale_date`, `sale_time`, `customer_id`, `gender`, `age`, `category`, `quantity`, `cogs`, `total_sale`).
- **Dropping helper columns** — removed the temporary `row_num` column once deduplication was complete.

### 2. Data Exploration

Basic EDA queries answer:
- Total number of sales records
- Total number of unique customers
- Total number of unique product categories

### 3. Business Analysis

The cleaned `retail_staging2` table is used to answer the following business questions:

1. Retrieve all columns for sales made on `2022-11-05`.
2. Retrieve all transactions where the category is `Clothing` and quantity sold is more than 3, in November 2022.
3. Calculate the total sales and total number of orders for each category.
4. Find the average age of customers who purchased from the `Beauty` category.
5. Find all transactions where `total_sale` is greater than 1000.
6. Find the total number of transactions made by each gender, per category.
7. Calculate the average sale for each month, and find the best-selling month in each year.
8. Find the top 5 customers by total sales.
9. Find the number of unique customers who purchased from each category.
10. Group orders into shifts — Morning (`< 12`), Afternoon (`12–17`), Evening (`> 17`) — and count orders per shift.

## Key Findings

- **Data quality:** the raw export contained duplicate rows, an encoding artifact in the primary key column name, a misspelled `quantity` column, and a handful of missing values — all resolved during cleaning.
- **Customer demographics:** customers span a range of ages, with purchases spread across Clothing, Beauty, and Electronics.
- **High-value transactions:** a meaningful number of transactions exceed a total sale of 1,000, pointing to premium purchases worth investigating further.
- **Sales trends:** average monthly sales vary noticeably, helping surface each year's best-performing month.
- **Customer insights:** the top 5 customers by total spend and the number of unique buyers per category highlight where revenue is concentrated.

## Files in This Repo

| File | Description |
|---|---|
| `retail.csv` | Raw retail sales dataset |
| `sql_retail_sales_p1.sql` | Full SQL script — staging setup, data cleaning, EDA, and business-question queries |
| `README.md` | Project documentation (this file) |

## How to Use

1. Clone this repository.
2. Import `retail.csv` into a MySQL database as a table named `retail`.
3. Run `sql_retail_sales_p1.sql` top to bottom — it builds the staging tables, cleans the data, and runs the analysis queries.
4. Explore or adapt the business-question queries at the bottom of the script for your own analysis.

## Tech Stack

- **SQL dialect:** MySQL
- **Techniques used:** window functions (`ROW_NUMBER`, `RANK`), CTEs via subqueries, `GROUP BY` aggregations, `CASE` expressions, date/time extraction functions

## Conclusion

This project is an end-to-end introduction to SQL for data analysts — covering staging-based data cleaning, exploratory data analysis, and business-driven querying. The workflow and findings here can serve as a template for cleaning and analyzing similar transactional datasets.
