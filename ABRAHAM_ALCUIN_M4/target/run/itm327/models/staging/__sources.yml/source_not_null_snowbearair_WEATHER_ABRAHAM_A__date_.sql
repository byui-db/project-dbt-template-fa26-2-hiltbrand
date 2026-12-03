select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select "date"
from PROJECT_DB.RAW.WEATHER_ABRAHAM_A
where "date" is null



      
    ) dbt_internal_test