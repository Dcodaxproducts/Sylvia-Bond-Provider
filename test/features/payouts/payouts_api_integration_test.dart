import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/data/repository/payouts_repo.dart';
import 'package:sylvia_bond_provider/features/payouts/data/repository/payouts_repo_impl.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/service/payouts_service.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/service/payouts_service_impl.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  group('payouts API integration', () {
    test('repo calls provider payout and method endpoints with maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final PayoutsRepo repo = PayoutsRepoImpl(apiClient: apiClient);

      await repo.getSummary();
      await repo.getPayouts(<String, String>{'limit': '5', 'status': 'COMPLETED'});
      await repo.previewPayout(<String, String>{'amount': '1250', 'payoutMethodId': 'method-1'});
      await repo.requestPayout(<String, dynamic>{
        'amount': 1250,
        'payoutMethodId': 'method-1',
        'idempotencyKey': 'payout-key-1',
      });
      await repo.getPayout('payout-1');
      await repo.runPayoutAction('payout-1', <String, dynamic>{'action': 'CANCEL'});
      await repo.getPayoutMethods();
      await repo.createBankAccount(<String, dynamic>{'accountHolderName': 'Sylvia Bond'});
      await repo.getPayoutMethod('method-1');
      await repo.updatePayoutMethod('method-1', <String, dynamic>{'bankName': 'Chase Personal'});
      await repo.deletePayoutMethod('method-1');
      await repo.setDefaultPayoutMethod('method-1');
      await repo.verifyPayoutMethod('method-1', <String, dynamic>{'verificationMethod': 'MANUAL'});
      await repo.getEarningsSummary(<String, String>{'range': 'LAST_30_DAYS'});
      await repo.getEarningsChart(<String, String>{'range': 'DAILY'});
      await repo.getEarningsLedger(<String, String>{'limit': '5', 'type': 'ORDER_EARNING'});

      expect(apiClient.getRequests, <_GetRequest>[
        const _GetRequest(Endpoints.providerPayoutsSummary, null),
        const _GetRequest(Endpoints.providerPayouts, <String, String>{'limit': '5', 'status': 'COMPLETED'}),
        const _GetRequest(Endpoints.providerPayoutsPreview, <String, String>{
          'amount': '1250',
          'payoutMethodId': 'method-1',
        }),
        const _GetRequest('${Endpoints.providerPayouts}/payout-1', null),
        const _GetRequest(Endpoints.providerPayoutMethods, null),
        const _GetRequest('${Endpoints.providerPayoutMethods}/method-1', null),
        const _GetRequest(Endpoints.providerEarningsSummary, <String, String>{'range': 'LAST_30_DAYS'}),
        const _GetRequest(Endpoints.providerEarningsChart, <String, String>{'range': 'DAILY'}),
        const _GetRequest(Endpoints.providerEarningsLedger, <String, String>{
          'limit': '5',
          'type': 'ORDER_EARNING',
        }),
      ]);
      expect(apiClient.postRequests, <_BodyRequest>[
        const _BodyRequest(Endpoints.providerPayoutsRequest, <String, dynamic>{
          'amount': 1250,
          'payoutMethodId': 'method-1',
          'idempotencyKey': 'payout-key-1',
        }),
        const _BodyRequest('${Endpoints.providerPayouts}/payout-1/action', <String, dynamic>{
          'action': 'CANCEL',
        }),
        const _BodyRequest(Endpoints.providerPayoutBankAccounts, <String, dynamic>{
          'accountHolderName': 'Sylvia Bond',
        }),
        const _BodyRequest('${Endpoints.providerPayoutMethods}/method-1/verify', <String, dynamic>{
          'verificationMethod': 'MANUAL',
        }),
      ]);
      expect(apiClient.patchRequests, <_BodyRequest>[
        const _BodyRequest('${Endpoints.providerPayoutMethods}/method-1', <String, dynamic>{
          'bankName': 'Chase Personal',
        }),
        const _BodyRequest('${Endpoints.providerPayoutMethods}/method-1/default', <String, dynamic>{}),
      ]);
      expect(apiClient.deleteRequests, <String>['${Endpoints.providerPayoutMethods}/method-1']);
    });

    test('service parses payout envelopes and serializes request models', () async {
      final _StubPayoutsRepo repo = _StubPayoutsRepo(
        summaryResult: Success<Response>(Response(_summaryEnvelope(), 200)),
        payoutsResult: Success<Response>(Response(_payoutsEnvelope(), 200)),
        methodsResult: Success<Response>(Response(_methodsEnvelope(), 200)),
        previewResult: Success<Response>(Response(_previewEnvelope(), 200)),
        requestResult: Success<Response>(Response(_payoutDetailEnvelope(status: 'PENDING'), 200)),
        detailResult: Success<Response>(Response(_payoutDetailEnvelope(status: 'COMPLETED'), 200)),
        actionResult: Success<Response>(Response(_payoutDetailEnvelope(status: 'CANCELLED'), 200)),
        methodResult: Success<Response>(Response(_methodEnvelope(), 200)),
        deleteMethodResult: Success<Response>(Response(_deleteEnvelope(), 200)),
        earningsSummaryResult: Success<Response>(Response(_earningsSummaryEnvelope(), 200)),
        earningsChartResult: Success<Response>(Response(_earningsChartEnvelope(), 200)),
        earningsLedgerResult: Success<Response>(Response(_earningsLedgerEnvelope(), 200)),
      );
      final PayoutsService service = PayoutsServiceImpl(payoutsRepo: repo);

      final PayoutData data = await service.getPayoutData(
        query: const PayoutQueryModel(limit: 5, status: PayoutStatus.completed),
        earningsQuery: const EarningsQueryModel(range: 'LAST_30_DAYS'),
        earningsChartQuery: const EarningsChartQueryModel(range: 'DAILY'),
        earningsLedgerQuery: const EarningsLedgerQueryModel(limit: 5, type: 'ORDER_EARNING'),
      );
      final PayoutPreviewModel? preview = await service.previewPayout(
        query: const PayoutPreviewQueryModel(amount: 1250, payoutMethodId: 'method-1'),
      );
      final PayoutHistoryModel? requested = await service.requestPayout(
        request: const PayoutRequestModel(
          amount: 1250,
          payoutMethodId: 'method-1',
          idempotencyKey: 'payout-key-1',
        ),
      );
      final PayoutHistoryModel? detail = await service.getPayoutDetails('payout-1');
      final PayoutHistoryModel? cancelled = await service.cancelPayout(
        id: 'payout-1',
        request: const PayoutActionRequestModel.cancel(reason: 'Requested by provider.'),
      );
      final PayoutMethodModel? createdMethod = await service.createBankAccount(
        request: const BankAccountRequestModel(
          accountHolderName: 'Sylvia Bond',
          bankName: 'Chase Bank',
          accountType: 'CHECKING',
          country: 'US',
          currency: 'USD',
          routingNumber: '110000000',
          accountNumber: '000123456789',
          isDefault: true,
        ),
      );
      final PayoutMethodModel? updatedMethod = await service.updatePayoutMethod(
        id: 'method-1',
        request: const PayoutMethodUpdateRequestModel(bankName: 'Chase Personal'),
      );
      final bool deleted = await service.deletePayoutMethod('method-1');
      final PayoutMethodModel? defaultMethod = await service.setDefaultPayoutMethod('method-1');
      final PayoutMethodModel? verifiedMethod = await service.verifyPayoutMethod(
        id: 'method-1',
        request: const PayoutMethodVerifyRequestModel(verificationMethod: 'MANUAL'),
      );

      expect(repo.payoutQueries.single, <String, String>{'limit': '5', 'status': 'COMPLETED'});
      expect(repo.earningsSummaryQueries.single, <String, String>{'range': 'LAST_30_DAYS'});
      expect(repo.earningsChartQueries.single, <String, String>{'range': 'DAILY'});
      expect(repo.earningsLedgerQueries.single, <String, String>{'limit': '5', 'type': 'ORDER_EARNING'});
      expect(data.totalBalance, r'$640.00');
      expect(data.pendingPayouts, r'$125.00');
      expect(data.availableForPayout, r'$640.00');
      expect(data.netEarnings, r'$2,500.00');
      expect(data.chartPoints.first.labelKey, 'jun_24');
      expect(data.chartPoints.first.normalizedValue, 0.5);
      expect(data.earningsLedger.single.titleKey, 'Order earning');
      expect(data.earningsLedger.single.statusKey, 'AVAILABLE');
      expect(data.history.single.idKey, 'PO-1001');
      expect(data.history.single.status, PayoutStatus.completed);
      expect(data.methods.first.id, 'method-1');
      expect(data.methods.first.isPrimary, isTrue);
      expect(data.methods.first.accountEnding, '5678');
      expect(preview?.processingFee, r'$5.00');
      expect(preview?.totalToReceive, r'$1,245.00');
      expect(repo.requestBodies.single, <String, dynamic>{
        'amount': 1250.0,
        'payoutMethodId': 'method-1',
        'idempotencyKey': 'payout-key-1',
      });
      expect(repo.actionBodies.single, <String, dynamic>{
        'action': 'CANCEL',
        'reason': 'Requested by provider.',
      });
      expect(requested?.status, PayoutStatus.pending);
      expect(detail?.status, PayoutStatus.completed);
      expect(cancelled?.status, PayoutStatus.failed);
      expect(createdMethod?.bankNameKey, 'Chase Bank');
      expect(updatedMethod?.bankNameKey, 'Chase Bank');
      expect(defaultMethod?.isPrimary, isTrue);
      expect(verifiedMethod?.isVerified, isTrue);
      expect(deleted, isTrue);
    });

    test('service starts payout reads in parallel and preserves partial success', () async {
      final _ParallelPayoutsRepo repo = _ParallelPayoutsRepo();
      final PayoutsService service = PayoutsServiceImpl(payoutsRepo: repo);

      final Future<PayoutData> pendingData = service.getPayoutData(query: const PayoutQueryModel(limit: 5));
      await Future<void>.delayed(Duration.zero);

      expect(repo.startedCalls, <String>[
        'summary',
        'payouts',
        'methods',
        'earningsSummary',
        'earningsChart',
        'earningsLedger',
      ]);

      repo.summaryCompleter.complete(const Failure<Response>('summary failed'));
      repo.payoutsCompleter.complete(Success<Response>(Response(_payoutsEnvelope(), 200)));
      repo.methodsCompleter.complete(Success<Response>(Response(_methodsEnvelope(), 200)));
      repo.earningsSummaryCompleter.complete(const Failure<Response>('earnings summary failed'));
      repo.earningsChartCompleter.complete(const Failure<Response>('earnings chart failed'));
      repo.earningsLedgerCompleter.complete(const Failure<Response>('earnings ledger failed'));

      final PayoutData data = await pendingData;

      expect(data.totalBalance, PayoutData.empty().totalBalance);
      expect(data.history.single.idKey, 'PO-1001');
      expect(data.methods.single.id, 'method-1');
    });

    test('controller loads payouts and generates idempotency outside widgets', () async {
      final _FakePayoutsService service = _FakePayoutsService();
      final PayoutsController controller = PayoutsController(
        payoutsService: service,
        createIdempotencyKey: () => 'provider_payout_test_key',
      );

      expect(controller.hasLoaded, isFalse);

      final Future<void> pendingLoad = controller.loadPayouts();
      expect(controller.isLoading, isTrue);
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;

      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isInitialLoading, isFalse);
      expect(controller.data.totalBalance, r'$640.00');
      expect(controller.selectedMethod.id, 'method-1');

      final bool requested = await controller.requestPayout('1250');

      expect(requested, isTrue);
      expect(controller.isRequestingPayout, isFalse);
      expect(controller.lastRequestedAmount, r'$1,250.00');
      expect(service.requests.single.idempotencyKey, 'provider_payout_test_key');
      expect(service.requests.single.payoutMethodId, 'method-1');
    });

    test('controller creates bank payout method through service and selects it', () async {
      final _FakePayoutsService service = _FakePayoutsService();
      final PayoutsController controller = PayoutsController(payoutsService: service);

      await controller.loadPayouts();

      final bool created = await controller.createBankAccount(
        const BankAccountRequestModel(
          accountHolderName: 'Sylvia Bond',
          bankName: 'Chase Bank',
          accountType: 'CHECKING',
          country: 'US',
          currency: 'USD',
          routingNumber: '110000000',
          accountNumber: '000123456789',
          isDefault: true,
        ),
      );

      expect(created, isTrue);
      expect(controller.isSavingPayoutMethod, isFalse);
      expect(service.bankAccountRequests.single.bankName, 'Chase Bank');
      expect(service.bankAccountRequests.single.accountType, 'CHECKING');
      expect(controller.selectedMethod.id, 'method-created');
      expect(controller.data.methods.first.id, 'method-created');
    });

    test('controller previews payout amount through selected method', () async {
      final _FakePayoutsService service = _FakePayoutsService();
      final PayoutsController controller = PayoutsController(payoutsService: service);

      await controller.loadPayouts();
      final Future<void> pendingPreview = controller.previewPayoutAmount('1205');
      expect(controller.isPreviewLoading, isTrue);
      await pendingPreview;

      expect(controller.isPreviewLoading, isFalse);
      expect(controller.payoutPreview?.amount, r'$1,205.00');
      expect(controller.payoutPreview?.processingFee, r'$5.00');
      expect(controller.payoutPreview?.totalToReceive, r'$1,200.00');
      expect(service.previewQueries.single.amount, 1205);
      expect(service.previewQueries.single.payoutMethodId, 'method-1');
    });

    test('payout layers follow repository/service responsibilities', () {
      expect(File('lib/features/payouts/data/model/payout_models.dart').existsSync(), isFalse);
      expect(File('lib/features/payouts/data/model/models.dart').existsSync(), isTrue);

      final Iterable<File> modelFiles = Directory(
        'lib/features/payouts/data/model',
      ).listSync(recursive: true).whereType<File>().where((File file) => file.path.endsWith('.dart'));
      final Iterable<String> fileNames = modelFiles.map((File file) => file.uri.pathSegments.last);
      final String modelBarrel = File('lib/features/payouts/data/model/models.dart').readAsStringSync();
      final String repoSource = File(
        'lib/features/payouts/data/repository/payouts_repo.dart',
      ).readAsStringSync();
      final String repoImplSource = File(
        'lib/features/payouts/data/repository/payouts_repo_impl.dart',
      ).readAsStringSync();
      final String serviceSource = Directory(
        'lib/features/payouts/domain/service',
      ).listSync().whereType<File>().map((File file) => file.readAsStringSync()).join('\n');
      final String controllerSource = File(
        'lib/features/payouts/presentation/controller/payouts_controller.dart',
      ).readAsStringSync();
      final String bindingSource = File(
        'lib/features/payouts/domain/binding/payouts_binding.dart',
      ).readAsStringSync();

      expect(
        fileNames,
        containsAll(<String>[
          'models.dart',
          'data_model.dart',
          'method_model.dart',
          'history_model.dart',
          'query_model.dart',
          'request_model.dart',
          'preview_model.dart',
          'earnings_query_model.dart',
          'earnings_summary_model.dart',
          'earnings_chart_model.dart',
          'earnings_ledger_model.dart',
        ]),
      );
      expect(fileNames.where((String name) => name.endsWith('_models.dart')), isEmpty);
      expect(modelBarrel, isNot(contains('class ')));
      expect(repoSource, isNot(contains('RequestModel')));
      expect(repoSource, isNot(contains('PayoutData')));
      expect(repoSource, isNot(contains('PayoutMethodModel')));
      expect(repoImplSource, isNot(contains('.toJson()')));

      for (final String forbidden in <String>[
        'ApiClient',
        'SharedPreferences',
        'SharedKeys',
        'updateHeader',
      ]) {
        expect(serviceSource, isNot(contains(forbidden)));
        expect(controllerSource, isNot(contains(forbidden)));
      }

      expect(controllerSource, isNot(contains('TextEditingController')));
      expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
      expect(bindingSource, contains('PayoutsRepoImpl(apiClient: Get.find())'));
    });
  });
}

