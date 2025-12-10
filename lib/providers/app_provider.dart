import 'package:flutter/foundation.dart';
import '../models/driver.dart';
import '../models/session.dart';
import '../services/mock_api_service.dart';

class AppProvider with ChangeNotifier {
  final MockApiService _apiService = MockApiService();
  
  Driver? _currentDriver;
  Session? _currentSession;
  List<Session> _sessions = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  Driver? get currentDriver => _currentDriver;
  Session? get currentSession => _currentSession;
  List<Session> get sessions => _sessions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentDriver != null;
  bool get isTripActive => _currentSession?.isActive ?? false;

  // Initialize provider
  void initialize() {
    _currentDriver = _apiService.getCurrentDriver();
    _currentSession = _apiService.getCurrentSession();
    _sessions = _apiService.getSessionsHistory();
    notifyListeners();
  }

  // Login
  Future<bool> login(String name, String phoneNumber) async {
    _setLoading(true);
    _clearError();

    try {
      _currentDriver = await _apiService.login(name, phoneNumber);
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Start trip
  Future<bool> startTrip() async {
    if (!isLoggedIn) {
      _setError('Please login first');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      _currentSession = await _apiService.startTrip();
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // End trip
  Future<bool> endTrip() async {
    if (!isTripActive) {
      _setError('No active trip to end');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      final endedSession = await _apiService.endTrip();
      _currentSession = null;
      _sessions = _apiService.getSessionsHistory();
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Refresh current session (for real-time updates)
  void refreshCurrentSession() {
    _currentSession = _apiService.getCurrentSession();
    notifyListeners();
  }

  // Check payment statuses (for Telebirr integration)
  Future<void> checkPaymentStatuses() async {
    try {
      await _apiService.checkPaymentStatuses();
      refreshCurrentSession();
    } catch (e) {
      print('Error checking payment statuses: $e');
    }
  }

  // Refresh sessions history
  void refreshSessions() {
    _sessions = _apiService.getSessionsHistory();
    notifyListeners();
  }

  // Logout
  void logout() {
    _currentDriver = null;
    _currentSession = null;
    _sessions = [];
    _clearError();
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Cleanup
  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
} 