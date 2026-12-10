select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

with child as (
    select SYMBOL_KEY as from_field
    from PROJECT_DB.MODELED.stock_news_daily_ABRAHAMA
    where SYMBOL_KEY is not null
),

parent as (
    select SYMBOL_KEY as to_field
    from PROJECT_DB.MODELED.dim_symbols_ABRAHAMA
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



      
    ) dbt_internal_test