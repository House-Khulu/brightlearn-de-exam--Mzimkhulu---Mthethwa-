/*=============================================================================
Dynamic Data Masking (Hiding Sensitive Information From Least Privellege Users) 
==============================================================================*/

USE [dwh_brightlearn_sales]
GO

ALTER TABLE dbo.dwh_dim_email
ALTER COLUMN customer_email
ADD MASKED WITH (FUNCTION = 'email()');

GO

ALTER TABLE dbo.dwh_dim_customer
ALTER COLUMN customer_phone
ADD MASKED WITH (FUNCTION = 'partial(0, "XXX-XXX-", 4)');

