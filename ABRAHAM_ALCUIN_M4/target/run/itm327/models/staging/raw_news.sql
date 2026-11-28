
  create or replace   view PROJECT_DB.STAGING.raw_news_ABRAHAMA
  
   as (
    -- TODO: Update the source table name to match your prefix (e.g., SMITHJ_NEWS)
select 
"id"::VARCHAR AS id,
TRIM("headline"::VARCHAR) AS headline,
"published_at"::TIMESTAMP_LTZ AS datetime,

TRIM(UPPER("category"::VARCHAR)) as category,
TRIM("source"::VARCHAR) AS source,
TRIM(UPPER("related"::VARCHAR)) AS related,

TRIM("summary"::VARCHAR) AS summary,
TRIM("url"::VARCHAR) AS url,
TRIM("image"::VARCHAR) AS image

from PROJECT_DB.RAW.NEWS_DAG_ABRAHAM_A

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY "id"
    ORDER BY "published_at" DESC
) = 1
  );

