import 'package:shared_preferences/shared_preferences.dart';
import 'game_config.dart'; // Config faylni import qilish

class CurrencyManager {
  static const String _coinsKey = 'user_coins';
  static const String _gemsKey = 'user_gems';

  // === Coins ===
  static Future<int> getCoins() async {
    final prefs = await SharedPreferences.getInstance();
    // Agar birinchi marta ochilsa, config dan boshlang'ich balansni beradi
    if (!prefs.containsKey(_coinsKey)) {
      await prefs.setInt(_coinsKey, GameConfig.startingCoins);
      return GameConfig.startingCoins;
    }
    return prefs.getInt(_coinsKey) ?? GameConfig.startingCoins;
  }

  static Future<void> addCoins(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    int current = await getCoins();
    await prefs.setInt(_coinsKey, current + amount);
  }

  static Future<bool> spendCoins(int amount) async {
    int current = await getCoins();
    if (current < amount) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_coinsKey, current - amount);
    return true;
  }

  // === Gems ===
  static Future<int> getGems() async {
    final prefs = await SharedPreferences.getInstance();
    // Agar birinchi marta ochilsa, config dan boshlang'ich balansni beradi
    if (!prefs.containsKey(_gemsKey)) {
      await prefs.setInt(_gemsKey, GameConfig.startingGems);
      return GameConfig.startingGems;
    }
    return prefs.getInt(_gemsKey) ?? GameConfig.startingGems;
  }

  static Future<void> addGems(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    int current = await getGems();
    await prefs.setInt(_gemsKey, current + amount);
  }

  static Future<bool> spendGems(int amount) async {
    int current = await getGems();
    if (current < amount) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_gemsKey, current - amount);
    return true;
  }

  // === Exchange: Coins/Gems -> Real game currency ===
  // PUBG UC
  static Future<int> getPubgUC() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('pubg_uc') ?? 0;
  }

  static Future<void> addPubgUC(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    int current = await getPubgUC();
    await prefs.setInt('pubg_uc', current + amount);
  }

  // Free Fire Diamonds
  static Future<int> getFFDiamonds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('ff_diamonds') ?? 0;
  }

  static Future<void> addFFDiamonds(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    int current = await getFFDiamonds();
    await prefs.setInt('ff_diamonds', current + amount);
  }

  // Mobile Legends Diamonds
  static Future<int> getMLDiamonds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('ml_diamonds') ?? 0;
  }

  static Future<void> addMLDiamonds(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    int current = await getMLDiamonds();
    await prefs.setInt('ml_diamonds', current + amount);
  }

  // Call of Duty CP
  static Future<int> getCODCP() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('cod_cp') ?? 0;
  }

  static Future<void> addCODCP(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    int current = await getCODCP();
    await prefs.setInt('cod_cp', current + amount);
  }

  // ========================================
  // 🔄 BALANSNI QAYTA TIKLASH (Reset)
  // ========================================
  static Future<void> resetBalance() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_coinsKey);
    await prefs.remove(_gemsKey);
    await prefs.remove('pubg_uc');
    await prefs.remove('ff_diamonds');
    await prefs.remove('ml_diamonds');
    await prefs.remove('cod_cp');
  }

  // Balansni boshlang'ich qiymatga qaytarish
  static Future<void> setStartingBalance() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_coinsKey, GameConfig.startingCoins);
    await prefs.setInt(_gemsKey, GameConfig.startingGems);
  }
}
