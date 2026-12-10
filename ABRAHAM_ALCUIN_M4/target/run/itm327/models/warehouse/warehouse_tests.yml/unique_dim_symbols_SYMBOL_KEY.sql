select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    SYMBOL_KEY as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.dim_symbols_ABRAHAMA
where SYMBOL_KEY is not null
group by SYMBOL_KEY
having count(*) > 1



      
    ) dbt_internal_test