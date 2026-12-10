
    
    

select
    FULL_DATE as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.dim_date_ABRAHAMA
where FULL_DATE is not null
group by FULL_DATE
having count(*) > 1


