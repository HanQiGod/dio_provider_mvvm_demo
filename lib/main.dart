import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/http_manager.dart';
import 'core/network/mock/mock_server.dart';
import 'repositories/auth_repository.dart';
import 'repositories/home_repository.dart';
import 'services/notification_service.dart';
import 'services/token_manager.dart';
import 'viewmodels/home_view_model.dart';
import 'viewmodels/login_view_model.dart';
import 'views/home_page.dart';
import 'views/login_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final notificationService = NotificationService();
  final tokenManager = TokenManager();
  final mockServer = MockServer();
  final httpManager = HttpManager(
    tokenManager: tokenManager,
    notificationService: notificationService,
    mockServer: mockServer,
  );

  runApp(
    DioProviderMvvmDemo(
      notificationService: notificationService,
      tokenManager: tokenManager,
      httpManager: httpManager,
      mockServer: mockServer,
    ),
  );
}

class DioProviderMvvmDemo extends StatelessWidget {
  const DioProviderMvvmDemo({
    super.key,
    required this.notificationService,
    required this.tokenManager,
    required this.httpManager,
    required this.mockServer,
  });

  final NotificationService notificationService;
  final TokenManager tokenManager;
  final HttpManager httpManager;
  final MockServer mockServer;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: notificationService),
        Provider.value(value: tokenManager),
        Provider.value(value: mockServer),
        Provider.value(value: httpManager),
        Provider(
          create: (context) => AuthRepository(
            httpManager: context.read<HttpManager>(),
            tokenManager: context.read<TokenManager>(),
          ),
        ),
        Provider(
          create: (context) =>
              HomeRepository(httpManager: context.read<HttpManager>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              LoginViewModel(authRepository: context.read<AuthRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => HomeViewModel(
            homeRepository: context.read<HomeRepository>(),
            authRepository: context.read<AuthRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Dio + Provider MVVM Demo',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: notificationService.messengerKey,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1D4ED8),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        routes: {
          LoginPage.routeName: (_) => const LoginPage(),
          HomePage.routeName: (_) => const HomePage(),
        },
        initialRoute: LoginPage.routeName,
      ),
    );
  }
}
