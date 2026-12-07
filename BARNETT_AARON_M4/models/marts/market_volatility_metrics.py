# ============================================================
# market_volatility_metrics
# DS Mart: per-symbol statistical features for risk modeling
# Grain: SYMBOL (one row per stock ticker)
# Sources: dbt.ref('fct_daily_stocks'), dbt.ref('dim_news')
# Client: Data Scientist — ML feature store input
# ============================================================

from snowflake.snowpark.functions import col, avg, stddev, count
from snowflake.snowpark.functions import max as max_, min as min_
from snowflake.snowpark.functions import sum as sum_, when, lit
from snowflake.snowpark.functions import round as round_


def model(dbt, session):
    stocks_df = dbt.ref("fct_daily_stocks")
    news_df = dbt.ref("dim_news")

    # Aggregate daily stock metrics to SYMBOL grain
    stock_metrics_df = (
        stocks_df
        .group_by("SYMBOL")
        .agg(
            count(col("TRADE_DATE")).alias("TRADING_DAYS"),
            min_(col("TRADE_DATE")).alias("FIRST_TRADE_DATE"),
            max_(col("TRADE_DATE")).alias("LAST_TRADE_DATE"),
            max_(col("HIGH")).alias("PERIOD_HIGH"),
            min_(col("LOW")).alias("PERIOD_LOW"),
            round_(avg(col("CLOSE")), 4).alias("AVG_CLOSE"),
            round_(avg(col("VOLUME")), 0).alias("AVG_DAILY_VOLUME"),
            sum_(col("VOLUME")).alias("TOTAL_VOLUME"),
            round_(avg(col("DAILY_RANGE")), 4).alias("AVG_DAILY_RANGE"),
            round_(stddev(col("PCT_CHANGE")), 4).alias("RETURN_VOLATILITY"),
            round_(avg(col("PCT_CHANGE")), 4).alias("AVG_DAILY_RETURN_PCT"),
            sum_(when(col("DAILY_CHANGE") > 0, lit(1)).otherwise(lit(0))).alias("UP_DAYS"),
            sum_(when(col("DAILY_CHANGE") < 0, lit(1)).otherwise(lit(0))).alias("DOWN_DAYS"),
        )
    )

    # Aggregate dim_news headlines to SYMBOL grain, then score sentiment via Cortex AI
    news_df.create_or_replace_temp_view("tmp_dim_news_for_sentiment")
    sentiment_df = session.sql("""
        WITH headlines_by_symbol AS (
            SELECT
                SYMBOL,
                LEFT(
                    LISTAGG(HEADLINE, ' | ') WITHIN GROUP (ORDER BY PUBLISHED_AT DESC),
                    4000
                ) AS COMBINED_HEADLINES
            FROM tmp_dim_news_for_sentiment
            WHERE HEADLINE IS NOT NULL
              AND TRIM(HEADLINE) != ''
            GROUP BY SYMBOL
        )
        SELECT
            SYMBOL,
            ROUND(SNOWFLAKE.CORTEX.SENTIMENT(COMBINED_HEADLINES), 4) AS SENTIMENT_SCORE
        FROM headlines_by_symbol
    """)

    return stock_metrics_df.join(sentiment_df, on="SYMBOL", how="left")
