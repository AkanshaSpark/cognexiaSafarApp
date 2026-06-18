import 'package:flutter/material.dart';

import 'features/auth/auth/auth_controller.dart';
import 'features/auth/auth/api_auth_repository.dart';
import 'features/auth/auth/auth_scope.dart';
import 'navigation/app_router.dart';
import 'shared/theme/app_theme.dart';

void main() {
  runApp(const CognexiaiSafarApp());
}

class CognexiaiSafarApp extends StatefulWidget {
  const CognexiaiSafarApp({super.key});

  @override
  State<CognexiaiSafarApp> createState() => _CognexiaiSafarAppState();
}

class _CognexiaiSafarAppState extends State<CognexiaiSafarApp> {
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(repository: ApiAuthRepository());
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      controller: _authController,
      child: MaterialApp(
        title: 'Cognexiai Safar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);
          final textScaler = mediaQuery.textScaler.clamp(
            minScaleFactor: 0.9,
            maxScaleFactor: 1.15,
          );

          return MediaQuery(
            data: mediaQuery.copyWith(textScaler: textScaler),
            child: Builder(
              builder: (context) => child ?? const SizedBox.shrink(),
            ),
          );
        },
        initialRoute: AppRouter.splash,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
