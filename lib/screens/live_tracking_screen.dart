import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../services/journey_controller.dart';
import '../theme.dart';
import 'wake_alert_screen.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  final MapController _map = MapController();
  bool _ready = false;
  bool _alertOpen = false;
  bool _fitted = false;

  String _fmtDistance(double m) =>
      m >= 1000 ? '${(m / 1000).toStringAsFixed(1)} km' : '${m.round()} m';

  String _fmtEta(Duration? d) {
    if (d == null) return '--';
    if (d.inMinutes >= 60) return '${d.inHours} h ${d.inMinutes % 60} min';
    return '${d.inMinutes} min';
  }

  void _maybeShowAlert(JourneyController j) {
    if (j.alarmRinging && !_alertOpen) {
      _alertOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await Navigator.push(context,
            MaterialPageRoute(builder: (_) => const WakeAlertScreen()));
        _alertOpen = false;
      });
    }
  }

  void _follow(JourneyController j) {
    final p = j.position;
    if (p == null || !_ready) return;
    final me = LatLng(p.latitude, p.longitude);
    final dest = LatLng(j.destination!.lat, j.destination!.lng);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_fitted) {
        _fitted = true;
        _map.fitCamera(CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([me, dest]),
          padding: const EdgeInsets.all(80),
        ));
      } else {
        _map.move(me, _map.camera.zoom);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final j = context.watch<JourneyController>();
    if (!j.active || j.destination == null) {
      return const Scaffold(body: Center(child: Text('No active journey')));
    }
    _maybeShowAlert(j);
    _follow(j);

    final dest = LatLng(j.destination!.lat, j.destination!.lng);
    final me = j.position == null
        ? null
        : LatLng(j.position!.latitude, j.position!.longitude);

    return Scaffold(
      appBar: AppBar(title: const Text('Live Tracking')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: dest,
              initialZoom: 9,
              onMapReady: () => setState(() => _ready = true),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vizhithunai.vizhithunai_app',
              ),
              // 500 m wake-up zone around the destination
              CircleLayer(circles: [
                CircleMarker(
                  point: dest,
                  radius: 500,
                  useRadiusInMeter: true,
                  color: AppColors.red.withOpacity(0.15),
                  borderColor: AppColors.red,
                  borderStrokeWidth: 2,
                ),
              ]),
              PolylineLayer(polylines: [
                if (j.trail.length > 1)
                  Polyline(
                    points: j.trail.map((e) => LatLng(e.lat, e.lng)).toList(),
                    strokeWidth: 5,
                    color: AppColors.blue,
                  ),
                if (me != null)
                  Polyline(
                    points: [me, dest],
                    strokeWidth: 3,
                    color: AppColors.yellow,
                    pattern: StrokePattern.dashed(segments: const [14, 10]),
                  ),
              ]),
              MarkerLayer(markers: [
                Marker(
                  point: dest,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: const Icon(Icons.location_on,
                      size: 44, color: AppColors.red),
                ),
                if (me != null)
                  Marker(
                    point: me,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.blue,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black38, blurRadius: 6)
                        ],
                      ),
                      child: const Icon(Icons.directions_bus,
                          color: Colors.white, size: 22),
                    ),
                  ),
              ]),
              const SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors'),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 12)
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (j.missedStop)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: AppColors.red.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8)),
                        child: const Text('⚠ You may have passed your stop!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: AppColors.red,
                                fontWeight: FontWeight.w700)),
                      ),
                    Row(children: [
                      const Icon(Icons.directions_bus,
                          size: 36, color: AppColors.blue),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              j.position == null
                                  ? 'Getting GPS...'
                                  : _fmtDistance(j.distanceMeters),
                              style: const TextStyle(
                                  fontSize: 26, fontWeight: FontWeight.w800)),
                          Text('to ${j.destination!.name}',
                              style: const TextStyle(color: AppColors.muted)),
                        ],
                      ),
                      const Spacer(),
                      Column(children: [
                        const Icon(Icons.access_time, color: AppColors.navy),
                        Text('ETA: ${_fmtEta(j.eta)}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ]),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await j.stop(status: 'cancelled');
                            if (context.mounted) Navigator.pop(context);
                          },
                          child: const Text('End Journey'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('Journey in Progress...',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.muted)),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
