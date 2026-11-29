import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../models/bus_stop.dart';
import '../services/journey_controller.dart';
import '../services/places_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'live_tracking_screen.dart';

class DestinationScreen extends StatefulWidget {
  const DestinationScreen({super.key});

  @override
  State<DestinationScreen> createState() => _DestinationScreenState();
}

class _DestinationScreenState extends State<DestinationScreen> {
  final _search = TextEditingController();
  final _places = PlacesService();
  final MapController _map = MapController();
  bool _mapReady = false;
  BusStop? _selected;
  bool _starting = false;
  bool _searching = false;
  Timer? _debounce;
  List<PlaceSuggestion> _remote = [];

  List<BusStop> get _local {
    final q = _search.text.trim().toLowerCase();
    final all = kBusStops;
    if (q.isEmpty) return all;
    return all
        .where((s) =>
            s.name.toLowerCase().contains(q) ||
            s.district.toLowerCase().contains(q) ||
            s.tamil.contains(q))
        .toList();
  }

  void _onChanged(String _) {
    setState(() {});
    _debounce?.cancel();
    // 800 ms debounce keeps us within Nominatim's 1 request/second rule
    _debounce = Timer(const Duration(milliseconds: 800), () async {
      final q = _search.text.trim();
      if (q.length < 3) {
        if (mounted) setState(() => _remote = []);
        return;
      }
      setState(() => _searching = true);
      try {
        final r = await _places.autocomplete(q);
        if (mounted) setState(() => _remote = r);
      } catch (_) {
        if (mounted) setState(() => _remote = []);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  void _select(BusStop s) {
    FocusScope.of(context).unfocus();
    setState(() => _selected = s);
    if (_mapReady) _map.move(LatLng(s.lat, s.lng), 12);
  }

  /// Tap anywhere on the map to choose a village / bus stop / any point.
  Future<void> _pickOnMap(LatLng p) async {
    final name = await _places.reverseName(p.latitude, p.longitude);
    _select(BusStop(name, '', p.latitude, p.longitude, 'Picked on map'));
  }

  Future<void> _goMyLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) showMsg(context, 'Location permission is required');
        return;
      }
      final p = await Geolocator.getCurrentPosition();
      if (_mapReady) _map.move(LatLng(p.latitude, p.longitude), 13);
    } catch (e) {
      if (mounted) showMsg(context, 'Could not get location');
    }
  }

  Future<bool> _ensurePermissions() async {
    if (!kIsWeb && !await Geolocator.isLocationServiceEnabled()) {
      if (mounted) showMsg(context, 'Please turn on GPS / Location');
      await Geolocator.openLocationSettings();
      return false;
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
      if (mounted) showMsg(context, 'Location permission is required');
      if (p == LocationPermission.deniedForever && !kIsWeb) {
        await openAppSettings();
      }
      return false;
    }
    if (!kIsWeb) {
      // Ask for "Allow all the time" so tracking continues with phone locked.
      if (p == LocationPermission.whileInUse) {
        await Permission.locationAlways.request();
      }
      await Permission.notification.request();
    }
    return true;
  }

  Future<void> _confirm() async {
    if (_selected == null) {
      showMsg(context, 'Select a destination first');
      return;
    }
    setState(() => _starting = true);
    try {
      if (!await _ensurePermissions()) return;
      await context.read<JourneyController>().start(_selected!);
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const LiveTrackingScreen()));
    } catch (e) {
      if (mounted) showMsg(context, 'Could not start: $e');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final local = _local;
    final localNames = local.map((e) => e.name.toLowerCase()).toSet();
    final remote =
        _remote.where((r) => !localNames.contains(r.title.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Select Destination')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Search any city, town or village...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 230,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final s in local)
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.location_on,
                        color: _selected?.name == s.name
                            ? AppColors.red
                            : AppColors.blue),
                    title: Text(
                        s.tamil.isEmpty ? s.name : '${s.name}  •  ${s.tamil}',
                        style: TextStyle(
                            fontWeight: _selected?.name == s.name
                                ? FontWeight.w800
                                : FontWeight.w500)),
                    subtitle: s.district.isEmpty
                        ? null
                        : Text('${s.district} district',
                            style: const TextStyle(fontSize: 11)),
                    trailing: _selected?.name == s.name
                        ? const Icon(Icons.check_circle, color: AppColors.green)
                        : null,
                    onTap: () => _select(s),
                  ),
                if (remote.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: Text('More places (OpenStreetMap)',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted)),
                  ),
                for (final r in remote)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.place_outlined,
                        color: AppColors.blue),
                    title: Text(r.title),
                    subtitle: Text(r.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11)),
                    onTap: () => _select(r.toStop()),
                  ),
                if (local.isEmpty && remote.isEmpty && !_searching)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                        'No match. Try another spelling, or tap the map to pick the stop.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: const LatLng(10.9, 78.4),
                    initialZoom: 6.6,
                    onMapReady: () => _mapReady = true,
                    onTap: (_, point) => _pickOnMap(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.vizhithunai.vizhithunai_app',
                    ),
                    MarkerLayer(markers: [
                      if (_selected != null)
                        Marker(
                          point: LatLng(_selected!.lat, _selected!.lng),
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: const Icon(Icons.location_on,
                              size: 44, color: AppColors.red),
                        ),
                    ]),
                    const SimpleAttributionWidget(
                      source: Text('OpenStreetMap contributors'),
                    ),
                  ],
                ),
                Positioned(
                  right: 12,
                  bottom: 36,
                  child: FloatingActionButton.small(
                    heroTag: 'myloc',
                    backgroundColor: Colors.white,
                    onPressed: _goMyLocation,
                    child: const Icon(Icons.my_location, color: AppColors.blue),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: ElevatedButton(
                onPressed: _starting ? null : _confirm,
                child: _starting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_selected == null
                        ? 'Confirm'
                        : 'Confirm & Start - ${_selected!.name}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