String _summaryEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'currency': 'USD',
      'totalPaidOut': 640,
      'pendingPayouts': 125,
      'failedPayouts': 5,
      'availableForPayout': 640,
      'netEarnings': 1240,
    },
  });
}

String _payoutsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'payout-1',
        'reference': 'PO-1001',
        'amount': 640,
        'processingFee': 5,
        'totalToReceive': 635,
        'currency': 'USD',
        'status': 'COMPLETED',
        'createdAt': '2026-06-24T09:30:00.000Z',
        'destination': <String, dynamic>{
          'bankName': 'Chase Bank',
          'maskedAccount': 'Checking Account **** 5678',
          'last4': '5678',
        },
      },
    ],
    'meta': <String, dynamic>{'page': 1, 'limit': 5, 'total': 1, 'totalPages': 1},
  });
}

String _methodsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'primary': <String, dynamic>{
        'id': 'method-1',
        'type': 'BANK_ACCOUNT',
        'bankName': 'Chase Bank',
        'maskedAccount': 'Checking Account **** 5678',
        'accountHolderName': 'Sylvia Bond',
        'payerId': 'SB-4491-001',
        'verificationStatus': 'VERIFIED',
        'isDefault': true,
        'isActive': true,
      },
      'methods': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'method-1',
          'type': 'BANK_ACCOUNT',
          'bankName': 'Chase Bank',
          'maskedAccount': 'Checking Account **** 5678',
          'accountHolderName': 'Sylvia Bond',
          'verificationStatus': 'VERIFIED',
          'isDefault': true,
          'isActive': true,
        },
      ],
    },
  });
}

