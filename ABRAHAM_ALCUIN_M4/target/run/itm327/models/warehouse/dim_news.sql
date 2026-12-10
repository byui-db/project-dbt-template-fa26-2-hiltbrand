
  
    

        create or replace transient table PROJECT_DB.MODELED.dim_news_ABRAHAMA
         as
        (-- ============================================================
-- dim_news
-- Dimension table: one row per news article
-- Grain: ID (unique article identifier)
-- Source: PROJECT_DB.MODELED.raw_news_ABRAHAMA
-- ============================================================
--
-- News articles are dimension data — they are rich with descriptive
-- string attributes (headline, category, source, summary) and contain
-- very few numeric measures. This makes them a natural dimension.
--
-- This table preserves one clean row per article. The aggregation
-- of news articles up to SYMBOL + DATE grain happens in the mart
-- layer, not here — different marts may aggregate news differently.
--
-- JOIN KEYS (how this table connects to the rest of the warehouse):
--
--   → dim_date      via DATE_KEY  (cast PUBLISHED_AT to DATE)
--   → dim_symbols   via SYMBOL    (from RELATED column in raw_news)
--   → fct_daily_stocks via SYMBOL + DATE_KEY (in the mart layer)
--
-- COLUMNS TO BUILD:
--
--   Key:
--     ID  — unique article identifier
--
--   Foreign keys:
--     SYMBOL    — stock ticker this article is about
--                 Hint: sourced from RELATED in raw_news
--                 Apply the same TRIM(UPPER()) standardization as raw_stocks
--     DATE_KEY  — calendar date of publication (cast PUBLISHED_AT to DATE)
--                 Joins to dim_date
--
--   Descriptive attributes:
--     PUBLISHED_AT  — full publication datetime (cast to TIMESTAMP)
--     HEADLINE      — article headline
--     CATEGORY      — type of news coverage
--     SOURCE        — publisher name
--     SUMMARY       — article summary
--     URL           — link to full article
--
-- MART HINT:
--   In your DA mart and DS mart, you will aggregate this table to
--   SYMBOL + DATE_KEY grain using LISTAGG for HEADLINE before joining
--   to fct_daily_stocks. The LISTAGG string is what Cortex SENTIMENT()
--   will consume in your DS mart — it expects a string, not an array.
--
-- ============================================================

-- TODO: Write your SELECT statement below
WITH standardized_news AS(
    SELECT 
        id,
        TRIM(UPPER(related)) AS symbol, 
        datetime::DATE as published_date,
        datetime::TIMESTAMP_LTZ AS published_at,
        headline,
        category,
        source,
        summary,
        url 

    FROM PROJECT_DB.MODELED.raw_news_ABRAHAMA
),

numbered_news AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY n.id) AS news_key,
        COALESCE(s.symbol_key, 0) AS symbol_key,
        COALESCE(d.date_key, 0) AS date_key,

        n.id,
        n.symbol,
        n.published_date,
        n.published_at,
        n.headline,
        n.category,
        n.source,
        n.summary,
        n.url

    FROM standardized_news as n

    LEFT JOIN PROJECT_DB.MODELED.dim_symbols_ABRAHAMA AS s
        ON n.symbol = s.symbol

    LEFT JOIN PROJECT_DB.MODELED.dim_date_ABRAHAMA AS d
        ON n.published_date = d.full_date
)

select
    0 as            news_key,
    0 AS            symbol_key, 
    0 AS            date_key, 
    'Unknown' AS    id,
    'Unknown' AS    symbol,
    '1900-01-01'::DATE AS published_date,
    '1900-01-01'::TIMESTAMP_LTZ AS published_at,
    'Unknown' AS    headline,
    'Unknown' AS    category,
    'Unknown' AS    source,
    'Unknown' AS    summary,
    'Unknown' AS    url

UNION ALL

SELECT
    news_key,
    symbol_key,
    date_key,
    id,
    symbol,
    published_date,
    published_at,
    headline,
    category,
    source,
    summary, 
    url

FROM numbered_news
        );
      
  