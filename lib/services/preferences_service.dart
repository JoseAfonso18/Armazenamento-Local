import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _currencyKey = 'currency';
  static const String _dailyLimitKey = 'daily_limit';

  // Moedas disponíveis
  static const List<String> availableCurrencies = ['R\$', '€', '\$'];

  // Salvar moeda selecionada
  Future<void> saveCurrency(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency);
  }

  // Carregar moeda salva
  Future<String> loadCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currencyKey) ?? 'R\$';
  }

  // Salvar limite diário
  Future<void> saveDailyLimit(double limit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_dailyLimitKey, limit);
  }

  // Carregar limite diário
  Future<double> loadDailyLimit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_dailyLimitKey) ?? 100.0;
  }
}
