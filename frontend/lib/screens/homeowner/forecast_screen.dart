import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/dashboard_provider.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({Key? key}) : super(key: key);

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  late String _projectId;
  Map<String, dynamic> _forecast = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _projectId = ModalRoute.of(context)?.settings.arguments as String? ?? '';
    if (_projectId.isNotEmpty) {
      _loadForecast();
    }
  }

  Future<void> _loadForecast() async {
    final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
    final forecast = await dashboardProvider.getForecast(_projectId);
    setState(() {
      _forecast = forecast;
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'on track':
        return Colors.green;
      case 'at risk':
        return Colors.orange;
      case 'over budget':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cost Forecast'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadForecast,
          ),
        ],
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, dashboardProvider, _) {
          if (dashboardProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_forecast.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No forecast available',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Submit expenses to generate forecast',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final currentSpent = _forecast['current_spent'] ?? 0;
          final estimatedRemaining = _forecast['estimated_remaining'] ?? 0;
          final projectedFinal = _forecast['projected_final'] ?? 0;
          final budget = _forecast['budget'] ?? 0;
          final overrun = _forecast['overrun'] ?? 0;
          final confidence = _forecast['confidence'] ?? 0.5;
          final status = _forecast['status'] ?? 'Unknown';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Card
                Card(
                  color: _getStatusColor(status).withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: _getStatusColor(status),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            status.toLowerCase() == 'on track'
                                ? Icons.check_circle
                                : status.toLowerCase() == 'at risk'
                                    ? Icons.warning
                                    : Icons.error,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Project Status',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                status,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: _getStatusColor(status),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Forecast Summary
                Text(
                  'Forecast Summary',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _ForecastRow(
                          label: 'Current Spent',
                          value: '₹${currentSpent.toStringAsFixed(0)}',
                          color: Colors.red,
                        ),
                        const Divider(),
                        _ForecastRow(
                          label: 'Estimated Remaining',
                          value: '₹${estimatedRemaining.toStringAsFixed(0)}',
                          color: Colors.orange,
                        ),
                        const Divider(),
                        _ForecastRow(
                          label: 'Projected Final Cost',
                          value: '₹${projectedFinal.toStringAsFixed(0)}',
                          color: Colors.blue,
                        ),
                        const Divider(),
                        _ForecastRow(
                          label: 'Budget',
                          value: '₹${budget.toStringAsFixed(0)}',
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Overrun/Savings
                Card(
                  color: overrun > 0 ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              overrun > 0 ? 'Projected Overrun' : 'Projected Savings',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              '₹${overrun.abs().toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: overrun > 0 ? Colors.red : Colors.green,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          overrun > 0 ? Icons.trending_down : Icons.trending_up,
                          color: overrun > 0 ? Colors.red : Colors.green,
                          size: 32,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Confidence Level
                Text(
                  'Forecast Confidence',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Confidence Level',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              '${(confidence * 100).toStringAsFixed(0)}%',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: confidence,
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Based on current spending patterns and historical data',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.lightbulb), label: 'Insights'),
          BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Forecast'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.of(context).pushReplacementNamed(
                '/homeowner-dashboard',
                arguments: _projectId,
              );
              break;
            case 1:
              Navigator.of(context).pushReplacementNamed(
                '/insights',
                arguments: _projectId,
              );
              break;
            case 3:
              Navigator.of(context).pushReplacementNamed(
                '/chat',
                arguments: _projectId,
              );
              break;
          }
        },
      ),
    );
  }
}

class _ForecastRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ForecastRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
