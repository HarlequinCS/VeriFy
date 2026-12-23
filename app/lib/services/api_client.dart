import 'dart:convert';

import 'package:http/http.dart' as http;

/// 10.0.2.2 is the emulator's address for the host PC. Override for a phone:
/// flutter run --dart-define=API_BASE_URL=https://example.ngrok.app/api
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api',
);

class ApiHealth {
  const ApiHealth({required this.reachable, required this.database});

  final bool reachable;
  final bool database;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ApiHealth> health() async {
    try {
      final response = await _client
          .get(
            Uri.parse('$apiBaseUrl/health'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));
      final body = jsonDecode(response.body);
      final isVerify = body is Map && body['service'] == 'VeriFy API';
      return ApiHealth(
        reachable: isVerify,
        database: isVerify && body['database'] == true,
      );
    } on Exception {
      return const ApiHealth(reachable: false, database: false);
    }
  }
}
