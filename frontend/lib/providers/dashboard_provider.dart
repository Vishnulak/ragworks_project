import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';
import '../models/dashboard_model.dart';
import '../models/expense_model.dart';
import '../models/project_model.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardSummary? _summary;
  ContractorStats? _contractorStats;
  List<Expense> _expenses = [];
  Project? _project;
  bool _isLoading = false;
  String? _error;

  DashboardSummary? get summary => _summary;
  ContractorStats? get contractorStats => _contractorStats;
  List<Expense> get expenses => _expenses;
  Project? get project => _project;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> getHomeownerDashboard(String projectId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getDashboardEndpoint(projectId)),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          final dashboardData = data['data'];
          _project = Project.fromJson(dashboardData['project']);
          _summary = DashboardSummary.fromJson(dashboardData['summary']);
          _expenses = (dashboardData['expenses'] as List)
              .map((e) => Expense.fromJson(e))
              .toList();
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to fetch dashboard';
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

  Future<bool> getContractorDashboard(String projectId, String contractorId) async {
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
          final dashboardData = data['data'];
          _project = Project.fromJson(dashboardData['project']);
          _contractorStats = ContractorStats.fromJson(dashboardData['contractor_stats']);
          _expenses = (dashboardData['expenses'] as List)
              .map((e) => Expense.fromJson(e))
              .toList();
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to fetch dashboard';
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

  Future<List<String>> getInsights(String projectId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getInsightsEndpoint(projectId)),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          final insights = List<String>.from(data['data']['insights'] ?? []);
          _isLoading = false;
          notifyListeners();
          return insights;
        }
      }

      _error = 'Failed to fetch insights';
      _isLoading = false;
      notifyListeners();
      return [];
    } catch (e) {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return [];
    }
  }

  Future<Map<String, dynamic>> getForecast(String projectId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getForecastEndpoint(projectId)),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          final forecast = data['data']['forecast'] ?? {};
          _isLoading = false;
          notifyListeners();
          return forecast;
        }
      }

      _error = 'Failed to fetch forecast';
      _isLoading = false;
      notifyListeners();
      return {};
    } catch (e) {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return {};
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
