select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select NEWS_ARTICLE_COUNT
from PROJECT_DB.MODELED.stock_news_daily_ABRAHAMA
where NEWS_ARTICLE_COUNT is null



      
    ) dbt_internal_test