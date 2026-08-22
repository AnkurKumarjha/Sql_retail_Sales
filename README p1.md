# Retail Sales Analysis SQL Project

## Project Overview

**Project Title:** Retail Sales Analysis
**Level:** Beginner
**Database:** `retail`

This project demonstrates SQL skills and techniques typically used by data analysts to clean, explore, and analyze retail sales data. It covers setting up a staging environment for data cleaning, performing exploratory data analysis (EDA), and answering business questions through SQL queries. It's a solid starting point for anyone building a foundation in SQL for data analysis.

## Objectives

1. **Set up a retail sales dataset**: load raw sales data into a working table.
2. **Data cleaning**: remove duplicate records, standardize column names and data types, and remove rows with missing values.
3. **Exploratory Data Analysis (EDA)**: understand the shape and structure of the dataset.
4. **Business analysis**: answer specific business questions using SQL and derive insights.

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

Sales span **01 Jan 2022 to 31 Dec 2023**, covering **155 unique customers** across **3 product categories**.

## Project Structure

### 1. Data Cleaning

The raw `retail` table is never modified directly. All cleaning happens in staging copies so the original data stays intact:

**Step 1: Create a staging copy of the raw table**
```sql
CREATE TABLE retail_staging
LIKE retail;

INSERT INTO retail_staging
SELECT*
FROM retail;
```

**Step 2: Create a second staging table with a duplicate-flagging column**
```sql
CREATE TABLE `retail_staging2` (
  `ï»¿transactions_id` int DEFAULT NULL,
  `sale_date` text,
  `sale_time` text,
  `customer_id` int DEFAULT NULL,
  `gender` text,
  `age` int DEFAULT NULL,
  `category` text,
  `quantiy` int DEFAULT NULL,
  `price_per_unit` int DEFAULT NULL,
  `cogs` int DEFAULT NULL,
  `total_sale` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO retail_staging2
SELECT*,
	ROW_NUMBER() OVER(PARTITION BY ï»¿transactions_id,
	sale_date,
	sale_time,
	customer_id,
	gender,
	age,
	category,
	quantiy,
	price_per_unit,
	cogs,
	total_sale) AS `row_num` 
FROM retail_staging;
```

**Step 3: Identify and remove duplicate rows**
```sql
SELECT *
FROM retail_staging2
WHERE row_num>1;

DELETE
FROM retail_staging2
WHERE row_num>1;
```

**Step 4: Standardize column names**
```sql
ALTER TABLE retail_staging2
RENAME COLUMN ï»¿transactions_id TO transaction_id;

ALTER TABLE retail_staging2
RENAME COLUMN quantiy TO quantity;
```

**Step 5: Check category values, then fix the date column type**
```sql
SELECT DISTINCT category
FROM retail_staging2;

ALTER TABLE retail_staging2
MODIFY COLUMN `sale_date` DATE;
```

**Step 6: Find and remove null values**
```sql
SELECT *
FROM retail_staging2
WHERE transaction_id IS NULL
OR sale_date IS  NULL
OR  sale_time IS NULL
OR customer_id IS NULL
OR gender IS NULL
OR age IS NULL
OR category IS NULL
OR quantity IS NULL
OR cogs is NULL
OR total_sale is NULL
;

DELETE
FROM retail_staging2
WHERE transaction_id IS NULL
OR sale_date IS  NULL
OR  sale_time IS NULL
OR customer_id IS NULL
OR gender IS NULL
OR age IS NULL
OR category IS NULL
OR quantity IS NULL
OR cogs is NULL
OR total_sale is NULL;
```

**Step 7: Drop the helper column**
```sql
ALTER TABLE retail_staging2
DROP COLUMN row_num;
```

### 2. Data Exploration

```sql
-- Total number of sales
SELECT COUNT(total_sale)
FROM retail_staging2;

-- Total number of unique customers
SELECT COUNT(DISTINCT customer_id)
FROM retail_staging2;

-- Total number of unique categories
SELECT DISTINCT category
FROM retail_staging2;

SELECT COUNT(DISTINCT category)
FROM retail_staging2;
```

### 3. Business Analysis

The cleaned `retail_staging2` table is used to answer the following business questions:

**Q1. Retrieve all columns for sales made on `2022-11-05`.**
```sql
SELECT*,
     ROW_NUMBER() OVER () AS row_num
FROM retail_staging2
WHERE sale_date = '2022-11-05';
```

