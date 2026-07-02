with source as (
    select * from {{ source('spotify_raw', 'raw_artists') }}
),

renamed as (
    select
        cast(artist_id as string) as artist_id,
        trim(artist_name) as artist_name,
        cast(extracted_at as timestamp) as extracted_at
    from source
)

select * from renamed