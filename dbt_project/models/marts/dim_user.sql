{{ config(
    materialized='table'
) }}

with users as (
    select * from {{ ref('stg_users') }}
)

select
    user_id,
    user_name,
    user_email,
    country_code,
    subscription_plan,
    account_created_at
from users