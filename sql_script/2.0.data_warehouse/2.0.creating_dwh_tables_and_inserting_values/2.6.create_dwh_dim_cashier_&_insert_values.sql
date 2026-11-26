--------------------------------------
--Checking for distinct cashier_name
--------------------------------------
  SELECT DISTINCT [cashier_name]
  FROM [stg_brightlearn_sales].[dbo].[clean_dim_cashier];
  
/* =========================================================================
   CREATE dwh_dim_cashier Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_cashier ]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier] (

        [cashier_key] INT IDENTITY (1,1) NOT NULL,
        [cashier_name] VARCHAR(250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        
        CONSTRAINT [pk_cashier] 
            PRIMARY KEY (cashier_key),
        
        CONSTRAINT [uc_cashier]
            UNIQUE (cashier_key)
    );

END;

/* ===================================================================
   INSERT INTO clean_dim_cashier (SAFE RERUN)
   1.Used the SELECT DISTINCT Clause to return only unique values
   2.Then used the WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier]
(
        [cashier_name]
)


SELECT DISTINCT 
        c.[cashier_name]

FROM [stg_brightlearn_sales].[dbo].[clean_dim_cashier] c
WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier] dwh
    WHERE c.[cashier_name] = dwh.[cashier_name]
   
);
GO

----------------------
--View dwh_dim_cashier 
----------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier];


