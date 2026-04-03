import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:splitbill/models/bill_model.dart';
import 'package:splitbill/models/item_model.dart';
import 'package:splitbill/services/sql_services.dart';

class BillDetailViewmodel extends ChangeNotifier {
  late BillModel _bill;
  BillModel get bill => _bill;

  void getItemsForBill(int id) async {
    var items = await SqlServices.instance.getItemsForBill(id);
    _bill.items = items;
    notifyListeners();
  }

  void initBill(BillModel bill) {
    _bill = bill;
  }

  void setBill(BillModel bill) {
    _bill = bill;
    notifyListeners();
  }

  void addParticipant(String name) {
    _bill.participants.add(name);
    notifyListeners();
  }

  void removeParticipant(String name) {
    _bill.participants.remove(name);
    notifyListeners();
  }

  void addItem(
    String name,
    double price,
    List<String> participants,
    List<String> firstPay,
  ) async {
    log("adding item");
    final item = ItemModel(
      billId: _bill.id!,
      name: name,
      price: price,
      participants: participants,
      firstPay: firstPay,
    );
    var result = await SqlServices.instance.insertItem(item);
    _bill.items.add(result);
    notifyListeners();
  }

  void removeItem(ItemModel item) async {
    await SqlServices.instance.deleteItem(item.id!);
    _bill.items.remove(item);
    notifyListeners();
  }
}
