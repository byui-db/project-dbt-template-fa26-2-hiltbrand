select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    CITY_KEY as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.dim_weather_cities_ABRAHAMA
where CITY_KEY is not null
group by CITY_KEY
having count(*) > 1



      
    ) dbt_internal_test