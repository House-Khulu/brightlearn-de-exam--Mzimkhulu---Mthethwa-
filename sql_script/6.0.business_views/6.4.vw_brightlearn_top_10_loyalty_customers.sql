/*==============================================
View 4 : Top 10 loyalty customers by total spend
================================================*/
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER VIEW dbo.vw_brightlearn_top_10_loyalty_customers
AS

SELECT TOP 10
    c.customer_key,
    c.customer_first_name,
    c.customer_last_name,

    SUM(f.transaction_amount) AS total_spend,

    RANK() OVER (
        ORDER BY SUM(f.transaction_amount) DESC
    ) AS ranked_customers

FROM dbo.fact_sales AS f

LEFT JOIN dbo.dwh_dim_customer AS c
    ON f.customer_key = c.customer_key

WHERE c.customer_first_name <> 'UNKNOWN'
  AND c.customer_last_name <> 'UNKNOWN'

GROUP BY 
    c.customer_first_name,
    c.customer_last_name,
    c.customer_key

ORDER BY
    total_spend DESC;
GO


-- Retrieve results from the view

SELECT *
FROM dbo.vw_brightlearn_top_10_loyalty_customers
ORDER BY ranked_customers;