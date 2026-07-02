with source as (
    select * from {{ source('spotify_raw', 'raw_users') }}
),

renamed as (
    select
        cast(user_id as string) as user_id,
        trim(user_name) as user_name,
        lower(trim(user_email)) as user_email,
        upper(trim(country)) as country_code,
        initcap(replace(subscription_plan, '_', ' ')) as subscription_plan, -- Ajusta premium_individual para Premium Individual
        cast(created_at as timestamp) as account_created_at
    from source
)

select * from renamed