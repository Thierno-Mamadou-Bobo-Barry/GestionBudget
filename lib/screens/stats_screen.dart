import 'package:budget_buddy/providers/app_provider.dart';
import 'package:budget_buddy/providers/month_provider.dart';
import 'package:budget_buddy/providers/settings_provider.dart';
import 'package:budget_buddy/utils/formatters.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final month = context.watch<MonthProvider>().selectedMonth;
    final currency = context.watch<SettingsProvider>().currency;

    if (app.loading) return const Center(child: CircularProgressIndicator());

    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1).subtract(const Duration(days: 1));

    final expense = app.transactions.where((t) {
      if (t.transactionType != 'expense') return false;
      return !t.date.isBefore(start) && !t.date.isAfter(end);
    }).toList();

    final map = <int, double>{};
    for (final t in expense) {
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }

    final total = map.values.fold<double>(0, (a, b) => a + b);

    final entries = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    final sections = entries.map((e) {
      final value = e.value;
      final percent = total == 0 ? 0 : (value / total) * 100;
      return PieChartSectionData(
        value: value,
        title: '${percent.toStringAsFixed(0)}%',
        radius: 80,
      );
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Répartition des dépenses (${month.month}/${month.year})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: total == 0
                ? const Center(child: Text('Aucune dépense pour ce mois.'))
                : PieChart(PieChartData(sections: sections)),
          ),
          const SizedBox(height: 12),
          const Text('Légende', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: entries.map((e) {
                final cat = app.categoryById(e.key);
                return ListTile(
                  dense: true,
                  leading: Text(cat?.icon ?? '❓'),
                  title: Text(cat?.name ?? 'Catégorie'),
                  trailing: Text(Formatters.money(e.value, currency: currency)),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
