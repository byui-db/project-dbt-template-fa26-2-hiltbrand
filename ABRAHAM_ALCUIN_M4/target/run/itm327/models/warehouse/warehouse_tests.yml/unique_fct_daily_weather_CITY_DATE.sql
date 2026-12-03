select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    CITY || '|' || DATE as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.fct_daily_weather_ABRAHAMA
where CITY || '|' || DATE is not null
group by CITY || '|' || DATE
having count(*) > 1



      
    ) dbt_internal_test