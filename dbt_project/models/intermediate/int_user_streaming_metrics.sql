with streams as (
    select * from {{ ref('stg_streams') }}
),

aggregated as (
    select
        user_id,
        cast(streamed_at as date) as stream_date,
        count(distinct stream_id) as total_streams,
        sum(ms_played) as total_ms_played,
        -- Transforma milissegundos acumulados em minutos ouvidos no dia
        round(sum(ms_played) / 60000, 2) as total_minutes_played,
        
        -- Conta quantas vezes o usuário trocou de música com menos de 60 segundos (simulando um "skip")
        count(distinct case when ms_played < 60000 then stream_id end) as count_skips,
        
        -- Dispositivos mais utilizados no dia por aquele usuário (Ajustado com LOWER)
        count(distinct case when lower(device_type) = 'mobile' then stream_id end) as mobile_streams,
        count(distinct case when lower(device_type) = 'desktop' then stream_id end) as desktop_streams
    from streams
    group by 1, 2
)

select * from aggregated