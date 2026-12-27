/*========================================
View 8 : Inventory below reorder threshold
=========================================*/
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER VIEW dbo.vw_brightlearn_inventory_reorder_alerts
AS

SELECT 
    s.store_name,
    p.product_name,
    f.stock_on_hand,
    f.reorder_threshold

FROM dbo.fact_sales AS f

INNER JOIN dbo.dwh_dim_store AS s
    ON f.store_key = s.store_key

INNER JOIN dbo.dwh_dim_product AS p
    ON f.product_key = p.product_key

INNER JOIN dbo.dwh_dim_date AS d
    ON f.transaction_date_key = d.date_key

WHERE d.full_date = '2024-06-30'
  AND f.stock_on_hand < f.reorder_threshold;
GO


-- Retrieve results from the view
SELECT *
FROM dbo.vw_brightlearn_inventory_reorder_alerts;