
    
    

select
    CITY_KEY || '|' || DATE_KEY as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.fct_daily_weather_ABRAHAMA
where CITY_KEY || '|' || DATE_KEY is not null
group by CITY_KEY || '|' || DATE_KEY
having count(*) > 1


