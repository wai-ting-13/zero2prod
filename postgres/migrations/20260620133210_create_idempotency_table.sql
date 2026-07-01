CREATE TYPE newsletter.header_pair AS (
    name TEXT,
    value BYTEA
);

CREATE TABLE newsletter.idempotency (
    user_id uuid NOT NULL REFERENCES newsletter.users(user_id),
    idempotency_key TEXT NOT NULL,
    response_status_code SMALLINT,
    response_headers newsletter.header_pair[],
    response_body BYTEA,
    created_at timestamptz NOT NULL,
    PRIMARY KEY(user_id, idempotency_key)
);
