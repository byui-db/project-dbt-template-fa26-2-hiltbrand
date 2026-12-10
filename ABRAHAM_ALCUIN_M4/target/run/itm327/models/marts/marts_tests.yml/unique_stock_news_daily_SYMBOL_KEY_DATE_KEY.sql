select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    SYMBOL_KEY || '|' || DATE_KEY as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.stock_news_daily_ABRAHAMA
where SYMBOL_KEY || '|' || DATE_KEY is not null
group by SYMBOL_KEY || '|' || DATE_KEY
having count(*) > 1



      
    ) dbt_internal_test