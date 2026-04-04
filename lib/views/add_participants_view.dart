import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitbill/view_models/bill_detail_viewmodel.dart';

class AddParticipantsView extends StatefulWidget {
  const AddParticipantsView({super.key});

  @override
  State<AddParticipantsView> createState() => _AddParticipantsViewState();
}

class _AddParticipantsViewState extends State<AddParticipantsView> {
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BillDetailViewmodel>();

    return Scaffold(
      appBar: AppBar(title: Text("Add Participants"), centerTitle: true),
      body: Column(
        spacing: 20,
        children: [
          Container(
            padding: EdgeInsets.all(30),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Participant Name",
                suffixIcon: IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () {
                    if (controller.text.isNotEmpty) {
                      viewModel.addParticipant(controller.text);
                      controller.clear();
                      viewModel.updateBill();
                    }
                  },
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 10,
            children: viewModel.bill.participants
                .map(
                  (e) => Chip(
                    label: Text(e!, style: TextStyle(fontSize: 15)),
                    deleteIcon: Icon(Icons.close),
                    deleteIconColor: Colors.red,
                    onDeleted: () async {
                      viewModel.removeParticipant(e);
                      viewModel.updateBill();
                    },
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