String _previewEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{'amount': 1250, 'processingFee': 5, 'totalToReceive': 1245, 'currency': 'USD'},
  });
}

String _payoutDetailEnvelope({required String status}) {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'payout-1',
      'reference': 'PO-1001',
      'amount': 640,
      'processingFee': 5,
      'totalToReceive': 635,
      'currency': 'USD',
      'status': status,
      'createdAt': '2026-06-24T09:30:00.000Z',
    },
  });
}

String _methodEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'method-1',
      'type': 'BANK_ACCOUNT',
      'bankName': 'Chase Bank',
      'maskedAccount': 'Checking Account **** 5678',
      'accountHolderName': 'Sylvia Bond',
      'verificationStatus': 'VERIFIED',
      'isDefault': true,
      'isActive': true,
    },
  });
}

String _deleteEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{'id': 'method-1', 'deleted': true},
  });
}

String _earningsSummaryEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'currency': 'USD',
      'totalEarnings': 2500,
      'availableForPayout': 1825,
      'pendingPayouts': 275,
      'paidOut': 640,
    },
  });
}

String _earningsChartEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{'label': 'jun_24', 'amount': 50},
      <String, dynamic>{'label': 'jun_25', 'amount': 100},
    ],
  });
}

String _earningsLedgerEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'ledger-1',
        'type': 'ORDER_EARNING',
        'status': 'AVAILABLE',
        'description': 'Order earning',
        'amount': 125,
        'currency': 'USD',
        'createdAt': '2026-06-24T09:30:00.000Z',
      },
    ],
    'meta': <String, dynamic>{'page': 1, 'limit': 5, 'total': 1, 'totalPages': 1},
  });
}

