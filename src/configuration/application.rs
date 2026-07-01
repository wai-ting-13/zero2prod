use secrecy::SecretString;

#[derive(serde::Deserialize, Clone)]
pub struct ApplicationSettings {
    pub hostname: String,
    pub port: u16,
    pub base_url: String,
    pub hmac_secret: SecretString,
}
