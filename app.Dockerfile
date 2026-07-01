# Builder stage
FROM rust:1.96.0-slim-bookworm AS builder
WORKDIR /app
RUN apt update && apt install lld clang pkg-config libssl-dev -y
COPY Cargo.toml .
COPY Cargo.lock .
COPY src/ ./src/
COPY .sqlx/ ./.sqlx/
ENV SQLX_OFFLINE=true
RUN cargo build --release

# Runtime stage
FROM debian:bookworm-slim AS runtime
WORKDIR /app
RUN apt-get update -y \
    && apt-get install -y --no-install-recommends openssl ca-certificates \
    && apt-get autoremove -y \
    && apt-get clean -y \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/target/release/zero2prod zero2prod
COPY configuration configuration
ENV APP_ENVIRONMENT=local_docker
ENTRYPOINT ["./zero2prod"]