class _RecordingApiClient implements ApiClient {
  final List<_GetRequest> getRequests = <_GetRequest>[];
  final List<_BodyRequest> postRequests = <_BodyRequest>[];
  final List<_BodyRequest> patchRequests = <_BodyRequest>[];
  final List<String> deleteRequests = <String>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async {
    deleteRequests.add(url);
    return Success<Response>(Response('{}', 200));
  }

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(_GetRequest(uri, queryParams));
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
  }) async {
    postRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}

class _StubPayoutsRepo implements PayoutsRepo {
  final ApiResult<Response> summaryResult;
  final ApiResult<Response> payoutsResult;
  final ApiResult<Response> methodsResult;
  final ApiResult<Response> previewResult;
  final ApiResult<Response> requestResult;
  final ApiResult<Response> detailResult;
  final ApiResult<Response> actionResult;
  final ApiResult<Response> methodResult;
  final ApiResult<Response> deleteMethodResult;
  final ApiResult<Response> earningsSummaryResult;
  final ApiResult<Response> earningsChartResult;
  final ApiResult<Response> earningsLedgerResult;
  final List<Map<String, String>> payoutQueries = <Map<String, String>>[];
  final List<Map<String, String>> earningsSummaryQueries = <Map<String, String>>[];
  final List<Map<String, String>> earningsChartQueries = <Map<String, String>>[];
  final List<Map<String, String>> earningsLedgerQueries = <Map<String, String>>[];
  final List<Map<String, dynamic>> requestBodies = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> actionBodies = <Map<String, dynamic>>[];

