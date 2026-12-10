select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    SYMBOL || '|' || TRADE_DATE as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.fct_daily_stocks_ABRAHAMA
where SYMBOL || '|' || TRADE_DATE is not null
group by SYMBOL || '|' || TRADE_DATE
having count(*) > 1



      
    ) dbt_internal_test