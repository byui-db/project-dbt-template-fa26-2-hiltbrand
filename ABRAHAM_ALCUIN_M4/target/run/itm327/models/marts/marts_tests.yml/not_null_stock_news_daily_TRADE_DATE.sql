select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select TRADE_DATE
from PROJECT_DB.MODELED.stock_news_daily_ABRAHAMA
where TRADE_DATE is null



      
    ) dbt_internal_test