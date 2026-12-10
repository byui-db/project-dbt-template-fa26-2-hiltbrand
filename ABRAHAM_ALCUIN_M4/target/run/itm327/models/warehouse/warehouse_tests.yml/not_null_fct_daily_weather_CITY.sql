select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select CITY
from PROJECT_DB.MODELED.fct_daily_weather_ABRAHAMA
where CITY is null



      
    ) dbt_internal_test