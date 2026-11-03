import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../domain/network_models.dart';

/// Turns latitude/longitude into pixels, fitted to whatever airports exist.
/// Add an airport in the admin and the map re-fits itself.
class MapProjection {
  MapProjection(NetworkData data, this.size) {
    final lats = data.airports.map((a) => a.lat), lons = data.airports.map((a) => a.lon);
    final minLat = lats.reduce(math.min), maxLat = lats.reduce(math.max);
    final minLon = lons.reduce(math.min), maxLon = lons.reduce(math.max);
    final latPad = math.max((maxLat - minLat) * .12, .5);
    final lonPad = math.max((maxLon - minLon) * .12, .5);
    _minLat = minLat - latPad;
    _maxLat = maxLat + latPad;
    _minLon = minLon - lonPad;
    _maxLon = maxLon + lonPad;
  }
  final Size size;
  late final double _minLat, _maxLat, _minLon, _maxLon;

  Offset project(Airport a) => Offset(
        (a.lon - _minLon) / (_maxLon - _minLon) * size.width,
        (1 - (a.lat - _minLat) / (_maxLat - _minLat)) * size.height,
      );
}

class NetworkMap extends StatefulWidget {
  const NetworkMap({super.key, required this.data});
  final NetworkData data;

  @override
  State<NetworkMap> createState() => _NetworkMapState();
}

class _NetworkMapState extends State<NetworkMap> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  String? _selected;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap(Offset p, Size size) {
    final proj = MapProjection(widget.data, size);
    String? best;
    var bestD = 28.0;
    for (final a in widget.data.airports) {
      final d = (proj.project(a) - p).distance;
      if (d < bestD) {
        bestD = d;
        best = a.iata;
      }
    }
    setState(() => _selected = best == _selected ? null : best);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    if (data.airports.length < 2) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('No airports in the network yet.', style: TextStyle(color: AppColors.silver)),
      );
    }
    final sel = _selected == null ? null : data.airport(_selected!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: data.mapAspect,
          child: LayoutBuilder(
            builder: (context, box) {
              final size = Size(box.maxWidth, box.maxHeight);
              return GestureDetector(
                onTapDown: (d) => _tap(d.localPosition, size),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (_, __) => CustomPaint(
                      size: size,
                      painter: _MapPainter(data, _c.value, _selected),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            sel == null ? 'Tap an airport to see its routes.' : _describe(data, sel),
            key: ValueKey(_selected),
            style: TextStyle(
              color: sel == null ? AppColors.silver.withValues(alpha: .6) : AppColors.ivory,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  String _describe(NetworkData d, Airport a) {
    final rs = d.routes.where((r) => r.touches(a.iata)).toList();
    final hs = rs.where((r) => r.kind == RouteKind.hubSpoke).length;
    final p2p = rs.length - hs;
    final role = a.isHub ? 'Hub' : 'Spoke';
    return '${a.city} (${a.iata}), $role. ${a.name}. '
        '${rs.length} routes: $hs through a hub, $p2p direct.';
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.data, this.t, this.selected);
  final NetworkData data;
  final double t;
  final String? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final proj = MapProjection(data, size);
    final pos = {for (final a in data.airports) a.iata: proj.project(a)};

    for (final (i, r) in data.routes.indexed) {
      final a = pos[r.origin], b = pos[r.destination];
      if (a == null || b == null) continue;
      final lit = selected == null || r.touches(selected!);
      final color = r.kind == RouteKind.p2p ? AppColors.silver : AppColors.gold;
      final d = b - a;
      if (d.distance == 0) continue;
      final n = Offset(-d.dy, d.dx) / d.distance;
      final ctrl = Offset.lerp(a, b, .5)! + n * d.distance * (r.kind == RouteKind.p2p ? .12 : .18);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = lit && selected != null ? 1.6 : 1
          ..color = color.withValues(alpha: lit ? .4 : .08),
      );
      if (lit) {
        final m = path.computeMetrics().first;
        final tan = m.getTangentForOffset(m.length * ((t + i * .137) % 1.0));
        if (tan != null) {
          canvas.drawCircle(tan.position, 7, Paint()..color = color.withValues(alpha: .18));
          canvas.drawCircle(tan.position, 2.6, Paint()..color = color);
        }
      }
    }

    for (final a in data.airports) {
      final p = pos[a.iata]!;
      final dim = selected != null &&
          selected != a.iata &&
          !data.routes.any((r) => r.touches(a.iata) && r.touches(selected!));
      final op = dim ? .35 : 1.0;
      if (a.isHub) {
        final pulse = 10 + 6 * math.sin(t * 2 * math.pi * 4);
        canvas.drawCircle(p, pulse, Paint()..color = AppColors.gold.withValues(alpha: .12 * op));
      }
      canvas.drawCircle(p, a.isHub ? 5.5 : 3.5,
          Paint()..color = (a.isHub ? AppColors.gold : AppColors.ivory).withValues(alpha: op));
      _label(canvas, a.iata, p + const Offset(9, -7), a.isHub, op, 11,
          a.isHub ? FontWeight.w700 : FontWeight.w500);
      if (a.isHub) {
        _label(canvas, a.city, p + const Offset(9, 6), true, op * .7, 10, FontWeight.w400);
      }
    }
  }

  void _label(Canvas c, String s, Offset at, bool hub, double op, double size, FontWeight w) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          color: (hub ? AppColors.gold : AppColors.silver).withValues(alpha: op),
          fontSize: size,
          fontWeight: w,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, at);
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.t != t || old.selected != selected || old.data != data;
}
