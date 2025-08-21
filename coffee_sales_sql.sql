create database coffee_shop_sales_db;
use coffee_shop_sales_db;
SELECT 
    COUNT(*)
FROM
    coffee_shop_sales;
describe coffee_shop_sales;

SET SQL_SAFE_UPDATES = 0;


-- MODIFYING THE transaction_date COLUMN 
UPDATE coffee_shop_sales 
SET 
    transaction_date = STR_TO_DATE(transaction_date, '%d-%m-%Y');

alter table coffee_shop_sales
modify column transaction_date date;

describe coffee_shop_sales;


-- MODIFYING THE transaction_time COLUMN
UPDATE coffee_shop_sales 
SET 
    transaction_time = STR_TO_DATE(transaction_time, '%H:%i:%s');

alter table coffee_shop_sales
modify column transaction_time time;

describe coffee_shop_sales;


-- CHANGING THE NAME OF ï»¿transaction_id COLUMN
SELECT 
    *
FROM
    coffee_shop_sales;
alter table coffee_shop_sales
change column ï»¿transaction_id transaction_id int;



######### BUISNESS REQUIREMENTS QUERY 

##### 1. TOTAL SALES FOR EACH RESPECTIVE MONTH
SELECT 
    ROUND(SUM(unit_price * transaction_qty), 1) AS total_sales
FROM
    coffee_shop_sales
WHERE
    MONTH(transaction_date) = 5;  -- for may month

SELECT 
    ROUND(SUM(unit_price * transaction_qty), 1) AS total_sales,
    MONTH(transaction_date) AS month_number
FROM
    coffee_shop_sales
GROUP BY MONTH(transaction_date);

