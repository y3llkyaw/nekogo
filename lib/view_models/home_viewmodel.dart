import 'package:flutter/material.dart';
import 'package:splitbill/models/bill_model.dart';
import 'package:splitbill/services/sql_services.dart';

class HomeViewModel extends ChangeNotifier {
  List<BillModel> _bills = [];
  List<BillModel> get bills => _bills;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  HomeViewModel() {
    fetchBills();
  }

  Future<void> fetchBills() async {
    _isLoading = true;
    notifyListeners();
    _bills = await SqlServices.instance.getBills();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteBill(int id) async {
    _isLoading = true;
    notifyListeners();
    await SqlServices.instance.deleteBill(id);
    _bills.removeWhere((bill) => bill.id == id);
    _isLoading = false;

    notifyListeners();
  }

  Future<BillModel> insertBill(BillModel bill) async {
    _isLoading = true;
    notifyListeners();
    final newBill = await SqlServices.instance.insertBill(bill);
    _bills.add(newBill);
    _isLoading = false;
    notifyListeners();
    return newBill;
  }

  Future<void> updateBill(BillModel bill) async {
    _isLoading = true;
    notifyListeners();
    await SqlServices.instance.updateBill(bill);
    _bills[_bills.indexWhere((b) => b.id == bill.id)] = bill;
    _isLoading = false;
    notifyListeners();
  }
}
