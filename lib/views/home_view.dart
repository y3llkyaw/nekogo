import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:provider/provider.dart';
import 'package:splitbill/models/bill_model.dart';
import 'package:splitbill/view_models/home_viewmodel.dart';
import 'package:splitbill/views/bill_detail_view.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    var bills = homeViewModel.bills;

    return Scaffold(
      appBar: AppBar(title: const Text("Split Bill"), centerTitle: true),
      body: Stack(
        children: [
          ListView.builder(
            itemCount: bills.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BillDetailView(bill: bills[index]),
                    ),
                  );
                },
                child: ListTile(
                  title: Text(bills[index].name),
                  subtitle: Text(
                    "Participants: ${bills[index].participants.length}",
                  ),
                  trailing: Row(
                    spacing: 20,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () => showDialog(
                          context: context,
                          builder: (context) =>
                              CreateBillDialog(bill: bills[index]),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () => showDialog(
                          context: context,
                          builder: (context) => Confirm(id: bills[index].id!),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (homeViewModel.isLoading) const LoadingDialog(),
        ],
      ),
      floatingActionButton: SpeedDial(
        icon: CupertinoIcons.tickets,
        animatedIcon: AnimatedIcons.menu_close,
        children: [
          SpeedDialChild(
            child: Icon(Icons.receipt_long),
            label: "Create Bill",
            onTap: () => showDialog(
              context: context,
              builder: (context) => CreateBillDialog(),
            ),
          ),
        ],
      ),
    );
  }
}

class CreateBillDialog extends StatefulWidget {
  final BillModel? bill;
  const CreateBillDialog({super.key, this.bill});

  @override
  State<CreateBillDialog> createState() => _CreateBillDialogState();
}

class _CreateBillDialogState extends State<CreateBillDialog> {
  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.bill != null) {
      nameController.text = widget.bill!.name;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);
    final isEditing = widget.bill != null;

    return AlertDialog(
      title: Text(isEditing ? "Edit Bill" : "Create Bill"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: nameController,
            builder: (context, value, child) {
              return TextField(
                controller: nameController,
                autofocus: true,
                style: TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  labelText: "Bill Name",
                  errorText: value.text.trim().isEmpty
                      ? "Name cannot be empty"
                      : null,
                ),
              );
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel"),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: nameController,
          builder: (context, value, child) {
            final isValid = value.text.trim().isNotEmpty;
            return TextButton(
              onPressed: isValid
                  ? () async {
                      if (isEditing) {
                        final updatedBill = BillModel(
                          id: widget.bill!.id,
                          name: nameController.text.trim(),
                          participants: widget.bill!.participants,
                        );
                        await homeViewModel.updateBill(updatedBill);
                      } else {
                        await homeViewModel.insertBill(
                          BillModel(
                            name: nameController.text.trim(),
                            participants: [],
                          ),
                        );
                      }
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    }
                  : null,
              child: Text(isEditing ? "Save" : "Create"),
            );
          },
        ),
      ],
    );
  }
}

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class Confirm extends StatelessWidget {
  const Confirm({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<HomeViewModel>(context);

    return AlertDialog(
      title: const Text('Please Confirm'),
      content: const Text('Are you sure you want to delete this bill'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false), // Returns false
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            await homeViewModel.deleteBill(id);
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}
