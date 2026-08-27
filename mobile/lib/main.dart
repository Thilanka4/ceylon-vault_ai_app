import 'package:first_flutter_project/providers/app_state_provider.dart';
import 'package:first_flutter_project/providers/transaction_provider.dart';
import 'package:first_flutter_project/screens/auth_gate.dart';
import 'package:first_flutter_project/screens/launch_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'configs/size_config.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()..init()),
        ChangeNotifierProvider(create: (_) => TransactionProvider())
      ],
      child: Consumer<AppStateProvider>(
          builder: ( context, appState, _) {
            return MaterialApp(
              builder: (context, child){
                SizeConfig.init(context);
                return child!;
              },
              debugShowCheckedModeBanner: false,
              themeMode: appState.themeMode,
              theme: ThemeData(
                colorScheme: const ColorScheme.light(),
              ),
              darkTheme: ThemeData(
                colorScheme: const ColorScheme.dark(),
              ),
              home: appState.isFirstTime ? const LaunchScreen(title: "title") : const AuthGate(),
            );
          }
      )
    );
  }
}
