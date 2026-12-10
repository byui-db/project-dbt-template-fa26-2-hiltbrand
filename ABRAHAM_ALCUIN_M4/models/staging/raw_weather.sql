-- TODO: Update the source table name to match your prefix (e.g., SMITHJ_WEATHER)
select 
    "date"::DATE AS date,
    TRIM(UPPER("city"::VARCHAR)) AS city,
    "max_temp"::FLOAT AS max_temp,
    "min_temp"::FLOAT AS min_temp,
    COALESCE("precip"::FLOAT,0) AS precip,
    COALESCE("max_wind"::FLOAT,0) AS max_wind
    
from {{ source('snowbearair', 'WEATHER_ABRAHAM_A') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY "city", "date"
    ORDER BY "date"::DATE DESC
) = 1
