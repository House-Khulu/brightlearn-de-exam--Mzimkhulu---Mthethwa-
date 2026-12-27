/*=================================================
View 5 : Customers eligible for a win-back campaign
===================================================*/

CREATE OR ALTER VIEW dbo.vw_brightlearn_customer_winback_campaign
AS

SELECT
    c.customer_key,
    c.customer_first_name,
    c.customer_last_name,
    MAX(d.full_date) AS last_purchase_date

FROM dbo.dwh_dim_customer AS c

LEFT JOIN dbo.fact_sales AS f
    ON c.customer_key = f.customer_key

LEFT JOIN dbo.dwh_dim_date AS d
    ON f.transaction_date_key = d.date_key

WHERE c.customer_first_name <> 'UNKNOWN'
  AND c.customer_last_name <> 'UNKNOWN'

GROUP BY
    c.customer_key,
    c.customer_first_name,
    c.customer_last_name

HAVING MAX(d.full_date) <= '2024-04-28';
GO

-- Retrieve results from the view
SELECT *
FROM dbo.vw_brightlearn_customer_winback_campaign
ORDER BY customer_key;