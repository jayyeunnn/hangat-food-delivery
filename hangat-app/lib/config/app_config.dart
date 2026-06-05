/// Konfigurasi environment app.
/// Android Emulator: 10.0.2.2 = localhost mesin host.
/// Physical device: ganti dengan IP LAN mesin development (mis. 192.168.1.x)
class AppConfig {
  AppConfig._();

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );

  static const connectTimeoutMs = 10000;
  static const receiveTimeoutMs = 15000;
}
