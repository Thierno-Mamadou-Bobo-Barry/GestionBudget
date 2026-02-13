import 'package:budget_buddy/providers/app_provider.dart';
import 'package:budget_buddy/providers/settings_provider.dart';
import 'package:budget_buddy/screens/add_transaction_screen.dart';
import 'package:budget_buddy/screens/budgets_screen.dart';
import 'package:budget_buddy/screens/home_screen.dart';
import 'package:budget_buddy/screens/settings_screen.dart';
import 'package:budget_buddy/screens/stats_screen.dart';
import 'package:budget_buddy/screens/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:budget_buddy/providers/month_provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  runApp(const BudgetBuddyApp());
}


class BudgetBuddyApp extends StatelessWidget {
  const BudgetBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
  ChangeNotifierProvider(create: (_) => AppProvider()..init()),
  ChangeNotifierProvider(create: (_) => SettingsProvider()..init()),
  ChangeNotifierProvider(create: (_) => MonthProvider()),
],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BudgetBuddy',
        theme: ThemeData(useMaterial3: true),
        home: const MainShell(),
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [
        Locale('fr', 'FR'),
        Locale('en', 'US'),
        ],
        localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
],

      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    HomeScreen(),
    TransactionsScreen(),
    BudgetsScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BudgetBuddy')),
      body: _pages[_index],
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.list), label: 'Transactions'),
          NavigationDestination(icon: Icon(Icons.savings), label: 'Budgets'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: 'Stats'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Paramètres'),
        ],
      ),
    );
  }
}
