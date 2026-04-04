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

  List<DataRow> calulate(ItemModel item) {
    List<DataRow> rows = [];
    double pricePerPerson = item.price / item.participants.length;
    for (String? name in _bill.participants) {
      var total = pricePerPerson;
      if (!item.participants.contains(name)) {
        total = 0;
      }
      for (Map fp in item.firstPay) {
        print(fp.values);
        total = total - (fp[name] ?? 0);
      }
      rows.add(
        DataRow(
          cells: [
            DataCell(
              Checkbox(
                value: item.participants.contains(name),
                onChanged: (v) {
                  if (item.participants.contains(name)) {
                    item.participants.remove(name);
                  } else {
                    item.participants.add(name);
                  }
                  updateItem(item);
                  notifyListeners();
                },
              ),
            ),
            DataCell(Text(name.toString())),
            item.participants.contains(name)
                ? DataCell(Text(total < 0 ? "0" : total.round().toString()))
                : DataCell(Text("0")),
            DataCell(Text(total < 0 ? (total.round() * -1).toString() : "0")),
          ],
        ),
      );
    }
    return rows;
  }
}
