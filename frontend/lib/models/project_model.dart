class Project {
  final String projectId;
  final String homeownerId;
  final String name;
  final String description;
  final double budget;
  final double spent;
  final double remaining;
  final double spentPercentage;
  final String createdAt;

  Project({
    required this.projectId,
    required this.homeownerId,
    required this.name,
    required this.description,
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.spentPercentage,
    required this.createdAt,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      projectId: json['project_id'] ?? '',
      homeownerId: json['homeowner_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      budget: (json['budget'] ?? 0).toDouble(),
      spent: (json['spent'] ?? 0).toDouble(),
      remaining: (json['remaining'] ?? 0).toDouble(),
      spentPercentage: (json['spent_percentage'] ?? 0).toDouble(),
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'project_id': projectId,
      'homeowner_id': homeownerId,
      'name': name,
      'description': description,
      'budget': budget,
      'spent': spent,
      'remaining': remaining,
      'spent_percentage': spentPercentage,
      'created_at': createdAt,
    };
  }
}
