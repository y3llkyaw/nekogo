import 'dart:convert';

void main() {
  String text = '[{"Alice": 1000}]';
  List<Map<String, int>> firstPay = (jsonDecode(text) as List<dynamic>)
      .map((e) => Map<String, int>.from(e as Map))
      .toList();
  print(firstPay);
}
