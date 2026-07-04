{{ config(
    materialized='table',
    partition_by={
      "field": "stream_date",
      "data_type": "date",
      "granularity": "day"
    },
    cluster_by=["user_id", "track_id"]
) }}

with streams as (
    select * from {{ ref('stg_streams') }}
),

final as (
    select
        stream_id,
        user_id,
        track_id,
        cast(streamed_at as date) as stream_date,
        streamed_at,
        device_type,
        ms_played,
        round(ms_played / 60000, 2) as minutes_played
    from streams
)

select * from final