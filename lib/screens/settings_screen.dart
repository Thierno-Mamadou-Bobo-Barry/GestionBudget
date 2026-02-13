import 'dart:io';

import 'package:budget_buddy/db/app_database.dart';
import 'package:budget_buddy/providers/app_provider.dart';
import 'package:budget_buddy/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'Paramètres',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        // Devise
        Card(
          child: ListTile(
            title: const Text('Devise'),
            subtitle: Text('Actuelle : ${settings.currency}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chooseCurrency(context),
          ),
        ),

        const SizedBox(height: 12),

        // Export CSV
        Card(
          child: ListTile(
            title: const Text('Exporter les transactions (CSV)'),
            subtitle: const Text('Enregistre un fichier local'),
            trailing: const Icon(Icons.download),
            onTap: () async {
              final path = await context.read<AppProvider>().exportCsv();
              if (context.mounted) {
                _showInfo(
                  context,
                  title: 'Export terminé',
                  message: 'Fichier enregistré ici :\n$path',
                );
              }
            },
          ),
        ),

        const SizedBox(height: 12),

        // Backup DB
        Card(
          child: ListTile(
            title: const Text('Sauvegarder la base de données'),
            subtitle: const Text('Crée un fichier de sauvegarde locale'),
            trailing: const Icon(Icons.backup),
            onTap: () async {
              try {
                final dir = await getApplicationDocumentsDirectory();
                final backupPath = '${dir.path}/budget_buddy_backup.db';

                final saved = await AppDatabase.instance.backupDatabaseTo(backupPath);

                if (context.mounted) {
                  _showInfo(
                    context,
                    title: 'Sauvegarde OK',
                    message: 'Sauvegarde créée ici :\n$saved',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  _showInfo(
                    context,
                    title: 'Erreur',
                    message: 'Impossible de sauvegarder.\n$e',
                  );
                }
              }
            },
          ),
        ),

        const SizedBox(height: 12),

        // Restore DB
        Card(
          child: ListTile(
            title: const Text('Restaurer la base de données'),
            subtitle: const Text('Restaure depuis la sauvegarde locale'),
            trailing: const Icon(Icons.restore),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Restaurer ?'),
                  content: const Text(
                    'Cette action remplace la base actuelle par la sauvegarde.\n'
                    'Continuer ?',
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                    ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Oui')),
                  ],
                ),
              );

              if (ok != true) return;

              try {
                final dir = await getApplicationDocumentsDirectory();
                final backupPath = '${dir.path}/budget_buddy_backup.db';

                await AppDatabase.instance.restoreDatabaseFrom(backupPath);

                // Rafraîchir les données en mémoire
                await context.read<AppProvider>().init();

                if (context.mounted) {
                  _showInfo(
                    context,
                    title: 'Restauration OK',
                    message: 'Base restaurée depuis :\n$backupPath',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  _showInfo(
                    context,
                    title: 'Erreur',
                    message: 'Impossible de restaurer.\n$e',
                  );
                }
              }
            },
          ),
        ),

        const SizedBox(height: 12),

        // Info
        Card(
          child: ListTile(
            title: const Text('Info'),
            subtitle: Text('Plateforme : ${Platform.operatingSystem}'),
          ),
        ),
      ],
    );
  }

  Future<void> _chooseCurrency(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    final currencies = const ['GNF', 'XOF', 'EUR', 'USD'];

    final chosen = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Choisir une devise'),
        children: currencies
            .map(
              (c) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, c),
                child: Text(c),
              ),
            )
            .toList(),
      ),
    );

    if (chosen != null) {
      await settings.setCurrency(chosen);
    }
  }

  void _showInfo(BuildContext context, {required String title, required String message}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }
}
