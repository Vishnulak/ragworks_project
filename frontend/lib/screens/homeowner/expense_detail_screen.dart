import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/expense_model.dart';
import '../../providers/expense_provider.dart';
import '../../config/theme_config.dart';
import '../../widgets/risk_indicator.dart';

class ExpenseDetailScreen extends StatefulWidget {
  final Expense expense;

  const ExpenseDetailScreen({
    Key? key,
    required this.expense,
  }) : super(key: key);

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  @override
  void initState() {
    super.initState();
  }

  Future<void> _makeDecision(String decision) async {
    try {
      await context.read<ExpenseProvider>().makeDecision(
        projectId: widget.expense.projectId,
        expenseId: widget.expense.expenseId,
        decision: decision,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Expense $decision')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String currentDecision = widget.expense.decision ?? 'PENDING';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Details'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Risk Score
            Container(
              padding: const EdgeInsets.all(20),
              color: ThemeConfig.backgroundColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.expense.description,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: ThemeConfig.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.expense.type,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: ThemeConfig.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      RiskIndicator(riskScore: widget.expense.riskScore.toInt()),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '₹${widget.expense.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Expense Details
                  _buildSection(
                    title: 'Expense Details',
                    children: [
                      _buildDetailRow(
                        'Amount',
                        '₹${widget.expense.amount.toStringAsFixed(2)}',
                      ),
                      _buildDetailRow(
                        'Submitted',
                        _formatDate(widget.expense.createdAt),
                      ),
                      _buildDetailRow(
                        'Status',
                        widget.expense.status.toUpperCase(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Risk Analysis
                  _buildSection(
                    title: 'Risk Analysis',
                    children: [
                      _buildDetailRow(
                        'Risk Score',
                        '${widget.expense.riskScore}/100',
                      ),
                      _buildDetailRow(
                        'Risk Level',
                        widget.expense.riskLevel,
                      ),
                      if (widget.expense.flags.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Flags',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: ThemeConfig.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: widget.expense.flags.map((flag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: ThemeConfig.warningColor.withOpacity(0.1),
                                border: Border.all(
                                  color: ThemeConfig.warningColor.withOpacity(0.3),
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                flag,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: ThemeConfig.warningColor,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Explanation
                  if (widget.expense.explanation != null)
                    _buildSection(
                      title: 'AI Analysis',
                      children: [
                        Text(
                          widget.expense.explanation!,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: ThemeConfig.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 24),

                  // Decision Section
                  if (currentDecision == 'PENDING')
                    _buildDecisionSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: ThemeConfig.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ThemeConfig.backgroundColor,
            border: Border.all(color: ThemeConfig.borderColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: ThemeConfig.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ThemeConfig.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecisionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Decision',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: ThemeConfig.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DecisionButton(
                label: 'Approve',
                icon: Icons.check_circle_outline,
                color: ThemeConfig.successColor,
                onPressed: () => _makeDecision('APPROVE'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DecisionButton(
                label: 'Negotiate',
                icon: Icons.chat_bubble_outline,
                color: ThemeConfig.warningColor,
                onPressed: () => _makeDecision('NEGOTIATE'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DecisionButton(
                label: 'Reject',
                icon: Icons.cancel_outlined,
                color: ThemeConfig.errorColor,
                onPressed: () => _makeDecision('REJECT'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}

class _DecisionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _DecisionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
