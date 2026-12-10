select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select OPEN
from PROJECT_DB.RAW.STOCK_API_DAG_ABRAHAM_A
where OPEN is null



      
    ) dbt_internal_test