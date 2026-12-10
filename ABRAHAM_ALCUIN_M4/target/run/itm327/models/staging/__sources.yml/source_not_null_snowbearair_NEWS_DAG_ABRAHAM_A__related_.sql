select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select "related"
from PROJECT_DB.RAW.NEWS_DAG_ABRAHAM_A
where "related" is null



      
    ) dbt_internal_test