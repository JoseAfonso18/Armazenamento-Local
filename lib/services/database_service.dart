import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/expense.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      // Para web, usar sqflite_common_ffi_web
      if (kIsWeb) {
        // Inicializar o databaseFactory para web
        databaseFactory = databaseFactoryFfiWeb;
        if (kDebugMode) {
          print('Database factory inicializado para web');
        }
      }
      
      String path = join(await getDatabasesPath(), 'expenses.db');
      if (kDebugMode) {
        print('Caminho do banco: $path');
      }
      
      return await openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
        onOpen: (db) {
          if (kDebugMode) {
            print('Banco de dados aberto com sucesso');
          }
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao inicializar banco: $e');
      }
      rethrow;
    }
  }

  Future<void> _createDatabase(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE expenses(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          description TEXT NOT NULL,
          value REAL NOT NULL,
          date TEXT NOT NULL
        )
      ''');
      if (kDebugMode) {
        print('Tabela expenses criada com sucesso');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao criar tabela: $e');
      }
      rethrow;
    }
  }

  Future<int> addExpense(Expense expense) async {
    try {
      final db = await database;
      if (kDebugMode) {
        print('Tentando adicionar despesa: ${expense.description} - ${expense.value}');
      }
      
      final result = await db.insert('expenses', expense.toMap());
      
      if (kDebugMode) {
        print('Despesa adicionada com ID: $result');
      }
      
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao adicionar despesa: $e');
      }
      rethrow;
    }
  }

  Future<List<Expense>> getAllExpenses() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('expenses', orderBy: 'date DESC');
      
      if (kDebugMode) {
        print('Despesas carregadas: ${maps.length}');
      }
      
      return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao carregar despesas: $e');
      }
      rethrow;
    }
  }

  Future<int> updateExpense(Expense expense) async {
    try {
      final db = await database;
      return await db.update(
        'expenses',
        expense.toMap(),
        where: 'id = ?',
        whereArgs: [expense.id],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao atualizar despesa: $e');
      }
      rethrow;
    }
  }

  Future<int> deleteExpense(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao deletar despesa: $e');
      }
      rethrow;
    }
  }
}
