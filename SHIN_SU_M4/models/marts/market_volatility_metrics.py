
from snowflake.snowpark.functions import col, avg, stddev, count
from snowflake.snowpark.functions import max as max_, min as min_
from snowflake.snowpark.functions import sum as sum_, when, lit
from snowflake.snowpark.functions import listagg, call_function


def model(dbt, session):
    dbt.config(materialized="table")

    stocks_df = dbt.ref("fct_daily_stocks")
    news_df = dbt.ref("dim_news")

    stock_metrics = stocks_df.groupBy("SYMBOL").agg(
        count("TRADE_DATE").alias("TRADING_DAYS"),
        min_("TRADE_DATE").alias("FIRST_TRADE_DATE"),
        max_("TRADE_DATE").alias("LAST_TRADE_DATE"),

        max_("HIGH").alias("PERIOD_HIGH"),
        min_("LOW").alias("PERIOD_LOW"),
        avg("CLOSE").alias("AVG_CLOSE"),

        avg("VOLUME").alias("AVG_DAILY_VOLUME"),
        sum_("VOLUME").alias("TOTAL_VOLUME"),

        avg("DAILY_RANGE").alias("AVG_DAILY_RANGE"),
        stddev("PCT_CHANGE").alias("RETURN_VOLATILITY"),
        avg("PCT_CHANGE").alias("AVG_DAILY_RETURN_PCT"),

        sum_(
            when(col("DAILY_CHANGE") > 0, lit(1))
            .otherwise(lit(0))
        ).alias("UP_DAYS"),

        sum_(
            when(col("DAILY_CHANGE") < 0, lit(1))
            .otherwise(lit(0))
        ).alias("DOWN_DAYS")
    )

    news_by_symbol = news_df.filter(
        col("HEADLINE").is_not_null()
    ).groupBy("SYMBOL").agg(
        listagg("HEADLINE", " | ")
        .within_group(col("PUBLISHED_AT"))
        .alias("HEADLINES")
    )

    sentiment_df = news_by_symbol.select(
        col("SYMBOL"),
        call_function(
            "SNOWFLAKE.CORTEX.SENTIMENT",
            col("HEADLINES")
        ).alias("SENTIMENT_SCORE")
    )

    final_df = stock_metrics.join(
        sentiment_df,
        on="SYMBOL",
        how="left"
    )

    return final_df
