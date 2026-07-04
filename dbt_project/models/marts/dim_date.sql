{{ config(
    materialized='table'
) }}

with date_series as (
    select *
    from unnest(generate_date_array('2025-01-01', '2026-12-31', interval 1 day)) as date_id
),

final as (
    select
        date_id,
        extract(year from date_id) as year,
        extract(month from date_id) as month,
        format_date('%B', date_id) as month_name,
        extract(day from date_id) as day,
        extract(dayofweek from date_id) as day_of_week,
        format_date('%A', date_id) as day_name,
        extract(quarter from date_id) as quarter
    from date_series
)

select * from final