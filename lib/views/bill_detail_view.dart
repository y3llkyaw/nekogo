import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:provider/provider.dart';
import 'package:splitbill/models/bill_model.dart';
import 'package:splitbill/models/item_model.dart';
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
      appBar: AppBar(
        title: Text(viewModel.bill.name),
        centerTitle: true,
        actions: [
          CircleAvatar(
            child: Text(viewModel.bill.participants.length.toString()),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: viewModel.bill.items.length,
        itemBuilder: (context, index) {
          final item = viewModel.bill.items[index];

          return ItemTile(item: item);
        },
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

class ItemTile extends StatefulWidget {
  const ItemTile({super.key, required this.item});
  final ItemModel item;
  @override
  State<ItemTile> createState() => _ItemTileState();
}

class _ItemTileState extends State<ItemTile> {
  bool isSplitEqually = false;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BillDetailViewmodel>();
    final item = widget.item;
    final pricePerPerson = item.price / viewModel.bill.participants.length;

    return Column(
      children: [
        ExpansionTile(
          trailing: IconButton(
            onPressed: () {
              viewModel.removeItem(item);
            },
            icon: Icon(Icons.delete),
          ),
          leading: Icon(Icons.receipt_long),
          title: Text(item.name),
          subtitle: Text(item.price.toString()),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: item.firstPay
                  .map(
                    (e) => ListTile(
                      leading: Icon(Icons.attach_money),
                      title: Text(e.keys.first),
                      subtitle: Text(e.values.first.toString()),
                    ),
                  )
                  .toList(),
            ),
            Divider(),
            Column(
              children: [
                DataTable(
                  columns: [
                    DataColumn(label: Text("Involve")),
                    DataColumn(label: Text("Names")),
                    DataColumn(label: Text("Pay")),
                    DataColumn(label: Text("Get")),
                  ],
                  rows: viewModel.calulate(item),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
