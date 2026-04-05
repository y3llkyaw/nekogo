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

  void updateBill() async {
    log(_bill.participants.toString());
    await SqlServices.instance.updateBill(_bill);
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
    int price,
    List<String?> participants,
    List<Map<String, int>> firstPay,
  ) async {
    log("adding item");
    final item = ItemModel(
      billId: _bill.id!,
      name: name,
      price: price,
      participants: List.from(participants),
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

  void updateItem(ItemModel item) async {
    await SqlServices.instance.updateItem(item);
    notifyListeners();
  }

  void toggleParticipantInvolvement(ItemModel item, String name) {
    if (item.participants.contains(name)) {
      item.participants.remove(name);
    } else {
      item.participants.add(name);
    }
    updateItem(item);
    // notifyListeners(); // updateItem already notifies? Actually updateItem does notifyListeners() but let's be explicitly safe if we expect immediate redraw
  }

  List<Map<String, dynamic>> calculateSplitDetails(ItemModel item) {
    List<Map<String, dynamic>> rows = [];
    double pricePerPerson = item.participants.isEmpty
        ? 0
        : item.price / item.participants.length;

    for (String? name in _bill.participants) {
      if (name == null) continue;

      var total = pricePerPerson;
      bool isInvolved = item.participants.contains(name);

      if (!isInvolved) {
        total = 0;
      }
      for (Map fp in item.firstPay) {
        total = total - (fp[name] ?? 0);
      }

      int pay = isInvolved ? (total < 0 ? 0 : total.round()) : 0;
      int getAmount = total < 0 ? (total.round() * -1) : 0;

      rows.add({
        'name': name,
        'isInvolved': isInvolved,
        'pay': pay,
        'get': getAmount,
      });
    }
    return rows;
  }

  Map<String, double> get netBalances {
    Map<String, double> balances = {};
    for (String? name in _bill.participants) {
      if (name != null) balances[name] = 0;
    }

    for (var item in _bill.items) {
      double pricePerPerson = item.participants.isEmpty
          ? 0
          : item.price / item.participants.length;
      for (String? name in _bill.participants) {
        if (name == null) continue;
        double totalOwed = 0;
        if (item.participants.contains(name)) {
          totalOwed = pricePerPerson;
        }
        for (Map fp in item.firstPay) {
          totalOwed -= (fp[name] ?? 0);
        }
        balances[name] = (balances[name] ?? 0) + totalOwed;
      }
    }
    return balances;
  }
}
