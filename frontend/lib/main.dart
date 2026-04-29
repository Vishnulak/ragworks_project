import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme_config.dart';
import 'config/api_config.dart';
import 'providers/auth_provider.dart';
import 'providers/project_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/chat_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/homeowner/homeowner_home_screen.dart';
import 'screens/homeowner/create_project_screen.dart';
import 'screens/homeowner/homeowner_dashboard_screen.dart';
import 'screens/homeowner/expense_detail_screen.dart';
import 'screens/homeowner/insights_screen.dart';
import 'screens/homeowner/forecast_screen.dart';
import 'screens/contractor/contractor_dashboard.dart';
import 'screens/contractor/submit_expense_screen.dart';

import 'screens/contractor/join_project_screen.dart';

void main() {
  runApp(const ExpenseManagerApp());
}

class ExpenseManagerApp extends StatelessWidget {
  const ExpenseManagerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: MaterialApp(
        title: 'Expense Manager',
        theme: ThemeConfig.lightTheme,
        darkTheme: ThemeConfig.darkTheme,
        themeMode: ThemeMode.light,
        home: const SplashScreen(),
        routes: {
          // Auth Routes
          '/role-selection': (context) => const RoleSelectionScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),

          // Homeowner Routes
          '/homeowner-home': (context) => const HomeownerHomeScreen(),
          '/create-project': (context) => const CreateProjectScreen(),
          '/homeowner-dashboard': (context) => const HomeownerDashboardScreen(),
          '/insights': (context) => const InsightsScreen(),
          '/forecast': (context) => const ForecastScreen(),
          '/chat': (context) => Scaffold(appBar: AppBar(title: const Text('Chat'))),

          // Contractor Routes
          '/contractor-home': (context) => const JoinProjectScreen(),
          '/join-project': (context) => const JoinProjectScreen(),
          '/contractor-dashboard': (context) => const ContractorDashboard(),
          '/submit-expense': (context) => const SubmitExpenseScreen(projectId: '', contractorId: ''),
          '/expense-status': (context) => Scaffold(appBar: AppBar(title: const Text('Expense Status'))),
        },
      ),
    );
  }
}
