import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/debt_model.dart';
import '../providers/game_provider.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/game_background.dart';
import '../widgets/glass_card.dart';

class DebtScreen extends StatefulWidget {
  const DebtScreen({super.key});

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen> {
  final _titleC = TextEditingController();
  final _amountC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final user = gp.user;
    if (user == null) return const SizedBox.shrink();

    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.tr('Debt Rescue'))),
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
                      Text(context.tr('Break your money chains'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        context.tr('Every payment gives XP, coins, and energy back to your avatar.'),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _DebtSummary(
                              title: context.tr('Open debts'),
                              value: '${gp.unpaidDebts.length}',
                              color: AppTheme.warning,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DebtSummary(
                              title: context.tr('Left to pay'),
                              value: '\$${gp.totalDebtOutstanding.toStringAsFixed(0)}',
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
                      Text(context.tr('Add a debt'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _titleC,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(labelText: context.tr('Debt name')),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _amountC,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(labelText: context.tr('Amount')),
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
                            await context.read<GameProvider>().addDebt(
                                  _titleC.text.trim(),
                                  amount,
                                );
                            _titleC.clear();
                            _amountC.clear();
                          },
                          child: Text(context.tr('Add Debt')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(context.tr('Your debts'), style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                if (gp.debts.isEmpty)
                  GlassCard(
                    child: Text(context.tr('No debts yet. Good start.')),
                  )
                else
                  for (final debt in gp.debts) ...[
                    _DebtTile(
                      debt: debt,
                      onPay: () => _showPaymentSheet(context, debt),
                    ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPaymentSheet(BuildContext context, DebtModel debt) async {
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
                  context.tr('Pay "{name}"', values: {'name': debt.title}),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(labelText: context.tr('Payment amount')),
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
                          await context.read<GameProvider>().payDebt(debt, amount);
                          if (context.mounted) Navigator.pop(context);
                        },
                        child: Text(context.tr('Pay')),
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

class _DebtSummary extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _DebtSummary({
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

class _DebtTile extends StatelessWidget {
  final DebtModel debt;
  final VoidCallback onPay;

  const _DebtTile({
    required this.debt,
    required this.onPay,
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
                child: Text(debt.title, style: Theme.of(context).textTheme.titleMedium),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: debt.isPaid
                      ? AppTheme.success.withValues(alpha: 0.16)
                      : AppTheme.warning.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.tr(debt.isPaid ? 'Paid' : 'Open'),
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
            value: debt.progress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
            color: AppTheme.accent,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
          ),
          const SizedBox(height: 10),
          Text(
            '\$${debt.paidAmount.toStringAsFixed(0)} / \$${debt.amount.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (!debt.isPaid) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onPay,
                child: Text(context.tr('Make Payment')),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
