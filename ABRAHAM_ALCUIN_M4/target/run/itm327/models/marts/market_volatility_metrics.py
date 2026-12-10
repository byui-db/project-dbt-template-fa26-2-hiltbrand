
  
    
    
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
    stocks_df = dbt.ref("fct_daily_stocks")
    news_df = dbt.ref("dim_news")

    # TODO: Compute derived columns before aggregation
    stocks_with_flags_df = (
        stocks_df
        .with_column(
            "UP_FLAG",
            when(
                col("DAILY_CHANGE") > lit(0),
                lit(1)
            ).otherwise(lit(0))
        )
        .with_column(
            "DOWN_FLAG",
            when(
                col("DAILY_CHANGE") < lit(0),
                lit(1)
            ).otherwise(lit(0))
        )
    )

    # TODO: Aggregate per symbol using .groupBy().agg()
    stock_metrics_df = (
        stocks_with_flags_df
        .groupBy("SYMBOL")
        .agg(
            count(col("TRADE_DATE")).alias("TRADING_DAYS"),
            min_(col("TRADE_DATE")).alias("FIRST_TRADE_DATE"),
            max_(col("TRADE_DATE")).alias("LAST_TRADE_DATE"),

            max_(col("HIGH")).alias("PERIOD_HIGH"),
            min_(col("LOW")).alias("PERIOD_LOW"),
            avg(col("CLOSE")).alias("AVG_CLOSE"),

            avg(col("VOLUME")).alias("AVG_DAILY_VOLUME"),
            sum_(col("VOLUME")).alias("TOTAL_VOLUME"),

            avg(col("DAILY_RANGE")).alias("AVG_DAILY_RANGE"),
            stddev(col("PCT_CHANGE")).alias("RETURN_VOLATILITY"),
            avg(col("PCT_CHANGE")).alias("AVG_DAILY_RETURN_PCT"),

            sum_(col("UP_FLAG")).alias("UP_DAYS"),
            sum_(col("DOWN_FLAG")).alias("DOWN_DAYS")
        )
    )

    # TODO: Join Cortex sentiment scores via session.sql()
    news_df.create_or_replace_temp_view("NEWS_FOR_SENTIMENT")

    sentiment_df = session.sql(
        """
        WITH headlines_by_symbol AS (
            SELECT
                SYMBOL,
                LISTAGG(HEADLINE, ' | ')
                    WITHIN GROUP (ORDER BY PUBLISHED_AT) AS HEADLINES
            FROM NEWS_FOR_SENTIMENT
            GROUP BY SYMBOL
        )

        SELECT
            SYMBOL,
            SNOWFLAKE.CORTEX.SENTIMENT(HEADLINES)
                AS SENTIMENT_SCORE
        FROM headlines_by_symbol
        """
    )

    final_df = stock_metrics_df.join(
        sentiment_df,
        on=["SYMBOL"],
        how="left"
    )

    # TODO: Return the final Snowpark DataFrame
    return final_df.select(
        col("SYMBOL"),
        col("TRADING_DAYS"),
        col("FIRST_TRADE_DATE"),
        col("LAST_TRADE_DATE"),
        col("PERIOD_HIGH"),
        col("PERIOD_LOW"),
        col("AVG_CLOSE"),
        col("AVG_DAILY_VOLUME"),
        col("TOTAL_VOLUME"),
        col("AVG_DAILY_RANGE"),
        col("RETURN_VOLATILITY"),
        col("AVG_DAILY_RETURN_PCT"),
        col("UP_DAYS"),
        col("DOWN_DAYS"),
        col("SENTIMENT_SCORE")
    )


# This part is user provided model code
# you will need to copy the next section to run the code
# COMMAND ----------
# this part is dbt logic for get ref work, do not modify

def ref(*args, **kwargs):
    refs = {"dim_news": "PROJECT_DB.MODELED.dim_news_ABRAHAMA", "fct_daily_stocks": "PROJECT_DB.MODELED.fct_daily_stocks_ABRAHAMA"}
    key = '.'.join(args)
    version = kwargs.get("v") or kwargs.get("version")
    if version:
        key += f".v{version}"
    dbt_load_df_function = kwargs.get("dbt_load_df_function")
    return dbt_load_df_function(refs[key])


def source(*args, dbt_load_df_function):
    sources = {}
    key = '.'.join(args)
    return dbt_load_df_function(sources[key])


config_dict = {}


class config:
    def __init__(self, *args, **kwargs):
        pass

    @staticmethod
    def get(key, default=None):
        return config_dict.get(key, default)

class this:
    """dbt.this() or dbt.this.identifier"""
    database = "PROJECT_DB"
    schema = "MODELED"
    identifier = "market_volatility_metrics_ABRAHAMA"
    
    def __repr__(self):
        return 'PROJECT_DB.MODELED.market_volatility_metrics_ABRAHAMA'


class dbtObj:
    def __init__(self, load_df_function) -> None:
        self.source = lambda *args: source(*args, dbt_load_df_function=load_df_function)
        self.ref = lambda *args, **kwargs: ref(*args, **kwargs, dbt_load_df_function=load_df_function)
        self.config = config
        self.this = this()
        self.is_incremental = False

# COMMAND ----------



def materialize(session, df, target_relation):
    # make sure pandas exists
    import importlib.util
    package_name = 'pandas'
    if importlib.util.find_spec(package_name):
        import pandas
        if isinstance(df, pandas.core.frame.DataFrame):
          session.use_database(target_relation.database)
          session.use_schema(target_relation.schema)
          # session.write_pandas does not have overwrite function
          df = session.createDataFrame(df)
    
    df.write.mode("overwrite").save_as_table('PROJECT_DB.MODELED.market_volatility_metrics_ABRAHAMA', table_type='transient')

def main(session):
    dbt = dbtObj(session.table)
    df = model(dbt, session)
    materialize(session, df, dbt.this)
    return "OK"

  