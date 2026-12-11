/* =========================================================================
   CREATE Fact Sales Table using the IF NOT EXISTS clause (SAFE RERUN)
   Database : dwh_brightlearn_sales
   Schema   : dbo
   ========================================================================= */

IF OBJECT_ID('[dwh_brightlearn_sales].[dbo].[fact_sales]','U') IS NULL
BEGIN

    CREATE TABLE [dwh_brightlearn_sales].[dbo].[fact_sales] (

        [sales_key] INT IDENTITY(1,1) NOT NULL,

        ---------------------
        -- Date Foreign Key
        ---------------------

        [transaction_date_key] INT NULL,
        
        -------------------------
        -- Dimension Foreign Keys
        -------------------------

        [customer_key] INT NULL,
        [store_key] INT NULL,
        [cashier_key] INT NULL,
        [product_key] INT NULL,
        [payment_method_key] INT NULL,

        ------------
        -- Measures
        ------------
        [transaction_amount] DECIMAL (10,2),
        [transaction_amount_status] VARCHAR (50),
        [transaction_discount] DECIMAL (10,2),
        [unit_price] DECIMAL (10,2),
        [cost_price] DECIMAL (10,2),
        [qty] INT,
        [line_amount] DECIMAL (10,2),
        [stock_on_hand] INT,
        [reorder_threshold] INT,
        [date_loaded] DATETIME2(0) NOT NULL DEFAULT GETDATE()

         CONSTRAINT [pk_sales] 
            PRIMARY KEY (sales_key),
        

    );
    END;


/* =========================================
   INSERT INTO FACT SALES (SAFE RERUN)
   =======================================*/

INSERT INTO [dwh_brightlearn_sales].[dbo].[fact_sales]
(
    [transaction_date_key],
    [customer_key],
    [store_key],
    [cashier_key],
    [product_key],
    [payment_method_key],
    [transaction_amount],
    [transaction_amount_status],
    [transaction_discount],
    [unit_price],
    [cost_price],
    [qty],
    [line_amount],
    [stock_on_hand],
    [reorder_threshold]
)

SELECT

    CONVERT(
        INT,
        CONVERT(
            CHAR(8),
            COALESCE(
                TRY_CONVERT(DATE, r.transaction_date, 103),
                TRY_CONVERT(DATE, r.transaction_date, 106),
                TRY_CONVERT(DATE, r.transaction_date, 23)
            ),
            112
        )
    ) AS transaction_date_key,

    d.[customer_key],
    s.[store_key],
    c.[cashier_key],
    pr.[product_key],
    p.[payment_method_key],

    r.[transaction_amount],

    CASE
        WHEN r.[transaction_amount] IS NULL
            THEN 'MISSING'

        WHEN r.[transaction_amount] = 0
            THEN 'ZERO AMOUNT'

        WHEN r.[transaction_amount] < 0
            THEN 'NEGATIVE AMOUNT'

        ELSE 'VALID'
    END AS transaction_amount_status,

    r.[transaction_discount],
    r.[unit_price],
    r.[cost_price],
    r.[qty],
    r.[line_amount],
    r.[stock_on_hand],
    r.[reorder_threshold]

FROM [stg_brightlearn_sales].[dbo].[brightLearn_raw_data] r

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_customer] d
    ON COALESCE(TRIM(UPPER(r.customer_first_name)), 'UNKNOWN')
        = d.customer_first_name
    AND COALESCE(TRIM(UPPER(r.customer_last_name)), 'UNKNOWN')
        = d.customer_last_name

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_store] s
    ON TRIM(UPPER(r.store_name)) = s.store_name

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_cashier] c
    ON TRIM(UPPER(r.cashier_name)) = c.cashier_name

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_product] pr
    ON TRIM(UPPER(r.product_name)) = pr.product_name
    AND TRIM(UPPER(r.sku)) = pr.sku

INNER JOIN [dwh_brightlearn_sales].[dbo].[dwh_dim_payment_method] p
    ON TRIM(UPPER(r.payment_method)) = p.payment_method

WHERE NOT EXISTS
(
    SELECT 1

    FROM [dwh_brightlearn_sales].[dbo].[fact_sales] f

    WHERE
        f.transaction_date_key =
            CONVERT(
                INT,
                CONVERT(
                    CHAR(8),
                    COALESCE(
                        TRY_CONVERT(DATE, r.transaction_date, 103),
                        TRY_CONVERT(DATE, r.transaction_date, 106),
                        TRY_CONVERT(DATE, r.transaction_date, 23)
                    ),
                    112
                )
            )

        AND f.[customer_key] = d.[customer_key]
        AND f.[store_key] = s.[store_key]
        AND f.[cashier_key] = c.[cashier_key]
        AND f.[product_key] = pr.[product_key]

        AND f.[payment_method_key] = p.[payment_method_key]
        AND f.[transaction_amount] = r.[transaction_amount]
        AND f.[transaction_discount] = r.[transaction_discount]
        AND f.[unit_price] = r.[unit_price]
        AND f.[cost_price] = r.[cost_price]
        AND f.[qty] = r.[qty]
        AND f.[line_amount] = r.[line_amount]
        AND f.[stock_on_hand] = r.[stock_on_hand]
        AND f.[reorder_threshold] = r.[reorder_threshold]
);

------------------
-- View Fact Sales
------------------

SELECT * FROM [dwh_brightlearn_sales].[dbo].[fact_sales];
