/*======================================
View 3 : Month-over-month revenue growth
=======================================*/
USE [dwh_brightlearn_sales];
GO


CREATE OR ALTER VIEW dbo.vw_brightlearn_monthly_revenue_growth
AS

WITH monthly_revenue AS (

    SELECT 
        d.month,
        d.month_name,
        SUM(f.transaction_amount) AS revenue

    FROM dbo.fact_sales AS f

    LEFT JOIN dbo.dwh_dim_date AS d
        ON f.transaction_date_key = d.date_key

    WHERE d.full_date >= '2024-01-01'
      AND d.full_date < '2024-07-01'

    GROUP BY
        d.month,
        d.month_name
),

previous AS (

    SELECT 
        month,
        month_name,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS previous_revenue

    FROM monthly_revenue
)

SELECT 
    month,
    month_name,
    revenue,
    previous_revenue,

    CAST(
        100.0 * (revenue - previous_revenue)
        / NULLIF(previous_revenue, 0)
        AS DECIMAL(5,2)
    ) AS growth_percentage,

    CASE 
        WHEN previous_revenue IS NULL THEN 'First Month'
        WHEN revenue > previous_revenue THEN 'Growth'
        WHEN revenue < previous_revenue THEN 'Decline'
        ELSE 'Flat'
    END AS trend_label

FROM previous;
GO


-- Retrieve results from the view
SELECT *
FROM dbo.vw_brightlearn_monthly_revenue_growth
ORDER BY month;