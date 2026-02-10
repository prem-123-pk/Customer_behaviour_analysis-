USE customer_sales_data;
CREATE SCHEMA customer_sales_data;
CREATE TABLE SALES(
	mycol INT
);
ALTER TABLE sales 
DROP column MyUnknownColumn;
SELECT * FROM sales LIMIT 5;
DROP SCHEMA sales;
USE sales;
SELECT 
	gender,SUM(purchase_amount) AS revenue
    FROM sales
    GROUP BY gender;
    
SELECT 
	customer_id,purchase_amount 
    FROM sales 
    WHERE discount_applied='Yes' AND purchase_amount >=
    (SELECT AVG(purchase_amount) FROM sales);
    
SELECT 
	item_purchased,
    ROUND(AVG(review_rating),2) AS avg_rating 
    FROM sales
    GROUP BY item_purchased 
    ORDER BY AVG(review_rating) DESC
    LIMIT 5;
    
SELECT 
	shipping_type,
    ROUND(AVG(purchase_amount),2) AS avg_purchase_amt
    FROM sales
    WHERE shipping_type IN ('Standard','Express')
    GROUP BY shipping_type;

 -- Do subscribed customers spend more? 
 -- Compare average spend and total revenue between 
 -- subscribers and non-subscribers.
 
SELECT 
	subscription_status,
    COUNT(customer_id) AS total_cx,
    ROUND(AVG(purchase_amount),2) AS avg_spend,
    ROUND(SUM(purchase_amount),2) AS total_spend
    FROM sales
	GROUP BY subscription_status
	ORDER BY avg_spend,total_spend DESC;    

-- Which 5 products have the highest percentage 
-- of purchases with discounts applied?
SELECT 
	item_purchased,
	ROUND(100* 
        SUM(CASE WHEN discount_applied = 'Yes' THEN 1 
			ELSE 0 END) 
        / COUNT(*),2
    ) AS discount_percentage
FROM sales
WHERE discount_applied ='Yes'
GROUP BY item_purchased
ORDER BY discount_percentage DESC 
LIMIT 5;
	
-- Segment customers into New, Returning, and 
-- Loyal based on their total number of previous purchases,
-- and show the count of each segment

WITH customer_type AS (
	SELECT customer_id,previous_purchases,
    CASE
		WHEN previous_purchases = 1 THEN 'New'
		WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
        ELSE 'Loyal'
        END AS CX_segment
	FROM sales
)
SELECT CX_segment,COUNT(*) AS "Number of Cx's"
FROM customer_type
GROUP BY CX_segment;

-- What are the top 3 most purchased products 
-- within each category?
WITH item_counts AS (
    SELECT 
        category,
        item_purchased,
        COUNT(customer_id) AS total_orders,
        ROW_NUMBER() OVER (
            PARTITION BY category 
            ORDER BY COUNT(customer_id) DESC
        ) AS item_rank
    FROM sales
    GROUP BY category, item_purchased
)
SELECT 
    item_rank,
    category,
    item_purchased,
    total_orders
FROM item_counts
WHERE item_rank <= 3;


-- Are customers who are repeat buyers 
-- (more than 5 previous purchases) 
-- also likely to subscribe
SELECT 
	subscription_status,
	COUNT(customer_id) AS cx_count
    FROM sales 
    WHERE previous_purchases > 5
    GROUP BY subscription_status;
    
    
SELECT * FROM sales LIMIT 5;
-- What is the revenue contribution 
-- of each age group?
SELECT
	age_group,
	SUM(purchase_amount) AS total_spent
FROM sales
GROUP BY age_group
ORDER BY total_spent DESC;

    


SELECT * FROM sales LIMIT 5;

ALTER TABLE sales
DROP COLUMN MyUnknownColumn;
DELETE MyUnknownColumn FROM sales;

ALTER USER 'root'@'localhost'
IDENTIFIED WITH mysql_native_password
BY 'Pr@m3759';

FLUSH PRIVILEGES;

