import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/bus_stop.dart';

class PlaceSuggestion {
  final String title;
  final String subtitle;
  final double lat;
  final double lng;
  PlaceSuggestion(this.title, this.subtitle, this.lat, this.lng);

  BusStop toStop() => BusStop(title, '', lat, lng, subtitle);
}

/// Free place search using OpenStreetMap Nominatim (no API key, no billing).
/// Finds cities, towns, villages and bus stands inside Tamil Nadu.
/// Usage policy: max 1 request/second and a real User-Agent - the search
/// box is debounced for that reason.
class PlacesService {
  static const _host = 'nominatim.openstreetmap.org';
  static const _headers = {
    'User-Agent': 'VizhithunaiApp/1.0 (student project)',
    'Accept-Language': 'en',
  };

  Future<List<PlaceSuggestion>> autocomplete(String input) async {
    final q = input.trim();
    if (q.length < 3) return [];
    final uri = Uri.https(_host, '/search', {
      'q': q,
      'format': 'jsonv2',
      'countrycodes': 'in',
      // Tamil Nadu bounding box: west,north,east,south
      'viewbox': '76.2,13.6,80.4,8.0',
      'bounded': '1',
      'limit': '8',
      'accept-language': 'en',
    });
    final res =
        await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return [];
    final list = jsonDecode(res.body) as List;
    return list.map((e) {
      final display = (e['display_name'] ?? '') as String;
      final parts = display.split(',').map((s) => s.trim()).toList();
      final name = ((e['name'] ?? '') as String).isNotEmpty
          ? e['name'] as String
          : (parts.isNotEmpty ? parts.first : 'Place');
      final sub = parts.skip(1).take(3).join(', ');
      return PlaceSuggestion(
        name,
        sub,
        double.parse(e['lat'].toString()),
        double.parse(e['lon'].toString()),
      );
    }).toList();
  }

  /// Name for a point the user tapped on the map (village, bus stop...).
  Future<String> reverseName(double lat, double lng) async {
    try {
      final uri = Uri.https(_host, '/reverse', {
        'lat': '$lat',
        'lon': '$lng',
        'format': 'jsonv2',
        'zoom': '14',
        'accept-language': 'en',
      });
      final res =
          await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final j = jsonDecode(res.body) as Map<String, dynamic>;
        final a = (j['address'] ?? {}) as Map<String, dynamic>;
        for (final k in ['village', 'town', 'city', 'suburb', 'hamlet', 'county']) {
          if (a[k] != null) return a[k] as String;
        }
        if ((j['name'] ?? '') != '') return j['name'] as String;
      }
    } catch (_) {}
    return 'Selected location';
  }
}
