import 'session_model.dart';

class SessionResponseModel {
  final bool success;
  final String? message;
  final SessionModel? data;

  const SessionResponseModel({required this.success, this.message, this.data});

  factory SessionResponseModel.fromJson(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    return SessionResponseModel(
      success: json['success'] == true,
      message: json['message']?.toString(),
      data: data is Map<String, dynamic> ? SessionModel.fromJson(data) : null,
    );
  }
}
