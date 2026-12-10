--------------------------------
--Checking for distinct product
--------------------------------
 SELECT DISTINCT 
       [product_name],
       [sku]
  FROM [stg_brightlearn_sales].[dbo].[clean_dim_product];

/* =========================================================================
   CREATE dwh_dim_product Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_product]', 'U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_product] (

        [product_key] INT IDENTITY(1,1) NOT NULL,
        [category_key] INT,
	    [sub_category_key] INT,
        [supplier_key] INT,
        [product_name] VARCHAR(250) NOT NULL,
	    [sku] VARCHAR(250) NOT NULL,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

        CONSTRAINT [pk_product] 
            PRIMARY KEY (product_key),
        
        CONSTRAINT [uc_product]
            UNIQUE (product_name, sku)
    );
END;

/* ===================================================================
   INSERT INTO dwh_dim_product (SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique values
   2.INNER JOINS to Dim Category, Dim Sub Category and Dim Supplier
   3.WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */

INSERT INTO [dwh_brightlearn_sales].[dbo].[dwh_dim_product]
(
        [category_key],
        [sub_category_key],
        [supplier_key],
        [product_name],
        [sku]
)

SELECT DISTINCT
        dc.[category_key],
        ds.[sub_category_key],
        s.[supplier_key],
        c.[product_name],
        c.[sku]
       
FROM [stg_brightlearn_sales].[dbo].[clean_dim_product] AS c

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_category] AS dc 
    ON c.[category] = dc.[category]


INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_sub_category] AS ds 
    ON c.[sub_category] = ds.[sub_category]


INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_supplier] AS s 
    ON c.[supplier] = s.[supplier]


WHERE NOT EXISTS
(
    SELECT 1
    FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_product] dwh
    WHERE dwh.[product_name] = c.[product_name]
      AND dwh.[sku] = c.[sku]
  
);


-----------------------
--View dwh_dim_product
-----------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[dwh_dim_product];



