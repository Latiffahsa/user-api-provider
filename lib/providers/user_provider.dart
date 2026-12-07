import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state user.
///
/// Class ini menggunakan [ChangeNotifier] untuk memberitahu
/// listener saat state berubah.
class UserProvider extends ChangeNotifier {
  final ApiService _apiService;
  UserProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();
  // State
  List<User> _users = [];
  bool _isLoading = false;
  bool _isDataLoaded = false;
  bool get isDataLoaded => _isDataLoaded;
  String? _errorMessage;
  // State pencarian
  String _searchQuery = '';
  List<User> _filteredUsers = [];

  List<User> get filteredUsers => _filteredUsers;
  String get searchQuery => _searchQuery;
  bool get noSearchResult => _users.isNotEmpty && _filteredUsers.isEmpty;
  // Getter
  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _users.isEmpty && !_isLoading && !hasError;

  /// Memuat daftar user dari API.
  /// Hanya fetch jika data belum ada, atau saat [forceRefresh] true.
  Future<void> fetchUsers({bool forceRefresh = false}) async {
    if (_isDataLoaded && !forceRefresh) {
      debugPrint('Data diambil dari cache, tidak fetch ulang');
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _apiService.getUsers();
      _isDataLoaded = true;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _users = [];
      _isDataLoaded = false;
    } finally {
      _applyFilter();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh = selalu fetch ulang (force).
  Future<void> refresh() async {
    await fetchUsers(forceRefresh: true);
  }

  /// Dipanggil setiap teks pencarian berubah.
  void search(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  /// Filter berdasarkan nama atau email (hasil disimpan di cache).
  void _applyFilter() {
    final q = _searchQuery.trim().toLowerCase();
    _filteredUsers = q.isEmpty
        ? _users
        : _users
              .where(
                (u) =>
                    u.name.toLowerCase().contains(q) ||
                    u.email.toLowerCase().contains(q),
              )
              .toList();
  }

  /// Menutup resource.
  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
