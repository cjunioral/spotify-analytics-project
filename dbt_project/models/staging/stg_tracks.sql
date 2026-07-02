with source as (
    select * from {{ source('spotify_raw', 'raw_tracks') }}
),

renamed as (
    select
        cast(track_id as string) as track_id,
        trim(track_name) as track_name,
        cast(track_popularity as int64) as popularity,
        cast(duration_ms as int64) as duration_ms,
        cast(album_id as string) as album_id,
        cast(artist_id as string) as artist_id,
        cast(extracted_at as timestamp) as extracted_at
    from source
)

select * from renamed