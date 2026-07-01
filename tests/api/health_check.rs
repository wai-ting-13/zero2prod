use crate::common;

#[tokio::test]
async fn health_check_works() {
    // Arrange
    let test_app = common::spawn_app().await;
    let address = test_app.app_address.clone();
    let client = reqwest::Client::new();

    // Act
    let response = client
        .get(format!("{}/health_check", &address))
        .send()
        .await
        .expect("Failed to execute request.");

    // Assert
    assert!(response.status().is_success());
    assert_eq!(Some(0), response.content_length());
}
