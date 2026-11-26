/// A location point waiting in the phone's queue to be uploaded to
/// `POST /emp_requests/v1/tracking/sessions/{sessionId}/points` (request-linked tracking).
///
/// [clientPointId] is made once per point and never changes, so a re-sent point is never saved
/// twice by the server.
class TrackingQueuePoint {
  final String clientPointId;
  final int sessionId;
  final int requestId;
  final double latitude;
  final double longitude;

  /// When the phone took the point (not when it is sent).
  final DateTime recordedAt;
  final double? accuracy;
  final double? speed;
  final double? heading;
  final double? altitude;

  /// `auto` | `manual`
  final String pointType;
  final String? label;

  const TrackingQueuePoint({
    required this.clientPointId,
    required this.sessionId,
    required this.requestId,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.accuracy,
    this.speed,
    this.heading,
    this.altitude,
    this.pointType = 'auto',
    this.label,
  });

  bool get isManual => pointType == 'manual';

  /// ISO 8601 in UTC without milliseconds, e.g. `2026-11-17T07:16:00Z`.
  static String isoUtc(DateTime t) => '${t.toUtc().toIso8601String().split('.').first}Z';

  /// Body item of the upload request.
  Map<String, dynamic> toApiJson() => {
        'client_point_id': clientPointId,
        'latitude': latitude,
        'longitude': longitude,
        // UTC: the server drops the offset and stores the clock time as UTC, so
        // `13:43+02:00` came back as `13:43Z` (two hours late). `11:43:00Z` is read right.
        'recorded_at': isoUtc(recordedAt),
        if (accuracy != null) 'accuracy': accuracy,
        if (speed != null && speed! >= 0) 'speed': speed,
        if (heading != null && heading! >= 0) 'heading': heading,
        if (altitude != null) 'altitude': altitude,
        'point_type': pointType,
        if (label != null && label!.trim().isNotEmpty) 'label': label!.trim(),
      };

  /// Local storage (SharedPreferences).
  Map<String, dynamic> toJson() => {
        'id': clientPointId,
        'session_id': sessionId,
        'request_id': requestId,
        'lat': latitude,
        'lng': longitude,
        'at': recordedAt.toUtc().toIso8601String(),
        'acc': accuracy,
        'speed': speed,
        'heading': heading,
        'alt': altitude,
        'type': pointType,
        'label': label,
      };

  static double? _d(dynamic v) => v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

  factory TrackingQueuePoint.fromJson(Map<String, dynamic> json) => TrackingQueuePoint(
        clientPointId: json['id'].toString(),
        sessionId: int.parse(json['session_id'].toString()),
        requestId: int.tryParse(json['request_id']?.toString() ?? '') ?? 0,
        latitude: _d(json['lat']) ?? 0,
        longitude: _d(json['lng']) ?? 0,
        recordedAt: DateTime.parse(json['at'].toString()).toLocal(),
        accuracy: _d(json['acc']),
        speed: _d(json['speed']),
        heading: _d(json['heading']),
        altitude: _d(json['alt']),
        pointType: json['type']?.toString() ?? 'auto',
        label: json['label']?.toString(),
      );
}
