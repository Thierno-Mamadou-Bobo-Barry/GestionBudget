import 'package:budget_buddy/providers/app_provider.dart';
import 'package:budget_buddy/providers/month_provider.dart';
import 'package:budget_buddy/providers/settings_provider.dart';
import 'package:budget_buddy/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:budget_buddy/screens/edit_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  bool onlySelectedMonth = true;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final currency = context.watch<SettingsProvider>().currency;
    final month = context.watch<MonthProvider>().selectedMonth;

    if (app.loading) return const Center(child: CircularProgressIndicator());

    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1).subtract(const Duration(days: 1));

    final list = onlySelectedMonth
        ? app.transactions.where((t) => !t.date.isBefore(start) && !t.date.isAfter(end)).toList()
        : app.transactions;

    return Column(
      children: [
        // Barre filtre
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Mois: ${month.month}/${month.year}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const Text('Ce mois'),
              Switch(
                value: onlySelectedMonth,
                onChanged: (v) => setState(() => onlySelectedMonth = v),
              ),
            ],
          ),
        ),
        const Divider(height: 0),

        // Liste
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('Aucune transaction pour cette vue.'))
              : ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 0),
                  itemBuilder: (context, i) {
                    final t = list[i];
                    final cat = app.categoryById(t.categoryId);
                    final isExpense = t.transactionType == 'expense';

                    return ListTile(
                      leading: Text(cat?.icon ?? '❓', style: const TextStyle(fontSize: 22)),
                      title: Text(t.title),
                      subtitle: Text(
                        '${Formatters.date(t.date)} • ${isExpense ? "Dépense" : "Revenu"} • ${cat?.name ?? ""}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            (isExpense ? '-' : '+') + Formatters.money(t.amount, currency: currency),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isExpense ? Colors.red : Colors.green,
                            ),
                          ),

                          IconButton(
  icon: const Icon(Icons.edit),
  onPressed: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditTransactionScreen(initial: t)),
    );
  },
),


                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Supprimer ?'),
                                  content: const Text('Tu veux supprimer cette transaction ?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Non'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Oui'),
                                    ),
                                  ],
                                ),
                              );

                              if (ok == true) {
                                await context.read<AppProvider>().deleteTransaction(t.id!);
                              }
                            },
                          )
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
