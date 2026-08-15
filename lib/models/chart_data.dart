import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A single planet's placement in the chart — house number is 1..12.
/// In production this comes from your astrology API response, not hardcoded.
class PlanetPlacement {
  final String name;
  final String symbol; // short glyph shown on the chart, e.g. "Su", "Mo"
  final int house;
  final Color color;

  const PlanetPlacement({
    required this.name,
    required this.symbol,
    required this.house,
    required this.color,
  });

  /// Real astrology-API responses vary in exact field names/shape, so this
  /// is deliberately defensive — adjust the key names below once you've
  /// confirmed Prokerala's exact response shape against their current docs.
  factory PlanetPlacement.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? json['planet'] ?? 'Unknown') as String;
    final house = (json['house'] ?? json['position']?['house'] ?? 1) as int;
    final symbol = (json['symbol'] as String?) ?? _symbolFor(name);

    return PlanetPlacement(
      name: name,
      symbol: symbol,
      house: house,
      color: _colorFor(name),
    );
  }

  static String _symbolFor(String planet) {
    const map = {
      'sun': 'Su', 'moon': 'Mo', 'mars': 'Ma', 'mercury': 'Me',
      'jupiter': 'Ju', 'venus': 'Ve', 'saturn': 'Sa', 'rahu': 'Ra', 'ketu': 'Ke',
    };
    return map[planet.toLowerCase()] ?? planet.substring(0, planet.length.clamp(0, 2));
  }

  static Color _colorFor(String planet) {
    switch (planet.toLowerCase()) {
      case 'sun':
        return AppColors.gold;
      case 'moon':
        return AppColors.lavender;
      case 'mars':
        return AppColors.sindoor;
      case 'jupiter':
        return AppColors.success;
      case 'venus':
        return AppColors.goldSoft;
      default:
        return AppColors.ivoryDim;
    }
  }
}

/// Birth details collected during onboarding — the three inputs the whole
/// app is built around.
class BirthProfile {
  final String name;
  final DateTime date;
  final TimeOfDay time;
  final String place;

  const BirthProfile({
    required this.name,
    required this.date,
    required this.time,
    required this.place,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'date': '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}',
    'time': '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}',
    'place': place,
  };
}

enum Sender { user, ai }

class ChatMessage {
  final Sender sender;
  final String text;
  final String? tag; // e.g. "Based on your chart"

  const ChatMessage({required this.sender, required this.text, this.tag});

  /// OpenAI-style role for sending as conversation history to the backend.
  String get role => sender == Sender.user ? 'user' : 'assistant';
}

/// The full chart bundle returned by POST /api/kundali (v2 backend).
/// The client holds onto this and passes the relevant pieces back into
/// every /api/chat call, keeping the backend stateless.
class ChartBundle {
  final String name;
  final String resolvedPlace;
  final Map<String, dynamic> chart;
  final Map<String, dynamic>? dashaPeriods;
  final dynamic doshas; // null if none flagged
  final Map<String, dynamic>? transits;
  final List<PlanetPlacement> planets; // parsed subset used for the chart widget

  const ChartBundle({
    required this.name,
    required this.resolvedPlace,
    required this.chart,
    required this.planets,
    this.dashaPeriods,
    this.doshas,
    this.transits,
  });

  factory ChartBundle.fromJson(Map<String, dynamic> json) {
    final chart = json['chart'] as Map<String, dynamic>? ?? {};
    final rawPlanets = (chart['planets'] as List<dynamic>?) ?? [];

    return ChartBundle(
      name: json['name'] as String? ?? '',
      resolvedPlace: json['resolvedPlace'] as String? ?? '',
      chart: chart,
      dashaPeriods: json['dashaPeriods'] as Map<String, dynamic>?,
      doshas: json['doshas'],
      transits: json['transits'] as Map<String, dynamic>?,
      planets: rawPlanets
          .whereType<Map<String, dynamic>>()
          .map((p) => PlanetPlacement.fromJson(p))
          .toList(),
    );
  }

  /// Compact payload sent back to /api/chat — avoid re-sending the entire
  /// raw chart if it's huge; trim to what the prompt actually needs.
  Map<String, dynamic> toChatContext() => {
        'chart': chart,
        'dashaPeriods': dashaPeriods,
        'doshas': doshas,
        'transits': transits,
      };
}
