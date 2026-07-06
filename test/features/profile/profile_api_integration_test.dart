import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/data/repository/profile_repo.dart';
import 'package:sylvia_bond_provider/features/profile/data/repository/profile_repo_impl.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service_impl.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';

void main() {
  group('profile API integration', () {
    test('repo calls auth me endpoint with maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final ProfileRepo repo = ProfileRepoImpl(apiClient: apiClient);

      await repo.getProfile();
      await repo.updateProfile(<String, dynamic>{'firstName': 'Shafique'});

      expect(apiClient.getRequests, <String>[Endpoints.authMe]);
      expect(apiClient.patchRequests, <_BodyRequest>[
        const _BodyRequest(Endpoints.authMe, <String, dynamic>{'firstName': 'Shafique'}),
      ]);
    });

    test('service parses profile envelope and serializes update request', () async {
      final _StubProfileRepo repo = _StubProfileRepo(
        profileResult: Success<Response>(Response(_profileEnvelope(), 200)),
        updateProfileResult: Success<Response>(Response(_updatedProfileEnvelope(), 200)),
      );
      final ProfileService service = ProfileServiceImpl(profileRepo: repo);

      final ProfileModel profile = await service.getProfile();
      final ProfileModel? updatedProfile = await service.updateProfile(
        request: const ProfileRequestModel(
          firstName: 'Shafique',
          lastName: 'QA Provider',
          phone: '+15550109237',
          avatarUrl: 'https://cdn.example.com/avatar.png',
        ),
      );

      expect(profile.nameKey, 'Shafique QA Provider Store');
      expect(profile.handle, 'shafiquecbl@gmail.com');
      expect(profile.memberSinceKey, 'Member since Jun 2026');
      expect(profile.firstName, 'Shafique');
      expect(profile.lastName, 'QA Provider');
      expect(repo.profileBodies.single, <String, dynamic>{
        'firstName': 'Shafique',
        'lastName': 'QA Provider',
        'phone': '+15550109237',
        'avatarUrl': 'https://cdn.example.com/avatar.png',
      });
      expect(updatedProfile?.phone, '+15550109238');
    });

    test('controller owns profile loading and saving state', () async {
      final ProfileController controller = ProfileController(
        profileService: _FakeProfileService(ProfileModel.empty().copyWith(nameKey: 'Live Provider')),
      );

      expect(controller.profile.nameKey, isEmpty);

      final Future<void> pendingLoad = controller.loadProfile();
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;

      expect(controller.profile.nameKey, 'Live Provider');
      expect(controller.hasLoaded, isTrue);

      final bool saved = await controller.updateProfile(
        request: const ProfileRequestModel(firstName: 'Updated', lastName: 'Provider'),
      );
      expect(saved, isTrue);
      expect(controller.profile.nameKey, 'Updated Provider');
    });
  });
}

String _profileEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'user-1',
      'email': 'shafiquecbl@gmail.com',
      'firstName': 'Shafique',
      'lastName': 'QA Provider',
      'fullName': 'Shafique QA Provider',
      'phone': '+15550109237',
      'avatarUrl': null,
      'provider': <String, dynamic>{
        'businessName': 'Shafique QA Provider Store',
        'memberSince': '2026-06-23T07:38:55.002Z',
      },
    },
  });
}

String _updatedProfileEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'user-1',
      'email': 'shafiquecbl@gmail.com',
      'firstName': 'Shafique',
      'lastName': 'QA Provider',
      'fullName': 'Shafique QA Provider',
      'phone': '+15550109238',
      'avatarUrl': 'https://cdn.example.com/avatar.png',
    },
  });
}

class _StubProfileRepo implements ProfileRepo {
  final ApiResult<Response> profileResult;
  final ApiResult<Response> updateProfileResult;
  final List<Map<String, dynamic>> profileBodies = <Map<String, dynamic>>[];

  _StubProfileRepo({required this.profileResult, required this.updateProfileResult});

  @override
  Future<ApiResult<Response>> getProfile() async => profileResult;

  @override
  Future<ApiResult<Response>> updateProfile(Map<String, dynamic> body) async {
    profileBodies.add(body);
    return updateProfileResult;
  }
}

class _FakeProfileService implements ProfileService {
  final ProfileModel loadedProfile;

  const _FakeProfileService(this.loadedProfile);

  @override
  Future<ProfileModel> getProfile() async {
    await Future<void>.delayed(Duration.zero);
    return loadedProfile;
  }

  @override
  Future<ProfileModel?> updateProfile({required ProfileRequestModel request}) async =>
      ProfileModel.empty().copyWith(nameKey: '${request.firstName} ${request.lastName}');
}

class _RecordingApiClient implements ApiClient {
  final List<String> getRequests = <String>[];
  final List<_BodyRequest> patchRequests = <_BodyRequest>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async =>
      Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(uri);
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    patchRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _BodyRequest &&
          runtimeType == other.runtimeType &&
          uri == other.uri &&
          _mapEquals(body, other.body);

  @override
  int get hashCode => Object.hash(uri, Object.hashAll(body.entries));
}

bool _mapEquals(Map<String, dynamic> left, Map<String, dynamic> right) {
  if (left.length != right.length) return false;
  for (final MapEntry<String, dynamic> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}
