import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitbill/view_models/home_viewmodel.dart';
import 'package:splitbill/views/home_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => HomeViewModel())],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006C4C)),
        ),
        home: HomePage(),
      ),
    );
  }
}
