{{ config(
    materialized='table'
) }}

with track_details as (
    select * from {{ ref('int_track_details') }}
)

select
    track_id,
    track_name,
    track_popularity,
    duration_ms,
    duration_minutes,
    album_id,
    album_name,
    album_release_date,
    artist_id,
    artist_name
from track_details