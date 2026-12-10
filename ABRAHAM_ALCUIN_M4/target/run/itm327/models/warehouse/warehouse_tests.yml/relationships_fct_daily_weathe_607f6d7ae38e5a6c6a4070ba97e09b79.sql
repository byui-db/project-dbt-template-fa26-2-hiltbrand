select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

with child as (
    select CITY_KEY as from_field
    from PROJECT_DB.MODELED.fct_daily_weather_ABRAHAMA
    where CITY_KEY is not null
),

parent as (
    select CITY_KEY as to_field
    from PROJECT_DB.MODELED.dim_weather_cities_ABRAHAMA
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



      
    ) dbt_internal_test