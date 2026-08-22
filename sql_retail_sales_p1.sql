-- DATA CLEANING 

CREATE TABLE retail_staging
LIKE retail;

INSERT INTO retail_staging
SELECT*
FROM retail;

----------- DELETE DUPLICATES-------------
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

SELECT *
FROM retail_staging2
WHERE row_num>1;

DELETE
FROM retail_staging2
WHERE row_num>1;

------------ STANDARDIZE THE `DATA`----------

------------ CHANGING COLUMNNAME------------
ALTER TABLE retail_staging2
RENAME COLUMN ï»¿transactions_id TO transaction_id;

ALTER TABLE retail_staging2
RENAME COLUMN quantiy TO quantity;


------------ CHECKING FORCATEGORIES------------
SELECT DISTINCT category
FROM retail_staging2;

---------- CHANGING DATEFORMAT ----------


ALTER TABLE retail_staging2
MODIFY COLUMN `sale_date` DATE;


----------- DELETING NULL ---------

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

----------- DELETING COLUMNS -----------

ALTER TABLE retail_staging2
DROP COLUMN row_num;

-- DATA EXPLORATION

-- Total number of sales:
SELECT COUNT(total_sale)
FROM retail_staging2;

-- Total number of unique customers
SELECT COUNT(DISTINCT customer_id)
FROM retail_staging2;

-- Total number of unique categories we have
SELECT DISTINCT category
FROM retail_staging2;

SELECT COUNT(DISTINCT category)
FROM retail_staging2;

-- Data Analysis & Business Key Problems & Answers

-- Q.1 Write a SQL query to retrieve all columns for sales made on '2022-11-05'

SELECT*,
     ROW_NUMBER() OVER () AS row_num
FROM retail_staging2
WHERE sale_date = '2022-11-05';

-- Q.2 Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 3 in the month of Nov-2022

SELECT*,
     ROW_NUMBER() OVER () AS row_num
FROM retail_staging2
WHERE sale_date >= '2022-11-01'
	AND sale_date < '2022-12-01'
	AND category LIKE 'Clothing'
    AND quantity>3;

-- Q.3 Write a SQL query to calculate the total sales (total_sale) and total orders for each category.

SELECT category, SUM(total_sale), COUNT(*) AS Total_orders
FROM retail_staging2
GROUP BY category;

-- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.

SELECT category, ROUND(AVG(age),2) AS Avg_age
FROM retail_staging2
GROUP BY category
HAVING category LIKE 'Beauty';

-- Q.5 Write a SQL query to find all transactions where the total_sale is greater than 1000.

SELECT *, ROW_NUMBER()OVER() AS row_num
FROM retail_staging2
WHERE total_sale > 1000;

-- Q.6 Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.

SELECT category, gender, COUNT(transaction_id)
FROM retail_staging2
GROUP BY 
category,
gender
ORDER BY category;

-- Q.7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year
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

-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales
SELECT `S.NO`,customer_id,total_sales
FROM
	(SELECT
		ROW_NUMBER() OVER (ORDER BY SUM(total_sale) DESC) AS `S.No`,
		customer_id,
		SUM(total_sale) AS total_sales
	FROM retail_staging2
	GROUP BY customer_id) AS t1
WHERE `S.NO`<6;

-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category.

SELECT category, count(distinct customer_id)
FROM retail_staging2
group by category;

-- Q.10 Write a SQL query to create each shift and number of orders (Example Morning <= 12, Afternoon Between 12 & 17, Evening >17)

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
