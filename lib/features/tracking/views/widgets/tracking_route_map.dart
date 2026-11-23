import 'package:app_test/core/constants/app_sizes.dart';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_design.dart';
import 'package:app_test/core/services/localization_service.dart';
import 'package:app_test/core/constants/app_constants.dart';
import '../../data/models/tracking_point.model.dart';
import 'tracking_google_route_map.dart';

/// The 10 route colours of the group map. Spec: one page shows at most 10 employees, and each one
/// takes the colour of their position on the page (not a colour stored per employee), so colours
/// never repeat on one page. Legs of one request use the same list.
abstract class TrackingPalette {
  static const List<Color> colors = [
    Color(0xFF3389EE), // blue
    Color(0xFF2D9D6B), // green
    Color(0xFFF08A24), // orange
    Color(0xFF9C4995), // purple
    Color(0xFF16A6C9), // cyan
    Color(0xFF2C376C), // navy
    Color(0xFFD9434F), // red
    Color(0xFFAE702B), // brown
    Color(0xFFE05EA0), // pink
    Color(0xFF6B7A2E), // olive
  ];

  static Color colorAt(int index) => colors[index % colors.length];
}

/// One route drawn on [TrackingRouteMap]: the points of one session / one employee in one colour.
class TrackingRouteLine {
  final Color color;
  final List<TrackingPointModel> points;

  /// Short text shown next to the current-position marker (employee name on the group map).
  final String? liveLabel;

  /// Draw the last point as the employee's current position (live mode).
  final bool showLivePosition;

  /// Lines that are not selected are drawn faded when another one is selected.
  final bool dimmed;

  const TrackingRouteLine({
    required this.color,
    required this.points,
    this.liveLabel,
    this.showLivePosition = false,
    this.dimmed = false,
  });
}

/// The map of tracking routes used by the request route dialog and the group map.
///
/// With [AppConstants.googleMapsEnabled] the routes are drawn on Google Maps; otherwise (no key
/// yet) they are drawn to scale without map tiles. Either way: one line per session in its colour,
/// green start, red end, manual points in the route colour with their title, tap a key point to
/// select it.
class TrackingRouteMap extends StatelessWidget {
  final List<TrackingRouteLine> lines;
  final TrackingPointModel? selectedPoint;
  final ValueChanged<TrackingPointModel>? onPointTap;
  final bool showAutoPoints;

  const TrackingRouteMap({
    super.key,
    required this.lines,
    this.selectedPoint,
    this.onPointTap,
    this.showAutoPoints = true,
  });

  @override
  Widget build(BuildContext context) {
    if (AppConstants.googleMapsEnabled) {
      return TrackingGoogleRouteMap(lines: lines, selectedPoint: selectedPoint, onPointTap: onPointTap);
    }
    return _DrawnRouteMap(
      lines: lines,
      selectedPoint: selectedPoint,
      onPointTap: onPointTap,
      showAutoPoints: showAutoPoints,
    );
  }
}

/// Routes drawn to scale on a light street-like background (no map SDK); pinch to zoom, drag to
/// pan. Used until Google Maps is turned on.
class _DrawnRouteMap extends StatelessWidget {
  final List<TrackingRouteLine> lines;
  final TrackingPointModel? selectedPoint;
  final ValueChanged<TrackingPointModel>? onPointTap;
  final bool showAutoPoints;

  const _DrawnRouteMap({
    required this.lines,
    this.selectedPoint,
    this.onPointTap,
    this.showAutoPoints = true,
  });

  static bool _isKey(TrackingPointModel p) => p.isKeyPoint;

