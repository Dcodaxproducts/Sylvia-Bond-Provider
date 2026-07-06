import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_filter.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_type.dart';

class NotificationQueryModel {
  final int page;
  final int limit;
  final NotificationFilter filter;
  final NotificationType? type;
  final bool? isRead;
  final bool groupByDate;
  final String sortOrder;

  const NotificationQueryModel({
    this.page = 1,
    this.limit = 10,
    this.filter = NotificationFilter.all,
    this.type,
    this.isRead,
    this.groupByDate = true,
    this.sortOrder = 'DESC',
  });

  NotificationQueryModel copyWith({NotificationFilter? filter, NotificationType? type}) {
    return NotificationQueryModel(
      page: page,
      limit: limit,
      filter: filter ?? this.filter,
      type: type ?? this.type,
      isRead: isRead,
      groupByDate: groupByDate,
      sortOrder: sortOrder,
    );
  }

  Map<String, String> toQueryParams() {
    final Map<String, String> queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      'filter': filter.apiValue,
      'groupByDate': groupByDate.toString(),
      'sortOrder': sortOrder,
    };
    if (type != null) queryParams['type'] = type!.apiValue;
    if (isRead != null) queryParams['isRead'] = isRead.toString();
    return queryParams;
  }
}
