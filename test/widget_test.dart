import 'package:flutter_test/flutter_test.dart';

import 'package:dio_provider_mvvm_demo/core/network/http_manager.dart';
import 'package:dio_provider_mvvm_demo/core/network/mock/mock_server.dart';
import 'package:dio_provider_mvvm_demo/main.dart';
import 'package:dio_provider_mvvm_demo/services/notification_service.dart';
import 'package:dio_provider_mvvm_demo/services/token_manager.dart';

void main() {
  testWidgets('登录页正常渲染', (WidgetTester tester) async {
    final notificationService = NotificationService();
    final tokenManager = TokenManager();
    final mockServer = MockServer();
    final httpManager = HttpManager(
      tokenManager: tokenManager,
      notificationService: notificationService,
      mockServer: mockServer,
    );

    await tester.pumpWidget(
      DioProviderMvvmDemo(
        notificationService: notificationService,
        tokenManager: tokenManager,
        httpManager: httpManager,
        mockServer: mockServer,
      ),
    );

    expect(find.text('登录并进入首页'), findsOneWidget);
    expect(find.textContaining('Provider MVVM'), findsWidgets);
  });
}
