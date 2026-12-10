select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    NEWS_KEY as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.dim_news_ABRAHAMA
where NEWS_KEY is not null
group by NEWS_KEY
having count(*) > 1



      
    ) dbt_internal_test