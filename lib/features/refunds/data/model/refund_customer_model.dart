import 'refund_value_parser.dart';

class RefundCustomerModel {
  final String name;
  final String email;
  final String avatarUrl;

  const RefundCustomerModel({this.name = '', this.email = '', this.avatarUrl = ''});

  factory RefundCustomerModel.fromJson(Map<String, dynamic> json) {
    return RefundCustomerModel(
      name: RefundValueParser.stringValue(json['name']),
      email: RefundValueParser.stringValue(json['email']),
      avatarUrl: RefundValueParser.stringValue(json['avatarUrl']),
    );
  }
}
