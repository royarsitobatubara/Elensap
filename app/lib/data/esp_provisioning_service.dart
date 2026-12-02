import 'dart:convert';

import 'package:http/http.dart' as http;

class EspProvisioningService {
  EspProvisioningService._();
  static final EspProvisioningService instance = EspProvisioningService._();

  static const String defaultEspBaseUrl = 'http://192.168.4.1';

  Future<void> sendCredentials({
    required String ssid,
    required String password,
    required String userId,
    String baseUrl = defaultEspBaseUrl,
    String endpoint = '/connect',
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'ssid': ssid.trim(),
            'password': password,
            'userId': userId.trim(),
          }),
        )
        .timeout(timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('ESP responded with status ${response.statusCode}');
    }
  }
}