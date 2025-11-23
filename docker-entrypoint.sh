#!/bin/sh
set -e

# wait for Postgres
echo "Waiting for postgres at ${DATABASE_HOST:-db}:${DATABASE_PORT:-5432}..."

RETRIES=30
until pg_isready -h "${DATABASE_HOST:-db}" -p "${DATABASE_PORT:-5432}" -U "${DATABASE_USER:-postgres}" || [ $RETRIES -le 0 ]; do
  echo "Postgres is unavailable - sleeping"
  sleep 1
  RETRIES=$((RETRIES - 1))
done

if [ $RETRIES -le 0 ]; then
  echo "Postgres did not become available - exiting"
  exit 1
fi

# Run migrations and collectstatic (collectstatic is optional for dev)
echo "Running migrations..."
python manage.py migrate --noinput

# Optionally collect static files in production builds
# echo "Collecting static files..."
# python manage.py collectstatic --noinput

# Execute the container's main process (what's set as CMD in the Dockerfile)
exec "$@"
