--------------------------------------------------------------------------------------
-- This is to establish that every FOREIGN KEY corresponds to a valid dimension record
--------------------------------------------------------------------------------------

/*==================================================================
NOTE: If this query returns records, you have orphaned foreign keys
=================================================================*/


-- Checking customer_key
SELECT f.customer_key
FROM [dwh_brightlearn_sales].[dbo].[fact_sales] f
LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] c
	ON f.customer_key = c.customer_key
	WHERE c.customer_key IS NULL;


-- Checking product_key
SELECT f.product_key
FROM [dwh_brightlearn_sales].[dbo].[fact_sales] f
LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_product] p
	ON f.product_key = p.product_key
	WHERE p.product_key IS NULL;


-- Checking store_key
SELECT f.store_key
FROM [dwh_brightlearn_sales].[dbo].[fact_sales] f
LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_store] s
	ON f.store_key = s.store_key
	WHERE s.store_key IS NULL;


-- Checking cashier_key
SELECT f.cashier_key
FROM [dwh_brightlearn_sales].[dbo].[fact_sales] f
LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier] c
	ON f.cashier_key = c.cashier_key
	WHERE c.cashier_key IS NULL;


-- Checking payment_method_key
SELECT f.payment_method_key
FROM [dwh_brightlearn_sales].[dbo].[fact_sales] f
LEFT JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_payment_method] p
	ON f.payment_method_key = p.payment_method_key
	WHERE p.payment_method_key IS NULL;