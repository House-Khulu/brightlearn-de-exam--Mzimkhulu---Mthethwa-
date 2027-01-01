/*======================================================================
These two queries DENIES UNMASK to USERS data_analyst and data_scientist
to be able to VIEW the customer_phone and customer_email
======================================================================*/

USE [dwh_brightlearn_sales]
GO

DENY UNMASK TO data_analyst;

GO

DENY UNMASK TO data_scientist;