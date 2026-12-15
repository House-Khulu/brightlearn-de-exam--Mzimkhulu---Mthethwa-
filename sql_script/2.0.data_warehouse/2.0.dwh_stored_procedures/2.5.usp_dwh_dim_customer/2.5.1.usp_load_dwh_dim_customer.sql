/* =======================================================================================
   Stored Procedure : Load Data into the dwh_dim_customer INSERT NEW DISTINCT RECORDS ONLY
   ======================================================================================= */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_load_dwh_dim_customer]
   AS
   BEGIN
        SET NOCOUNT ON;

/* ====================================================================
   INSERT INTO dwh_dim_customer (SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.WHERE NOT EXISTS clause to avoid data duplication
   3.STUFF FUNCTION to format the customer_phone
   =================================================================== */   
        

WITH customer_cte AS (

    SELECT DISTINCT
    e.[email_key],
    l.[loyalty_tier_key],
    c.[city_key],
    p.[province_key],
    s.[customer_first_name],
    s.[customer_last_name],


    CASE
        WHEN [customer_phone] = 'UNKNOWN' THEN 'UNKNOWN'
        ELSE STUFF(STUFF('0' + s.[customer_phone], 4, 0, '-'), 8, 0, '-')
        END AS customer_phone, 

    CASE
        WHEN s.[customer_since] = '9999-12-31' THEN 99991231
        ELSE d.date_key
    END AS customer_since_date_key,

    s.[customer_since_status]

FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer] AS s


LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_date] AS d
    ON s.[customer_since] = d.[full_date]


INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_email] AS e
    ON s.[customer_email] = e.[customer_email] 


INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier] AS l
    ON s.[customer_loyalty_tier] = l.[customer_loyalty_tier]


INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_city] AS c
    ON s.[customer_city] = c.[customer_city]


INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_province] AS p
    ON s.[customer_province] = p.[customer_province]

)


INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_customer]
(   

    [email_key],
    [loyalty_tier_key],
    [city_key],
    [province_key],
    [customer_first_name],
    [customer_last_name],
    [customer_phone],
    [customer_since_date_key],
    [customer_since_status]
)

SELECT * FROM customer_cte cc

WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] dwh
    WHERE dwh.[customer_first_name] = cc.[customer_first_name]
    AND dwh.[customer_last_name] = cc.[customer_last_name]
    AND dwh.[customer_phone] = cc.customer_phone
);

END;
GO

