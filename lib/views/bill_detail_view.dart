import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:provider/provider.dart';
import 'package:splitbill/models/bill_model.dart';
import 'package:splitbill/view_models/bill_detail_viewmodel.dart';
import 'package:splitbill/views/add_item_view.dart';
import 'package:splitbill/views/add_participants_view.dart';

class BillDetailView extends StatefulWidget {
  const BillDetailView({super.key, required this.bill});
  final BillModel bill;

  @override
  State<BillDetailView> createState() => _BillDetailViewState();
}

class _BillDetailViewState extends State<BillDetailView> {
  @override
  void initState() {
    super.initState();
    context.read<BillDetailViewmodel>().initBill(widget.bill);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BillDetailViewmodel>();

    return Scaffold(
      appBar: AppBar(title: Text(viewModel.bill.name), centerTitle: true),
      body: ListView.builder(
        itemCount: viewModel.bill.items.length,
        itemBuilder: (context, index) => Column(
          children: [
            ExpansionTile(
              leading: Icon(Icons.receipt_long),
              title: Text(viewModel.bill.items[index].name),
              subtitle: Text(viewModel.bill.items[index].price.toString()),
              children: [
                CheckboxListTile(
                  title: Text("Split Equally"),
                  value: true,
                  onChanged: (v) {},
                ),
                Container(
                  padding: EdgeInsets.all(10),
                  child: Row(
                    spacing: 10,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: viewModel.bill.participants
                        .map((e) => Chip(label: Text("$e")))
                        .toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: SpeedDial(
        icon: CupertinoIcons.tickets,
        animatedIcon: AnimatedIcons.menu_close,
        children: [
          SpeedDialChild(
            child: Icon(Icons.person_add),
            label: "Add Participants",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddParticipantsView(),
                ),
              );
              // viewModel.addParticipant("hello");
            },
          ),
          SpeedDialChild(
            child: Icon(Icons.receipt_long),
            label: "Add Item",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddItemView()),
              );
            },
          ),
        ],
      ),
    );
  }
}
