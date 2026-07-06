import 'package:flutter/widgets.dart';
import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';

class ReviewModel {
  final String id;
  final String customerNameKey;
  final String dateKey;
  final String bodyKey;
  final String orderKey;
  final String avatarInitials;
  final int rating;
  final int likes;
  final bool isNew;
  final String? responseKey;
  final String chatThreadId;

  const ReviewModel({
    required this.id,
    required this.customerNameKey,
    required this.dateKey,
    required this.bodyKey,
    required this.orderKey,
    required this.avatarInitials,
    required this.rating,
    required this.likes,
    required this.chatThreadId,
    this.isNew = false,
    this.responseKey,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final Object? customer = json['customer'] ?? json['user'];
    final Object? order = json['order'];
    final Object? response = json['response'] ?? json['providerResponse'];
    final String customerName = customer is Map<String, dynamic>
        ? _string(customer['name'] ?? customer['fullName'], fallback: 'customer')
        : _string(json['customerName'], fallback: 'customer');
    final String responseBody = response is Map<String, dynamic>
        ? _string(response['body'] ?? response['comment'])
        : _string(json['responseBody']);

    return ReviewModel(
      id: _string(json['id']),
      customerNameKey: customerName,
      dateKey: _dateLabel(json['createdAt']),
      bodyKey: _string(json['comment'] ?? json['body']),
      orderKey: order is Map<String, dynamic>
          ? _string(order['orderNumber'] ?? order['id'], fallback: 'order')
          : _string(json['orderNumber'], fallback: 'order'),
      avatarInitials: _initials(customerName),
      rating: _int(json['rating']).clamp(0, 5),
      likes: _int(json['likes'] ?? json['helpfulCount']),
      isNew: responseBody.isEmpty,
      responseKey: responseBody.isEmpty ? null : responseBody,
      chatThreadId: _string(json['chatThreadId']),
    );
  }

  factory ReviewModel.empty() => const ReviewModel(
    id: '',
    customerNameKey: '',
    dateKey: '',
    bodyKey: '',
    orderKey: '',
    avatarInitials: '',
    rating: 0,
    likes: 0,
    chatThreadId: '',
  );

  ReviewStatus get status => isNew ? ReviewStatus.newReview : ReviewStatus.replied;

  ReviewModel copyWith({
    String? id,
    String? customerNameKey,
    String? dateKey,
    String? bodyKey,
    String? orderKey,
    String? avatarInitials,
    int? rating,
    int? likes,
    bool? isNew,
    String? responseKey,
    String? chatThreadId,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      customerNameKey: customerNameKey ?? this.customerNameKey,
      dateKey: dateKey ?? this.dateKey,
      bodyKey: bodyKey ?? this.bodyKey,
      orderKey: orderKey ?? this.orderKey,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      rating: rating ?? this.rating,
      likes: likes ?? this.likes,
      isNew: isNew ?? this.isNew,
      responseKey: responseKey,
      chatThreadId: chatThreadId ?? this.chatThreadId,
    );
  }
}

String _string(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

int _int(dynamic value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

String _dateLabel(dynamic value) {
  final DateTime? parsed = DateTime.tryParse(_string(value));
  if (parsed == null) return 'today';
  const List<String> months = <String>[
    'jan',
    'feb',
    'mar',
    'apr',
    'may',
    'jun',
    'jul',
    'aug',
    'sep',
    'oct',
    'nov',
    'dec',
  ];
  return '${months[parsed.month - 1]}_${parsed.day}_${parsed.year}';
}

String _initials(String name) {
  final List<String> parts = name.split(RegExp(r'\s+')).where((String part) => part.isNotEmpty).toList();
  if (parts.isEmpty) return 'CU';
  if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
  return '${parts.first.characters.first}${parts.last.characters.first}'.toUpperCase();
}
