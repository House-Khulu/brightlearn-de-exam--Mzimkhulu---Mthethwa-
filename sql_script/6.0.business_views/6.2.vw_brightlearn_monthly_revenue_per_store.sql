/*================================
View 2 : Monthly revenue per store
==================================*/
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER VIEW dbo.vw_brightlearn_monthly_revenue_per_store
AS

SELECT 
    s.store_name,
    d.month,
    d.month_name,
    SUM(f.transaction_amount) AS total_revenue_per_store

FROM dbo.fact_sales AS f

LEFT JOIN dbo.dwh_dim_store AS s
    ON f.store_key = s.store_key

LEFT JOIN dbo.dwh_dim_date AS d
    ON f.transaction_date_key = d.date_key

WHERE d.full_date >= '2024-01-01'
  AND d.full_date < '2024-07-01'

GROUP BY
    s.store_name,
    d.month,
    d.month_name;
GO

-- Retrieve results from the view

SELECT *
FROM dbo.vw_brightlearn_monthly_revenue_per_store
ORDER BY
    month,
    total_revenue_per_store DESC;