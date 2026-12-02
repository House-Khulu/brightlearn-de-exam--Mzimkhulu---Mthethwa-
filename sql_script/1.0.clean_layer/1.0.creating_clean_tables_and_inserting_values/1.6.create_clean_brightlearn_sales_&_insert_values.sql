
  --------------------------------------
  --Retrieving numeric and dates columns
  --------------------------------------
  SELECT 
        [transaction_date],
        [transaction_amount],
        [transaction_discount],
        [unit_price],
        [cost_price],
        [qty],
        [line_amount],
        [stock_on_hand],
        [reorder_threshold]
  
    FROM [stg_brightlearn_sales].[dbo].[brightLearn_raw_data];


/* =========================================================================
   CREATE clean_brightlearn_sales Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : stg_brightlearn_sales
   Schema   : dbo
   ========================================================================= */
IF OBJECT_ID('[stg_brightlearn_sales].[dbo].[clean_brightlearn_sales]', 'U') IS NULL
BEGIN
     CREATE TABLE [stg_brightlearn_sales].[dbo].[clean_brightlearn_sales] (
     
        [transaction_date] DATE,
        [transaction_amount] DECIMAL (10,2),
        [transaction_amount_status] VARCHAR (50),
        [transaction_discount] DECIMAL (10,2),
        [unit_price] DECIMAL (10,2),
        [cost_price] DECIMAL (10,2),
        [quantity] INT,
        [line_amount] DECIMAL (10,2),
        [stock_on_hand] INT,
        [reorder_threshold] INT,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

)
END;

WITH brightlearn_sales_cte AS ( 

  SELECT 

    COALESCE(
        TRY_CONVERT(DATE, transaction_date, 103), -- DD/MM/YYYY
        TRY_CONVERT(DATE, transaction_date, 106), -- DD Mon YYYY
        TRY_CONVERT(DATE, transaction_date, 23)   -- YYYY-MM-DD
    ) AS transaction_date,

        [transaction_amount],

      CASE
        WHEN transaction_amount IS NULL
            THEN 'MISSING'

        WHEN transaction_amount = 0
            THEN 'ZERO AMOUNT'

        WHEN transaction_amount < 0
            THEN 'NEGATIVE AMOUNT'

        ELSE 'VALID'
    END AS transaction_amount_status,
    
        [transaction_discount],
        [unit_price],
        [cost_price],
        [qty] AS quantity,
        [line_amount],
        [stock_on_hand],
        [reorder_threshold]

  FROM [stg_brightlearn_sales].[dbo].[brightLearn_raw_data]

)


/* ===================================================================
   INSERT INTO clean_brightlearn_sales (SAFE RERUN)
   1.SELECT DISTINCT Clause to return only unique value
   2.WHERE NOT EXISTS clause to avoid data duplication
   =================================================================== */
INSERT INTO [stg_brightlearn_sales].[dbo].[clean_brightlearn_sales]
(
        [transaction_date],
        [transaction_amount],
        [transaction_amount_status],
        [transaction_discount],
        [unit_price],
        [cost_price],
        [quantity],
        [line_amount],
        [stock_on_hand],
        [reorder_threshold]
)


SELECT * FROM brightlearn_sales_cte s

WHERE NOT EXISTS
(
    SELECT 1
    FROM [stg_brightlearn_sales].[dbo].[clean_brightlearn_sales] c
    WHERE s.[transaction_date] = c.[transaction_date]
      AND s.[transaction_amount] = c.[transaction_amount]
      AND s.[transaction_amount_status] = c.[transaction_amount_status]
      AND s.[transaction_discount] = c.[transaction_discount]
      AND s.[unit_price] = c.[unit_price]
      AND s.[cost_price] = c.[cost_price]
      AND s.[quantity] = c.[quantity]
      AND s.[line_amount] = c.[line_amount]
      AND s.[stock_on_hand] = c.[stock_on_hand]
      AND s.[reorder_threshold] = c.[reorder_threshold]

);

-------------------------------
-- View clean_brightlearn_sales
-------------------------------

SELECT * FROM [stg_brightlearn_sales].[dbo].[clean_brightlearn_sales];