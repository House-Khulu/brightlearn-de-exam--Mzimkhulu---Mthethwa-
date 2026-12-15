/* =======================================================================
   Stored Procedure : Add Foreign Key Constraints into the dwh_dim_product
   ===================================================================== */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_add_fks_constraints_on_dwh_dim_product]
   AS
   BEGIN
        SET NOCOUNT ON;

---------------------------------------------------------------------------
--Rerunnable ALTER TABLE dwh_dim_product – Add category_key as a foreign key
---------------------------------------------------------------------------
IF NOT EXISTS (    
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_category'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_product]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_product]
    ADD 
        CONSTRAINT [fk_category]
        FOREIGN KEY (category_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_category] (category_key);
END;

---------------------------------------------------------------------------------
--Rerunnable ALTER TABLE dwh_dim_product – Add sub_category_key as a foreign key
---------------------------------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_sub_category'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_product]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_product]
    ADD 
        CONSTRAINT [fk_sub_category]
        FOREIGN KEY (sub_category_key)
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_sub_category] (sub_category_key);
END;
---------------------------------------------------------------------------------
--Rerunnable ALTER TABLE dwh_dim_product – Add supplier_key as a foreign key
---------------------------------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'fk_supplier'
      AND parent_object_id = OBJECT_ID('[dwh_brightlearn_sales].[dbo].[dwh_dim_product]')
)
BEGIN
    ALTER TABLE [dwh_brightlearn_sales].[dbo].[dwh_dim_product]
    ADD 
        CONSTRAINT [fk_supplier]
        FOREIGN KEY ([supplier_key])
        REFERENCES [dwh_brightlearn_sales].[dbo].[dwh_dim_supplier] ([supplier_key]);
END;
END;
