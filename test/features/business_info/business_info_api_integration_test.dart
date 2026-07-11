import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/business_info/data/model/models.dart';
import 'package:sylvia_bond_provider/features/business_info/data/repository/business_info_repo.dart';
import 'package:sylvia_bond_provider/features/business_info/data/repository/business_info_repo_impl.dart';
import 'package:sylvia_bond_provider/features/business_info/domain/service/business_info_service.dart';
import 'package:sylvia_bond_provider/features/business_info/domain/service/business_info_service_impl.dart';

void main() {
  group('business info API integration', () {
    test('repo calls provider business info endpoint with maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final BusinessInfoRepo repo = BusinessInfoRepoImpl(apiClient: apiClient);

      await repo.getBusinessInfo();
      await repo.updateBusinessInfo(<String, dynamic>{'businessName': 'Shafique QA Provider Store'});

      expect(apiClient.getRequests, <String>[Endpoints.providerBusinessInfo]);
      expect(apiClient.patchRequests, <_BodyRequest>[
        const _BodyRequest(Endpoints.providerBusinessInfo, <String, dynamic>{
          'businessName': 'Shafique QA Provider Store',
        }),
      ]);
    });

    test('service parses business info and keeps response-only fields out of update body', () async {
      final _StubBusinessInfoRepo repo = _StubBusinessInfoRepo(
        businessInfoResult: Success<Response>(Response(_businessInfoEnvelope(), 200)),
        updateBusinessInfoResult: Success<Response>(Response(_updatedBusinessInfoEnvelope(), 200)),
      );
      final BusinessInfoService service = BusinessInfoServiceImpl(businessInfoRepo: repo);

      final BusinessInfoModel businessInfo = await service.getBusinessInfo();
      final BusinessInfoModel? updatedBusinessInfo = await service.updateBusinessInfo(
        request: const BusinessInfoRequestModel(
          businessName: 'Shafique QA Provider Store',
          legalName: 'Shafique QA LLC',
          taxId: 'SHAFIQUE-QA-2026',
          businessCategoryId: 'category-1',
          email: 'shafiquecbl@gmail.com',
          phone: '+15550109237',
          businessAddress: '12 Test Market Street, Lahore',
          fulfillmentMethods: <String>['PICKUP', 'DELIVERY'],
        ),
      );

      expect(businessInfo.businessName, 'Shafique QA Provider Store');
      expect(businessInfo.categoryKey, 'Gift Supplier');
      expect(businessInfo.businessCategoryId, 'category-1');
      expect(businessInfo.fulfillmentMethods, <String>['PICKUP', 'DELIVERY']);
      expect(businessInfo.headquarters, '31.5204,74.3587');
      expect(businessInfo.storeAddress.line1, '12 Test Market Street, Lahore');
      expect(businessInfo.autoAcceptOrders, isFalse);
      expect(businessInfo.approvalStatus, '');
      expect(businessInfo.status, '');
      expect(repo.businessInfoBodies.single, <String, dynamic>{
        'businessName': 'Shafique QA Provider Store',
        'legalName': 'Shafique QA LLC',
        'taxId': 'SHAFIQUE-QA-2026',
        'businessCategoryId': 'category-1',
        'email': 'shafiquecbl@gmail.com',
        'phone': '+15550109237',
        'businessAddress': '12 Test Market Street, Lahore',
        'fulfillmentMethods': <String>['PICKUP', 'DELIVERY'],
      });
      expect(updatedBusinessInfo?.legalName, 'Shafique QA LLC Updated');
    });
  });
}

String _businessInfoEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'businessName': 'Shafique QA Provider Store',
      'legalName': null,
      'taxId': 'SHAFIQUE-QA-2026',
      'businessCategoryId': 'category-1',
      'businessCategory': <String, dynamic>{'id': 'category-1', 'name': 'Gift Supplier'},
      'email': 'shafiquecbl@gmail.com',
      'phone': '+15550109237',
      'businessAddress': '12 Test Market Street, Lahore',
      'serviceArea': null,
      'headquarters': '31.5204,74.3587',
      'website': null,
      'storeAddress': <String, dynamic>{'line1': '12 Test Market Street, Lahore'},
      'businessHours': <Map<String, dynamic>>[],
      'fulfillmentMethods': <String>['PICKUP', 'DELIVERY'],
      'autoAcceptOrders': false,
      'verificationRequired': false,
    },
  });
}

String _updatedBusinessInfoEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'businessName': 'Shafique QA Provider Store',
      'legalName': 'Shafique QA LLC Updated',
      'taxId': 'SHAFIQUE-QA-2026',
      'businessCategoryId': 'category-1',
      'businessCategory': <String, dynamic>{'id': 'category-1', 'name': 'Gift Supplier'},
    },
  });
}

class _StubBusinessInfoRepo implements BusinessInfoRepo {
  final ApiResult<Response> businessInfoResult;
  final ApiResult<Response> updateBusinessInfoResult;
  final List<Map<String, dynamic>> businessInfoBodies = <Map<String, dynamic>>[];

  _StubBusinessInfoRepo({required this.businessInfoResult, required this.updateBusinessInfoResult});

  @override
  Future<ApiResult<Response>> getBusinessInfo() async => businessInfoResult;

  @override
  Future<ApiResult<Response>> updateBusinessInfo(Map<String, dynamic> body) async {
    businessInfoBodies.add(body);
    return updateBusinessInfoResult;
  }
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
