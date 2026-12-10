select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select SYMBOL
from PROJECT_DB.MODELED.stock_news_daily_ABRAHAMA
where SYMBOL is null



      
    ) dbt_internal_test