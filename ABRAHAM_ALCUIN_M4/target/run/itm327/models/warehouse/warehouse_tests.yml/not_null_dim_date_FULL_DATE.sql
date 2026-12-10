select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select FULL_DATE
from PROJECT_DB.MODELED.dim_date_ABRAHAMA
where FULL_DATE is null



      
    ) dbt_internal_test