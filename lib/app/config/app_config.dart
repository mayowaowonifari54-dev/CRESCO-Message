/// Centralized application configuration for CRESCO Message.
///
/// This class contains non-secret configuration values that describe
/// the application and its current environment.
///
/// Never place passwords, private keys, API secrets, service-account
/// credentials, or other sensitive values in this file.
abstract final class AppConfig {
  // ─────────────────────────────────────────────────────────────────────────
  // Application Identity
  // ─────────────────────────────────────────────────────────────────────────

  /// Official product name.
  static const String appName = 'CRESCO Message';

  /// Company responsible for the product.
  static const String companyName = 'CRESCO Studio';

  /// Current development version.
  static const String appVersion = '0.1.0';

  // ─────────────────────────────────────────────────────────────────────────
  // Environment
  // ─────────────────────────────────────────────────────────────────────────

  /// Current application environment.
  ///
  /// Development is used while we are building the product.
  /// Test and production environments will be introduced when needed.
  static const AppEnvironment environment = AppEnvironment.development;

  // ─────────────────────────────────────────────────────────────────────────
  // Feature Configuration
  // ─────────────────────────────────────────────────────────────────────────

  /// Whether development-only features are enabled.
  static const bool enableDevelopmentFeatures = true;

  /// Whether emergency communication development features are enabled.
  ///
  /// This does not mean the emergency network is currently implemented.
  /// It only provides a configuration point for future development.
  static const bool enableEmergencyFeatures = false;

  /// Whether CRESCO AI integration is enabled.
  ///
  /// The shared CRESCO AI architecture will be connected later.
  static const bool enableCrescoAi = false;

  // ─────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────

  /// Whether the application is running in development mode.
  static bool get isDevelopment =>
      environment == AppEnvironment.development;

  /// Whether the application is running in test mode.
  static bool get isTest => environment == AppEnvironment.test;

  /// Whether the application is running in production mode.
  static bool get isProduction =>
      environment == AppEnvironment.production;
}

/// Supported CRESCO Message application environments.
enum AppEnvironment {
  development,
  test,
  production,
}