FROM rust:1.96.0-slim-bookworm
WORKDIR /app
COPY ./migrations/ ./migrations
RUN apt update && apt install lld clang pkg-config libssl-dev -y
RUN cargo install sqlx-cli
ENTRYPOINT [ "sqlx", "migrate", "run" ]
