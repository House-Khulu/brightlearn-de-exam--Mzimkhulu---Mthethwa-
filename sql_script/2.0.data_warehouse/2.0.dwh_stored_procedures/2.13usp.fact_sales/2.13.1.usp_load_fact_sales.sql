/* ===========================================================
   Stored Procedure : Load Data into the fact_sales SAFE RERUN
   ========================================================== */
   USE [dwh_brightlearn_sales];
   GO

   CREATE OR ALTER PROCEDURE [usp_load_fact_sales]
   AS
   BEGIN
        SET NOCOUNT ON;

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
END;
GO