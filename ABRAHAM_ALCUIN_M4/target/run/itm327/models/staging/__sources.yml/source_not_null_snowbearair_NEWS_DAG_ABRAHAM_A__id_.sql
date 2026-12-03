select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select "id"
from PROJECT_DB.RAW.NEWS_DAG_ABRAHAM_A
where "id" is null



      
    ) dbt_internal_test