  @override
  Widget build(BuildContext context) {
    final isAr = LocalizationService.isArabic(context: context);
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      final projection = _Projection.of(lines, size);
      return ClipRect(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 5,
          boundaryMargin: const EdgeInsets.all(AppSizes.s80),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: onPointTap == null || projection == null
                ? null
                : (d) {
                    TrackingPointModel? best;
                    var bestDist = 30.0;
                    for (final line in lines) {
                      for (final p in line.points.where(_isKey)) {
                        final dist = (projection.toCanvas(p) - d.localPosition).distance;
                        if (dist < bestDist) {
                          bestDist = dist;
                          best = p;
                        }
                      }
                    }
                    if (best != null) onPointTap!(best);
                  },
            child: CustomPaint(
              size: size,
              painter: _RouteMapPainter(
                lines: lines,
                projection: projection,
                selectedPoint: selectedPoint,
                showAutoPoints: showAutoPoints,
                isArabic: isAr,
                emptyText: 'no_coordinates_recorded_to_display'.tr(),
                startText: 'start'.tr(),
                endText: 'end'.tr(),
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Maps latitude / longitude to canvas offsets, keeping a margin around the routes. Longitude is
/// scaled by cos(latitude) so the route keeps its real shape (a degree of longitude is shorter than a
/// degree of latitude away from the equator).
class _Projection {
  final double minLat, minLng, latRange, lngRange, lngFactor;
  final Size size;
  static const double margin = 56;

  _Projection(this.minLat, this.minLng, this.latRange, this.lngRange, this.lngFactor, this.size);

  static _Projection? of(List<TrackingRouteLine> lines, Size size) {
    final pts = [for (final l in lines) ...l.points];
    if (pts.isEmpty || !size.width.isFinite || !size.height.isFinite) return null;
    var minLat = pts.first.latitude, maxLat = minLat;
    var minLng = pts.first.longitude, maxLng = minLng;
    for (final p in pts) {
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLng = math.min(minLng, p.longitude);
      maxLng = math.max(maxLng, p.longitude);
    }
    final lngFactor = math.max(0.05, math.cos((minLat + maxLat) / 2 * math.pi / 180));
    var latRange = maxLat - minLat;
    var lngRange = (maxLng - minLng) * lngFactor;
    // A single point (or a straight line) still gets a sensible area (~200 m) around it.
    if (latRange < 0.002) {
      minLat -= (0.002 - latRange) / 2;
      latRange = 0.002;
    }
    if (lngRange < 0.002) {
      minLng -= (0.002 - lngRange) / 2 / lngFactor;
      lngRange = 0.002;
    }
    return _Projection(minLat, minLng, latRange, lngRange, lngFactor, size);
  }

  double get _scale => math.min((size.width - margin * 2) / lngRange, (size.height - margin * 2) / latRange);

  /// Metres covered by one canvas pixel (a degree of latitude is ~111 km).
  double get metersPerPixel => 111320 / _scale;

  Offset toCanvas(TrackingPointModel p) {
    final w = size.width - margin * 2;
    final h = size.height - margin * 2;
    // Keep the aspect ratio so the route shape is not stretched.
    final scale = _scale;
    final dx = (w - lngRange * scale) / 2;
    final dy = (h - latRange * scale) / 2;
    return Offset(
      margin + dx + (p.longitude - minLng) * lngFactor * scale,
      size.height - margin - dy - (p.latitude - minLat) * scale,
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  final List<TrackingRouteLine> lines;
  final _Projection? projection;
  final TrackingPointModel? selectedPoint;
  final bool showAutoPoints;
  final bool isArabic;
  final String emptyText, startText, endText;

  _RouteMapPainter({
    required this.lines,
    required this.projection,
    required this.selectedPoint,
    required this.showAutoPoints,
    required this.isArabic,
    required this.emptyText,
    required this.startText,
    required this.endText,
  });

  static const _land = Color(0xFFF4F6FB);
  static const _grid = Color(0xFFE3E8F2);

  /// Label rectangles already drawn, so later labels move instead of covering them.
  final List<Rect> _labelRects = [];

  @override
  void paint(Canvas canvas, Size size) {
    _labelRects.clear();
    _paintBackground(canvas, size);
    final proj = projection;
    if (proj == null) {
      _text(canvas, emptyText, Offset(size.width / 2, size.height / 2),
          const Color(0xFF8A8FA3), 13, center: true);
      return;
    }

    // Routes: a soft halo, the line, then small arrows that show the direction of travel.
    for (final line in lines) {
      if (line.points.length < 2) continue;
      final alpha = line.dimmed ? 0.25 : 1.0;
      final offsets = [for (final p in line.points) proj.toCanvas(p)];
      final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (final o in offsets.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
          path,
          Paint()
            ..color = line.color.withValues(alpha: 0.16 * alpha)
            ..strokeWidth = 11
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);
      canvas.drawPath(
          path,
          Paint()
            ..color = line.color.withValues(alpha: 0.95 * alpha)
            ..strokeWidth = 4
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);
      if (!line.dimmed) _directionArrows(canvas, offsets, line.color);
    }

    // Recorded (automatic) points: white dot with a coloured ring, so each reading is visible.
    if (showAutoPoints) {
      for (final line in lines) {
        final alpha = line.dimmed ? 0.3 : 1.0;
        for (final p in line.points) {
          if (p.isKeyPoint) continue;
          final o = proj.toCanvas(p);
          canvas.drawCircle(o, 4.2, Paint()..color = Colors.white.withValues(alpha: alpha));
          canvas.drawCircle(
              o,
              4.2,
              Paint()
                ..color = line.color.withValues(alpha: 0.9 * alpha)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2);
        }
      }
    }

    // Key points on top: start (green), end (red), manual points numbered in order.
    final green = Color(AppColors.successGreen);
    final red = Color(AppColors.failureRed);
    for (final line in lines) {
      final alpha = line.dimmed ? 0.35 : 1.0;
      var manualIndex = 0;
      for (final p in line.points) {
        if (!p.isKeyPoint) continue;
        final o = proj.toCanvas(p);
        final selected = p == selectedPoint;
        if (p.isStartPoint) {
          _pin(canvas, o, green.withValues(alpha: alpha), startText, glyph: '▶', selected: selected);
        } else if (p.isEndPoint) {
          _pin(canvas, o, red.withValues(alpha: alpha), endText, glyph: '■', selected: selected);
        } else {
          manualIndex++;
          _pin(canvas, o, line.color.withValues(alpha: alpha), p.getDisplayLabel(isArabic: isArabic),
              glyph: '$manualIndex', selected: selected);
        }
      }
      if (line.showLivePosition && line.points.isNotEmpty) {
        _livePosition(canvas, proj.toCanvas(line.points.last), line.color.withValues(alpha: alpha), line.liveLabel);
      }
    }

    _scaleBar(canvas, size, proj);
  }

  /// Plain light background with a faint grid (no fake streets: the drawing is to scale but has
  /// no map data, so it should not look like one).
  void _paintBackground(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _land);
    final grid = Paint()
      ..color = _grid
      ..strokeWidth = 1;
    const step = 40.0;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  /// Small chevrons along the route, about every 70 px, pointing the way the employee moved.
  void _directionArrows(Canvas canvas, List<Offset> offsets, Color color) {
    const spacing = 70.0;
    var carried = spacing / 2;
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var i = 1; i < offsets.length; i++) {
      final a = offsets[i - 1], b = offsets[i];
      final seg = b - a;
      final len = seg.distance;
      if (len < 0.5) continue;
      final dir = seg / len;
      var t = carried;
      while (t < len) {
        final c = a + dir * t;
        final back = c - dir * 3.5;
        final normal = Offset(-dir.dy, dir.dx) * 3.2;
        canvas.drawPath(
            Path()
              ..moveTo((back + normal).dx, (back + normal).dy)
              ..lineTo((c + dir * 1.5).dx, (c + dir * 1.5).dy)
              ..lineTo((back - normal).dx, (back - normal).dy),
            paint);
        t += spacing;
      }
      carried = t - len;
    }
  }

  void _pin(Canvas canvas, Offset o, Color color, String label, {required String glyph, bool selected = false}) {
    if (selected) {
      canvas.drawCircle(o, 22, Paint()..color = color.withValues(alpha: 0.18));
      canvas.drawCircle(
          o,
          22,
          Paint()
            ..color = color.withValues(alpha: 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }
    canvas.drawCircle(o.translate(0, 1.5), 12, Paint()..color = Colors.black.withValues(alpha: 0.15));
    canvas.drawCircle(o, 12, Paint()..color = Colors.white);
    canvas.drawCircle(o, 10, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(color: Colors.white, fontSize: glyph.length > 1 ? 9 : 10.5, fontWeight: FontWeight.w800),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o - Offset(tp.width / 2, tp.height / 2));
    _chip(canvas, label, o, color, strong: selected);
  }

  void _livePosition(Canvas canvas, Offset o, Color color, String? label) {
    canvas.drawCircle(o, 18, Paint()..color = color.withValues(alpha: 0.18));
    canvas.drawCircle(o, 10, Paint()..color = Colors.white);
    canvas.drawCircle(o, 7.5, Paint()..color = color);
    if (label != null && label.isNotEmpty) _chip(canvas, label, o, color, strong: true);
  }

  /// A white label with a coloured border next to a marker. It tries above the marker first,
  /// then below, then to the sides, and takes the first place that does not cover another label.
  void _chip(Canvas canvas, String text, Offset marker, Color color, {bool strong = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 10.5, fontWeight: strong ? FontWeight.w800 : FontWeight.w700),
      ),
      maxLines: 1,
      ellipsis: '…',
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
    )..layout(maxWidth: 140);
    final w = tp.width + 14, h = tp.height + 7;
    final candidates = [
      Offset(0, -(12 + 6 + h / 2)),
      Offset(0, 12 + 6 + h / 2),
      Offset(12 + 6 + w / 2, 0),
      Offset(-(12 + 6 + w / 2), 0),
    ];
    Rect rect = Rect.fromCenter(center: marker + candidates.first, width: w, height: h);
    for (final c in candidates) {
      final r = Rect.fromCenter(center: marker + c, width: w, height: h);
      if (!_labelRects.any((e) => e.overlaps(r.inflate(2)))) {
        rect = r;
        break;
      }
    }
    _labelRects.add(rect);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(AppRadius.pill));
    canvas.drawRRect(rrect.shift(const Offset(0, 1)), Paint()..color = Colors.black.withValues(alpha: 0.08));
    canvas.drawRRect(rrect, Paint()..color = Colors.white);
    canvas.drawRRect(
        rrect,
        Paint()
          ..color = color.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);
    tp.paint(canvas, Offset(rect.left + 7, rect.top + 3.5));
  }

  /// Distance scale in the bottom corner (50 m, 100 m, 200 m ... 5 km), so the size of the route
  /// can be read without map tiles.
  void _scaleBar(Canvas canvas, Size size, _Projection proj) {
    final metersPerPx = proj.metersPerPixel;
    if (metersPerPx <= 0 || !metersPerPx.isFinite) return;
    const steps = [10, 20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 20000, 50000];
    var meters = steps.first;
    for (final m in steps) {
      if (m / metersPerPx <= 110) meters = m;
    }
    final px = meters / metersPerPx;
    final label = meters >= 1000 ? '${meters ~/ 1000} km' : '$meters m';
    final y = size.height - 14;
    final x = isArabic ? size.width - 14 - px : 14.0;
    final paint = Paint()
      ..color = const Color(0xFF5B6275)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x, y), Offset(x + px, y), paint);
    canvas.drawLine(Offset(x, y - 5), Offset(x, y), paint);
    canvas.drawLine(Offset(x + px, y - 5), Offset(x + px, y), paint);
    _text(canvas, label, Offset(x + px / 2, y - 12), const Color(0xFF5B6275), 10, center: true);
  }

  void _text(Canvas canvas, String text, Offset at, Color color, double size, {bool center = false}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size)),
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
  }

  @override
  bool shouldRepaint(covariant _RouteMapPainter old) =>
      old.lines != lines || old.selectedPoint != selectedPoint || old.projection?.size != projection?.size;
}