  _StubPayoutsRepo({
    required this.summaryResult,
    required this.payoutsResult,
    required this.methodsResult,
    required this.previewResult,
    required this.requestResult,
    required this.detailResult,
    required this.actionResult,
    required this.methodResult,
    required this.deleteMethodResult,
    required this.earningsSummaryResult,
    required this.earningsChartResult,
    required this.earningsLedgerResult,
  });

  @override
  Future<ApiResult<Response>> createBankAccount(Map<String, dynamic> body) async => methodResult;

  @override
  Future<ApiResult<Response>> deletePayoutMethod(String id) async => deleteMethodResult;

  @override
  Future<ApiResult<Response>> getPayout(String id) async => detailResult;

  @override
  Future<ApiResult<Response>> getPayoutMethod(String id) async => methodResult;

  @override
  Future<ApiResult<Response>> getEarningsChart(Map<String, String> queryParams) async {
    earningsChartQueries.add(queryParams);
    return earningsChartResult;
  }

  @override
  Future<ApiResult<Response>> getEarningsLedger(Map<String, String> queryParams) async {
    earningsLedgerQueries.add(queryParams);
    return earningsLedgerResult;
  }

  @override
  Future<ApiResult<Response>> getEarningsSummary(Map<String, String> queryParams) async {
    earningsSummaryQueries.add(queryParams);
    return earningsSummaryResult;
  }

