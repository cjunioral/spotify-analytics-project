{{ config(
    materialized='table',
    partition_by={
      "field": "stream_date",
      "data_type": "date",
      "granularity": "day"
    },
    cluster_by=["user_id"]
) }}

with metrics as (
    select * from {{ ref('int_user_streaming_metrics') }}
)

select
    user_id,
    stream_date,
    total_streams,
    total_ms_played,
    total_minutes_played,
    count_skips,
    mobile_streams,
    desktop_streams
from metrics