#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

if command -v docker-compose >/dev/null 2>&1; then
    compose=(docker-compose)
elif docker compose version >/dev/null 2>&1; then
    compose=(docker compose)
else
    echo "Docker Compose was not found. Install the Docker Compose plugin or standalone docker-compose." >&2
    exit 1
fi

"${compose[@]}" -f docker-compose-old.yml up -d --no-recreate

echo "Waiting for PostgreSQL to become ready..."
for attempt in {1..30}; do
    if docker exec shop-postgres pg_isready -U postgres -d postgres >/dev/null 2>&1; then
        break
    fi
    if [[ "${attempt}" == 30 ]]; then
        echo "PostgreSQL did not become ready in time." >&2
        exit 1
    fi
    sleep 2
done

# POSTGRES_PASSWORD only applies when the data volume is first initialized.
# Keep the role password in an existing volume aligned with docker-compose-old.yml.
docker exec shop-postgres psql -U postgres -d postgres \
    -c "ALTER ROLE postgres WITH PASSWORD 'postgres'"

for database in ecom_product_db ecom_inventory_db ecom_payment_db ecom_order_db ecom_auth_db; do
    exists="$(docker exec shop-postgres psql -U postgres -d postgres -tAc \
        "SELECT 1 FROM pg_database WHERE datname = '${database}'")"
    if [[ "${exists//[[:space:]]/}" != "1" ]]; then
        docker exec shop-postgres createdb -U postgres "${database}"
    fi
done

echo "PostgreSQL, Redis, Kafka, and the service databases are ready."
