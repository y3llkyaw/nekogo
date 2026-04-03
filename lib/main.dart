import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitbill/view_models/bill_detail_viewmodel.dart';
import 'package:splitbill/view_models/home_viewmodel.dart';
import 'package:splitbill/views/home_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => BillDetailViewmodel()),
      ],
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
