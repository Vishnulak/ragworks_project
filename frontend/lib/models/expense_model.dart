import 'package:flutter/material.dart';

class Expense {
  final String expenseId;
  final String projectId;
  final String contractorId;
  final String type; // 'labor', 'material', 'transport', 'equipment'
  final String description;
  final double amount;
  final String status; // 'pending', 'approved', 'rejected', 'negotiated'
  final double riskScore;
  final List<String> flags;
  final String? decision;
  final String? recommendation;
  final String? explanation;
  final List<Map<String, dynamic>>? similarExpenses;
  final String createdAt;

  Expense({
    required this.expenseId,
    required this.projectId,
    required this.contractorId,
    required this.type,
    required this.description,
    required this.amount,
    required this.status,
    required this.riskScore,
    required this.flags,
    this.decision,
    this.recommendation,
    this.explanation,
    this.similarExpenses,
    required this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      expenseId: json['expense_id'] ?? '',
      projectId: json['project_id'] ?? '',
      contractorId: json['contractor_id'] ?? '',
      type: json['type'] ?? '',
      description: json['description'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      riskScore: (json['risk_score'] ?? 0).toDouble(),
      flags: List<String>.from(json['flags'] ?? []),
      decision: json['decision'],
      recommendation: json['recommendation'],
      explanation: json['explanation'],
      similarExpenses: json['similar_expenses'] != null
          ? List<Map<String, dynamic>>.from(json['similar_expenses'])
          : null,
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'expense_id': expenseId,
      'project_id': projectId,
      'contractor_id': contractorId,
      'type': type,
      'description': description,
      'amount': amount,
      'status': status,
      'risk_score': riskScore,
      'flags': flags,
      'decision': decision,
      'recommendation': recommendation,
      'explanation': explanation,
      'similar_expenses': similarExpenses,
      'created_at': createdAt,
    };
  }

  String get riskLevel {
    if (riskScore < 25) return 'Low';
    if (riskScore < 50) return 'Medium';
    return 'High';
  }

  Color get riskColor {
    if (riskScore < 25) return Colors.green;
    if (riskScore < 50) return Colors.orange;
    return Colors.red;
  }
}
