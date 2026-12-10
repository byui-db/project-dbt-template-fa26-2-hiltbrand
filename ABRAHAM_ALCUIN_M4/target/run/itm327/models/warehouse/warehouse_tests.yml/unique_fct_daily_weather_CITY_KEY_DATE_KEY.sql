select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    CITY_KEY || '|' || DATE_KEY as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.fct_daily_weather_ABRAHAMA
where CITY_KEY || '|' || DATE_KEY is not null
group by CITY_KEY || '|' || DATE_KEY
having count(*) > 1



      
    ) dbt_internal_test