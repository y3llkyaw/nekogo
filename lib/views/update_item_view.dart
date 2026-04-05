import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitbill/models/item_model.dart';
import 'package:splitbill/view_models/bill_detail_viewmodel.dart';

class UpdateItemSheet extends StatefulWidget {
  final ItemModel item;
  const UpdateItemSheet({super.key, required this.item});

  @override
  State<UpdateItemSheet> createState() => _UpdateItemSheetState();
}

class _UpdateItemSheetState extends State<UpdateItemSheet> {
  final TextEditingController itemName = TextEditingController();
  final TextEditingController totoalPrice = TextEditingController();
  final TextEditingController backedPrice = TextEditingController();
  final TextEditingController participants = TextEditingController();
  List<Map<String, int>> firstPay = [];

  @override
  void initState() {
    super.initState();
    itemName.text = widget.item.name;
    totoalPrice.text = widget.item.price.toString();
    firstPay = List<Map<String, int>>.from(
      widget.item.firstPay.map((e) => Map<String, int>.from(e)),
    );
  }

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

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Update Item",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: -0.5),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 20,
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: itemName,
                    decoration: InputDecoration(
                      labelText: "Item Name",
                      filled: true,
                      fillColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: totoalPrice,
                    decoration: InputDecoration(
                      labelText: "Price",
                      filled: true,
                      fillColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            ListTile(
              contentPadding: const EdgeInsets.all(0),
              title: const Text("Select who pay for this item"),
              subtitle: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownMenu(
                      controller: participants,
                      inputDecorationTheme: InputDecorationTheme(
                        filled: true,
                        fillColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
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
                        filled: true,
                        fillColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            if (participants.text.isEmpty ||
                                backedPrice.text.isEmpty) {
                              return;
                            }
                            String newPayer = participants.text.toString();
                            if (firstPay.any((e) => e.containsKey(newPayer))) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '$newPayer is already added as a payer.',
                                  ),
                                ),
                              );
                              return;
                            }
                            setState(() {
                              firstPay.add({
                                newPayer: int.parse(backedPrice.text.trim()),
                              });
                              backedPrice.clear();
                            });
                            log(firstPay.toString());
                          },
                          icon: const Icon(Icons.add),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: firstPay.length,
                itemBuilder: (context, index) {
                  return Card(
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.outlineVariant.withValues(alpha: 0.2),
                      ),
                    ),
                    child: ListTile(
                      title: Text(firstPay[index].keys.first),
                      subtitle: Text(firstPay[index].values.first.toString()),
                      trailing: IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: () {
                          setState(() {
                            firstPay.removeAt(index);
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                if (itemName.text.isEmpty || totoalPrice.text.isEmpty) {
                  return;
                }
                widget.item.name = itemName.text.toString();
                widget.item.price = int.parse(totoalPrice.text);
                widget.item.firstPay = firstPay;
                viewModel.updateItem(widget.item);
                Navigator.of(context).pop();
              },
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Save Changes"),
            ),
            const SizedBox(height: 24),
          ],
        ),
    );
  }
}
