-- CREATE DATABASE maven_toys;
-- USE maven_toys;
-- SHOW TABLES;
-- Q1. How many stores are there?
SELECT 
    COUNT(*) AS Total_Stores
FROM
    stores;

-- Q2. How many products are available?
SELECT 
    COUNT(*) AS Total_Products
FROM
    products;

-- Q3. How many product categories exist?
SELECT 
    COUNT(DISTINCT Product_Category)
FROM
    products;

-- Q4. Total Inventory
SELECT 
    SUM(Stock_On_Hand) AS Total_Inventory
FROM
    inventory;


-- Q5. Total Revenue
SELECT 
    SUM(sales.Units * products.Product_Price) AS Total_Revenue
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID;

-- Q6. Total Profit
SELECT 
    SUM((sales.Units * products.Product_Price) - (sales.Units * products.Product_Cost)) AS Total_Profit
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID;

-- Q7. Average Selling Price
SELECT 
    ROUND(AVG(Product_Price), 2) AS Avg_Selling_Price
FROM
    products;

-- Q8. Store with Highest Inventory
SELECT 
    stores.Store_Name,
    SUM(inventory.Stock_On_Hand) AS Total_Stock
FROM
    inventory
        JOIN
    stores ON inventory.Store_ID = stores.Store_ID
GROUP BY stores.Store_Name
ORDER BY Total_Stock DESC
LIMIT 1;

-- Q9. Product with Highest Stock
SELECT 
    products.Product_Name, SUM(inventory.Stock_On_Hand) AS Stock
FROM
    inventory
        JOIN
    products ON inventory.Product_ID = products.Product_ID
GROUP BY products.Product_Name
ORDER BY Stock DESC
LIMIT 1;

-- Q10. Category with Most Products
SELECT 
    Product_Category, COUNT(*) AS Total_Products
FROM
    products
GROUP BY Product_Category
ORDER BY Total_Products DESC;


-- Q11. Top 10 Products by Revenue
SELECT 
    products.Product_Name,
    SUM(sales.Units * products.Product_Price) AS Revenue
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY products.Product_Name
ORDER BY Revenue DESC
LIMIT 10;


-- Q12. Highest Sales Category
SELECT 
    products.Product_Category,
    SUM(sales.Units * products.Product_Price) AS Revenue
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY products.Product_Category
ORDER BY Revenue DESC;

-- Q13. Store with Highest Revenue
SELECT 
    stores.Store_Name,
    SUM(sales.Units * products.Product_Price) Revenue
FROM
    sales
        JOIN
    stores ON sales.Store_ID = stores.Store_ID
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY stores.Store_Name
ORDER BY Revenue DESC;


-- Q14. City with Highest Sales
SELECT 
    stores.Store_City,
    SUM(sales.Units * products.Product_Price) Revenue
FROM
    sales
        JOIN
    stores ON sales.Store_ID = stores.Store_ID
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY stores.Store_City
ORDER BY Revenue DESC;


-- Q15. Top 10 Best Selling Products
SELECT 
    products.Product_Name, SUM(sales.Units) Units_Sold
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY products.Product_Name
ORDER BY Units_Sold DESC
LIMIT 10;


-- Q16. Products with Highest Profit
SELECT 
    products.Product_Name,
    SUM((sales.Units * products.Product_Price) - (sales.Units * products.Product_Cost)) Profit
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY products.Product_Name
ORDER BY Profit DESC;

-- Q17. Fastest Selling Products
SELECT 
    products.Product_Name, SUM(sales.Units) Units_Sold
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY products.Product_Name
ORDER BY Units_Sold DESC;

-- Q18. High Inventory but Low Sales
SELECT 
    products.Product_Name,
    SUM(inventory.Stock_On_Hand) Stock,
    SUM(sales.Units) Sales
FROM
    inventory
        JOIN
    products ON inventory.Product_ID = products.Product_ID
        JOIN
    sales ON sales.Product_ID = products.Product_ID
GROUP BY products.Product_Name
ORDER BY Stock DESC , Sales;

-- Q19. Products to Restock First
SELECT 
    products.Product_Name, SUM(inventory.Stock_On_Hand) Stock
FROM
    inventory
        JOIN
    products ON inventory.Product_ID = products.Product_ID
