import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/game_background.dart';
import '../widgets/glass_card.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amountC = TextEditingController();
  final _noteC = TextEditingController();
  String _category = 'Food';
  String _type = 'necessary';

  static const _categories = [
    'Food',
    'Transport',
    'Study',
    'Shopping',
    'Fun',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<GameProvider>().user;
    final amount = double.tryParse(_amountC.text) ?? 0;
    final futureSpent = (user?.todaySpent ?? 0) + amount;
    final overBudget = user != null && futureSpent > user.dailyLimit;

    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.tr('Log Today\'s Spend'))),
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
                      Text(context.tr('Step 1. How much did you spend?'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _amountC,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        style: Theme.of(context).textTheme.displayMedium,
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          prefixText: '\$ ',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Step 2. What was it for?'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _categories.map((category) {
                          final selected = _category == category;
                          return ChoiceChip(
                            label: Text(context.tr(category)),
                            selected: selected,
                            onSelected: (_) => setState(() => _category = category),
                            selectedColor: AppTheme.primaryStart,
                            backgroundColor: Colors.white.withValues(alpha: 0.06),
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : AppTheme.textSecondary,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Step 3. Was it needed?'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _ChoiceCard(
                              title: context.tr('Needed'),
                              subtitle: context.tr('No punishment, honest XP'),
                              icon: Icons.verified_rounded,
                              selected: _type == 'necessary',
                              color: AppTheme.success,
                              onTap: () => setState(() => _type = 'necessary'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ChoiceCard(
                              title: context.tr('Just wanted it'),
                              subtitle: context.tr('Can hurt if budget breaks'),
                              icon: Icons.warning_amber_rounded,
                              selected: _type == 'unnecessary',
                              color: AppTheme.warning,
                              onTap: () => setState(() => _type = 'unnecessary'),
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
                      Text(context.tr('Optional note'), style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _noteC,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: context.tr('Example: coffee after class'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('What will happen?'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 10),
                      Text(
                        _type == 'necessary'
                            ? context.tr('Your avatar gets honest XP and the path continues.')
                            : overBudget
                                ? context.tr('This goes over budget. Health and energy will drop.')
                                : context.tr('You stay in budget, so the hit is small.'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        user == null
                            ? ''
                            : context.tr(
                                'After this: {spent} / {limit}',
                                values: {
                                  'spent': '\$${futureSpent.toStringAsFixed(0)}',
                                  'limit': '\$${user.dailyLimit.toStringAsFixed(0)}',
                                },
                              ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: overBudget ? AppTheme.warning : AppTheme.accent,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final amount = double.tryParse(_amountC.text);
                      if (amount == null || amount <= 0) return;
                      final navigator = Navigator.of(context);
                      await context.read<GameProvider>().addExpense(
                            amount,
                            _category,
                            _type,
                            note: _noteC.text.trim().isEmpty ? null : _noteC.text.trim(),
                          );
                      if (!mounted) return;
                      navigator.pop();
                    },
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.success),
                    child: Text(context.tr('Finish Step')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? color : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
