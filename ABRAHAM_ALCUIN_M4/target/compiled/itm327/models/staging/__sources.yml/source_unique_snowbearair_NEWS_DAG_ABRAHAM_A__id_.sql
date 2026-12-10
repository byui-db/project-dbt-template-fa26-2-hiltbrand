
    
    

select
    "id" as unique_field,
    count(*) as n_records

from PROJECT_DB.RAW.NEWS_DAG_ABRAHAM_A
where "id" is not null
group by "id"
having count(*) > 1


