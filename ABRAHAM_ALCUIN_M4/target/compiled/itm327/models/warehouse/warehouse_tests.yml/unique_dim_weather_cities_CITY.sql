
    
    

select
    CITY as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.dim_weather_cities_ABRAHAMA
where CITY is not null
group by CITY
having count(*) > 1


