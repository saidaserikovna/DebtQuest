import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/expense_model.dart';
import '../providers/game_provider.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/game_background.dart';
import '../widgets/glass_card.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final user = gp.user;
    if (user == null) return const SizedBox.shrink();

    final chartData = _weeklyTotals(context, gp.expenses);
    final maxSpend = chartData.fold<double>(1, (max, item) => item.amount > max ? item.amount : max);

    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.tr('Stats Lab'))),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        title: context.tr('Best streak'),
                        value: context.tr(
                          '{count} days',
                          values: {'count': user.bestStreak},
                        ),
                        subtitle: context.tr('longest combo'),
                        color: AppTheme.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        title: context.tr('Saved total'),
                        value: '\$${user.totalSaved.toStringAsFixed(0)}',
                        subtitle: context.tr('future power'),
                        color: AppTheme.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        title: context.tr('Debt paid'),
                        value: '\$${user.totalDebtPaid.toStringAsFixed(0)}',
                        subtitle: context.tr('chains broken'),
                        color: AppTheme.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        title: context.tr('Avg spend'),
                        value: '\$${gp.averageDailySpend.toStringAsFixed(0)}',
                        subtitle: context.tr('recent trend'),
                        color: AppTheme.gold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Weekly Spend Pulse'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 180,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final item in chartData) ...[
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '\$${item.amount.toStringAsFixed(0)}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 10),
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          width: 26,
                                          height: ((item.amount / maxSpend) * 120).clamp(12, 120),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                AppTheme.accent,
                                                AppTheme.primaryEnd,
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      item.label,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (item != chartData.last) const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Health History'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 10),
                      Text(
                        context.tr('Derived from your current health, streak, and recent spending pressure.'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 120,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final point in _healthWave(user.health, user.todaySpent > user.dailyLimit)) ...[
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    height: point,
                                    decoration: BoxDecoration(
                                      color: AppTheme.success.withValues(alpha: 0.84),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ),
                              if (point != _healthWave(user.health, user.todaySpent > user.dailyLimit).last)
                                const SizedBox(width: 6),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<_DaySpend> _weeklyTotals(BuildContext context, List<ExpenseModel> expenses) {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final day = now.subtract(Duration(days: 6 - index));
      final total = expenses
          .where((expense) => _isSameDay(expense.date, day))
          .fold<double>(0, (sum, expense) => sum + expense.amount);
      return _DaySpend(
        label: DateFormat.E(
          Localizations.localeOf(context).languageCode,
        ).format(day),
        amount: total,
      );
    });
  }

  List<double> _healthWave(int health, bool overBudget) {
    final base = health.clamp(15, 100).toDouble();
    return List.generate(7, (index) {
      final modifier = overBudget ? -10 + (index * 2) : 6 - (index * 1.2);
      return (base + modifier).clamp(18, 100);
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _DaySpend {
  final String label;
  final double amount;

  const _DaySpend({
    required this.label,
    required this.amount,
  });
}
