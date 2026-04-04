import 'dart:convert';

class ItemModel {
  int? id;
  int billId; // Foreign key
  String name;
  int price;
  List<String?> participants;
  List<Map<String, int>> firstPay;

  ItemModel({
    this.id,
    required this.billId,
    required this.name,
    required this.price,
    required this.participants,
    this.firstPay = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'billId': billId,
      'name': name,
      'price': price,
      'participants': jsonEncode(participants),
      'firstPay': jsonEncode(firstPay),
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'],
      billId: map['billId'],
      name: map['name'] as String,
      price: (map['price'] as num).toInt(),
      participants: (jsonDecode(map['participants'] as String) as List<dynamic>)
          .map((e) => e as String?)
          .toList(),
      firstPay: (jsonDecode(map['firstPay'] as String) as List<dynamic>)
          .map((e) => Map<String, int>.from(e as Map))
          .toList(),
    );
  }
}
