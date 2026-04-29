import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';
import '../models/expense_model.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  Expense? _currentExpense;
  bool _isLoading = false;
  String? _error;

  List<Expense> get expenses => _expenses;
  Expense? get currentExpense => _currentExpense;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> submitExpense({
    required String projectId,
    required String contractorId,
    required String type,
    required String description,
    required double amount,
    required Map<String, dynamic> categoryData,
    String? billImageUrl,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.submitExpenseEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'project_id': projectId,
          'contractor_id': contractorId,
          'type': type,
          'description': description,
          'amount': amount,
          'category_data': categoryData,
          'bill_image_url': billImageUrl,
        }),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          _currentExpense = Expense.fromJson(data['data']);
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to submit expense';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> makeDecision({
    required String projectId,
    required String expenseId,
    required String decision,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.makeDecisionEndpoint(expenseId)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'project_id': projectId,
          'decision': decision,
          'notes': notes,
        }),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to make decision';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Map<String, dynamic> _dashboardStats = {
    'total_submitted': 0.0,
    'total_approved': 0.0,
    'pending_count': 0,
    'approved_count': 0,
    'rejected_count': 0,
  };

  Map<String, dynamic> get dashboardStats => _dashboardStats;

  Future<bool> fetchContractorDashboard(String projectId, String contractorId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getContractorDashboardEndpoint(projectId, contractorId)),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          _expenses = (data['data']['expenses'] as List)
              .map((e) => Expense.fromJson(e))
              .toList();
          _dashboardStats = data['data']['contractor_stats'];
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      final errorData = jsonDecode(response.body);
      _error = errorData['error'] ?? 'Failed to fetch dashboard';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
