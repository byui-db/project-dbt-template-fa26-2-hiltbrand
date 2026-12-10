select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select DATE
from PROJECT_DB.MODELED.fct_daily_weather_ABRAHAMA
where DATE is null



      
    ) dbt_internal_test