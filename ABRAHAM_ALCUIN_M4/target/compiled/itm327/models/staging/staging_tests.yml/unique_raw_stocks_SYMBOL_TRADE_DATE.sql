
    
    

select
    SYMBOL || '|' || TRADE_DATE as unique_field,
    count(*) as n_records

from PROJECT_DB.MODELED.raw_stocks_ABRAHAMA
where SYMBOL || '|' || TRADE_DATE is not null
group by SYMBOL || '|' || TRADE_DATE
having count(*) > 1


