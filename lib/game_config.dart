// ============================================================================
// 🎮 LUCKY SPIN PRO - GAME CONFIG
// ============================================================================
// Bu faylda BARCHA narxlar va sovrinlarni sozlashingiz mumkin!
// Faqat raqamlarni o'zgartiring, kod ishlab turadi.
// ============================================================================

class GameConfig {
  // ========================================
  // 💰 BOSHLANG'ICH BALANS
  // ========================================
  static const int startingCoins = 0; // Ilovani birinchi ochganda
  static const int startingGems = 0; // Ilovani birinchi ochganda

  // ========================================
  // 🎰 G'ILDIRAK SOVRINLARI
  // ========================================
  // Barcha mumkin bo'lgan sovrinlar ro'yxati
  // Format: "raqam Tur" - misol: "100 Coins", "5 Gems"
  static const List<WheelPrize> wheelPrizes = [
    WheelPrize(label: "10 Coins", coins: 10, gems: 0),
    WheelPrize(label: "Try Again", coins: 0, gems: 0),
    WheelPrize(label: "50 Coins", coins: 50, gems: 0),
    WheelPrize(label: "10 Gems", coins: 0, gems: 10),
    WheelPrize(label: "150 Coins", coins: 150, gems: 0),
    WheelPrize(label: "1 Gem", coins: 0, gems: 1),
    WheelPrize(label: "100 Coins", coins: 100, gems: 0),
    WheelPrize(label: "Jackpot", coins: 200, gems: 50), // Jackpot sovg'asi
  ];

  // ========================================
  // 🎮 PUBG MOBILE SHOP
  // ========================================
  static const List<ShopItem> pubgItems = [
    ShopItem(
      gameName: "PUBG Mobile",
      gameCurrency: "UC",
      amount: 60,
      costCoins: 2500, // 💰 Coin bilan narxi
      costGems: 0, // 💎 Gem bilan narxi (0 = sotilmaydi)
      icon: "🎮",
    ),
    ShopItem(
      gameName: "PUBG Mobile",
      gameCurrency: "UC",
      amount: 325,
      costCoins: 0, // Coin bilan sotilmaydi
      costGems: 100, // Faqat gem bilan
      icon: "🎮",
    ),
    ShopItem(
      gameName: "PUBG Mobile",
      gameCurrency: "UC",
      amount: 660,
      costCoins: 0,
      costGems: 500,
      icon: "🎮",
    ),
  ];

  // ========================================
  // 💎 FREE FIRE SHOP
  // ========================================
  static const List<ShopItem> freeFireItems = [
    ShopItem(
      gameName: "Free Fire",
      gameCurrency: "Diamonds",
      amount: 50,
      costCoins: 900,
      costGems: 0,
      icon: "💎",
    ),
    ShopItem(
      gameName: "Free Fire",
      gameCurrency: "Diamonds",
      amount: 310,
      costCoins: 0,
      costGems: 45,
      icon: "💎",
    ),
    ShopItem(
      gameName: "Free Fire",
      gameCurrency: "Diamonds",
      amount: 530,
      costCoins: 0,
      costGems: 75,
      icon: "💎",
    ),
  ];

  // ========================================
  // ⚔️ MOBILE LEGENDS SHOP
  // ========================================
  static const List<ShopItem> mobileLegends = [
    ShopItem(
      gameName: "Mobile Legends",
      gameCurrency: "Diamonds",
      amount: 44,
      costCoins: 550,
      costGems: 0,
      icon: "⚔️",
    ),
    ShopItem(
      gameName: "Mobile Legends",
      gameCurrency: "Diamonds",
      amount: 296,
      costCoins: 0,
      costGems: 40,
      icon: "⚔️",
    ),
    ShopItem(
      gameName: "Mobile Legends",
      gameCurrency: "Diamonds",
      amount: 625,
      costCoins: 0,
      costGems: 85,
      icon: "⚔️",
    ),
  ];

  // ========================================
  // 🔫 CALL OF DUTY SHOP
  // ========================================
  static const List<ShopItem> callOfDuty = [
    ShopItem(
      gameName: "Call of Duty",
      gameCurrency: "CP",
      amount: 80,
      costCoins: 750,
      costGems: 0,
      icon: "🔫",
    ),
    ShopItem(
      gameName: "Call of Duty",
      gameCurrency: "CP",
      amount: 560,
      costCoins: 0,
      costGems: 55,
      icon: "🔫",
    ),
    ShopItem(
      gameName: "Call of Duty",
      gameCurrency: "CP",
      amount: 1200,
      costCoins: 0,
      costGems: 110,
      icon: "🔫",
    ),
  ];
}

// ============================================================================
// 📦 DATA MODELS (O'zgartirmang!)
// ============================================================================

class WheelPrize {
  final String label;
  final int coins;
  final int gems;

  const WheelPrize({
    required this.label,
    required this.coins,
    required this.gems,
  });
}

class ShopItem {
  final String gameName;
  final String gameCurrency;
  final int amount;
  final int costCoins; // 0 bo'lsa coin bilan sotilmaydi
  final int costGems; // 0 bo'lsa gem bilan sotilmaydi
  final String icon;

  const ShopItem({
    required this.gameName,
    required this.gameCurrency,
    required this.amount,
    required this.costCoins,
    required this.costGems,
    required this.icon,
  });

  // Qaysi valyuta bilan sotiladi
  String get costType {
    if (costCoins > 0) return "coins";
    if (costGems > 0) return "gems";
    return "coins"; // default
  }

  // Narx
  int get cost {
    if (costCoins > 0) return costCoins;
    if (costGems > 0) return costGems;
    return 0;
  }
}

// ============================================================================
// 📚 QANDAY ISHLATISH:
// ============================================================================
/*

1️⃣ G'ILDIRAK SOVRINLARINI O'ZGARTIRISH:
   - wheelPrizes ichida label, coins, gems ni o'zgartiring
   - Misol: WheelPrize(label: "777 Coins", coins: 777, gems: 0)

2️⃣ DO'KON NARXLARINI O'ZGARTIRISH:
   - pubgItems, freeFireItems va boshqalarda:
   - amount: O'yinchilar qancha UC/Diamonds oladi
   - costCoins: Coin narxi (0 = coin bilan sotilmaydi)
   - costGems: Gem narxi (0 = gem bilan sotilmaydi)

3️⃣ YANGI MAHSULOT QO'SHISH:
   ShopItem(
     gameName: "PUBG Mobile",
     gameCurrency: "UC",
     amount: 1800,          // Qancha UC
     costCoins: 0,          // Coin bilan sotilmaydi
     costGems: 200,         // 200 gem kerak
     icon: "🎮",
   ),

4️⃣ IKKI VALYUTA BILAN SOTISH:
   Hozircha faqat bitta valyuta bilan (coins YOKI gems)
   Ikkalasi bilan sotishni xohlasangiz, ayting - qo'shaman!

5️⃣ BOSHLANG'ICH BALANS:
   - startingCoins va startingGems ni o'zgartiring

*/
