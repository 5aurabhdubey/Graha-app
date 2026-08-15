import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chart_data.dart';

/// IMPORTANT: Never call Prokerala or OpenAI directly from the Flutter app
/// with an embedded API key — either key would be extractable from the
/// compiled app. This service talks to your OWN backend (see /graha_backend
/// in this project), which holds both keys server-side and proxies:
///
///   1. POST /api/kundali  -> backend calls Prokerala, geocodes the birth
///                            place, returns chart + dasha + doshas + transits
///   2. POST /api/chat     -> backend sends {question, chart context, history}
///                            to OpenAI, returns the AI astrologer's reply
///
/// Replace `_baseUrl` with your deployed backend URL.
class AstrologyService {
  ///static const String _baseUrl = 'http://10.0.2.2:8080/api';
  static const String _baseUrl = 'http://10.208.99.239:8080/api';

  /// Generates the full chart bundle for a given birth profile — houses,
  /// planets, current dasha periods, doshas, and today's transits.
  static Future<ChartBundle> generateKundali(BirthProfile profile) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/kundali'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(profile.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to generate kundali: ${response.statusCode} ${response.body}');
    }

    return ChartBundle.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// Sends a chat question along with the user's chart context and prior
  /// turns, and gets back an AI-generated, chart-grounded reply from Graha.
  static Future<String> askQuestion({
    required String question,
    required String userName,
    required ChartBundle chart,
    required List<ChatMessage> history,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'question': question,
        'name': userName,
        'history': history
            .map((m) => {'role': m.role, 'content': m.text})
            .toList(),
        ...chart.toChatContext(),
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to get response: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['reply'] as String;
  }

  /// Today's panchang (tithi, nakshatra, auspicious windows) for a place.
  static Future<Map<String, dynamic>> getPanchang(String place) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/panchang'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'place': place}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch panchang: ${response.statusCode}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
