import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/notification_service.dart';
import '../viewmodels/home_view_model.dart';
import '../viewmodels/login_view_model.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const routeName = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().loadDashboard();
    });
  }

  Future<void> _handleLogout() async {
    final homeViewModel = context.read<HomeViewModel>();
    final loginViewModel = context.read<LoginViewModel>();

    await homeViewModel.logout();

    if (!mounted) {
      return;
    }

    loginViewModel.reset();
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(LoginPage.routeName, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final stats = viewModel.stats;
    final user = viewModel.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider MVVM 首页'),
        actions: [
          IconButton(
            onPressed: viewModel.isLoading
                ? null
                : () {
                    context.read<NotificationService>().showInfo(
                      '重新请求首页数据，观察 refresh 次数是否保持稳定',
                    );
                    viewModel.loadDashboard();
                  },
            icon: const Icon(Icons.refresh),
            tooltip: '重新加载',
          ),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout),
            tooltip: '退出登录',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.loadDashboard,
        child: ListView(
          padding: const EdgeInsets.all(20),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _HeroIntroCard(isLoading: viewModel.isLoading),
            const SizedBox(height: 16),
            if (viewModel.errorMessage != null)
              _ErrorCard(message: viewModel.errorMessage!)
            else if (viewModel.isLoading && user == null && stats == null)
              const Padding(
                padding: EdgeInsets.only(top: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              if (user != null) _ProfileCard(userName: user.name),
              if (stats != null) ...[
                const SizedBox(height: 16),
                _StatsGrid(
                  pendingApprovals: stats.pendingApprovals,
                  unreadMessages: stats.unreadMessages,
                  refreshHits: stats.refreshHits,
                ),
                const SizedBox(height: 16),
                _ArchitectureCard(
                  tokenState: stats.tokenState,
                  note: stats.note,
                  lastUpdatedAt: _formatDateTime(stats.lastUpdatedAt),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    final second = value.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }
}

class _HeroIntroCard extends StatelessWidget {
  const _HeroIntroCard({required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '401 自动刷新演示',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '首页会并发请求 /me 和 /dashboard。登录返回的是一个“已过期 access token”，因此首轮请求必然 401，随后进入共享 Future 刷新并自动重放原请求。',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _Tag(text: isLoading ? '请求进行中' : '请求已完成'),
              const _Tag(text: 'Dio 单例'),
              const _Tag(text: 'Provider + MVVM'),
              const _Tag(text: '共享 Future 防抖刷新'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFF8FAFC),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFFDBEAFE),
              child: Text(
                userName.characters.first,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D4ED8),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Repository 只负责拿数据，ViewModel 管状态，View 只渲染。',
                    style: TextStyle(color: Color(0xFF475569), height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.pendingApprovals,
    required this.unreadMessages,
    required this.refreshHits,
  });

  final int pendingApprovals;
  final int unreadMessages;
  final int refreshHits;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 3,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.1,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _MetricCard(label: '待审批', value: '$pendingApprovals'),
        _MetricCard(label: '未读消息', value: '$unreadMessages'),
        _MetricCard(label: 'refresh 次数', value: '$refreshHits'),
      ],
    );
  }
}

class _ArchitectureCard extends StatelessWidget {
  const _ArchitectureCard({
    required this.tokenState,
    required this.note,
    required this.lastUpdatedAt,
  });

  final String tokenState;
  final String note;
  final String lastUpdatedAt;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '这次请求链路发生了什么',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            _Bullet(text: tokenState),
            _Bullet(text: note),
            const _Bullet(text: 'ErrorInterceptor 负责全局提示，401 首次失败不会先弹错。'),
            const _Bullet(text: '重试请求会打上 _retried 标记，避免死循环。'),
            const SizedBox(height: 12),
            Text(
              '最近刷新时间：$lastUpdatedAt',
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFEF2F2),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '加载失败',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF991B1B),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(color: Color(0xFF7F1D1D), height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF64748B))),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 8, color: Color(0xFF1D4ED8)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(height: 1.5))),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
