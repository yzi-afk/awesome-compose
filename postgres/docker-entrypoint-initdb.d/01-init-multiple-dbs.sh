#!/usr/bin/env bash
set -euo pipefail

# Create additional databases from POSTGRES_MULTIPLE_DATABASES (comma-separated)
# Example: POSTGRES_MULTIPLE_DATABASES=app_db,analytics_db

if [[ -z "${POSTGRES_MULTIPLE_DATABASES:-}" ]]; then
  echo "POSTGRES_MULTIPLE_DATABASES is not set; skipping extra DB creation."
  exit 0
fi

IFS="," read -ra DBS <<< "$POSTGRES_MULTIPLE_DATABASES"
for db in "${DBS[@]}"; do
  db_trimmed="$(echo "$db" | xargs)"
  if [[ -n "$db_trimmed" ]]; then
    echo "Creating database: $db_trimmed"
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "postgres" <<-EOSQL
      CREATE DATABASE "$db_trimmed";
EOSQL
  fi
done
