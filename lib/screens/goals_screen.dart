import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/goal_model.dart';
import '../providers/game_provider.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/game_background.dart';
import '../widgets/glass_card.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _titleC = TextEditingController();
  final _amountC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.tr('Savings Quest'))),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Build something real'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        context.tr('Saving moves your avatar forward and unlocks stronger cosmetic rewards.'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _GoalSummary(
                              title: context.tr('Goals'),
                              value: '${gp.goals.length}',
                              color: AppTheme.primaryEnd,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GoalSummary(
                              title: context.tr('Saved'),
                              value: '\$${gp.totalGoalSaved.toStringAsFixed(0)}',
                              color: AppTheme.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Create a goal'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _titleC,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(labelText: context.tr('Goal name')),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _amountC,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(labelText: context.tr('Target amount')),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () async {
                            final amount = double.tryParse(_amountC.text);
                            if (amount == null || amount <= 0 || _titleC.text.trim().isEmpty) {
                              return;
                            }
                            await context.read<GameProvider>().addGoal(
                                  _titleC.text.trim(),
                                  amount,
                                );
                            _titleC.clear();
                            _amountC.clear();
                          },
                          child: Text(context.tr('Create Goal')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(context.tr('Your savings path'), style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                if (gp.goals.isEmpty)
                  GlassCard(
                    child: Text(context.tr('No goals yet. Add one and start building.')),
                  )
                else
                  for (final goal in gp.goals) ...[
                    _GoalTile(
                      goal: goal,
                      onSave: () => _showSaveSheet(context, goal),
                    ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showSaveSheet(BuildContext context, GoalModel goal) async {
    final controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20,
          ),
          child: GlassCard(
            margin: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Save into "{name}"', values: {'name': goal.title}),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(labelText: context.tr('Amount to save')),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.tr('Cancel')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          final amount = double.tryParse(controller.text);
                          if (amount == null || amount <= 0) return;
                          await context.read<GameProvider>().addToGoal(goal, amount);
                          if (context.mounted) Navigator.pop(context);
                        },
                        child: Text(context.tr('Save')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GoalSummary extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _GoalSummary({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  final GoalModel goal;
  final VoidCallback onSave;

  const _GoalTile({
    required this.goal,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(goal.title, style: Theme.of(context).textTheme.titleMedium),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: goal.isCompleted
                      ? AppTheme.success.withValues(alpha: 0.16)
                      : AppTheme.primaryEnd.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.tr(goal.isCompleted ? 'Done' : 'Active'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: goal.progress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
            color: AppTheme.primaryEnd,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
          ),
          const SizedBox(height: 10),
          Text(
            '\$${goal.savedAmount.toStringAsFixed(0)} / \$${goal.targetAmount.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (!goal.isCompleted) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onSave,
                child: Text(context.tr('Add Savings')),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
