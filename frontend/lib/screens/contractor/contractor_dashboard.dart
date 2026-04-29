import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme_config.dart';
import '../../widgets/expense_card.dart';
import 'submit_expense_screen.dart';

class ContractorDashboard extends StatefulWidget {
  const ContractorDashboard({Key? key}) : super(key: key);

  @override
  State<ContractorDashboard> createState() => _ContractorDashboardState();
}

class _ContractorDashboardState extends State<ContractorDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExpenses();
    });
  }

  Future<void> _loadExpenses() async {
    final authProvider = context.read<AuthProvider>();
    final projectProvider = context.read<ProjectProvider>();
    final expenseProvider = context.read<ExpenseProvider>();

    if (authProvider.user != null && projectProvider.currentProject != null) {
      await expenseProvider.fetchContractorDashboard(
        projectProvider.currentProject!.projectId,
        authProvider.user!.userId,
      );
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<AuthProvider>().logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final project = context.watch<ProjectProvider>().currentProject;

    return Scaffold(
      appBar: AppBar(
        title: Text(project?.name ?? 'My Expenses'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              // TODO: Navigate to profile
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadExpenses,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              _buildWelcomeSection(user?.name ?? 'Contractor'),
              const SizedBox(height: 24),

              // Stats
              _buildStatsSection(),
              const SizedBox(height: 24),

              // My Expenses
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Expenses',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ThemeConfig.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // TODO: Filter expenses
                    },
                    child: const Text('Filter'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildExpensesList(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (project == null || user == null) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SubmitExpenseScreen(
                projectId: project.projectId,
                contractorId: user.userId,
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Submit Expense'),
      ),
    );
  }

  Widget _buildWelcomeSection(String name) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ThemeConfig.primaryColor,
            ThemeConfig.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, $name!',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Submit your construction expenses and track their status',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final stats = provider.dashboardStats;
        return Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Total Submitted',
                value: '₹${stats['total_submitted']?.toStringAsFixed(0) ?? '0'}',
                icon: Icons.receipt_long,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Approved',
                value: '${stats['approved_count'] ?? 0}',
                icon: Icons.check_circle_outline,
                color: ThemeConfig.successColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Pending',
                value: '${stats['pending_count'] ?? 0}',
                icon: Icons.schedule,
                color: ThemeConfig.warningColor,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildExpensesList() {
    return Consumer<ExpenseProvider>(
      builder: (context, expenseProvider, _) {
        if (expenseProvider.isLoading) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(32.0),
            child: CircularProgressIndicator(),
          ));
        }

        if (expenseProvider.expenses.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: ThemeConfig.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 48,
                  color: ThemeConfig.textTertiary,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No expenses submitted yet',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: ThemeConfig.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final project = context.read<ProjectProvider>().currentProject;
                    final user = context.read<AuthProvider>().user;
                    if (project == null || user == null) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SubmitExpenseScreen(
                          projectId: project.projectId,
                          contractorId: user.userId,
                        ),
                      ),
                    );
                  },
                  child: const Text('Submit Your First Expense'),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: expenseProvider.expenses.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final expense = expenseProvider.expenses[index];
            return ExpenseCard(expense: expense);
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.color = ThemeConfig.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeConfig.surfaceColor,
        border: Border.all(color: ThemeConfig.borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: ThemeConfig.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
