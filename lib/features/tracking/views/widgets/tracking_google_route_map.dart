import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:app_test/core/constants/app_colors.dart';
import 'package:app_test/core/constants/app_design.dart';
import 'package:app_test/core/utils/app_styles.dart';
import '../../data/models/tracking_point.model.dart';
import 'tracking_route_map.dart';

/// [TrackingRouteMap] on Google Maps: a polyline per line (faded when [TrackingRouteLine.dimmed]),
/// markers for start (green), end (red), manual points (route colour, title in the info window)
/// and the live position. The camera fits every point whenever the lines change.
class TrackingGoogleRouteMap extends StatefulWidget {
  final List<TrackingRouteLine> lines;
  final TrackingPointModel? selectedPoint;
  final ValueChanged<TrackingPointModel>? onPointTap;

  const TrackingGoogleRouteMap({super.key, required this.lines, this.selectedPoint, this.onPointTap});

  @override
  State<TrackingGoogleRouteMap> createState() => _TrackingGoogleRouteMapState();
}

class _TrackingGoogleRouteMapState extends State<TrackingGoogleRouteMap> {
  GoogleMapController? _controller;
  String _fittedFor = '';

  /// Marker images drawn on the device (same look as the drawn map): coloured circles with a
  /// glyph and a label for key points, small ringed dots for recorded points. Built once per
  /// look and cached; `defaultMarkerWithHue` is not used because the web ignores the hue.
  final Map<String, BitmapDescriptor> _icons = {};
  final Set<String> _building = {};

  List<TrackingPointModel> get _allPoints => [for (final l in widget.lines) ...l.points];

  /// The points the camera frames: only the highlighted lines when some are dimmed (an employee
  /// or a leg is selected), otherwise everything.
  List<TrackingPointModel> get _focusPoints {
    final focused = widget.lines.where((l) => !l.dimmed).toList();
    if (focused.isEmpty || focused.length == widget.lines.length) return _allPoints;
    return [for (final l in focused) ...l.points];
  }

  /// Changes when the set of points changes, so the camera refits only then (not on a tap).
  String get _signature {
    final pts = _focusPoints;
    if (pts.isEmpty) return '';
    return '${pts.length}|${pts.first.latitude},${pts.first.longitude}|${pts.last.latitude},${pts.last.longitude}';
  }

