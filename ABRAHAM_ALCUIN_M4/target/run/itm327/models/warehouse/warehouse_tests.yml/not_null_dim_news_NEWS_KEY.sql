select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select NEWS_KEY
from PROJECT_DB.MODELED.dim_news_ABRAHAMA
where NEWS_KEY is null



      
    ) dbt_internal_test