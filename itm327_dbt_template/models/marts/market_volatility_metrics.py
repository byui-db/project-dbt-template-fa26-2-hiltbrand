# ============================================================
# market_volatility_metrics
# DS Mart: per-symbol statistical features for risk modeling
# Grain: SYMBOL (one row per stock ticker)
# Source: dbt.ref('fct_daily_stocks')
# Client: Data Scientist — ML feature store input
# ============================================================
#
# This mart answers: "Which stocks are most volatile, which
# direction do they trend, and what does news sentiment tell
# us about how the market perceives them?"
#
# Unlike SQL marts, this model uses Snowpark DataFrames.
# It receives a dbt session and must return a Snowpark DataFrame.
# dbt materializes the returned DataFrame as a table.
#
# COLUMNS TO BUILD:
#
#   Key:
#     SYMBOL
#
#   Trading activity:
#     TRADING_DAYS          — count of days in your dataset
#     FIRST_TRADE_DATE      — earliest date for this symbol
#     LAST_TRADE_DATE       — latest date for this symbol
#
#   Price range:
#     PERIOD_HIGH           — highest HIGH across all history
#     PERIOD_LOW            — lowest LOW across all history
#     AVG_CLOSE             — average closing price
#
#   Volume:
#     AVG_DAILY_VOLUME      — average daily volume
#     TOTAL_VOLUME          — total volume across all history
#
#   Statistical features (what makes this a DS mart):
#     AVG_DAILY_RANGE       — average intraday range (HIGH - LOW)
#     RETURN_VOLATILITY     — standard deviation of daily return %
#                             higher = more unpredictable stock
#     AVG_DAILY_RETURN_PCT  — average daily return %
#
#   Direction counts:
#     UP_DAYS               — days where DAILY_CHANGE > 0
#     DOWN_DAYS             — days where DAILY_CHANGE < 0
#
#   Sentiment (Cortex AI):
#     SENTIMENT_SCORE       — average news sentiment for this symbol
#                             computed by SNOWFLAKE.CORTEX.SENTIMENT()
#                             on aggregated headlines from dim_news
#                             range: -1 (negative) to 1 (positive)
#
# SNOWPARK HINT:
#   Reference warehouse models with dbt.ref() — the Python equivalent of
#   the ref() function you use in SQL models. (Jinja tag syntax is NOT
#   allowed anywhere in a Python model, even in comments — use dbt.ref().)
#
#     stocks_df = dbt.ref('fct_daily_stocks')
#
#   Use .groupBy('SYMBOL').agg(...) to compute per-symbol stats.
#   Import aggregation functions from snowflake.snowpark.functions.
#
# CORTEX HINT:
#   SNOWFLAKE.CORTEX.SENTIMENT() is a SQL function. You can call
#   it from Python using session.sql() — Python and SQL work
#   together inside Snowflake. Aggregate dim_news headlines to
#   SYMBOL grain first, then apply the sentiment function.
#
# ============================================================

from snowflake.snowpark.functions import col, avg, stddev, count
from snowflake.snowpark.functions import max as max_, min as min_
from snowflake.snowpark.functions import sum as sum_, when, lit


def model(dbt, session):
    # TODO: Reference your warehouse models via dbt.ref()
    # TODO: Compute derived columns before aggregation
    # TODO: Aggregate per symbol using .groupBy().agg()
    # TODO: Join Cortex sentiment scores via session.sql()
    # TODO: Return the final Snowpark DataFrame

    dbt.config(materialized="table")

    # Reference warehouse models
    stocks_df = dbt.ref("fct_daily_stocks")
    news_df = dbt.ref("dim_news")

    # Aggregate stock statistics by symbol
    stock_stats = stocks_df.groupBy("SYMBOL").agg(

        # Trading activity
        count("TRADE_DATE").alias("TRADING_DAYS"),
        min_("TRADE_DATE").alias("FIRST_TRADE_DATE"),
        max_("TRADE_DATE").alias("LAST_TRADE_DATE"),

        # Price range
        max_("HIGH").alias("PERIOD_HIGH"),
        min_("LOW").alias("PERIOD_LOW"),
        avg("CLOSE").alias("AVG_CLOSE"),

        # Volume
        avg("VOLUME").alias("AVG_DAILY_VOLUME"),
        sum_("VOLUME").alias("TOTAL_VOLUME"),

        # Statistical features
        avg("DAILY_RANGE").alias("AVG_DAILY_RANGE"),
        stddev("PCT_CHANGE").alias("RETURN_VOLATILITY"),
        avg("PCT_CHANGE").alias("AVG_DAILY_RETURN_PCT"),

        # Direction counts
        sum_(
            when(col("DAILY_CHANGE") > 0, lit(1))
            .otherwise(lit(0))
        ).alias("UP_DAYS"),

        sum_(
            when(col("DAILY_CHANGE") < 0, lit(1))
            .otherwise(lit(0))
        ).alias("DOWN_DAYS")
    )

    # Create a temporary view of the news data
    news_df.create_or_replace_temp_view("DS_NEWS")

    # Aggregate headlines and calculate sentiment
    sentiment_df = session.sql("""
        SELECT
            SYMBOL,
            SNOWFLAKE.CORTEX.SENTIMENT(
                LISTAGG(HEADLINE, '. ')
                WITHIN GROUP (ORDER BY PUBLISHED_AT)
            ) AS SENTIMENT_SCORE
        FROM DS_NEWS
        WHERE HEADLINE IS NOT NULL
            AND TRIM(HEADLINE) <> ''
        GROUP BY SYMBOL
    """)

    # Join stock statistics with news sentiment
    final_df = stock_stats.join(
        sentiment_df,
        on="SYMBOL",
        how="left"
    )

    # Return the final Snowpark DataFrame
    return final_df