  @override
  Future<ApiResult<Response>> getPayoutMethods() async => methodsResult;

  @override
  Future<ApiResult<Response>> getPayouts(Map<String, String> queryParams) async {
    payoutQueries.add(queryParams);
    return payoutsResult;
  }

  @override
  Future<ApiResult<Response>> getSummary() async => summaryResult;

  @override
  Future<ApiResult<Response>> previewPayout(Map<String, String> queryParams) async => previewResult;

  @override
  Future<ApiResult<Response>> requestPayout(Map<String, dynamic> body) async {
    requestBodies.add(body);
    return requestResult;
  }

  @override
  Future<ApiResult<Response>> runPayoutAction(String id, Map<String, dynamic> body) async {
    actionBodies.add(body);
    return actionResult;
  }

  @override
  Future<ApiResult<Response>> setDefaultPayoutMethod(String id) async => methodResult;

  @override
  Future<ApiResult<Response>> updatePayoutMethod(String id, Map<String, dynamic> body) async => methodResult;

  @override
  Future<ApiResult<Response>> verifyPayoutMethod(String id, Map<String, dynamic> body) async => methodResult;
}

class _ParallelPayoutsRepo implements PayoutsRepo {
  final Completer<ApiResult<Response>> summaryCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> payoutsCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> methodsCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> earningsSummaryCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> earningsChartCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> earningsLedgerCompleter = Completer<ApiResult<Response>>();
  final List<String> startedCalls = <String>[];

  @override
  Future<ApiResult<Response>> createBankAccount(Map<String, dynamic> body) async =>
      Success<Response>(Response(_methodEnvelope(), 200));

  @override
  Future<ApiResult<Response>> deletePayoutMethod(String id) async => Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> getPayout(String id) async =>
      Success<Response>(Response(_payoutDetailEnvelope(status: 'PENDING'), 200));

  @override
  Future<ApiResult<Response>> getPayoutMethod(String id) async =>
      Success<Response>(Response(_methodEnvelope(), 200));

