import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/auth/sign_in_screen.dart';
import 'screens/shell/app_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  final appState = AppState();
  await appState.bootstrap();
  runApp(MelonApp(appState: appState));
}

class MelonApp extends StatelessWidget {
  const MelonApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: appState,
      child: MaterialApp(
        title: 'mElon Basic Education',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: Consumer<AppState>(
          builder: (context, state, _) {
            if (!state.ready) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (!state.auth.isLoggedIn) {
              return const SignInScreen();
            }
            return const AppShell();
          },
        ),
      ),
    );
  }
}
