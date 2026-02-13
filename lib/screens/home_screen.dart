import 'package:budget_buddy/providers/app_provider.dart';
import 'package:budget_buddy/providers/month_provider.dart';
import 'package:budget_buddy/providers/settings_provider.dart';
import 'package:budget_buddy/utils/formatters.dart';
import 'package:budget_buddy/widgets/metric_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final currency = context.watch<SettingsProvider>().currency;
    final month = context.watch<MonthProvider>().selectedMonth;

    if (app.loading) return const Center(child: CircularProgressIndicator());

    final monthLabel = DateFormat('MMMM yyyy', 'fr_FR').format(month);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: ListView(
        children: [
          // Choix du mois
          Row(
            children: [
              const Text('Mois:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              ActionChip(
                label: Text(monthLabel),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: month,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    helpText: 'Choisir une date (on prendra le mois)',
                  );
                  if (picked != null) {
                    final start = DateTime(picked.year, picked.month, 1);
                    context.read<MonthProvider>().setMonth(start);
                    await context.read<AppProvider>().recalcForMonth(start);
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          MetricCard(
            title: 'Solde',
            value: Formatters.money(app.balance, currency: currency),
            icon: Icons.account_balance_wallet,
          ),
          MetricCard(
            title: 'Revenus (mois)',
            value: Formatters.money(app.monthIncome, currency: currency),
            icon: Icons.arrow_downward,
          ),
          MetricCard(
            title: 'Dépenses (mois)',
            value: Formatters.money(app.monthExpense, currency: currency),
            icon: Icons.arrow_upward,
          ),

          Card(
  child: Padding(
    padding: const EdgeInsets.all(12),
    child: Text(
      app.balance >= 0
          ? '✅ Économies du mois: ${Formatters.money(app.balance, currency: currency)}'
          : '⚠️ Déficit du mois: ${Formatters.money(app.balance.abs(), currency: currency)}',
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
),


          const SizedBox(height: 12),
          const Text('Dernières transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          if (app.transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Aucune transaction pour le moment.')),
            )
          else
            ...app.transactions
                // option : on montre toujours les dernières, même hors mois.
                // si tu veux filtrer sur le mois choisi, dis-moi et je le fais.
                .take(10)
                .map((t) {
              final cat = app.categoryById(t.categoryId);
              final isExpense = t.transactionType == 'expense';

              return ListTile(
                leading: Text(cat?.icon ?? '❓', style: const TextStyle(fontSize: 20)),
                title: Text(t.title),
                subtitle: Text('${Formatters.date(t.date)} • ${cat?.name ?? ""}'),
                trailing: Text(
                  (isExpense ? '-' : '+') + Formatters.money(t.amount, currency: currency),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isExpense ? Colors.red : Colors.green,
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
