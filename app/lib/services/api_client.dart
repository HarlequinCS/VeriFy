import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/scan_result.dart';

/// 10.0.2.2 is the emulator's address for the host PC. Override for a phone:
/// flutter run --dart-define=API_BASE_URL=https://example.ngrok.app/api
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api',
);

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class Trending {
  const Trending({required this.types, required this.domains});

  final Map<String, int> types;
  final Map<String, int> domains;
}

/// How many checks of one kind the account has left today.
class CheckLimit {
  const CheckLimit({required this.limit, required this.remaining});

  final int limit;
  final int remaining;
}

class ApiClient {
  ApiClient({required this.getToken, http.Client? client})
    : _client = client ?? http.Client();

  final Future<String?> Function() getToken;
  final http.Client _client;

  /// Text read from an image has its own daily limit.
  Future<ScanResult> scanMessage(String text, {bool fromImage = false}) async =>
      ScanResult.fromMap(
        await _send('scan/message', {
          'text': text,
          'source': fromImage ? 'image' : 'text',
        }),
      );

  Future<ScanResult> scanUrl(String url) async =>
      ScanResult.fromMap(await _send('scan/url', {'url': url}));

  /// Keyed by 'message', 'link' and 'image'.
  Future<Map<String, CheckLimit>> limits() async {
    final body = await _send('scan/limits');
    return {
      for (final MapEntry(:key, :value) in body.entries)
        if (value case {'limit': int limit, 'remaining': int remaining})
          key: CheckLimit(limit: limit, remaining: remaining),
    };
  }

  Future<String> report(String content, String scamType) async {
    final body = await _send('reports', {
      'content': content,
      'scam_type': scamType,
    });
    return body['message'] as String? ?? 'Report received.';
  }

  Future<Trending> trending() async {
    final body = await _send('reports/trending');
    Map<String, int> counts(String list, String key) => {
      for (final row in body[list] as List? ?? const [])
        row[key] as String: (row['total'] as num).toInt(),
    };
    return Trending(
      types: counts('types', 'scam_type'),
      domains: counts('domains', 'domain'),
    );
  }

  /// Posts when [body] is given, otherwise gets.
  Future<Map<String, dynamic>> _send(
    String path, [
    Map<String, String>? body,
  ]) async {
    final uri = Uri.parse('$apiBaseUrl/$path');
    try {
      final headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await getToken() ?? ''}',
      };
      // Longer than the server's own limits, so it can still return a partial result.
      final response =
          await (body == null
                  ? _client.get(uri, headers: headers)
                  : _client.post(uri, headers: headers, body: jsonEncode(body)))
              .timeout(const Duration(seconds: 65));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 200 && response.statusCode < 300) return data;
      throw ApiException(
        response.statusCode < 500 && data['message'] is String
            ? data['message'] as String
            : 'The server had a problem. Please try again.',
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('The check took too long. Please try again.');
    } on http.ClientException {
      throw const ApiException(
        "Can't reach VeriFy. Check your internet connection.",
      );
    } on Object {
      throw const ApiException('Something went wrong. Please try again.');
    }
  }
}
