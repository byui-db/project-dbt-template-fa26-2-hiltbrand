
    
    

select
    ID as unique_field,
    count(*) as n_records

from PROJECT_DB.STAGING.raw_news_ABRAHAMA
where ID is not null
group by ID
having count(*) > 1


