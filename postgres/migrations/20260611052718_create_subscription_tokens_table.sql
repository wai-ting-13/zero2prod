CREATE TABLE newsletter.subscription_tokens(
    subscription_token TEXT NOT NULL,
    subscriber_id uuid NOT NULL
    REFERENCES newsletter.subscriptions (id),
    PRIMARY KEY (subscription_token)
);
