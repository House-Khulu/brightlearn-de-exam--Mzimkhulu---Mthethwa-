/*============================================
View 1: Top 5 best-selling products by revenue
=============================================*/

USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER VIEW dbo.vw_brightlearn_top_5_products_by_revenue
AS

SELECT TOP 5
    p.product_name,
    SUM(f.transaction_amount) AS total_revenue

FROM dbo.fact_sales AS f

LEFT JOIN dbo.dwh_dim_product AS p
    ON f.product_key = p.product_key

LEFT JOIN dbo.dwh_dim_date AS d
    ON f.transaction_date_key = d.date_key

WHERE d.full_date >= '2024-01-01'
  AND d.full_date < '2024-07-01'

GROUP BY
    p.product_name

ORDER BY
    total_revenue DESC;
GO


-- Retrieve results from the view

SELECT *
FROM dbo.vw_brightlearn_top_5_products_by_revenue
ORDER BY total_revenue DESC;
