class SessionActivityModel {
  final String id;
  final String deviceName;
  final String platform;
  final String ipAddress;
  final bool isCurrent;
  final DateTime? lastSeenAt;

  const SessionActivityModel({
    required this.id,
    required this.deviceName,
    this.platform = '',
    this.ipAddress = '',
    this.isCurrent = false,
    this.lastSeenAt,
  });

  factory SessionActivityModel.fromJson(Map<String, dynamic> json) {
    return SessionActivityModel(
      id: json['id']?.toString() ?? '',
      deviceName:
          json['deviceName']?.toString() ?? json['device']?.toString() ?? json['userAgent']?.toString() ?? '',
      platform: json['platform']?.toString() ?? '',
      ipAddress: json['ipAddress']?.toString() ?? json['ip']?.toString() ?? '',
      isCurrent: _readBool(json['isCurrent'] ?? json['current']),
      lastSeenAt: _readDate(json['lastSeenAt'] ?? json['updatedAt'] ?? json['createdAt']),
    );
  }

  static bool _readBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  static DateTime? _readDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
