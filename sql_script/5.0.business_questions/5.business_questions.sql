USE [dwh_brightlearn_sales];
GO

/*=========================================================================================
1. What were the TOP 5 best-selling products by total revenue between January and June 2024
==========================================================================================*/
SELECT TOP 5
    p.product_name,
    SUM(f.transaction_amount) AS total_revenue

FROM [dwh_brightlearn_sales].[dbo].[fact_sales] AS f

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_product] AS p
    ON f.product_key = p.product_key

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_date] AS d
    ON f.transaction_date_key = d.date_key

WHERE d.full_date >= '2024-01-01'
  AND d.full_date < '2024-07-01'

GROUP BY
    p.product_name

ORDER BY
    total_revenue DESC;


/*==============================================================================================
2. What was the total revenue per store, broken down by month, for the January-June 2024 period
===============================================================================================*/
SELECT 
    s.store_name,
    d.month,
    d.month_name,
    SUM(f.transaction_amount) AS total_revenue_per_store

FROM [dwh_brightlearn_sales].[dbo].[fact_sales] AS f

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_store] AS s
    ON f.store_key = s.store_key

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_date] AS d
    ON f.transaction_date_key = d.date_key

WHERE d.full_date >= '2024-01-01'
  AND d.full_date < '2024-07-01'

GROUP BY
    s.store_name,
    d.month,
    d.month_name

ORDER BY
    d.month,
    total_revenue_per_store DESC;

/*=============================================================================
3. What is the month-over-month revenue growth rate across all stores combined?
==============================================================================*/

------------------------------------------
-- CTE 1. To calculate the Monthly Revenue
------------------------------------------
WITH monthly_revenue AS (

SELECT 
    d.month,
    d.month_name,
    SUM(f.transaction_amount) AS revenue

FROM [dwh_brightlearn_sales].[dbo].[fact_sales] AS f

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_store] AS s
    ON f.store_key = s.store_key

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_date] AS d
    ON f.transaction_date_key = d.date_key

GROUP BY
    d.month,
    d.month_name

),

-------------------------------------------
-- CTE 2. To calcualte the Previous Revenue
-------------------------------------------
previous AS (

SELECT 
    month,
    month_name,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS previous_revenue
FROM monthly_revenue

)

-----------------------------------------
-- Main Query Sums up everything together
-----------------------------------------

SELECT 
    month,
    month_name,
    revenue,
    previous_revenue,
    CAST(100 * (revenue - previous_revenue) / NULLIF (previous_revenue, 0) AS DECIMAL(5,2)) 
    AS growth_percentage,

CASE 
    WHEN previous_revenue IS NULL THEN 'First Month'
    WHEN revenue > previous_revenue THEN 'Growth'
    WHEN revenue < previous_revenue THEN 'Decline'
    ELSE 'Flat'
    END AS trend_label

FROM previous
ORDER BY month;

/*======================================================================================
4. Who are the top 10 loyalty customers ranked by total spend over the reporting period?
======================================================================================*/

SELECT TOP 10
    c.customer_key,
    c.customer_first_name,
    c.customer_last_name,
    SUM(f.transaction_amount) AS total_spend,
    RANK() OVER (ORDER BY SUM(f.transaction_amount) DESC) AS ranked_customers

FROM [dwh_brightlearn_sales].[dbo].[fact_sales] AS f

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] AS c
    ON f.customer_key = c.customer_key

WHERE c.customer_first_name <> 'UNKNOWN'
AND c.customer_last_name <> 'UNKNOWN'

GROUP BY 
    c.customer_first_name,
    c.customer_last_name,
    c.customer_key;

/*==================================================================================
5. Which registered loyalty customers have not made a purchase since 28 April 2024?
These customers must be flagged for a targeted win-back campaign.
===================================================================================*/
SELECT
    c.customer_key,
    c.customer_first_name,
    c.customer_last_name,
    MAX(d.full_date) AS last_purchase_date

FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] AS c

LEFT JOIN [dwh_brightlearn_sales].[dbo].[fact_sales] AS f
    ON c.customer_key = f.customer_key

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_date] AS d
    ON f.transaction_date_key = d.date_key

WHERE c.customer_first_name <> 'UNKNOWN'
AND c.customer_last_name <> 'UNKNOWN'

GROUP BY
    c.customer_key,
    c.customer_first_name,
    c.customer_last_name

HAVING MAX(d.full_date) <= '2024-04-28'

ORDER BY c.customer_key;

/*=========================================================================================
Insight:
Returns zero rows. It means no identifiable customer meets the specified win-back criteria.
==========================================================================================*/


/*====================================================================================================
6. What is the average transaction value broken down by customer loyalty tier (Bronze, Silver, Gold)?
=====================================================================================================*/

WITH loyalty_tier AS (

    SELECT 
        c.customer_key,
        l.customer_loyalty_tier

    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] AS c

    INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier] AS l
        ON c.loyalty_tier_key = l.loyalty_tier_key

),

average_transaction AS (

    SELECT
        lt.customer_loyalty_tier,
        AVG(f.transaction_amount) AS average_transaction_value

    FROM loyalty_tier AS lt

    INNER JOIN [dwh_brightlearn_sales].[dbo].[fact_sales] AS f
        ON f.customer_key = lt.customer_key

    WHERE lt.customer_loyalty_tier <> 'UNKNOWN'

    GROUP BY
        lt.customer_loyalty_tier
)

SELECT *
FROM average_transaction
ORDER BY average_transaction_value DESC;


/*===========================================================================================
7. What is the total quantity sold per product category, per store, for the reporting period?
============================================================================================*/
SELECT
    s.store_name,
    c.category,
    SUM(f.qty) AS total_quantity_sold

FROM [dwh_brightlearn_sales].[dbo].[fact_sales] AS f

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_product] AS p
    ON f.product_key = p.product_key

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_category] AS c
    ON p.category_key = c.category_key

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_store] AS s
    ON f.store_key = s.store_key

GROUP BY
    s.store_name,
    c.category

ORDER BY total_quantity_sold DESC;

/*=========================================================================================================
8. Based on the June 2024 inventory snapshot embedded in the source data, which store-product combinations
   currently have stock levels below their reorder threshold?
==========================================================================================================*/

SELECT 
    s.store_name,
    p.product_name,
    f.stock_on_hand,
    f.reorder_threshold

FROM [dwh_brightlearn_sales].[dbo].[fact_sales] AS f

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_store] AS s
    ON f.store_key = s.store_key

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_product] AS p
    ON f.product_key = p.product_key


INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_date] AS d
    ON f.transaction_date_key = d.date_key


WHERE d.full_date = '2024-06-30'
AND stock_on_hand < reorder_threshold;


/*==============================================================================================
Insight: 
The June 2024 inventory snapshot indicates that none of the recorded store-product combinations
had stock levels below their respective reorder thresholds.
Consequently, no immediate inventory replenishment action is indicated by the available data.
================================================================================================*/