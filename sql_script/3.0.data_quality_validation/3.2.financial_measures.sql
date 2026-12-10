-----------------------------
-- Retrieving NUMERIC COLUMNS
-----------------------------

SELECT 
	   [transaction_amount]
      ,[transaction_discount]
      ,[unit_price]
      ,[cost_price]
      ,[qty]
      ,[line_amount]
      ,[stock_on_hand]
      ,[reorder_threshold]
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];


---------------------------------------------------------------------------------------------------
-- Comparing the SUM of NUMERIC COLUMNS in source against the  SUM of NUMERIC COLUMNS in FACT SALES
---------------------------------------------------------------------------------------------------

/*==================================================
-- Expected Results : SAME AMOUNT from both tables
==================================================*/

---------------------------------------------
-- 1. Checking the transaction_amount columns
---------------------------------------------
SELECT 
	SUM(transaction_amount)  AS fact_transaction_amount
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	



SELECT 
	SUM(TRY_CONVERT(DECIMAL(18,2), transaction_amount)) AS source_transaction_amount
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];


-----------------------------------------------
-- 2. Checking the transaction_discount columns
-----------------------------------------------
SELECT 
	SUM(transaction_discount)  AS fact_transaction_discount
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	


SELECT 
	SUM(TRY_CONVERT(DECIMAL(18,2), transaction_discount)) AS source_transaction_discount
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];


-------------------------------------
-- 3. Checking the unit_price columns
-------------------------------------
SELECT 
	SUM(unit_price)  AS fact_unit_price
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	


SELECT 
	SUM(TRY_CONVERT(DECIMAL(18,2), unit_price)) AS source_unit_price
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];


-------------------------------------
-- 4. Checking the cost_price columns
-------------------------------------
SELECT 
	SUM(unit_price)  AS fact_unit_price
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	


SELECT 
	SUM(TRY_CONVERT(DECIMAL(18,2), unit_price)) AS source_unit_price
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];


-------------------------------------
-- 5. Checking the cost_price columns
-------------------------------------
SELECT 
	SUM(cost_price)  AS fact_cost_price
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	


SELECT 
	SUM(TRY_CONVERT(DECIMAL(18,2), cost_price)) AS source_cost_price
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];


--------------------------------------
-- 6. Checking the line_amount columns
--------------------------------------
SELECT 
	SUM(line_amount)  AS fact_line_amount
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	


SELECT 
	SUM(TRY_CONVERT(DECIMAL(18,2), line_amount)) AS source_line_amount
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];



------------------------------
-- 7. Checking the QTY columns
------------------------------
SELECT 
	SUM(qty) AS fact_qty
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	


SELECT 
	SUM(TRY_CONVERT(DECIMAL(18,2), qty)) AS source_qty
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];



----------------------------------------
-- 8. Checking the stock_on_hand columns
----------------------------------------
SELECT 
	SUM(stock_on_hand) AS fact_stock_on_hand
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	


SELECT 
	SUM(stock_on_hand) AS source_stock_on_hand
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];



--------------------------------------------
-- 9. Checking the reorder_threshold columns
--------------------------------------------
SELECT 
	SUM(reorder_threshold) AS fact_reorder_threshold
FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
	


SELECT 
	SUM(reorder_threshold) AS source_reorder_threshold
	FROM [stg_brightlearn_sales].[dbo].[brightlearn_raw_data];



