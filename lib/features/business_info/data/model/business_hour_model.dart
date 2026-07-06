import 'package:sylvia_bond_provider/core/utils/value_parser.dart';

class BusinessHourModel {
  final String day;
  final bool isOpen;
  final String openTime;
  final String closeTime;

  const BusinessHourModel({
    required this.day,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });

  factory BusinessHourModel.fromJson(Map<String, dynamic> json) {
    return BusinessHourModel(
      day: parseStringValue(json['day']),
      isOpen: parseBoolValue(json['isOpen']),
      openTime: parseStringValue(json['openTime']),
      closeTime: parseStringValue(json['closeTime']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (day.isNotEmpty) 'day': day,
      'isOpen': isOpen,
      if (openTime.isNotEmpty) 'openTime': openTime,
      if (closeTime.isNotEmpty) 'closeTime': closeTime,
    };
  }
}
