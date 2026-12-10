select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select CITY_KEY
from PROJECT_DB.MODELED.dim_weather_cities_ABRAHAMA
where CITY_KEY is null



      
    ) dbt_internal_test