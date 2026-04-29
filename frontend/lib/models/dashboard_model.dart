class DashboardSummary {
  final double totalSpent;
  final double budget;
  final double remaining;
  final double spentPercentage;
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;
  final int lowRiskCount;
  final int mediumRiskCount;
  final int highRiskCount;

  DashboardSummary({
    required this.totalSpent,
    required this.budget,
    required this.remaining,
    required this.spentPercentage,
    required this.pendingCount,
    required this.approvedCount,
    required this.rejectedCount,
    required this.lowRiskCount,
    required this.mediumRiskCount,
    required this.highRiskCount,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalSpent: (json['total_spent'] ?? 0).toDouble(),
      budget: (json['budget'] ?? 0).toDouble(),
      remaining: (json['remaining'] ?? 0).toDouble(),
      spentPercentage: (json['spent_percentage'] ?? 0).toDouble(),
      pendingCount: json['pending_count'] ?? 0,
      approvedCount: json['approved_count'] ?? 0,
      rejectedCount: json['rejected_count'] ?? 0,
      lowRiskCount: json['low_risk_count'] ?? 0,
      mediumRiskCount: json['medium_risk_count'] ?? 0,
      highRiskCount: json['high_risk_count'] ?? 0,
    );
  }
}

class ContractorStats {
  final double totalSubmitted;
  final double totalApproved;
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;
  final int negotiatedCount;

  ContractorStats({
    required this.totalSubmitted,
    required this.totalApproved,
    required this.pendingCount,
    required this.approvedCount,
    required this.rejectedCount,
    required this.negotiatedCount,
  });

  factory ContractorStats.fromJson(Map<String, dynamic> json) {
    return ContractorStats(
      totalSubmitted: (json['total_submitted'] ?? 0).toDouble(),
      totalApproved: (json['total_approved'] ?? 0).toDouble(),
      pendingCount: json['pending_count'] ?? 0,
      approvedCount: json['approved_count'] ?? 0,
      rejectedCount: json['rejected_count'] ?? 0,
      negotiatedCount: json['negotiated_count'] ?? 0,
    );
  }
}
