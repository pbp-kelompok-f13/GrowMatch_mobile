import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/routes.dart';
import 'config/theme.dart';
import 'services/api_client.dart';
import 'services/auth_state.dart';
import 'widgets/app_shell.dart';

void main() {
  runApp(GrowMatchApp(apiClient: ApiClient()));
}

class GrowMatchApp extends StatelessWidget {
  const GrowMatchApp({this.apiClient, super.key});

  final ApiClient? apiClient;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>(create: (_) => apiClient ?? ApiClient()),
        ChangeNotifierProvider<AuthState>(
          create: (context) => AuthState(context.read<ApiClient>()),
        ),
      ],
      child: MaterialApp(
        title: 'GrowMatch',
        debugShowCheckedModeBanner: false,
        theme: GrowMatchTheme.light,
        home: const AppShell(),
        routes: AppRoutes.routes,
      ),
    );
  }
}
