import 'package:sylvia_bond_provider/core/utils/value_parser.dart';

class ProfileModel {
  final String id;
  final String nameKey;
  final String handle;
  final String memberSinceKey;
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final String avatarUrl;

  const ProfileModel({
    required this.id,
    required this.nameKey,
    required this.handle,
    required this.memberSinceKey,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.avatarUrl,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> provider = parseMap(json['provider']);
    final Map<String, dynamic> providerBusinessInfo = parseMap(provider['businessInfo']);
    final String email = parseStringValue(json['email']);
    final String firstName = parseStringValue(json['firstName']);
    final String lastName = parseStringValue(json['lastName']);
    final String fullName = parseStringValue(
      json['fullName'],
      <String>[firstName, lastName].where((String part) => part.isNotEmpty).join(' '),
    );
    final String businessName = parseStringValue(
      provider['businessName'],
      parseStringValue(
        providerBusinessInfo['businessName'],
        parseStringValue(provider['storeName'], parseStringValue(json['businessName'])),
      ),
    );

    return ProfileModel(
      id: parseStringValue(json['id']),
      nameKey: parseStringValue(businessName, fullName),
      handle: email,
      memberSinceKey: formatMemberSince(provider['memberSince']),
      email: email,
      firstName: firstName,
      lastName: lastName,
      phone: parseStringValue(json['phone']),
      avatarUrl: parseStringValue(json['avatarUrl']),
    );
  }

  factory ProfileModel.empty() {
    return const ProfileModel(
      id: '',
      nameKey: '',
      handle: '',
      memberSinceKey: '',
      email: '',
      firstName: '',
      lastName: '',
      phone: '',
      avatarUrl: '',
    );
  }

  ProfileModel copyWith({
    String? id,
    String? nameKey,
    String? handle,
    String? memberSinceKey,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    String? avatarUrl,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      nameKey: nameKey ?? this.nameKey,
      handle: handle ?? this.handle,
      memberSinceKey: memberSinceKey ?? this.memberSinceKey,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
