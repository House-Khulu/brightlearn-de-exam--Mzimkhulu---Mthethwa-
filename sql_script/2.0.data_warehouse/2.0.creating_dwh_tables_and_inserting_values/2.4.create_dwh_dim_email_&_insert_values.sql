------------------------------------------
--Checking for distinct clean_dim_customer
------------------------------------------

SELECT DISTINCT
      [customer_email]
FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer];
 

/* ===============================================================================
   CREATE dwh_dim_email Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   =============================================================================== */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_email]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_email] (

        [email_key] INT IDENTITY(1,1) NOT NULL,
        [customer_key] INT,
        [customer_email] VARCHAR (250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE(),

        CONSTRAINT [pk_email] 
            PRIMARY KEY (email_key),
        
        CONSTRAINT [uc_email]
            UNIQUE (email_key)

    )
END;

/* ===================================================================
   INSERT INTO dwh_dim_email (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */
INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_email]
(
    customer_email
)

SELECT DISTINCT
    [customer_email]

FROM [stg_brightlearn_sales].[dbo].[clean_dim_customer] c

WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_email] dwh
    WHERE c.[customer_email] = dwh.[customer_email]
);


-----------------------
--View dwh_dim_email
-----------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_email];


