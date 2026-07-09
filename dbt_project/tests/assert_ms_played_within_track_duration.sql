-- Falha se algum stream tiver reproduzido mais milissegundos do que a duração da própria faixa,
-- o que indicaria telemetria inconsistente inflando os KPIs de tempo ouvido.
select
    fs.stream_id,
    fs.ms_played,
    dt.duration_ms
from {{ ref('fact_streams') }} fs
inner join {{ ref('dim_track') }} dt on fs.track_id = dt.track_id
where fs.ms_played > dt.duration_ms