**Q2. Retrieve all transactions where the category is `Clothing` and quantity sold is more than 3, in November 2022.**
```sql
SELECT*,
     ROW_NUMBER() OVER () AS row_num
FROM retail_staging2
WHERE sale_date >= '2022-11-01'
	AND sale_date < '2022-12-01'
	AND category LIKE 'Clothing'
    AND quantity>3;
```

**Q3. Calculate the total sales and total number of orders for each category.**
```sql
SELECT category, SUM(total_sale), COUNT(*) AS Total_orders
FROM retail_staging2
GROUP BY category;
```

**Q4. Find the average age of customers who purchased from the `Beauty` category.**
```sql
SELECT category, ROUND(AVG(age),2) AS Avg_age
FROM retail_staging2
GROUP BY category
HAVING category LIKE 'Beauty';
```

**Q5. Find all transactions where `total_sale` is greater than 1000.**
```sql
SELECT *, ROW_NUMBER()OVER() AS row_num
FROM retail_staging2
WHERE total_sale > 1000;
```

**Q6. Find the total number of transactions made by each gender, per category.**
```sql
SELECT category, gender, COUNT(transaction_id)
FROM retail_staging2
GROUP BY 
category,
gender
ORDER BY category;
```

**Q7. Calculate the average sale for each month, and find the best-selling month in each year.**
```sql
SELECT 
	year,month, avg_sale
FROM
(SELECT 
	EXTRACT(YEAR FROM sale_date) AS year,
    EXTRACT(MONTH FROM sale_date) AS month,
    AVG(total_sale) AS avg_sale,
    RANK()OVER(PARTITION BY EXTRACT(YEAR FROM sale_date) ORDER BY AVG(total_sale) DESC) AS `ranking`
FROM retail_staging2
GROUP BY 
	year, month) as t1
WHERE `ranking` = 1;
```

**Q8. Find the top 5 customers by total sales.**
```sql
SELECT `S.NO`,customer_id,total_sales
FROM
	(SELECT
		ROW_NUMBER() OVER (ORDER BY SUM(total_sale) DESC) AS `S.No`,
		customer_id,
		SUM(total_sale) AS total_sales
	FROM retail_staging2
	GROUP BY customer_id) AS t1
WHERE `S.NO`<6;
```

**Q9. Find the number of unique customers who purchased from each category.**
```sql
SELECT category, count(distinct customer_id)
FROM retail_staging2
group by category;
```

**Q10. Group orders into shifts, Morning (< 12), Afternoon (12 to 17), Evening (> 17), and count orders per shift.**
```sql
SELECT shift, COUNT(total_sale)
FROM
(SELECT total_sale, sale_time,
	CASE 
		WHEN EXTRACT(HOUR FROM sale_time) <12 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
	END AS shift
FROM retail_staging2) as t1
GROUP BY shift;
```

## Key Findings

- **Data quality:** the raw export contained duplicate rows, an encoding artifact in the primary key column name, a misspelled `quantity` column, and a handful of missing values, all resolved during cleaning.
- **Customer demographics:** customers span a range of ages, with purchases spread across Clothing, Beauty, and Electronics.
- **High-value transactions:** a meaningful number of transactions exceed a total sale of 1,000, pointing to premium purchases worth investigating further.
- **Sales trends:** average monthly sales vary noticeably, helping surface each year's best-performing month.
- **Customer insights:** the top 5 customers by total spend and the number of unique buyers per category highlight where revenue is concentrated.

## Files in This Repo

| File | Description |
|---|---|
| `retail.csv` | Raw retail sales dataset |
| `sql_retail_sales_p1.sql` | Full SQL script: staging setup, data cleaning, EDA, and business-question queries |
| `README.md` | Project documentation (this file) |

## Tech Stack

- **SQL dialect:** MySQL
- **Techniques used:** window functions (`ROW_NUMBER`, `RANK`), subqueries, `GROUP BY` aggregations, `CASE` expressions, date/time extraction functions

## Conclusion

This project is an end-to-end introduction to SQL for data analysts, covering staging-based data cleaning, exploratory data analysis, and business-driven querying. The workflow and findings here can serve as a template for cleaning and analyzing similar transactional datasets.
