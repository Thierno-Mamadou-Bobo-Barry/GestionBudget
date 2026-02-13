import 'package:budget_buddy/models/category.dart';
import 'package:budget_buddy/models/transaction_item.dart';
import 'package:budget_buddy/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditTransactionScreen extends StatefulWidget {
  final TransactionItem initial;
  const EditTransactionScreen({super.key, required this.initial});

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _description;

  late String _type;
  int? _categoryId;
  late DateTime _date;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initial.title);
    _amount = TextEditingController(text: widget.initial.amount.toStringAsFixed(2));
    _description = TextEditingController(text: widget.initial.description ?? '');
    _type = widget.initial.transactionType;
    _categoryId = widget.initial.categoryId;
    _date = widget.initial.date;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final List<Category> cats = app.categories.where((c) => c.categoryType == _type).toList();

    if (cats.isNotEmpty && _categoryId == null) _categoryId = cats.first.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier transaction')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Titre'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatoire' : null,
              ),
              TextFormField(
                controller: _amount,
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
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'expense', child: Text('Dépense')),
                  DropdownMenuItem(value: 'income', child: Text('Revenu')),
                ],
                onChanged: (v) {
                  setState(() {
                    _type = v ?? 'expense';
                    final list = app.categories.where((c) => c.categoryType == _type).toList();
                    _categoryId = list.isNotEmpty ? list.first.id : null;
                  });
                },
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              DropdownButtonFormField<int>(
                value: _categoryId,
                items: cats
                    .map((c) => DropdownMenuItem<int>(
                          value: c.id!,
                          child: Text('${c.icon} ${c.name}'),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _categoryId = v),
                decoration: const InputDecoration(labelText: 'Catégorie'),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date'),
                subtitle: Text(_date.toLocal().toString().split(' ').first),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    initialDate: _date,
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(labelText: 'Description (optionnel)'),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  if (_categoryId == null) return;

                  final amount = double.parse(_amount.text.replaceAll(',', '.'));

                  final updated = TransactionItem(
                    id: widget.initial.id,
                    title: _title.text.trim(),
                    amount: amount,
                    date: _date,
                    categoryId: _categoryId!,
                    transactionType: _type,
                    description: _description.text.trim().isEmpty ? null : _description.text.trim(),
                    paymentMethod: widget.initial.paymentMethod,
                  );

                  await context.read<AppProvider>().updateTransaction(updated);
                  if (mounted) Navigator.pop(context);
                },
                child: const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
