select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      SELECT *
FROM PROJECT_DB.MODELED.fct_daily_stocks_ABRAHAMA
WHERE
    (direction = 'UP' AND daily_change <= 0)
    OR (direction = 'DOWN' AND daily_change >= 0)
    OR (direction = 'FLAT' AND daily_change <> 0)
      
    ) dbt_internal_test