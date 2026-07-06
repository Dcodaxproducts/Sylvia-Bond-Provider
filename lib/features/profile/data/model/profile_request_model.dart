class ProfileRequestModel {
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? avatarUrl;

  const ProfileRequestModel({this.firstName, this.lastName, this.phone, this.avatarUrl});

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (_hasValue(firstName)) 'firstName': firstName,
      if (_hasValue(lastName)) 'lastName': lastName,
      if (_hasValue(phone)) 'phone': phone,
      if (_hasValue(avatarUrl)) 'avatarUrl': avatarUrl,
    };
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
