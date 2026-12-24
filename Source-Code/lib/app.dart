import 'package:flutter/material.dart';

import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/services/role_session_service.dart';
import 'core/theme/app_theme.dart';

class SeniorSyncApp extends StatelessWidget {
  const SeniorSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: RoleSessionService.instance.initialize(),
      builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            title: 'SeniorSync',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        return MaterialApp(
          title: 'SeniorSync',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          onGenerateRoute: AppRouter.generateRoute,
          initialRoute: RoleSessionService.instance.isSignedIn
              ? AppRoutes.dashboard
              : AppRoutes.login,
        );
      },
    );
  }
}
