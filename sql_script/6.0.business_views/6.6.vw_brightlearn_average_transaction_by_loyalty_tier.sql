/*=================================================
View 6 : Average transaction value by loyalty tier
===================================================*/
USE [dwh_brightlearn_sales];
GO

CREATE OR ALTER VIEW dbo.vw_brightlearn_average_transaction_by_loyalty_tier
AS

WITH loyalty_tier AS (

    SELECT 
        c.customer_key,
        l.customer_loyalty_tier

    FROM dbo.dwh_dim_customer AS c

    INNER JOIN dbo.dwh_dim_loyalty_tier AS l
        ON c.loyalty_tier_key = l.loyalty_tier_key
),

average_transaction AS (

    SELECT
        lt.customer_loyalty_tier,
        AVG(f.transaction_amount) AS average_transaction_value

    FROM loyalty_tier AS lt

    INNER JOIN dbo.fact_sales AS f
        ON f.customer_key = lt.customer_key

    WHERE lt.customer_loyalty_tier <> 'UNKNOWN'

    GROUP BY
        lt.customer_loyalty_tier
)

SELECT *
FROM average_transaction;
GO


-- Retrieve results from the view
SELECT *
FROM dbo.vw_brightlearn_average_transaction_by_loyalty_tier
ORDER BY average_transaction_value DESC;