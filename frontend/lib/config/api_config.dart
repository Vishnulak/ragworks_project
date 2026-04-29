class ApiConfig {
  // Backend URL - changed from localhost to the computer's local Wi-Fi IP address
  static const String baseUrl = 'http://192.168.1.4:5000';

  // Auth Endpoints
  static const String registerEndpoint = '$baseUrl/api/auth/register';
  static const String loginEndpoint = '$baseUrl/api/auth/login';

  // Project Endpoints
  static const String createProjectEndpoint = '$baseUrl/api/projects';
  static String getProjectEndpoint(String projectId) => '$baseUrl/api/projects/$projectId';
  static String listProjectsEndpoint(String homeownerId) => '$baseUrl/api/projects/$homeownerId/list';
  static String joinProjectEndpoint(String projectCode) => '$baseUrl/api/projects/join/$projectCode';

  // Expense Endpoints
  static const String submitExpenseEndpoint = '$baseUrl/api/expenses/submit';
  static String getDashboardEndpoint(String projectId) => '$baseUrl/api/dashboard/$projectId';
  static String getContractorDashboardEndpoint(String projectId, String contractorId) =>
      '$baseUrl/api/contractor/dashboard/$projectId/$contractorId';
  static String makeDecisionEndpoint(String expenseId) => '$baseUrl/api/expenses/$expenseId/decide';

  // Insights & Forecast Endpoints
  static String getInsightsEndpoint(String projectId) => '$baseUrl/api/insights/$projectId';
  static String getForecastEndpoint(String projectId) => '$baseUrl/api/forecast/$projectId';

  // Chat Endpoint
  static const String chatEndpoint = '$baseUrl/api/chat/ask';

  // Timeout
  static const int timeoutSeconds = 30;
}
