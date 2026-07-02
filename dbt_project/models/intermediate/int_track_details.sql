with tracks as (
    select * from {{ ref('stg_tracks') }}
),

albums as (
    select * from {{ ref('stg_albums') }}
),

artists as (
    select * from {{ ref('stg_artists') }}
),

enriched as (
    select
        t.track_id,
        t.track_name,
        t.popularity as track_popularity,
        t.duration_ms,
        -- Conversão da duração para minutos para facilitar análises visuais
        round(t.duration_ms / 60000, 2) as duration_minutes,
        
        a.album_id,
        a.album_name,
        a.release_date as album_release_date,
        a.total_tracks as album_total_tracks,
        
        art.artist_id,
        art.artist_name
    from tracks t
    left join albums a on t.album_id = a.album_id
    left join artists art on t.artist_id = art.artist_id
)

select * from enriched