enum NotificationFilter {
  all('all', 'ALL'),
  unread('unread', 'UNREAD'),
  birthdays('birthdays', 'BIRTHDAYS'),
  deliveries('deliveries', 'DELIVERIES'),
  newContacts('new_contacts', 'NEW_CONTACTS');

  const NotificationFilter(this.labelKey, this.apiValue);

  final String labelKey;
  final String apiValue;
}
