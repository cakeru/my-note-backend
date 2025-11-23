# Backend — How to run (manual & Docker)

This file documents how to run the Django backend for development and in Docker.

Prerequisites
- Python 3.12 (recommended) and pip (if running locally)
- PostgreSQL for local DB (or use the included docker-compose DB service)
- Docker Engine if running via Docker

Run locally (host)
1. Create a virtual environment and install deps:

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

2. Configure environment variables (optional for dev):
- DATABASE settings in `config/settings.py` are currently set to use DB host `db` and port `5432` by default. For local host DB, change them to `localhost` and the correct port.

3. Run migrations and start dev server:

```bash
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

4. Create a superuser if needed:

```bash
python manage.py createsuperuser
```

Run in Docker (development)
1. From repo root build and run:

```bash
docker compose up --build
```

2. The backend dev server will be reachable at:

```
http://localhost:8000/
```

Common Docker commands
- Tail logs:

```bash
docker compose logs -f backend
```

- Run migrations inside the container:

```bash
docker compose exec backend python manage.py migrate
```

- Create superuser inside the container:

```bash
docker compose exec backend python manage.py createsuperuser
```

Notes and tips
- We recommend running migrations at container startup (entrypoint) or as a separate release step. A small `docker-entrypoint.sh` exists in the repository which waits for Postgres and runs `migrate` before starting the server; you can enable it by setting it as `ENTRYPOINT` in the Dockerfile (or run migrations manually as shown above).
- For production, use Gunicorn/Uvicorn behind a reverse proxy and run migrations as part of your CI/CD or release process.

Troubleshooting
- If backend cannot connect to Postgres, verify `docker compose ps` and `docker compose logs db`.
- If port conflicts exist with local Postgres, either stop the local service or change the host mapping for Postgres in `docker-compose.yml`.
