import '../core/network/http_manager.dart';
import '../models/dashboard_stats.dart';
import '../models/user.dart';

class HomeRepository {
  HomeRepository({required HttpManager httpManager})
    : _httpManager = httpManager;

  final HttpManager _httpManager;

  Future<User> fetchCurrentUser() {
    return _httpManager.get<User>(
      '/me',
      fromJson: (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<DashboardStats> fetchDashboardStats() {
    return _httpManager.get<DashboardStats>(
      '/dashboard',
      fromJson: (json) => DashboardStats.fromJson(json as Map<String, dynamic>),
    );
  }
}
