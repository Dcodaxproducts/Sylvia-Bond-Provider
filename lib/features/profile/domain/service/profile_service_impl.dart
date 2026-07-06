import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/data/repository/profile_repo.dart';

import 'profile_service.dart';

class ProfileServiceImpl implements ProfileService {
  final ProfileRepo profileRepo;

  const ProfileServiceImpl({required this.profileRepo});

  @override
  Future<ProfileModel> getProfile() async {
    final Map<String, dynamic>? data = _dataFromResult(await profileRepo.getProfile());
    if (data == null) return ProfileModel.empty();
    return ProfileModel.fromJson(data);
  }

  @override
  Future<ProfileModel?> updateProfile({required ProfileRequestModel request}) async {
    final Map<String, dynamic>? data = _dataFromResult(await profileRepo.updateProfile(request.toJson()));
    if (data == null) return null;
    return ProfileModel.fromJson(data);
  }

  Map<String, dynamic>? _dataFromResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final Object? data = json?['data'];
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
    }
    return null;
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    if (body.isEmpty) return null;
    final Object? decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    return null;
  }
}
