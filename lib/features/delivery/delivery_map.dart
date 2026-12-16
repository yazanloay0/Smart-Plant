import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/geo/places.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_tatreez.dart';

enum MapPinKind { warehouse, customer, courier, shop }

class MapPin {
  const MapPin({required this.point, required this.kind, this.label});

  final LatLng point;
  final MapPinKind kind;
  final String? label;
}

/// OpenStreetMap with the warehouse, customer pins, couriers and the
/// warehouse→customer routes, framed like the rest of the app.
class DeliveryMap extends StatelessWidget {
  const DeliveryMap({
    super.key,
    required this.pins,
    this.routes = const [],
    this.height = 260,
    this.onTap,
    this.interactive = true,
    this.showWarehouse = true,
    this.center,
    this.zoom = 13,
  });

  /// Where to look when there is nothing to frame (no pins yet).
  final LatLng? center;
  final double zoom;

  final List<MapPin> pins;

  /// Each route is drawn from the warehouse to its end point.
  final List<LatLng> routes;
  final double height;
  final void Function(LatLng point)? onTap;
  final bool interactive;

  /// Off for maps that aren't about a delivery (e.g. a visit address).
  final bool showWarehouse;

  @override
  Widget build(BuildContext context) {
    final points = [
      if (showWarehouse || (pins.isEmpty && center == null)) kWarehouse,
      if (!showWarehouse && pins.isEmpty && center != null) center!,
      for (final p in pins) p.point,
    ];
    final single = points.toSet().length == 1;

    return Container(
      height: height,
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      clipBehavior: Clip.antiAlias,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: points.first,
          initialZoom: zoom,
          initialCameraFit: single
              ? null
              : CameraFit.bounds(
                  bounds: LatLngBounds.fromPoints(points),
                  padding: const EdgeInsets.all(48),
                  maxZoom: 15,
                ),
          onTap: onTap == null ? null : (_, latLng) => onTap!(latLng),
          interactionOptions: InteractionOptions(
            flags: interactive
                ? InteractiveFlag.all & ~InteractiveFlag.rotate
                : InteractiveFlag.none,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'app.smartplanet.smart_planet',
          ),
          if (routes.isNotEmpty)
            PolylineLayer(
              polylines: [
                for (final end in routes)
                  Polyline(
                    points: [kWarehouse, end],
                    color: SpPal.red,
                    strokeWidth: 4,
                    pattern: const StrokePattern.dotted(),
                  ),
              ],
            ),
          MarkerLayer(
            markers: [
              if (showWarehouse)
                _marker(
                  const MapPin(point: kWarehouse, kind: MapPinKind.warehouse),
                ),
              for (final p in pins) _marker(p),
            ],
          ),
          const Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: Padding(
              padding: EdgeInsets.all(4),
              child: Text(
                '© OpenStreetMap',
                style: TextStyle(fontSize: 9, color: SpPal.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Marker _marker(MapPin p) {
    final (IconData icon, Color bg) = switch (p.kind) {
      MapPinKind.warehouse => (Icons.warehouse_outlined, SpPal.ink),
      MapPinKind.customer => (Icons.home_rounded, SpPal.green),
      MapPinKind.courier => (Icons.two_wheeler, SpPal.red),
      MapPinKind.shop => (Icons.storefront, SpPal.green),
    };
    return Marker(
      point: p.point,
      width: p.label == null ? 40 : 120,
      height: p.label == null ? 40 : 62,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: SpPal.ink, offset: Offset(1.5, 1.5)),
              ],
            ),
            child: Icon(icon, size: 19, color: Colors.white),
          ),
          if (p.label != null)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: SpPal.card,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: kSpLine),
              ),
              child: Text(
                p.label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(
                  color: SpPal.ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
