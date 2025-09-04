import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'lib/services/database_service.dart';
import 'lib/models/expense.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('=== TESTE DO BANCO DE DADOS ===');
  
  try {
    final dbService = DatabaseService();
    
    // Teste 1: Inicializar banco
    print('1. Inicializando banco...');
    final db = await dbService.database;
    print('✓ Banco inicializado com sucesso');
    
    // Teste 2: Adicionar despesa
    print('2. Adicionando despesa de teste...');
    final expense = Expense(
      description: 'Teste - Almoço',
      value: 25.50,
      date: DateTime.now(),
    );
    
    final result = await dbService.addExpense(expense);
    print('✓ Despesa adicionada com ID: $result');
    
    // Teste 3: Buscar despesas
    print('3. Buscando despesas...');
    final expenses = await dbService.getAllExpenses();
    print('✓ ${expenses.length} despesas encontradas');
    
    for (var exp in expenses) {
      print('  - ${exp.description}: R\$ ${exp.value} (${exp.date})');
    }
    
    print('\n=== TESTE CONCLUÍDO COM SUCESSO ===');
    
  } catch (e) {
    print('❌ ERRO NO TESTE: $e');
    print('\n=== TESTE FALHOU ===');
  }
} 