GROUP BY products.Product_Name
ORDER BY Stock
LIMIT 10;


-- Q20. Categories Contributing Most Profit
SELECT 
    products.Product_Category,
    SUM((sales.Units * products.Product_Price) - (sales.Units * products.Product_Cost)) Profit
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY products.Product_Category
ORDER BY Profit DESC;

-- Q21. Products Contributing 80% Revenue (Window Function)
CREATE VIEW Revenue AS
    SELECT 
        products.Product_ID,
        products.Product_Name,
        SUM(sales.Units * products.Product_Price) AS Revenue
    FROM
        sales
            JOIN
        products ON sales.Product_ID = products.Product_ID
    GROUP BY products.Product_ID , products.Product_Name;
SELECT *
FROM
(
    SELECT
        Product_Name,
        Revenue,
        SUM(Revenue) OVER(ORDER BY Revenue DESC) AS Running_Revenue,
        SUM(Revenue) OVER() AS Total_Revenue,
        ROUND(
            SUM(Revenue) OVER(ORDER BY Revenue DESC)
            / SUM(Revenue) OVER() * 100,
            2
        ) AS Cumulative_Percentage
    FROM Revenue
) AS R
WHERE Cumulative_Percentage <= 80;


-- 22. Which products are underperforming?
SELECT 
   products.Product_ID, products.Product_Name, sum(inventory.Stock_On_Hand) as total_stock, sum(sales.Units) as total_sales
FROM
    sales
        JOIN
    products ON products.Product_ID = sales.Product_ID
        JOIN
    inventory ON sales.Product_ID = inventory.Product_ID

GROUP BY products.Product_ID,products.Product_Name
ORDER BY total_stock DESC , total_sales ASC;


-- 23. Rank all stores by revenue.
select stores.Store_Name ,sum(sales.Units*products.Product_Price) as revenue , dense_rank() over(order by sum(sales.Units*products.Product_Price) desc) as Rank_of_store  from sales join stores on stores.Store_ID=sales.Store_ID join products on products.Product_ID=sales.Product_ID group by stores.Store_Name;

-- 24. Rank stores by profit.
select stores.Store_Name ,sum(sales.Units*products.Product_Price)-sum(sales.Units*products.Product_Cost) as Profit , dense_rank() over(order by sum(sales.Units*products.Product_Price)-sum(sales.Units*products.Product_Cost) desc) as Rank_of_store  from sales join stores on stores.Store_ID=sales.Store_ID join products on products.Product_ID=sales.Product_ID group by stores.Store_Name;


-- 25. Which store has the highest average transaction value?
SELECT 
    stores.Store_Name,  ROUND(AVG(sales.Units * products.Product_Price), 2) AS Avg_Transaction_Value
 
FROM
    sales
        JOIN
    stores ON sales.Store_ID = stores.Store_ID
    JOIN products 
    ON sales.Product_ID = products.Product_ID
GROUP BY stores.Store_Name
ORDER BY Avg_Transaction_Value DESC
LIMIT 1;


-- 26. Which city performs best overall?
SELECT 
    stores.Store_City,
    SUM(sales.Units * products.Product_Price) AS revenue
FROM
    sales
        JOIN
    stores ON sales.Store_ID = stores.Store_ID
        JOIN
    products ON sales.Product_ID = products.Product_ID
GROUP BY stores.Store_City
ORDER BY revenue DESC
LIMIT 1;


-- 27. Which store sells the most units?
SELECT 
    stores.Store_Name, SUM(sales.Units) as Units
FROM
    stores
        JOIN
    sales ON stores.Store_ID = sales.Store_ID
GROUP BY stores.Store_Name
ORDER BY Units DESC
LIMIT 1;


-- 28. Which store has the lowest inventory?
SELECT 
    stores.Store_Name, SUM(inventory.Stock_On_Hand) as Stock_ON_Hand
FROM
    stores
        JOIN
    inventory ON stores.Store_ID = inventory.Store_ID
GROUP BY stores.Store_Name
ORDER BY SUM(inventory.Stock_On_Hand) asc
LIMIT 1;


-- 29. Compare sales between store locations.

