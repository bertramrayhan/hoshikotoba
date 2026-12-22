import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SettingsService {
  final storage = FlutterSecureStorage();

  Future<String> getBaseUrl() async {
    final String baseUrl = await storage.read(key: 'base_url') ?? '';
    return baseUrl;
  }

  Future<void> setBaseUrl(String baseUrl) async {
    await storage.write(key: 'base_url', value: baseUrl);
  }

  Future<String> getApiKey() async {
    final String apiKey = await storage.read(key: 'api_key') ?? '';
    return apiKey;
  }

  Future<void> setApiKey(String apiKey) async {
    await storage.write(key: 'api_key', value: apiKey);
  }
}
