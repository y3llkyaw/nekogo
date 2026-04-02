import 'dart:convert';

class ItemModel {
  int? id;
  int? billId; // Foreign key
  String name;
  double price;
  List<String?> participants;
  List<String?> firstPay;

  ItemModel({
    this.id,
    this.billId,
    required this.name,
    required this.price,
    required this.participants,
    this.firstPay = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (billId != null) 'billId': billId,
      'name': name,
      'price': price,
      'participants': jsonEncode(participants),
      'firstPay': jsonEncode(firstPay),
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'] as int?,
      billId: map['billId'] as int?,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      participants: (jsonDecode(map['participants'] as String) as List<dynamic>)
          .map((e) => e as String?)
          .toList(),
      firstPay: (jsonDecode(map['firstPay'] as String) as List<dynamic>)
          .map((e) => e as String?)
          .toList(),
    );
  }
}
