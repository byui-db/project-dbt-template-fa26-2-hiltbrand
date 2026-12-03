
    
    

select
    CITY || '|' || DATE as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.fct_daily_weather_ABRAHAMA
where CITY || '|' || DATE is not null
group by CITY || '|' || DATE
having count(*) > 1


