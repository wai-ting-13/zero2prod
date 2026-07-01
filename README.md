# Code for the book _Zero To Production in Rust_

<p align="center">
    <img src="assets/book-cover.jpg" height="250"/>
</p>

Follow the instruction from the book Zero To Production in Rust (the version of yellow cover). However, I have changed some code and project strcutre in the book.

# Differences
## Docker
- Use `docker-compose.yaml` but not initialisation scripts 
  - For database initialisation:
    - `./postgres/init_database.sh` to initialise database (i.e. database, users, schema and permission).
    - Use `sqlx_runner` to perform `sqlx migrate run` (see `docker-compose.yml` and `./postgres/migrations/*.sql`).
- To me, `cargo-chef` is difficult. Hence, I use the simplest build method (see `app.Dockerfile`).

## Postgres Setups
- Added support of TLS (see `docker-compose.yml`).
- Added schema `newsletter`.
- Seperate Database Admin Account and App User Account:
  - Use `DB_SUPERUSER` to perform changes on the entire database.
  - Use `DB_APP_USER` to perform CRUD on schema `newsletter` on database `app`.

## Rust App
### Codebase
- Rearrange the directory structure and code to have better look.
- Change Testing Module to have clean database

### Testing
- At test time, create unique testing database using `./postgres/create_testing_database` with simple UUID. After the test finish, it destorys testing database using `./postgres/drop_testing_database`

# To Do
- [ ] Clean Code (May be?)