##### 2. TOTAL SALES KPI - MOM DIFFERENCE AND MOM GROWTH
SELECT 
    MONTH(transaction_date) AS month,
    ROUND(SUM(unit_price * transaction_qty)) AS total_sales,
    (SUM(unit_price * transaction_qty) - LAG(SUM(unit_price * transaction_qty), 1)
    OVER (ORDER BY MONTH(transaction_date))) / LAG(SUM(unit_price * transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
FROM 
    coffee_shop_sales
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);

#### 3. TOTAL NUMBER OF ORDERS BY MONTH
SELECT 
    MONTH(transaction_date),
    COUNT(transaction_id) AS total_orders
FROM
    coffee_shop_sales
GROUP BY MONTH(transaction_date);


#### 4. TOTAL ORDERS KPI - MOM DIFFERENCE AND MOM GROWTH
SELECT 
    MONTH(transaction_date) AS month,
    ROUND(COUNT(transaction_id)) AS total_orders,
    (COUNT(transaction_id) - LAG(COUNT(transaction_id), 1) 
    OVER (ORDER BY MONTH(transaction_date))) / LAG(COUNT(transaction_id), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
FROM 
    coffee_shop_sales
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);


#### 5. TOTAL QUANTITY SOLD IN EACH MONTH
SELECT 
    MONTH(transaction_date) AS month_number,
    SUM(transaction_qty) AS Total_Quantity_Sold
FROM
    coffee_shop_sales
GROUP BY MONTH(transaction_date);


#### 6. TOTAL QUANTITY SOLD KPI - MOM DIFFERENCE AND MOM GROWTH
SELECT 
    MONTH(transaction_date) AS month_number,
    ROUND(SUM(transaction_qty)) AS total_quantity_sold,
    (SUM(transaction_qty) - LAG(SUM(transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date))) / LAG(SUM(transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
FROM 
    coffee_shop_sales
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    MONTH(transaction_date);
    
    
#### 7. CALENDAR TABLE – DAILY SALES, QUANTITY and TOTAL ORDERS
SELECT 
    CONCAT(ROUND(SUM(unit_price * transaction_qty) / 1000, 1),'K') AS total_sales,
    CONCAT(ROUND(COUNT(transaction_id) / 1000, 1),'K') AS total_orders,
    CONCAT(ROUND(SUM(transaction_qty) / 1000, 1),'K') AS total_quantity_sold
FROM 
    coffee_shop_sales
WHERE 
    transaction_date = '2023-05-18'; -- For 18 May 2023
    
    
#### 8. SALES BY WEEKDAY / WEEKEND IN EACH MONTH:
SELECT 
    CASE
        WHEN DAYOFWEEK(transaction_date) IN (1 , 7) THEN 'Weekends'
        ELSE 'weekdays'
    END AS day_type,
    MONTH(transaction_date) AS month,
    ROUND(SUM(unit_price * transaction_qty), 2) AS total_sales
FROM
    coffee_shop_sales
GROUP BY day_type , month;


#### 9. SALES BY STORE LOCATION IN EACH MONTH
SELECT 
    store_location,
    MONTH(transaction_date) AS month_number,
    ROUND(SUM(unit_price * transaction_qty), 2) AS total_sales
FROM
    coffee_shop_sales
GROUP BY store_location , month_number
ORDER BY total_sales DESC;


#### 10. SALES BY PRODUCT CATEGORY IN EACH MONTH
SELECT 
    product_category,
    MONTH(transaction_date) AS month_number,
    ROUND(SUM(unit_price * transaction_qty), 1) AS total_sales
FROM
    coffee_shop_sales
GROUP BY product_category , month_number;


#### 11. SALES BY PRODUCTS (TOP 10)
SELECT 
    product_type,
    MONTH(transaction_date) AS month_number,
    ROUND(SUM(unit_price * transaction_qty), 1) AS total_sales
FROM
    coffee_shop_sales
GROUP BY product_type , month_number
ORDER BY SUM(unit_price * transaction_qty) DESC
LIMIT 10;


#### 12. SALES BY DAY | HOUR
SELECT 
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales,
    SUM(transaction_qty) AS Total_Quantity,
    COUNT(*) AS Total_Orders
FROM 
    coffee_shop_sales
WHERE 
    DAYOFWEEK(transaction_date) = 3 -- Filter for Tuesday (1 is Sunday, 2 is Monday, ..., 7 is Saturday)
    AND HOUR(transaction_time) = 8 -- Filter for hour number 8
    AND MONTH(transaction_date) = 5; -- Filter for May (month number 5)

######## 12.1 GET SALES FROM MONDAY TO SUNDAY FOR EACH MONTH
SELECT 
    MONTH(transaction_date) AS month_number,
    DAYNAME(transaction_date) as Day_Name,
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales
FROM
    coffee_shop_sales
GROUP BY Day_Name , month_number;

######## 12.2 TO GET SALES FOR ALL HOURS FOR MONTH OF MAY
SELECT 
    HOUR(transaction_time) AS Hour_of_Day,
    ROUND(SUM(unit_price * transaction_qty)) AS Total_Sales
FROM 
    coffee_shop_sales
WHERE 
    MONTH(transaction_date) = 5 -- Filter for May (month number 5)
GROUP BY 
    HOUR(transaction_time)
ORDER BY 
    HOUR(transaction_time);
    
    
#### 13. AVERAGE DAILY SALES IN EACH MONTH
SELECT 
    MONTH(transaction_date) AS month_number,
    ROUND(AVG(total_sales)) AS average_daily_sales
FROM (
    SELECT 
        transaction_date,
        SUM(unit_price * transaction_qty) AS total_sales
    FROM 
        coffee_shop_sales
    GROUP BY 
        transaction_date
) as table1
GROUP BY 
    MONTH(transaction_date)
ORDER BY 
    month_number;

######## 13.1 COMPARING DAILY SALES WITH AVERAGE SALES – IF GREATER THAN “ABOVE AVERAGE” and LESSER THAN “BELOW AVERAGE”
SELECT 
    day_of_month,
    CASE 
        WHEN total_sales > avg_sales THEN 'Above Average'
        WHEN total_sales < avg_sales THEN 'Below Average'
        ELSE 'Average'
    END AS sales_status,
    total_sales
FROM (
    SELECT 
        DAY(transaction_date) AS day_of_month,
        SUM(unit_price * transaction_qty) AS total_sales,
        AVG(SUM(unit_price * transaction_qty)) OVER () AS avg_sales
    FROM 
        coffee_shop_sales
    WHERE 
        MONTH(transaction_date) = 5  -- Filter for May
    GROUP BY 
        DAY(transaction_date)
) AS sales_data
ORDER BY 
    day_of_month;