SELECT 
    stores.Store_Location,
    SUM(sales.Units * products.Product_Price) AS Sales,
    CASE
        WHEN SUM(sales.Units * products.Product_Price) BETWEEN 4000 AND 12000 THEN 'Lowest Sales'
        WHEN SUM(sales.Units * products.Product_Price) BETWEEN 12001 AND 20000 THEN 'Medium Sales'
else 'Highest Sales'
   END AS Sales_Range
FROM
    sales
        JOIN
    stores ON sales.Store_ID = stores.Store_ID
        JOIN
    products ON sales.Product_ID = products.Product_ID
    group by Store_Location
;


-- 30. Which stores need inventory replenishment?
SELECT 
   stores.Store_ID, stores.Store_Name,   stores.Store_City,
    products.Product_Name,(inventory.Stock_On_Hand) as Stock_ON_Hand
FROM
    inventory
        JOIN
    stores ON stores.Store_ID = inventory.Store_ID
JOIN products 
    ON inventory.Product_ID = products.Product_ID
where Stock_On_Hand <10;


-- 31. Which stores have excess inventory?
SELECT 
   stores.Store_ID, stores.Store_Name,   stores.Store_City,
    products.Product_Name,(inventory.Stock_On_Hand) as Stock_ON_Hand
FROM
    inventory
        JOIN
    stores ON stores.Store_ID = inventory.Store_ID
JOIN products 
    ON inventory.Product_ID = products.Product_ID
where Stock_On_Hand >10;



-- 32. Which region has the highest profitability?
SELECT 
    stores.Store_City AS Region,
    SUM(sales.Units * products.Product_Price - sales.Units * products.Product_Cost) AS Profit
FROM
    sales
        JOIN
    products ON sales.Product_ID = products.Product_ID
        JOIN
    stores ON stores.Store_ID = sales.Store_ID
GROUP BY Region
ORDER BY Profit DESC
LIMIT 1;

-- 33. Which products are nearly out of stock?
SELECT 
    products.Product_ID,products.Product_Name, inventory.Stock_On_Hand
FROM
    inventory
        JOIN
    products ON products.Product_ID = inventory.Product_ID
WHERE
    Stock_On_Hand < 3 order by inventory.Stock_On_Hand asc;
    

--   34. Which category has the highest inventory value?
SELECT 
    products.Product_Category,
    SUM(inventory.Stock_On_Hand) AS inventory_value
FROM
    inventory
        JOIN
    products ON products.Product_ID = inventory.Product_ID
GROUP BY products.Product_Category
ORDER BY inventory_value DESC
LIMIT 1;


-- 35. Which stores have the highest inventory value?
SELECT 
    stores.Store_Name,
    SUM(inventory.Stock_On_Hand) AS inventory_value
FROM
    inventory
        JOIN
    stores ON stores.Store_ID = inventory.Store_ID
GROUP BY stores.Store_Name
ORDER BY inventory_value DESC
LIMIT 1;

-- 36. What is the average inventory per store?
SELECT 
    stores.Store_Name,
    round(avg(inventory.Stock_On_Hand),2) AS inventory_avg
FROM
    inventory
        JOIN
    stores ON stores.Store_ID = inventory.Store_ID
GROUP BY stores.Store_Name
ORDER BY inventory_avg DESC
;
-- 37. Rank products within each category by revenue.
select products.Product_Category ,products.Product_Name, sum(sales.Units*products.Product_Price) as revenue, dense_rank() over(partition by products.Product_Category order by sum(sales.Units*products.Product_Price)) as Rank_of_Category from sales join products on products.Product_ID=sales.Product_ID group by products.Product_Category, products.Product_Name order by revenue desc ,Rank_of_Category;


-- 38. Find the top-selling product in each store.
SELECT *
FROM (
    SELECT
        st.Store_Name,
        p.Product_Name,
        SUM(s.Units * p.Product_Price) AS Revenue,
        DENSE_RANK() OVER (
            PARTITION BY st.Store_Name
            ORDER BY SUM(s.Units * p.Product_Price) DESC
        ) AS Top_Product
    FROM sales s
    JOIN products p
        ON s.Product_ID = p.Product_ID
    JOIN stores st
        ON s.Store_ID = st.Store_ID
    GROUP BY
        st.Store_Name,
        p.Product_Name
) AS RankedProducts
WHERE Top_Product = 1;





