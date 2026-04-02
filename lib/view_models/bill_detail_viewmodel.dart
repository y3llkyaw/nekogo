import 'package:flutter/material.dart';
import 'package:splitbill/models/bill_model.dart';
import 'package:splitbill/models/item_model.dart';
import 'package:splitbill/services/sql_services.dart';

class BillDetailViewmodel extends ChangeNotifier {
  late BillModel _bill;
  BillModel get bill => _bill;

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

  void addItem(String name, double price, List<String> participants) async {
    var item = await SqlServices.instance.insertItem(
      ItemModel(name: name, price: price, participants: participants),
    );
    _bill.items.add(item);
    notifyListeners();
  }

  void removeItem(ItemModel item) async {
    await SqlServices.instance.deleteItem(item.id!);
    _bill.items.remove(item);
    notifyListeners();
  }
}
