/*=========================================================
View 7 : Total quantity sold per product category and store
==========================================================*/
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER VIEW dbo.vw_brightlearn_quantity_sold_per_category_store
AS

SELECT
    s.store_name,
    c.category,
    SUM(f.qty) AS total_quantity_sold

FROM dbo.fact_sales AS f

INNER JOIN dbo.dwh_dim_product AS p
    ON f.product_key = p.product_key

INNER JOIN dbo.dwh_dim_category AS c
    ON p.category_key = c.category_key

INNER JOIN dbo.dwh_dim_store AS s
    ON f.store_key = s.store_key

GROUP BY
    s.store_name,
    c.category;
GO


-- Retrieve results from the view
SELECT *
FROM dbo.vw_brightlearn_quantity_sold_per_category_store
ORDER BY total_quantity_sold DESC;