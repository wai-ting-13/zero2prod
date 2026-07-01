#!/bin/sh
# Use it only in local or staging environment

# # Variables
# 1. Database Config
DB_PORT=5432
DB_NAME=$1
DB_SCHEMA_NAME=newsletter

# 2. Postgres Admin
DB_SUPERUSER_USERNAME=postgres_admin
DB_SUPERUSER_PASSWORD=password_admin

# 3. App User
DB_APPUSER_USERNAME=app

# # Create Testing Database
# 1. Drop App Testing Database
PGPASSWORD="${DB_SUPERUSER_PASSWORD}" psql -h localhost -U "${DB_SUPERUSER_USERNAME}" \
    -c "DROP DATABASE IF EXISTS ${DB_NAME} WITH (FORCE);"

# 2. Create Testing App Database owned by PgAdmin
PGPASSWORD="${DB_SUPERUSER_PASSWORD}" psql -h localhost -U "${DB_SUPERUSER_USERNAME}" \
    -c "CREATE DATABASE ${DB_NAME} OWNER ${DB_SUPERUSER_USERNAME};"

# 3. Create schema called `newsletter` owned by PgAdmin
PGPASSWORD="${DB_SUPERUSER_PASSWORD}" psql -h localhost -U "${DB_SUPERUSER_USERNAME}" -d "${DB_NAME}" \
    -c "CREATE SCHEMA IF NOT EXISTS ${DB_SCHEMA_NAME} AUTHORIZATION ${DB_SUPERUSER_USERNAME};"

# 4. Grant Database Access to App User
PGPASSWORD="${DB_SUPERUSER_PASSWORD}" psql -h localhost -U "${DB_SUPERUSER_USERNAME}" -d "${DB_NAME}" \
    -c "GRANT CONNECT ON DATABASE ${DB_NAME} TO ${DB_APPUSER_USERNAME};"

# 5. Grant Schema Access to App User
PGPASSWORD="${DB_SUPERUSER_PASSWORD}" psql -h localhost -U "${DB_SUPERUSER_USERNAME}" -d "${DB_NAME}" \
    -c "GRANT USAGE, CREATE ON SCHEMA ${DB_SCHEMA_NAME} TO ${DB_APPUSER_USERNAME};"

# 6. Grant Default Privilege on Tables in the Schema to App User
PGPASSWORD="${DB_SUPERUSER_PASSWORD}" psql -h localhost -U "${DB_SUPERUSER_USERNAME}" -d "${DB_NAME}" \
    -c "ALTER DEFAULT PRIVILEGES IN SCHEMA ${DB_SCHEMA_NAME} GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO ${DB_APPUSER_USERNAME};"

PGPASSWORD="${DB_SUPERUSER_PASSWORD}" psql -h localhost -U "${DB_SUPERUSER_USERNAME}" -d "${DB_NAME}" \
    -c "ALTER DEFAULT PRIVILEGES IN SCHEMA ${DB_SCHEMA_NAME} GRANT USAGE, SELECT ON SEQUENCES TO ${DB_APPUSER_USERNAME};"

# 7. Run SQLx migration with `DATABASE_URL`
export DATABASE_URL="postgres://${DB_SUPERUSER_USERNAME}:${DB_SUPERUSER_PASSWORD}@localhost:${DB_PORT}/${DB_NAME}?options=-c%20search_path=${DB_SCHEMA_NAME}"
SCRIPT_DIR=$(dirname "$0")
sqlx migrate run --source "${SCRIPT_DIR}/migrations"
