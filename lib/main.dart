import 'package:cryptocurrency/provider/crypto_provider.dart';
import 'package:cryptocurrency/screens/crypto_add_edit_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/crypto_list_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CryptoProvider(),
      child: const CryptoApp(),
    ),
  );
}

class CryptoApp extends StatelessWidget {
  const CryptoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routes: {
        CryptoListScreen.routeName: (_) => const CryptoListScreen(),
        CryptoAddEditScreen.routeName: (_) => const CryptoAddEditScreen(),
      },
      initialRoute: CryptoListScreen.routeName,
    );
  }
}
