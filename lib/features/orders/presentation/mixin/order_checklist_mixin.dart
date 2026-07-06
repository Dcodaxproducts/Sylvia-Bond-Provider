import 'package:sylvia_bond_provider/features/orders/data/enum/order_checklist_field.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/domain/service/orders_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

mixin OrderChecklistMixin on GetxController {
  OrdersService get ordersService;

  OrderChecklistModel? _selectedChecklist;
  OrderChecklistModel? get selectedChecklist => _selectedChecklist;

  bool _isChecklistLoading = false;
  bool get isChecklistLoading => _isChecklistLoading;

  bool _hasLoadedChecklist = false;
  bool get hasLoadedChecklist => _hasLoadedChecklist;

  bool _isChecklistUpdating = false;
  bool get isChecklistUpdating => _isChecklistUpdating;

  Future<OrderChecklistModel?> loadChecklist(String id) async {
    _isChecklistLoading = true;
    _hasLoadedChecklist = false;
    update();

    _selectedChecklist = await ordersService.getChecklist(id);
    _isChecklistLoading = false;
    _hasLoadedChecklist = true;
    update();
    return _selectedChecklist;
  }

  Future<OrderChecklistModel?> updateChecklist({
    required String id,
    required OrderChecklistModel request,
  }) async {
    _isChecklistUpdating = true;
    update();

    final OrderChecklistModel? checklist = await ordersService.updateChecklist(id: id, request: request);
    _isChecklistUpdating = false;
    if (checklist == null) {
      update();
      return null;
    }

    _selectedChecklist = checklist;
    update();
    return checklist;
  }

  Future<OrderChecklistModel?> updateChecklistItem({
    required String id,
    required OrderChecklistField field,
    required bool value,
  }) async {
    final OrderChecklistModel current = _selectedChecklist ?? const OrderChecklistModel();
    final OrderChecklistModel request = switch (field) {
      OrderChecklistField.itemsPacked => current.copyWith(itemsPacked: value),
      OrderChecklistField.giftMessageAttached => current.copyWith(giftMessageAttached: value),
      OrderChecklistField.addressVerified => current.copyWith(addressVerified: value),
      OrderChecklistField.customerContactChecked => current.copyWith(customerContactChecked: value),
      OrderChecklistField.readyForCourier => current.copyWith(readyForCourier: value),
    };
    return updateChecklist(id: id, request: request);
  }
}
