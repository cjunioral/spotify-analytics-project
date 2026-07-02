with source as (
    select * from {{ source('spotify_raw', 'raw_albums') }}
),

renamed as (
    select
        cast(album_id as string) as album_id,
        trim(album_name) as album_name,
        cast(album_release_date as date) as release_date,
        cast(total_tracks as int64) as total_tracks,
        cast(artist_id as string) as artist_id,
        cast(extracted_at as timestamp) as extracted_at
    from source
)

select * from renamed