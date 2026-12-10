------------------------------------------
--Checking for distinct clean_dim_customer
------------------------------------------

SELECT DISTINCT
      [customer_first_name],
      [customer_last_name],
      [customer_email],
      [customer_phone],
      [customer_city],
      [customer_province],
      [customer_loyalty_tier]
  FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer]

/* =========================================================================
   CREATE dwh_dim_customer Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_customer]','U') IS NULL
BEGIN

     CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] (
      
        [customer_key] INT IDENTITY(1,1) NOT NULL,
        [city_key] INT,
	    [province_key] INT,
        [loyalty_tier_key] INT, 
        [email_key] INT,
        [customer_first_name] VARCHAR(250),
        [customer_last_name] VARCHAR(250),
        [customer_phone] VARCHAR(50),
<<<<<<< HEAD
        [customer_since] DATE,
=======
        [customer_since_date_key] INT,
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)
        [customer_since_status] VARCHAR (50),
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE(),

        CONSTRAINT [pk_dim_customer]
             PRIMARY KEY (customer_key),
        
        CONSTRAINT [uc_customer]
            UNIQUE (customer_phone)

    
)
END;


/* ================================================================================================
   INSERT INTO dwh_dim_customer (SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */   
        

WITH customer_cte AS (

    SELECT DISTINCT
    e.[email_key],
    l.[loyalty_tier_key],
    c.[city_key],
    p.[province_key],
    s.[customer_first_name],
    s.[customer_last_name],

<<<<<<< HEAD
    COALESCE(FORMAT(TRY_CONVERT(BIGINT, s.[customer_phone]), '0## ### ####'),'UNKNOWN') AS customer_phone, 

    CASE
        WHEN s.customer_since = '9999-12-31' THEN -1
=======

    CASE
        WHEN [customer_phone] = 'UNKNOWN' THEN 'UNKNOWN'
        ELSE STUFF(STUFF('0' + s.[customer_phone], 4, 0, '-'), 8, 0, '-')
        END AS customer_phone, 

    CASE
        WHEN s.[customer_since] = '9999-12-31' THEN -1
>>>>>>> 6a40acf (1. I altered stg_dim_customer sql script and introduced FOUR CTEs to get rid of NULL values that were duplicating data and causing further duplication when loading the FACT table.)
        ELSE d.date_key
    END AS customer_since_date_key,

    s.[customer_since_status]

FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer] AS s

LEFT JOIN [dwh_brightlearn_sales].[dbo].[dim_date] AS d
    ON s.customer_since = d.full_date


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


-----------------------
--View dwh_dim_customer
-----------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_customer];





