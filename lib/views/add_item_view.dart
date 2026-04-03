import 'package:flutter/material.dart';

class AddItemView extends StatelessWidget {
  const AddItemView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Item"), centerTitle: true),
      body: Column(
        children: [
          TextField(decoration: InputDecoration(labelText: "Item Name")),
          TextField(decoration: InputDecoration(labelText: "Price")),
        ],
      ),
    );
  }
}
