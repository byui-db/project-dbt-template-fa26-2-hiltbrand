
    
    

select
    NEWS_KEY as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.dim_news_ABRAHAMA
where NEWS_KEY is not null
group by NEWS_KEY
having count(*) > 1


