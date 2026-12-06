SELECT
    id::VARCHAR AS id,
    TRIM(headline::VARCHAR) AS headline,
    TO_TIMESTAMP_NTZ(datetime::NUMBER, 0) AS datetime,
    LOWER(TRIM(category)) AS category,
    TRIM(source::VARCHAR) AS source,
    UPPER(TRIM(related)) AS related,
    COALESCE(TRIM(summary), '') AS summary,
    TRIM(url::VARCHAR) AS url,
    TRIM(image::VARCHAR) AS image

FROM {{ source('snowbearair', 'NEWS_SHIN_S') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY id
    ORDER BY load_date DESC, datetime DESC
) = 1