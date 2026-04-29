import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';
import '../models/project_model.dart';

class ProjectProvider extends ChangeNotifier {
  Project? _currentProject;
  List<Project> _projects = [];
  bool _isLoading = false;
  String? _error;

  Project? get currentProject => _currentProject;
  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> createProject({
    required String homeownerId,
    required String name,
    required String description,
    required double budget,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.createProjectEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'homeowner_id': homeownerId,
          'name': name,
          'description': description,
          'budget': budget,
        }),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          _currentProject = Project.fromJson(data['data']);
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to create project';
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

  Future<bool> getProject(String projectId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getProjectEndpoint(projectId)),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          _currentProject = Project.fromJson(data['data']);
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to fetch project';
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

  Future<bool> listProjects(String homeownerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(ApiConfig.listProjectsEndpoint(homeownerId)),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          _projects = (data['data'] as List)
              .map((p) => Project.fromJson(p))
              .toList();
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to fetch projects';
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

  Future<bool> joinProject({
    required String projectCode,
    required String contractorId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.joinProjectEndpoint(projectCode)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contractor_id': contractorId,
        }),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          _currentProject = Project.fromJson(data['data']);
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _error = 'Failed to join project';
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
