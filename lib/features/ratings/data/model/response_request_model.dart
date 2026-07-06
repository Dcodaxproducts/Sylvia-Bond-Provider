class ReviewResponseRequestModel {
  final String body;

  const ReviewResponseRequestModel({required this.body});

  Map<String, dynamic> toJson() => <String, dynamic>{'body': body};
}
