use crate::{
    authentication::reject_anonymous_users,
    configuration::{DatabaseSettings, Settings},
    email_client::EmailClient,
    routes::*,
};
use actix_session::{SessionMiddleware, storage::RedisSessionStore};
use actix_web_flash_messages::{FlashMessagesFramework, storage::CookieMessageStore};
use secrecy::{ExposeSecret, SecretString};
use sqlx::{PgPool, postgres::PgPoolOptions};
use std::{net::TcpListener, time::Duration};
use tracing_actix_web::TracingLogger;

use actix_web::{
    App, HttpServer,
    cookie::Key,
    dev::Server,
    middleware::from_fn,
    web::{self},
};

pub struct Application {
    port: u16,
    server: Server,
}

pub struct ApplicationBaseUrl(pub String);

#[derive(Clone)]
pub struct HmacSecret(pub SecretString);

impl Application {
    pub async fn build(configuration: Settings) -> Result<Self, anyhow::Error> {
        let connection_pool = get_connection_pool(&configuration.database);

        let address = format!(
            "{}:{}",
            configuration.application.hostname, configuration.application.port
        );
        let listener = TcpListener::bind(address).expect("Failed to bind port");
        let port = listener.local_addr().unwrap().port();

        let sender_email = configuration
            .email_client
            .sender()
            .expect("Invalid sender email address.");

        let timeout = configuration.email_client.timeout();

        let email_client = EmailClient::new(
            configuration.email_client.base_url,
            sender_email,
            configuration.email_client.authorization_token,
            timeout,
        );

        let base_url = format!("{}:{}", configuration.application.base_url, port);

        let server = Self::run(
            listener,
            connection_pool,
            email_client,
            base_url,
            configuration.application.hmac_secret,
            configuration.redis_uri,
        )
        .await?;

        Ok(Self { port, server })
    }

    pub async fn run(
        listener: TcpListener,
        connection_pool: PgPool,
        email_client: EmailClient,
        base_url: String,
        hmac_secret: SecretString,
        redis_uri: SecretString,
    ) -> Result<Server, anyhow::Error> {
        let base_url = web::Data::new(ApplicationBaseUrl(base_url));
        let connection_pool = web::Data::new(connection_pool);
        let email_client = web::Data::new(email_client);
        let secret_key = Key::from(hmac_secret.expose_secret().as_bytes());
        let message_store = CookieMessageStore::builder(secret_key.clone()).build();
        let hmac_secret = web::Data::new(HmacSecret(hmac_secret));
        let message_framework = FlashMessagesFramework::builder(message_store).build();
        let redis_store = RedisSessionStore::new(redis_uri.expose_secret()).await?;
        let server = HttpServer::new(move || {
            App::new()
                .wrap(TracingLogger::default())
                .wrap(message_framework.clone())
                .wrap(SessionMiddleware::new(
                    redis_store.clone(),
                    secret_key.clone(),
                ))
                .route("/", web::get().to(home))
                .route("/login", web::get().to(login_form))
                .route("/login", web::post().to(login))
                .route("/health_check", web::get().to(health_check))
                .route("/subscriptions", web::post().to(subscribe))
                .route("/subscriptions/confirm", web::get().to(confirm))
                .service(
                    web::scope("/admin")
                        .wrap(from_fn(reject_anonymous_users))
                        .route("/dashboard", web::get().to(admin_dashboard))
                        .route("/newsletters", web::get().to(publish_newsletter_form))
                        .route("/newsletters", web::post().to(publish_newsletter))
                        .route("/password", web::get().to(change_password_form))
                        .route("/password", web::post().to(change_password))
                        .route("/logout", web::post().to(log_out)),
                )
                .app_data(connection_pool.clone())
                .app_data(email_client.clone())
                .app_data(base_url.clone())
                .app_data(hmac_secret.clone())
        })
        .listen(listener)?
        .run();
        Ok(server)
    }

    pub async fn run_until_stopped(self) -> Result<(), std::io::Error> {
        self.server.await
    }

    pub fn port(&self) -> u16 {
        self.port
    }
}

pub fn get_connection_pool(configuration: &DatabaseSettings) -> PgPool {
    PgPoolOptions::new()
        .acquire_timeout(Duration::from_secs(2))
        .connect_lazy_with(configuration.with_db())
}
