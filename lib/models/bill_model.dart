import 'dart:convert';
import 'package:splitbill/models/item_model.dart';

class BillModel {
  int? id;
  String name;
  List<String?> participants;
  List<ItemModel> items;

  BillModel({
    this.id,
    required this.participants,
    required this.name,
    List<ItemModel>? items,
  }) : items = items ?? [];

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'participants': jsonEncode(participants),
    };
  }

  factory BillModel.fromMap(Map<String, dynamic> map) {
    return BillModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      participants: (jsonDecode(map['participants'] as String) as List<dynamic>)
          .map((e) => e as String?)
          .toList(),
      items: [], // Items will be hydrated separately via SqlServices
    );
  }
}
