/* =========================================================================
   Stored Procedure : ALTER FACT SALES and ADD FOREIGN KEY CONSTRAINTS
   ========================================================================= */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_add_fks_constraints_on_fact_sales]
   AS
   BEGIN
        SET NOCOUNT ON;

/*
NOTE!!
PLEASE PROCEED WITH CAUTION ON THE FOLLOWING SQL SCRIPTS - ONCE EXECUTED, YOU CANNOT TRUNCATE YOUR DIMENSION TABLES.
YOU WILL HAVE TO FIRSTLY "DROP CONSTRAINTS" OR USE THE "DELETE" TO REMOVE RECORDS FROM YOUR DIMENSION TABLES.
*/

-------------------------------------------------------------------------------
--Rerunnable ALTER TABLE FACT SALES – Add transaction_date_key as a foreign key
-------------------------------------------------------------------------------

IF NOT EXISTS (    
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_transaction_date'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[fact_sales]
    ADD 
        CONSTRAINT [fk_transaction_date]
        FOREIGN KEY (transaction_date_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_date] (date_key);
END;



-----------------------------------------------------------------------
--Rerunnable ALTER TABLE FACT SALES – Add customer_key as a foreign key
-----------------------------------------------------------------------
IF NOT EXISTS (    
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_customer'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[fact_sales]
    ADD 
        CONSTRAINT [fk_customer]
        FOREIGN KEY (customer_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] (customer_key);
END;

-----------------------------------------------------------------------
--Rerunnable ALTER TABLE FACT SALES – Add store_key as a foreign key
-----------------------------------------------------------------------
IF NOT EXISTS (    
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_store'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[fact_sales]
    ADD 
        CONSTRAINT [fk_store]
        FOREIGN KEY (store_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_store] (store_key);

END;



-----------------------------------------------------------------------
--Rerunnable ALTER TABLE FACT SALES – Add cashier_key as a foreign key
-----------------------------------------------------------------------
IF NOT EXISTS (    
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_cashier'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[fact_sales]
    ADD 
        CONSTRAINT [fk_cashier]
        FOREIGN KEY (cashier_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier](cashier_key);

END;


-----------------------------------------------------------------------
--Rerunnable ALTER TABLE FACT SALES – Add product_key as a foreign key
-----------------------------------------------------------------------
IF NOT EXISTS (    
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_product'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[fact_sales]
    ADD 
        CONSTRAINT [fk_product]
        FOREIGN KEY (product_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_product](product_key);

END;


-----------------------------------------------------------------------------
--Rerunnable ALTER TABLE FACT SALES – Add payment_method_key as a foreign key
-----------------------------------------------------------------------------
IF NOT EXISTS (    
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_payment_method'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[fact_sales]
    ADD 
        CONSTRAINT [fk_payment_method]
        FOREIGN KEY (payment_method_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_payment_method](payment_method_key);

 END;
 END;