  @override
  void didUpdateWidget(covariant TrackingGoogleRouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_signature != _fittedFor) _fit();
  }

  Future<void> _fit() async {
    final controller = _controller;
    final pts = _focusPoints;
    if (controller == null || pts.isEmpty) return;
    _fittedFor = _signature;
    CameraUpdate update;
    if (pts.length == 1) {
      update = CameraUpdate.newLatLngZoom(LatLng(pts.first.latitude, pts.first.longitude), 15);
    } else {
      var minLat = pts.first.latitude, maxLat = minLat, minLng = pts.first.longitude, maxLng = minLng;
      for (final p in pts) {
        if (p.latitude < minLat) minLat = p.latitude;
        if (p.latitude > maxLat) maxLat = p.latitude;
        if (p.longitude < minLng) minLng = p.longitude;
        if (p.longitude > maxLng) maxLng = p.longitude;
      }
      if (maxLat - minLat < 0.002) {
        minLat -= 0.001;
        maxLat += 0.001;
      }
      if (maxLng - minLng < 0.002) {
        minLng -= 0.001;
        maxLng += 0.001;
      }
      update = CameraUpdate.newLatLngBounds(
          LatLngBounds(southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng)), 48);
    }
    try {
      await controller.animateCamera(update);
    } catch (_) {
      // The map may not be laid out yet; the next update fits it.
      _fittedFor = '';
    }
  }

  static double _hue(Color c) => HSVColor.fromColor(c).hue;

  Set<Polyline> get _polylines => {
        for (var i = 0; i < widget.lines.length; i++)
          if (widget.lines[i].points.length > 1)
            Polyline(
              polylineId: PolylineId('line_$i'),
              color: widget.lines[i].color.withValues(alpha: widget.lines[i].dimmed ? 0.25 : 0.9),
              width: widget.lines[i].dimmed ? 3 : 5,
              // Start and end are part of the route, so the line reaches both markers.
              points: [for (final p in widget.lines[i].points) LatLng(p.latitude, p.longitude)],
              jointType: JointType.round,
              startCap: Cap.roundCap,
              endCap: Cap.roundCap,
              zIndex: widget.lines[i].dimmed ? 0 : 1,
            ),
      };

  static const double _pinSize = 26;
  static const double _dotSize = 11;

  String _key(Color c, String kind, String glyph, String label) =>
      '${c.toARGB32()}|$kind|$glyph|$label';

  /// Returns the cached icon, or null while it is being drawn (the map redraws when it is ready).
  BitmapDescriptor? _icon(Color color, {required String kind, String glyph = '', String label = ''}) {
    final key = _key(color, kind, glyph, label);
    final cached = _icons[key];
    if (cached != null) return cached;
    if (_building.add(key)) {
      _draw(color, kind: kind, glyph: glyph, label: label).then((icon) {
        if (!mounted) return;
        setState(() => _icons[key] = icon);
      }).catchError((Object e) {
        _building.remove(key); // let a later rebuild try again
      });
    }
    return null;
  }

  /// Anchor of a pin icon: the centre of its circle (the label sits above it).
  final Map<String, Offset> _anchors = {};

  Future<BitmapDescriptor> _draw(Color color, {required String kind, String glyph = '', String label = ''}) async {
    const ratio = 3.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(ratio);
    double w, h;
    Offset anchor;
    if (kind == 'dot') {
      w = h = _dotSize;
      final c = Offset(w / 2, h / 2);
      canvas.drawCircle(c, w / 2, Paint()..color = Colors.white);
      canvas.drawCircle(
          c,
          w / 2 - 1.3,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2);
      anchor = const Offset(0.5, 0.5);
    } else {
      TextPainter? labelTp;
      if (label.isNotEmpty) {
        labelTp = TextPainter(
          text: TextSpan(text: label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
          maxLines: 1,
          ellipsis: '…',
          textDirection: ui.TextDirection.ltr,
        )..layout(maxWidth: 150);
      }
      final chipW = labelTp == null ? 0.0 : labelTp.width + 14;
      final chipH = labelTp == null ? 0.0 : labelTp.height + 7;
      const gap = 4.0;
      w = [_pinSize + 4, chipW + 2].reduce((a, b) => a > b ? a : b);
      h = (labelTp == null ? 0 : chipH + gap) + _pinSize + 4;
      final center = Offset(w / 2, h - _pinSize / 2 - 2);
      if (labelTp != null) {
        final rect = Rect.fromCenter(center: Offset(w / 2, chipH / 2 + 1), width: chipW, height: chipH);
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(AppRadius.pill));
        canvas.drawRRect(rrect, Paint()..color = Colors.white);
        canvas.drawRRect(
            rrect,
            Paint()
              ..color = color.withValues(alpha: 0.75)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2);
        labelTp.paint(canvas, Offset(rect.left + 7, rect.top + 3.5));
      }
      canvas.drawCircle(center.translate(0, 1.2), _pinSize / 2, Paint()..color = Colors.black.withValues(alpha: 0.2));
      canvas.drawCircle(center, _pinSize / 2, Paint()..color = Colors.white);
      canvas.drawCircle(center, _pinSize / 2 - 2.2, Paint()..color = color);
      final white = Paint()..color = Colors.white;
      if (glyph == 'start') {
        canvas.drawPath(
            Path()
              ..moveTo(center.dx - 3.5, center.dy - 5.5)
              ..lineTo(center.dx + 5.5, center.dy)
              ..lineTo(center.dx - 3.5, center.dy + 5.5)
              ..close(),
            white);
      } else if (glyph == 'end') {
        canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: 9, height: 9), const Radius.circular(1.5)),
            white);
      } else if (glyph == 'live') {
        canvas.drawCircle(center, 4.5, white);
      } else {
        final tp = TextPainter(
          text: TextSpan(
            text: glyph,
            style: TextStyle(color: Colors.white, fontSize: glyph.length > 1 ? 10 : 12, fontWeight: FontWeight.w800),
          ),
          textDirection: ui.TextDirection.ltr,
        )..layout();
        tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
      }
      anchor = Offset(0.5, center.dy / h);
    }
    final image = await recorder.endRecording().toImage((w * ratio).ceil(), (h * ratio).ceil());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    _anchors[_key(color, kind, glyph, label)] = anchor;
    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List(), width: w, height: h);
  }

  Set<Marker> _markers(bool isArabic) {
    final markers = <Marker>{};
    final green = Color(AppColors.successGreen);
    final red = Color(AppColors.failureRed);
    final timeFormat = DateFormat('hh:mm a', isArabic ? 'ar' : 'en');
    // With several routes on screen (a team's day, or every leg) the names pile up, so pins show
    // only their number; tapping a pin still shows its name. One route in focus shows the names.
    // One employee (or one leg) in focus = one colour, even when it has several lines.
    final showNames = widget.lines.where((l) => !l.dimmed).map((l) => l.color.toARGB32()).toSet().length <= 1;
    for (var i = 0; i < widget.lines.length; i++) {
      final line = widget.lines[i];
      final alpha = line.dimmed ? 0.45 : 1.0;
      var manualIndex = 0;
      for (var j = 0; j < line.points.length; j++) {
        final p = line.points[j];
        final String kind, glyph, label, title;
        final Color color;
        if (p.isStartPoint) {
          (kind, glyph, color, label) = ('pin', 'start', green, '');
          title = 'tracking_leg_started'.tr();
        } else if (p.isEndPoint) {
          (kind, glyph, color, label) = ('pin', 'end', red, '');
          title = 'tracking_leg_ended'.tr();
        } else if (p.isManual) {
          manualIndex++;
          (kind, glyph, color) = ('pin', '$manualIndex', line.color);
          final name = p.getDisplayLabel(isArabic: isArabic);
          label = showNames ? name : '';
          title = '$manualIndex. $name';
        } else {
          if (line.dimmed) continue;
          (kind, glyph, color, label) = ('dot', '', line.color, '');
          title = timeFormat.format(p.recordedAt);
        }
        final icon = _icon(color, kind: kind, glyph: glyph, label: label);
        markers.add(Marker(
          markerId: MarkerId('p_${i}_$j'),
          position: LatLng(p.latitude, p.longitude),
          icon: icon ?? BitmapDescriptor.defaultMarkerWithHue(_hue(color)),
          anchor: _anchors[_key(color, kind, glyph, label)] ?? const Offset(0.5, 1),
          alpha: alpha,
          infoWindow: InfoWindow(title: title, snippet: kind == 'dot' ? null : timeFormat.format(p.recordedAt)),
          zIndexInt: kind == 'dot' ? 1 : (widget.selectedPoint == p ? 4 : 3),
          onTap: widget.onPointTap == null || kind == 'dot' ? null : () => widget.onPointTap!(p),
        ));
      }
      if (line.showLivePosition && line.points.isNotEmpty) {
        final p = line.points.lastWhere((p) => !p.isEndPoint, orElse: () => line.points.last);
        final label = line.liveLabel ?? '';
        final icon = _icon(line.color, kind: 'pin', glyph: 'live', label: label);
        markers.add(Marker(
          markerId: MarkerId('live_$i'),
          position: LatLng(p.latitude, p.longitude),
          icon: icon ?? BitmapDescriptor.defaultMarkerWithHue(_hue(line.color)),
          anchor: _anchors[_key(line.color, 'pin', 'live', label)] ?? const Offset(0.5, 1),
          alpha: alpha,
          infoWindow: InfoWindow(title: line.liveLabel, snippet: timeFormat.format(p.recordedAt)),
          zIndexInt: 5,
        ));
      }
    }
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final pts = _allPoints;
    final isArabic = context.locale.languageCode == 'ar';
    final first = pts.isEmpty ? const LatLng(30.0444, 31.2357) : LatLng(pts.first.latitude, pts.first.longitude);
    return Stack(
      children: [
        Positioned.fill(
          child: GoogleMap(
            initialCameraPosition: CameraPosition(target: first, zoom: pts.isEmpty ? 10 : 14),
            polylines: _polylines,
            markers: _markers(isArabic),
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
            zoomControlsEnabled: kIsWeb,
            compassEnabled: false,
            // The map sits inside scrolling pages and dialogs: let it take pan / zoom gestures.
            gestureRecognizers: {Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer())},
            onMapCreated: (c) {
              _controller = c;
              WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
              // Dialogs animate in, so the first fit can use a smaller map; fit again once settled.
              Future.delayed(const Duration(milliseconds: 600), () {
                if (!mounted) return;
                _fittedFor = '';
                _fit();
              });
            },
          ),
        ),
        if (pts.isEmpty)
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(color: Colors.white, borderRadius: AppRadius.card, boxShadow: AppShadows.card),
              child: Text('no_coordinates_recorded_to_display'.tr(),
                  style: AppStyles.greyContent(context).copyWith(fontSize: 12, color: Color(AppColors.secondaryButton))),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
