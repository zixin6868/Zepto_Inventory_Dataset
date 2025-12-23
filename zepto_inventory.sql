DROP TABLE zepto;

--Check count of row
SELECT COUNT(*) FROM ZEPTO;

--Display the first 10 rows of dataset
SELECT * FROM ZEPTO
FETCH FIRST 10 ROWS ONLY;

--data cleaning--
--Change the variables name
ALTER TABLE zepto
RENAME COLUMN name TO product_name;
ALTER TABLE zepto
RENAME COLUMN discountpercent TO discount_percent;
ALTER TABLE zepto
RENAME COLUMN availablequantity TO available_quantity;
ALTER TABLE zepto
RENAME COLUMN discountedsellingprice TO discounted_selling_price;
ALTER TABLE zepto
RENAME COLUMN weightingms TO weight_in_gms;
ALTER TABLE zepto
RENAME COLUMN outofstock TO out_of_stock;

--Check null values
SELECT COUNT(*) AS null_count FROM zepto
WHERE category IS NULL;

SELECT COUNT(*) AS null_count FROM zepto
WHERE product_name IS NULL;

SELECT COUNT(*) AS null_count FROM zepto
WHERE mrp IS NULL;

SELECT COUNT(*) AS null_count FROM zepto
WHERE discount_percent IS NULL;

SELECT COUNT(*) AS null_count FROM zepto
WHERE available_quantity IS NULL;

SELECT COUNT(*) AS null_count FROM zepto
WHERE discounted_selling_price IS NULL;

SELECT COUNT(*) AS null_count FROM zepto
WHERE weight_in_gms IS NULL;

SELECT COUNT(*) AS null_count FROM zepto
WHERE out_of_stock IS NULL;

SELECT COUNT(*) AS null_count FROM zepto
WHERE quantity IS NULL;

--SELECT DIFFERENT PRODUCT CATEGORIES
SELECT DISTINCT category FROM zepto
ORDER BY category ASC;

--Check is there any product name duplicate
SELECT COUNT(DISTINCT (product_name)) FROM zepto;

--Add a new column called seq_no
ALTER TABLE zepto
ADD seq_no NUMBER;

--Populate the seq_no with ascending numbers
MERGE INTO zepto z
USING (
  SELECT ROWID rid,
         ROW_NUMBER() OVER (ORDER BY ROWID) AS rn
  FROM zepto
) t
ON (z.ROWID = t.rid)
WHEN MATCHED THEN
  UPDATE SET z.seq_no = t.rn;

--Verify 
SELECT seq_no
FROM zepto
ORDER BY seq_no;

--Check which products with price = 0
SELECT * FROM zepto
WHERE mrp = 0 OR discounted_selling_price = 0;

--Delete the product with price is 0
DELETE FROM zepto
WHERE mrp = 0;

--data analysis--
-- Q1. Find the top 10 best-value products based on the discount percentage.
SELECT DISTINCT product_name,discount_percent FROM zepto
ORDER BY discount_percent DESC
FETCH FIRST 10 ROWS ONLY;

--Q2.What are the Products with High MRP but Out of Stock
SELECT DISTINCT product_name, mrp FROM zepto
WHERE out_of_stock = 'TRUE' AND mrp > 30000
ORDER BY mrp DESC;

--Q3.Calculate Estimated Revenue for each category
SELECT category, SUM(discounted_selling_price*available_quantity) AS total_price FROM zepto
GROUP BY category
ORDER BY total_price DESC;

-- Q4. Find all products where MRP is greater than ₹500 and discount is less than 10%.
SELECT DISTINCT product_name,mrp,discount_percent FROM zepto
WHERE mrp > 50000 AND discount_percent < 10
ORDER BY mrp DESC;

-- Q5. Identify the top 5 categories offering the highest average discount percentage.
SELECT DISTINCT category, ROUND(AVG(discount_percent),2) AS average_discount_percent FROM zepto
GROUP BY category
ORDER BY average_discount_percent DESC
FETCH FIRST 5 ROWS ONLY;

-- Q6. Find the price per gram for products above 100g and sort by best value.
SELECT DISTINCT product_name, weight_in_gms, Round((discounted_selling_price/weight_in_gms),2) AS average_price FROM zepto
WHERE weight_in_gms > 100
ORDER BY average_price DESC;

--Q7.Group the products into categories like Low, Medium, Bulk.
SELECT MIN(weight_in_gms), MAX(weight_in_gms) FROM zepto;
SELECT DISTINCT product_name,weight_in_gms,
CASE WHEN weight_in_gms < 1000 THEN 'Low'
     WHEN weight_in_gms BETWEEN 1000 AND 5000 THEN 'Medium'
     ELSE 'Bulk'
END AS weight_group
FROM zepto;

--Q8.What is the Total Inventory Weight Per Category 
SELECT category, SUM(weight_in_gms*available_quantity) AS total_inventory_weight FROM zepto
GROUP BY category
ORDER BY total_inventory_weight DESC;