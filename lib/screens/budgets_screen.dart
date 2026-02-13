import 'package:budget_buddy/providers/app_provider.dart';
import 'package:budget_buddy/providers/month_provider.dart';
import 'package:budget_buddy/providers/settings_provider.dart';
import 'package:budget_buddy/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final month = context.watch<MonthProvider>().selectedMonth;
    final currency = context.watch<SettingsProvider>().currency;

    final expenseCats = app.categories.where((c) => c.categoryType == 'expense').toList();

    if (app.loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Budgets mensuels',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Text('${month.month}/${month.year}', style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 12),
        ...expenseCats.map((c) => _BudgetTile(
              categoryId: c.id!,
              title: '${c.icon} ${c.name}',
              month: month,
              currency: currency,
            )),
      ],
    );
  }
}

class _BudgetTile extends StatelessWidget {
  final int categoryId;
  final String title;
  final DateTime month;
  final String currency;

  const _BudgetTile({
    required this.categoryId,
    required this.title,
    required this.month,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    final existing = app.budgets.where((b) => b.categoryId == categoryId && b.periodType == 'monthly').toList();
    final limit = existing.isNotEmpty ? existing.first.amountLimit : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                Text(limit == 0 ? 'Pas de limite' : 'Limite: ${Formatters.money(limit, currency: currency)}'),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final v = await _askLimit(context, limit);
                    if (v != null) {
                      await context.read<AppProvider>().setMonthlyBudget(categoryId, v);
                    }
                  },
                )
              ],
            ),
            FutureBuilder<double>(
              future: app.budgetSpentForCategoryInMonth(categoryId, month),
              builder: (context, snap) {
                final spent = snap.data ?? 0.0;

                if (limit <= 0) {
                  return Text('Dépensé ce mois: ${Formatters.money(spent, currency: currency)}');
                }

                final ratio = spent / limit;
                final progress = ratio.clamp(0.0, 1.0);

                final warn80 = ratio >= 0.8 && ratio < 1.0;
                final over = ratio >= 1.0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dépensé: ${Formatters.money(spent, currency: currency)} / ${Formatters.money(limit, currency: currency)}',
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 6),
                    if (warn80)
                      const Text(
                        '⚠️ Attention: tu as atteint 80% du budget',
                        style: TextStyle(color: Colors.orange),
                      ),
                    if (over)
                      const Text(
                        '🚨 Budget dépassé !',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<double?> _askLimit(BuildContext context, double current) async {
    final ctrl = TextEditingController(text: current == 0 ? '' : current.toStringAsFixed(2));
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<double>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Définir limite mensuelle'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Montant'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Obligatoire';
                final x = double.tryParse(v.replaceAll(',', '.'));
                if (x == null) return 'Nombre invalide';
                if (x < 0) return 'Doit être >= 0';
                return null;
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final x = double.parse(ctrl.text.replaceAll(',', '.'));
                Navigator.pop(context, x);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

    // ✅ Evite le bug controller disposed trop tôt
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ctrl.dispose();
    });

    return result;
  }
}
