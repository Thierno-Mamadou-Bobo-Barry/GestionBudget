import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:io';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'budget_buddy.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: (db, version) async {
        await _createTables(db);
        await _seed(db);
      },
    );
  }

    Future<String> backupDatabaseTo(String backupPath) async {
    final dbPath = await getDatabasesPath();
    final source = File(join(dbPath, _dbName));
    final target = File(backupPath);
    await target.parent.create(recursive: true);
    await source.copy(backupPath);
    return backupPath;
  }

  Future<void> restoreDatabaseFrom(String backupPath) async {
    final dbPath = await getDatabasesPath();
    final dest = File(join(dbPath, _dbName));
    final source = File(backupPath);

    if (!await source.exists()) {
      throw Exception('Backup introuvable: $backupPath');
    }

    // Fermer la DB si ouverte
    if (_db != null) {
      await _db!.close();
      _db = null;
    }

    await source.copy(dest.path);
  }


  Future<void> _createTables(Database db) async {
    // categories (selon CDC)
    await db.execute('''
CREATE TABLE categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE,
  icon TEXT NOT NULL,
  color TEXT NOT NULL,
  category_type TEXT NOT NULL CHECK(category_type IN ('income','expense')),
  is_default BOOLEAN DEFAULT 1,
  is_active BOOLEAN DEFAULT 1,
  sort_order INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
''');

    // transactions (selon CDC, version utile)
    await db.execute('''
CREATE TABLE transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  amount REAL NOT NULL CHECK(amount >= 0),
  date TEXT NOT NULL,
  category_id INTEGER NOT NULL,
  transaction_type TEXT NOT NULL CHECK(transaction_type IN ('income','expense')),
  payment_method TEXT,
  description TEXT,
  location TEXT,
  is_recurring BOOLEAN DEFAULT 0,
  recurring_pattern TEXT,
  next_occurrence TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE RESTRICT
);
''');

    // budgets (selon CDC)
    await db.execute('''
CREATE TABLE budgets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  category_id INTEGER NOT NULL,
  amount_limit REAL NOT NULL CHECK(amount_limit >= 0),
  period_type TEXT NOT NULL CHECK(period_type IN ('daily','weekly','monthly','yearly')),
  start_date TEXT NOT NULL,
  end_date TEXT,
  current_spent REAL DEFAULT 0,
  is_active BOOLEAN DEFAULT 1,
  notifications_enabled BOOLEAN DEFAULT 1,
  notification_threshold REAL DEFAULT 80,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
);
''');

    await db.execute('CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions(date);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_transactions_type ON transactions(transaction_type);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_transactions_category ON transactions(category_id);');
}

  Future<void> _seed(Database db) async {
    // Categories défaut - Dépenses
    await db.insert('categories', {
      'name': 'Alimentation',
      'icon': '🍔',
      'color': '#FF6B6B',
      'category_type': 'expense',
      'sort_order': 1,
    });
    await db.insert('categories', {
      'name': 'Transport',
      'icon': '🚗',
      'color': '#4ECDC4',
      'category_type': 'expense',
      'sort_order': 2,
    });
    await db.insert('categories', {
      'name': 'Logement',
      'icon': '🏠',
      'color': '#45B7D1',
      'category_type': 'expense',
      'sort_order': 3,
    });
    await db.insert('categories', {
      'name': 'Services',
      'icon': '💡',
      'color': '#96CEB4',
      'category_type': 'expense',
      'sort_order': 4,
    });
    await db.insert('categories', {
      'name': 'Shopping',
      'icon': '🛍️',
      'color': '#FFEAA7',
      'category_type': 'expense',
      'sort_order': 5,
    });
    await db.insert('categories', {
      'name': 'Loisirs',
      'icon': '🎬',
      'color': '#DDA0DD',
      'category_type': 'expense',
      'sort_order': 6,
    });
    await db.insert('categories', {
      'name': 'Santé',
      'icon': '🏥',
      'color': '#F7DC6F',
      'category_type': 'expense',
      'sort_order': 7,
    });
    await db.insert('categories', {
      'name': 'Éducation',
      'icon': '📚',
      'color': '#BB8FCE',
      'category_type': 'expense',
      'sort_order': 8,
    });
    await db.insert('categories', {
      'name': 'Autres dépenses',
      'icon': '📦',
      'color': '#AAB7B8',
      'category_type': 'expense',
      'sort_order': 9,
    });

    // Categories défaut - Revenus
    await db.insert('categories', {
      'name': 'Salaire',
      'icon': '💰',
      'color': '#2ECC71',
      'category_type': 'income',
      'sort_order': 10,
    });
    await db.insert('categories', {
      'name': 'Freelance',
      'icon': '💼',
      'color': '#3498DB',
      'category_type': 'income',
      'sort_order': 11,
    });
    await db.insert('categories', {
      'name': 'Investissements',
      'icon': '📈',
      'color': '#9B59B6',
      'category_type': 'income',
      'sort_order': 12,
    });
    await db.insert('categories', {
      'name': 'Cadeaux',
      'icon': '🎁',
      'color': '#E74C3C',
      'category_type': 'income',
      'sort_order': 13,
    });
    await db.insert('categories', {
      'name': 'Remboursements',
      'icon': '↪️',
      'color': '#F39C12',
      'category_type': 'income',
      'sort_order': 14,
    });
    await db.insert('categories', {
      'name': 'Autres revenus',
      'icon': '📥',
      'color': '#95A5A6',
      'category_type': 'income',
      'sort_order': 15,
    });
  }
}
