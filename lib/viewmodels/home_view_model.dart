import 'package:flutter/foundation.dart';

import '../models/dashboard_stats.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/home_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required HomeRepository homeRepository,
    required AuthRepository authRepository,
  }) : _homeRepository = homeRepository,
       _authRepository = authRepository;

  final HomeRepository _homeRepository;
  final AuthRepository _authRepository;

  bool _isLoading = false;
  String? _errorMessage;
  User? _currentUser;
  DashboardStats? _stats;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get currentUser => _currentUser;
  DashboardStats? get stats => _stats;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        _homeRepository.fetchCurrentUser(),
        _homeRepository.fetchDashboardStats(),
      ]);
      _currentUser = results[0] as User;
      _stats = results[1] as DashboardStats;
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    clear();
  }

  void clear() {
    _isLoading = false;
    _errorMessage = null;
    _currentUser = null;
    _stats = null;
    notifyListeners();
  }
}
