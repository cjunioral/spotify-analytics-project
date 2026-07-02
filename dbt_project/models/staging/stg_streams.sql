with source as (
    select * from {{ source('spotify_raw', 'raw_streams') }}
),

renamed as (
    select
        cast(stream_id as string) as stream_id,
        cast(user_id as string) as user_id,
        cast(track_id as string) as track_id,
        cast(streamed_at as timestamp) as streamed_at,
        lower(trim(device)) as device_type,
        cast(ms_played as int64) as ms_played
    from source
)

select * from renamed