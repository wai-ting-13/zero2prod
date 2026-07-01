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
