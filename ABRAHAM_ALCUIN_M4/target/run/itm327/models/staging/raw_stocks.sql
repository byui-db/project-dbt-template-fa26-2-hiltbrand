
  create or replace   view PROJECT_DB.MODELED.raw_stocks_ABRAHAMA
  
   as (
    -- TODO: Update the source table name to match your prefix (e.g., SMITHJ_STOCKS)
select 
    DATETIME::DATE AS trade_date,
    TRIM(UPPER(SYMBOL::VARCHAR)) AS symbol,
    OPEN::FLOAT AS open,
    HIGH::FLOAT AS high, 
    LOW::FLOAT AS low,
    CLOSE::FLOAT AS close,
    VOLUME::NUMBER(38,0) AS volume
    
from PROJECT_DB.RAW.STOCK_API_DAG_ABRAHAM_A

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY SYMBOL, DATETIME::DATE
    ORDER BY DATETIME::TIMESTAMP_TZ DESC
) = 1
  );

