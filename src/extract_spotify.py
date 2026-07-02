import os
import random
import pandas as pd
from datetime import datetime, timedelta
from faker import Faker
from google.cloud import bigquery
from dotenv import load_dotenv

load_dotenv()
fake = Faker(['pt_BR'])

def load_to_bigquery(df, table_name):
    """Carrega o DataFrame para o BigQuery na camada RAW, criando o dataset se não existir"""
    client = bigquery.Client()
    project_id = os.getenv("GCP_PROJECT_ID")
    
    # 1. Garante que o dataset 'raw' existe
    dataset_id = f"{project_id}.raw"
    from google.cloud.exceptions import NotFound
    
    try:
        client.get_dataset(dataset_id)
    except NotFound:
        print(f"✨ Dataset 'raw' não encontrado. Criando dataset no projeto {project_id}...")
        dataset = bigquery.Dataset(dataset_id)
        dataset.location = "US"  # Altere para a região que preferir, se necessário
        client.create_dataset(dataset, timeout=30)
        print(f"✅ Dataset 'raw' criado com sucesso!")

    # 2. Faz a carga da tabela
    table_id = f"{dataset_id}.{table_name}"
    job_config = bigquery.LoadJobConfig(
        write_disposition="WRITE_TRUNCATE",
    )
    
    job = client.load_table_from_dataframe(df, table_id, job_config=job_config)
    job.result()
    print(f"✅ {len(df)} linhas carregadas com sucesso em: {table_id}")

def generate_full_mock_data(num_artists=30, num_albums=60, num_tracks=300, num_users=150, num_streams=8000):
    """Gera dados simulados completos e consistentes para simular o ecossistema Spotify"""
    print("⏳ Gerando catálogo simulado de Artistas, Álbuns e Músicas...")
    
    # 1. Gerar Artistas
    artists_data = []
    artist_ids = [f"art_{i:04d}" for i in range(1, num_artists + 1)]
    for a_id in artist_ids:
        artists_data.append({
            "artist_id": a_id,
            "artist_name": fake.name() if random.random() > 0.3 else f"Banda {fake.word().title()}",
            "extracted_at": datetime.utcnow().isoformat()
        })
    df_artists = pd.DataFrame(artists_data)

    # 2. Gerar Álbuns
    albums_data = []
    album_ids = [f"alb_{i:04d}" for i in range(1, num_albums + 1)]
    for al_id in album_ids:
        artist = random.choice(artists_data)
        release_date = fake.date_between(start_date="-10y", end_date="now")
        albums_data.append({
            "album_id": al_id,
            "album_name": f"Álbum {fake.word().title()}",
            "album_release_date": release_date.isoformat(),
            "total_tracks": random.randint(5, 15),
            "artist_id": artist["artist_id"],
            "extracted_at": datetime.utcnow().isoformat()
        })
    df_albums = pd.DataFrame(albums_data)

    # 3. Gerar Músicas (Tracks)
    tracks_data = []
    track_ids = [f"trk_{i:04d}" for i in range(1, num_tracks + 1)]
    for t_id in track_ids:
        album = random.choice(albums_data)
        tracks_data.append({
            "track_id": t_id,
            "track_name": f"Música {fake.word().title()}",
            "track_popularity": random.randint(10, 100),
            "duration_ms": random.randint(120000, 300000), # 2 a 5 minutos
            "album_id": album["album_id"],
            "artist_id": album["artist_id"],
            "extracted_at": datetime.utcnow().isoformat()
        })
    df_tracks = pd.DataFrame(tracks_data)

    print("⏳ Gerando dados fictícios de Usuários e Telemetria de Streaming...")
    
    # 4. Gerar Usuários
    users_data = []
    user_ids = [f"usr_{i:04d}" for i in range(1, num_users + 1)]
    plans = ["free", "premium_individual", "premium_duo", "premium_family"]
    countries = ["BR", "US", "AR", "MX", "PT"]
    
    for u_id in user_ids:
        users_data.append({
            "user_id": u_id,
            "user_name": fake.name(),
            "user_email": fake.email(),
            "country": random.choice(countries),
            "subscription_plan": random.choice(plans),
            "created_at": fake.date_time_between(start_date="-1y", end_date="now").isoformat()
        })
    df_users = pd.DataFrame(users_data)
    
    # 5. Gerar Streams (Histórico de Escuta)
    streams_data = []
    devices = ["mobile", "desktop", "smart_tv", "speaker"]
    
    for i in range(1, num_streams + 1):
        user = random.choice(users_data)
        track = random.choice(tracks_data)
        
        user_created = datetime.fromisoformat(user["created_at"])
        stream_time = fake.date_time_between(start_date=user_created, end_date="now")
        
        streams_data.append({
            "stream_id": f"str_{i:07d}",
            "user_id": user["user_id"],
            "track_id": track["track_id"],
            "streamed_at": stream_time.isoformat(),
            "device": random.choice(devices),
            "ms_played": random.randint(30000, int(track["duration_ms"])) # Garante que ouviu de 30s até o tempo total da música
        })
    df_streams = pd.DataFrame(streams_data)
    
    return df_artists, df_albums, df_tracks, df_users, df_streams

if __name__ == "__main__":
    # Removemos a dependência da API e chamamos o gerador completo
    df_artists, df_albums, df_tracks, df_users, df_streams = generate_full_mock_data()
    
    # Carga limpa na camada RAW do BigQuery
    print("\n🚀 Iniciando carga no Google BigQuery...")
    load_to_bigquery(df_artists, "raw_artists")
    load_to_bigquery(df_albums, "raw_albums")
    load_to_bigquery(df_tracks, "raw_tracks")
    load_to_bigquery(df_users, "raw_users")
    load_to_bigquery(df_streams, "raw_streams")
    
    print("\n🚀 FASE 1 CONCLUÍDA COM SUCESSO: O BigQuery está populado com dados consistentes!")