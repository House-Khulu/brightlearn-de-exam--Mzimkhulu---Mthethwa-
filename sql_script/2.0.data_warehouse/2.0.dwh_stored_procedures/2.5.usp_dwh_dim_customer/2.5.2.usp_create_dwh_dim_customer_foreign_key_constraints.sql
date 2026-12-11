/* =========================================================================
   Stored Procedure : ALTER dwh_dim_customer and ADD FOREIGN KEY CONSTRAINTS
   ========================================================================= */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_add_fks_constraints_on_dwh_dim_customer]
   AS
   BEGIN
        SET NOCOUNT ON;

/*
NOTE!!
PLEASE PROCEED WITH CAUTION ON THE FOLLOWING SQL SCRIPTS - ONCE EXECUTED, YOU CANNOT TRUNCATE YOUR DIMENSION TABLES.
YOU WILL HAVE TO FIRSTLY "DROP CONSTRAINTS" OR USE THE "DELETE" TO REMOVE RECORDS FROM YOUR DIMENSION TABLES.
*/

---------------------------------------------------------------------------
--Rerunnable ALTER TABLE dwh_dim_customer – Add email_key as a foreign key
---------------------------------------------------------------------------

IF NOT EXISTS (    
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_email'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_customer]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_customer]
    ADD 
        CONSTRAINT [fk_email]
        FOREIGN KEY (email_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_email] (email_key);
END;

---------------------------------------------------------------------------------
--Rerunnable ALTER TABLE dwh_dim_customer – Add loyalty_tier_key as a foreign key
---------------------------------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_loyalty_tier'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_customer]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_customer]
    ADD 
        CONSTRAINT [fk_loyalty_tier]
        FOREIGN KEY (loyalty_tier_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_loyalty_tier] (loyalty_tier_key);
END;


---------------------------------------------------------------------------------
--Rerunnable ALTER TABLE dwh_dim_customer – Add province_key as a foreign key
---------------------------------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_province'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_customer]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_customer]
    ADD 
        CONSTRAINT [fk_province]
        FOREIGN KEY ([province_key])
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_province] ([province_key]);
END;

---------------------------------------------------------------------------------
--Rerunnable ALTER TABLE dwh_dim_customer – Add city_key as a foreign key
---------------------------------------------------------------------------------

IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_city'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_customer]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_customer]
    ADD 
        CONSTRAINT [fk_city]
        FOREIGN KEY ([city_key])
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_city] ([city_key]);
END;

----------------------------------------------------------------------------------------
--Rerunnable ALTER TABLE dwh_dim_customer – Add customer_since_date_key as a foreign key
----------------------------------------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_customer_since_date'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_customer]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_customer]
    ADD 
        CONSTRAINT [fk_customer_since_date]
        FOREIGN KEY ([customer_since_date_key])
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_date] ([date_key]);
END;
END;
