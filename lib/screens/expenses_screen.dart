import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/expense.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';
import 'package:flutter/foundation.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final PreferencesService _preferencesService = PreferencesService();
  List<Expense> _expenses = [];
  String _selectedCurrency = 'R\$';
  double _dailyLimit = 100.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadPreferences();
    await _loadExpenses();
  }

  Future<void> _loadPreferences() async {
    final currency = await _preferencesService.loadCurrency();
    final limit = await _preferencesService.loadDailyLimit();
    
    setState(() {
      _selectedCurrency = currency;
      _dailyLimit = limit;
    });
  }

  Future<void> _loadExpenses() async {
    try {
      if (kDebugMode) {
        print('Carregando despesas...');
      }
      
      final expenses = await _databaseService.getAllExpenses();
      setState(() {
        _expenses = expenses;
      });
      
      if (kDebugMode) {
        print('Despesas carregadas: ${expenses.length}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erro ao carregar despesas: $e');
      }
      
      // Se houver erro ao carregar despesas, mostrar mensagem
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao carregar despesas: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Tentar Novamente',
              textColor: Colors.white,
              onPressed: () => _loadExpenses(),
            ),
          ),
        );
      }
    }
  }

  void _showAddExpenseDialog() {
    final descriptionController = TextEditingController();
    final valueController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: const Text('Nova Despesa'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Descrição',
                      border: OutlineInputBorder(),
                      hintText: 'Ex: Almoço, Uber, Hotel',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: valueController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Valor',
                      border: const OutlineInputBorder(),
                      suffixText: _selectedCurrency,
                      hintText: 'Ex: 25,50',
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Data'),
                    subtitle: Text(
                      '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        locale: const Locale('pt', 'BR'),
                      );
                      if (date != null) {
                        setState(() {
                          selectedDate = date;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Validação dos campos
                    if (descriptionController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Por favor, preencha a descrição'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    
                    if (valueController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Por favor, preencha o valor'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    
                    // Converter valor considerando vírgula como separador decimal
                    String valueText = valueController.text.trim();
                    if (valueText.contains(',')) {
                      valueText = valueText.replaceAll(',', '.');
                    }
                    
                    final value = double.tryParse(valueText);
                    if (value == null || value <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Por favor, insira um valor válido maior que zero'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    
                    try {
                      // Criar a despesa
                      final expense = Expense(
                        description: descriptionController.text.trim(),
                        value: value,
                        date: selectedDate,
                      );
                      
                      // Tentar adicionar a despesa
                      final result = await _databaseService.addExpense(expense);
                      
                      if (result > 0) {
                        // Sucesso - fechar dialog e atualizar lista
                        Navigator.of(context).pop();
                        await _loadExpenses();
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Despesa de $_selectedCurrency ${value.toStringAsFixed(2).replaceAll('.', ',')} adicionada com sucesso!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } else {
                        // Falha na inserção
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Falha ao adicionar despesa. Tente novamente.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    } catch (e) {
                      // Erro na operação
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Erro ao adicionar despesa: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Adicionar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  double _getTotalExpensesToday() {
    final today = DateTime.now();
    final todayExpenses = _expenses.where((expense) {
      return expense.date.year == today.year &&
             expense.date.month == today.month &&
             expense.date.day == today.day;
    }).toList();
    
    return todayExpenses.fold(0.0, (sum, expense) => sum + expense.value);
  }

  @override
  Widget build(BuildContext context) {
    final totalToday = _getTotalExpensesToday();
    final remainingBudget = _dailyLimit - totalToday;
    final isOverBudget = remainingBudget < 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Despesas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.pushNamed(context, '/settings');
              await _loadData();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Card de Resumo
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              children: [
                Text(
                  'Orçamento Diário',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Gasto hoje:',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '$_selectedCurrency ${totalToday.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isOverBudget ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Restante:',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '$_selectedCurrency ${remainingBudget.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isOverBudget ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Lista de Despesas
          Expanded(
            child: _expenses.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Nenhuma despesa registrada',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Toque no botão + para adicionar sua primeira despesa',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _expenses.length,
                    itemBuilder: (context, index) {
                      final expense = _expenses[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Icon(
                              Icons.receipt,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          title: Text(
                            expense.description,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${expense.date.day}/${expense.date.month}/${expense.date.year}',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          trailing: Text(
                            '$_selectedCurrency ${expense.value.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddExpenseDialog,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
