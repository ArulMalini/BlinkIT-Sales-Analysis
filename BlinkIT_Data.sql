------Q1 Top & Underperforming Products
SELECT
    item_type,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
    ROUND(AVG(sales)::NUMERIC, 2) AS avg_sales
FROM retail_sales
GROUP BY item_type
ORDER BY total_sales DESC;

-----Q2 Outlets to Prioritize for Improvement (CTE + Percentiles)
WITH outlet_sales AS (
    SELECT
        outlet_identifier,
        SUM(sales)::NUMERIC AS total_sales
    FROM retail_sales
    GROUP BY outlet_identifier
)
SELECT *
FROM outlet_sales
WHERE total_sales <= (
    SELECT PERCENTILE_CONT(0.25)
    WITHIN GROUP (ORDER BY total_sales)
    FROM outlet_sales
)
ORDER BY total_sales;

------Q3 Does Visibility Increase Sales?
SELECT
    CASE
        WHEN item_visibility < 0.05 THEN 'Low Visibility'
        WHEN item_visibility BETWEEN 0.05 AND 0.10 THEN 'Optimal Visibility'
        ELSE 'High Visibility'
    END AS visibility_group,
    ROUND(AVG(sales)::NUMERIC, 2) AS avg_sales
FROM retail_sales
GROUP BY visibility_group;

------Q4 High-Rating but Low-Sales Products (Promotion Targets)
SELECT *
FROM (
    SELECT
        item_identifier,
        item_type,
        sales,
        rating,
        AVG(sales) OVER (PARTITION BY item_type) AS avg_item_sales
    FROM retail_sales
) t
WHERE rating >= 4
AND sales < avg_item_sales
ORDER BY sales;

-----Q5 Outlet Age vs Sales Trend (CTE + LAG)
WITH age_sales AS (
    SELECT
        outlet_age,
        AVG(sales)::NUMERIC AS avg_sales
    FROM retail_sales
    GROUP BY outlet_age
)
SELECT
    outlet_age,
    ROUND(avg_sales, 2) AS avg_sales,
    ROUND(LAG(avg_sales) OVER (ORDER BY outlet_age), 2) AS previous_year_sales,
    ROUND(
        avg_sales - LAG(avg_sales) OVER (ORDER BY outlet_age),
        2
    ) AS growth
FROM age_sales
ORDER BY outlet_age;

----Q6 Categories with Too Many Low-Selling Items
SELECT
    item_type,
    COUNT(*) AS total_items,
    COUNT(
        CASE
            WHEN sales < (SELECT AVG(sales) FROM retail_sales)
            THEN 1
        END
    ) AS low_selling_items
FROM retail_sales
GROUP BY item_type
ORDER BY low_selling_items DESC;

-----Q7 Top 10 Outlets for Fast Revenue Growth
SELECT
    outlet_identifier,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS sales_rank
FROM retail_sales
GROUP BY outlet_identifier
ORDER BY sales_rank
LIMIT 10;

---Q8 Low-Fat vs Regular Product Performance
SELECT
    item_fat_content,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
    ROUND(AVG(sales)::NUMERIC, 2) AS avg_sales
FROM retail_sales
GROUP BY item_fat_content
ORDER BY total_sales DESC;

---Q9 Category-wise Sales Contribution

SELECT
    item_type,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
    ROUND(
        (
            100 * SUM(sales)
            / SUM(SUM(sales)) OVER ()
        )::NUMERIC,
        2
    ) AS contribution_percentage
FROM retail_sales
GROUP BY item_type
ORDER BY total_sales DESC;

--Q10 High Revenue Outlet Locations
SELECT
    outlet_location_type,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_sales
FROM retail_sales
GROUP BY outlet_location_type
HAVING SUM(sales) >
       0.15 * (SELECT SUM(sales) FROM retail_sales);

---Q11 Price Impact Analysis
SELECT
    item_identifier,
    ROUND(AVG(price_per_weight)::NUMERIC, 2) AS avg_price,
    ROUND(SUM(item_weight)::NUMERIC, 2) AS total_weight_sold,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_revenue
FROM retail_sales
GROUP BY item_identifier;

