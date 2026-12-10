select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select SYMBOL
from PROJECT_DB.STAGING.raw_stocks_ABRAHAMA
where SYMBOL is null



      
    ) dbt_internal_test