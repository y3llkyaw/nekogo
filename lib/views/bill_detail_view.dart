import 'package:flutter/material.dart';
import 'package:splitbill/models/bill_model.dart';

class BillDetailView extends StatelessWidget {
  const BillDetailView({super.key, required this.bill});
  final BillModel bill;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(bill.name), centerTitle: true),
      body: Column(children: [Text("Hello")]),
    );
  }
}
