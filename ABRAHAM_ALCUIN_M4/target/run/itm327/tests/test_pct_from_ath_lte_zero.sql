select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      SELECT *
FROM PROJECT_DB.MODELED.stock_news_daily_ABRAHAMA
WHERE pct_from_ath > 0
      
    ) dbt_internal_test