select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      

select *
from PROJECT_DB.RAW.STOCK_API_DAG_ABRAHAM_A
where HIGH is not null and HIGH <= 0


      
    ) dbt_internal_test