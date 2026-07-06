import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/features/business_info/data/model/models.dart';
import 'package:sylvia_bond_provider/features/business_info/data/repository/business_info_repo.dart';

import 'business_info_service.dart';

class BusinessInfoServiceImpl implements BusinessInfoService {
  final BusinessInfoRepo businessInfoRepo;

  const BusinessInfoServiceImpl({required this.businessInfoRepo});

  @override
  Future<BusinessInfoModel> getBusinessInfo() async {
    final Map<String, dynamic>? data = _dataFromResult(await businessInfoRepo.getBusinessInfo());
    if (data == null) return BusinessInfoModel.empty();
    return BusinessInfoModel.fromJson(data);
  }

  @override
  Future<BusinessInfoModel?> updateBusinessInfo({required BusinessInfoRequestModel request}) async {
    final Map<String, dynamic>? data = _dataFromResult(
      await businessInfoRepo.updateBusinessInfo(request.toJson()),
    );
    if (data == null) return null;
    return BusinessInfoModel.fromJson(data);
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
