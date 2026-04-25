import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/hair_journey_result.dart';

class HairJourneyApiService {
  HairJourneyApiService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? _defaultBaseUrl;

  static const String _defaultBaseUrl = 'http://51.21.1.14';
  final http.Client _client;
  final String _baseUrl;

  Future<HairJourneyResult> generateHairJourney(File imageFile) async {
    final uri = Uri.parse('$_baseUrl/api/v1/hair-journey/generate');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path),
    );

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _extractErrorMessage(response.body);
      throw HttpException(message, uri: uri);
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;

    final result = HairJourneyResult.fromJson(body);
    return result.withFourMonthTimeline();
  }

  String _extractErrorMessage(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic>) {
        return decoded['detail']?.toString() ??
            decoded['error_message']?.toString() ??
            'Hair journey generation failed';
      }
    } catch (_) {
      // Fall through to the raw response text.
    }

    final trimmed = responseBody.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    return 'Hair journey generation failed';
  }
}