  @override
  Future<ApiResult<Response>> getEarningsChart(Map<String, String> queryParams) {
    startedCalls.add('earningsChart');
    return earningsChartCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getEarningsLedger(Map<String, String> queryParams) {
    startedCalls.add('earningsLedger');
    return earningsLedgerCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getEarningsSummary(Map<String, String> queryParams) {
    startedCalls.add('earningsSummary');
    return earningsSummaryCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getPayoutMethods() {
    startedCalls.add('methods');
    return methodsCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getPayouts(Map<String, String> queryParams) {
    startedCalls.add('payouts');
    return payoutsCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getSummary() {
    startedCalls.add('summary');
    return summaryCompleter.future;
  }

  @override
  Future<ApiResult<Response>> previewPayout(Map<String, String> queryParams) async =>
      Success<Response>(Response(_previewEnvelope(), 200));

  @override
  Future<ApiResult<Response>> requestPayout(Map<String, dynamic> body) async =>
      Success<Response>(Response(_payoutDetailEnvelope(status: 'PENDING'), 200));

  @override
  Future<ApiResult<Response>> runPayoutAction(String id, Map<String, dynamic> body) async =>
      Success<Response>(Response(_payoutDetailEnvelope(status: 'CANCELLED'), 200));

  @override
  Future<ApiResult<Response>> setDefaultPayoutMethod(String id) async =>
      Success<Response>(Response(_methodEnvelope(), 200));

  @override
  Future<ApiResult<Response>> updatePayoutMethod(String id, Map<String, dynamic> body) async =>
      Success<Response>(Response(_methodEnvelope(), 200));

  @override
  Future<ApiResult<Response>> verifyPayoutMethod(String id, Map<String, dynamic> body) async =>
      Success<Response>(Response(_methodEnvelope(), 200));
}

class _FakePayoutsService implements PayoutsService {
  final List<PayoutRequestModel> requests = <PayoutRequestModel>[];
  final List<BankAccountRequestModel> bankAccountRequests = <BankAccountRequestModel>[];
  final List<PayoutPreviewQueryModel> previewQueries = <PayoutPreviewQueryModel>[];

  @override
  Future<PayoutHistoryModel?> cancelPayout({
    required String id,
    required PayoutActionRequestModel request,
  }) async => PayoutHistoryModel.empty().copyWith(idKey: id, status: PayoutStatus.failed);

  @override
  Future<PayoutMethodModel?> createBankAccount({required BankAccountRequestModel request}) async {
    bankAccountRequests.add(request);
    return PayoutMethodModel.empty().copyWith(
      id: 'method-created',
      titleKey: request.bankName,
      bankNameKey: request.bankName,
      accountEnding: '6789',
      subtitleKey: 'ending_6789',
      isPrimary: true,
    );
  }

  @override
  Future<bool> deletePayoutMethod(String id) async => true;

  @override
  Future<PayoutData> getPayoutData({
    PayoutQueryModel query = const PayoutQueryModel(limit: 5),
    EarningsQueryModel earningsQuery = const EarningsQueryModel(range: 'LAST_30_DAYS'),
    EarningsChartQueryModel earningsChartQuery = const EarningsChartQueryModel(range: 'DAILY'),
    EarningsLedgerQueryModel earningsLedgerQuery = const EarningsLedgerQueryModel(limit: 5),
  }) async {
    return PayoutFixtureData.data.copyWith(
      totalBalance: r'$640.00',
      methods: <PayoutMethodModel>[PayoutMethodModel.empty().copyWith(id: 'method-1')],
    );
  }

  @override
  Future<PayoutHistoryModel?> getPayoutDetails(String id) async =>
      PayoutHistoryModel.empty().copyWith(idKey: id);

  @override
  Future<PayoutMethodModel?> getPayoutMethod(String id) async => PayoutMethodModel.empty().copyWith(id: id);

  @override
  Future<PayoutPreviewModel?> previewPayout({required PayoutPreviewQueryModel query}) async {
    previewQueries.add(query);
    return const PayoutPreviewModel(
      amount: r'$1,205.00',
      processingFee: r'$5.00',
      totalToReceive: r'$1,200.00',
    );
  }

  @override
  Future<PayoutHistoryModel?> requestPayout({required PayoutRequestModel request}) async {
    requests.add(request);
    return PayoutHistoryModel.empty().copyWith(amount: r'$1,250.00', status: PayoutStatus.pending);
  }

  @override
  Future<PayoutMethodModel?> setDefaultPayoutMethod(String id) async =>
      PayoutMethodModel.empty().copyWith(id: id);

  @override
  Future<PayoutMethodModel?> updatePayoutMethod({
    required String id,
    required PayoutMethodUpdateRequestModel request,
  }) async => PayoutMethodModel.empty().copyWith(id: id);

  @override
  Future<PayoutMethodModel?> verifyPayoutMethod({
    required String id,
    required PayoutMethodVerifyRequestModel request,
  }) async => PayoutMethodModel.empty().copyWith(id: id, isVerified: true);
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _GetRequest &&
          runtimeType == other.runtimeType &&
          uri == other.uri &&
          _stringMapEquals(queryParams, other.queryParams);

  @override
  int get hashCode => Object.hash(uri, queryParams);

  @override
  String toString() => '_GetRequest(uri: $uri, queryParams: $queryParams)';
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
          _dynamicMapEquals(body, other.body);

  @override
  int get hashCode => Object.hash(uri, Object.hashAll(body.entries));

  @override
  String toString() => '_BodyRequest(uri: $uri, body: $body)';
}

bool _stringMapEquals(Map<String, String>? left, Map<String, String>? right) {
  if (identical(left, right)) return true;
  if (left == null || right == null || left.length != right.length) return false;
  for (final MapEntry<String, String> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}

bool _dynamicMapEquals(Map<String, dynamic> left, Map<String, dynamic> right) {
  if (left.length != right.length) return false;
  for (final MapEntry<String, dynamic> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}
