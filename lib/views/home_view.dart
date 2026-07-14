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
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          "Split Bill",
          style: TextStyle(fontSize: 20, letterSpacing: -0.5),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationName: "Split Bill",
                applicationVersion: "1.0.0",
                applicationLegalese: "Created by yehtetkyaw",
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.only(top: 16),
            itemCount: bills.length,
            itemBuilder: (context, index) {
              return Card(
                margin: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.outlineVariant.withValues(alpha: 0.2),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            BillDetailView(bill: bills[index]),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8.0,
                      horizontal: 4.0,
                    ),
                    child: ListTile(
                      title: Text(
                        bills[index].name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                          letterSpacing: -0.5,
                        ),
                      ),
                      subtitle: Text(
                        "${bills[index].participants.length} Participants",
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: Row(
                        spacing: 8,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                            onPressed: () => showDialog(
                              context: context,
                              builder: (context) =>
                                  CreateBillDialog(bill: bills[index]),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            onPressed: () => showDialog(
                              context: context,
                              builder: (context) =>
                                  Confirm(id: bills[index].id!),
                            ),
                          ),
                        ],
                      ),
                    ),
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
        activeIcon: Icons.close,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        overlayColor: Theme.of(context).colorScheme.onSurface,
        overlayOpacity: 0.4,
        spacing: 12,
        spaceBetweenChildren: 8,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.receipt_long),
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerLowest,
            foregroundColor: Theme.of(context).colorScheme.primary,
            label: "Create Bill",
            labelStyle: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onTap: () => showDialog(
              context: context,
              builder: (context) => const CreateBillDialog(),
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
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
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
          child: Text(
            "Cancel",
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: nameController,
          builder: (context, value, child) {
            final isValid = value.text.trim().isNotEmpty;
            return FilledButton(
              onPressed: isValid
                  ? () async {
                      if (isEditing) {
                        final updatedBill = BillModel(
                          id: widget.bill!.id,
                          name: nameController.text.trim(),
                          participants: widget.bill!.participants,
                        );
                        await homeViewModel.updateBill(updatedBill);
                        if (context.mounted) {
                          Navigator.pop(context);
                        }
                      } else {
                        final newBill = await homeViewModel.insertBill(
                          BillModel(
                            name: nameController.text.trim(),
                            participants: [],
                          ),
                        );
                        if (context.mounted) {
                          Navigator.pop(context); // Close the dialog
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BillDetailView(bill: newBill),
                            ),
                          );
                        }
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
          child: Text(
            'Cancel',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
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
