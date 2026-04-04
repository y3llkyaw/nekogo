import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitbill/view_models/bill_detail_viewmodel.dart';

class AddItemView extends StatefulWidget {
  const AddItemView({super.key});

  @override
  State<AddItemView> createState() => _AddItemViewState();
}

class _AddItemViewState extends State<AddItemView> {
  final TextEditingController itemName = TextEditingController();
  final TextEditingController totoalPrice = TextEditingController();
  final TextEditingController backedPrice = TextEditingController();
  final TextEditingController participants = TextEditingController();
  List<Map<String, int>> firstPay = [];
  @override
  void dispose() {
    itemName.dispose();
    totoalPrice.dispose();
    backedPrice.dispose();
    participants.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BillDetailViewmodel>();

    return Scaffold(
      appBar: AppBar(title: Text("Add Item"), centerTitle: true),
      body: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          spacing: 20,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 20,
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: itemName,
                    decoration: InputDecoration(labelText: "Item Name"),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: totoalPrice,
                    decoration: InputDecoration(
                      labelText: "Price",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            ListTile(
              contentPadding: EdgeInsets.all(0),
              title: Text("Select who pay for this item"),
              subtitle: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownMenu(
                      controller: participants,
                      inputDecorationTheme: InputDecorationTheme(
                        border: InputBorder.none,
                      ),
                      dropdownMenuEntries: viewModel.bill.participants
                          .map((e) => DropdownMenuEntry(value: e, label: e!))
                          .toList(),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: backedPrice,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Amount",
                        border: InputBorder.none,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              firstPay.add({
                                participants.text.toString(): int.parse(
                                  backedPrice.text.trim(),
                                ),
                              });
                            });
                            log(firstPay.toString());
                          },
                          icon: Icon(Icons.add),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: firstPay.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(firstPay[index].keys.first),
                    subtitle: Text(firstPay[index].values.first.toString()),
                  );
                },
              ),
            ),
            OutlinedButton(
              onPressed: () {
                viewModel.addItem(
                  itemName.text.toString(),
                  int.parse(totoalPrice.text),
                  viewModel.bill.participants,
                  firstPay,
                );
              },
              child: Text("Add Item"),
            ),
          ],
        ),
      ),
    );
  }
}
