import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'currency_manager.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage>
    with SingleTickerProviderStateMixin {
  int _coins = 0;
  int _gems = 0;
  int _pubgUC = 0;
  int _ffDiamonds = 0;
  int _mlDiamonds = 0;
  int _codCP = 0;

  late TabController _tabController;

  // Banner reklama
  BannerAd? _banner;
  bool _bannerLoaded = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAllBalances();
    _loadBanner();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _banner?.dispose();
    super.dispose();
  }

  // Banner yuklash
  static const String bannerIdAndroid =
      "ca-app-pub-5330822727049634/2365650675"; // Test ID

  void _loadBanner() {
    _banner = BannerAd(
      size: AdSize.banner,
      adUnitId: bannerIdAndroid,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() => _bannerLoaded = true);
        },
        onAdFailedToLoad: (ad, err) {
          print('Shop banner failed to load: $err');
          ad.dispose();
          setState(() => _bannerLoaded = false);
        },
      ),
      request: const AdRequest(),
    )..load();
  }

  Future<void> _loadAllBalances() async {
    _coins = await CurrencyManager.getCoins();
    _gems = await CurrencyManager.getGems();
    _pubgUC = await CurrencyManager.getPubgUC();
    _ffDiamonds = await CurrencyManager.getFFDiamonds();
    _mlDiamonds = await CurrencyManager.getMLDiamonds();
    _codCP = await CurrencyManager.getCODCP();
    if (mounted) setState(() {});
  }

  Future<void> _exchangeItem(ExchangeItem item) async {
    // ID so'rash
    final TextEditingController idController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Text(item.icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Enter Your ${item.gameName} ID",
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "You're buying: ${item.amount} ${item.gameCurrency}",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              "Cost: ${item.cost} ${item.costType == 'coins' ? '💰 Coins' : '💎 Gems'}",
              style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: idController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "${item.gameName} Player ID",
                hintText: "Enter your game ID",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Your request will be reviewed within 72 hours",
                      style: TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              if (idController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please enter your game ID"),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              Navigator.pop(context, true);
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    // Pulni tekshirish va sarflash
    bool success = false;
    if (item.costType == "coins") {
      success = await CurrencyManager.spendCoins(item.cost);
    } else {
      success = await CurrencyManager.spendGems(item.cost);
    }

    if (!mounted) return;

    if (!success) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 32),
              SizedBox(width: 12),
              Text("Insufficient Balance"),
            ],
          ),
          content: Text(
            "You don't have enough ${item.costType}.\nRequired: ${item.cost} ${item.costType == 'coins' ? '💰' : '💎'}",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
      return;
    }

    // O'yin valyutasini qo'shish
    switch (item.gameCurrency) {
      case "UC":
        await CurrencyManager.addPubgUC(item.amount);
        break;
      case "Diamonds":
        if (item.gameName == "Free Fire") {
          await CurrencyManager.addFFDiamonds(item.amount);
        } else {
          await CurrencyManager.addMLDiamonds(item.amount);
        }
        break;
      case "CP":
        await CurrencyManager.addCODCP(item.amount);
        break;
    }

    _loadAllBalances();

    // Muvaffaqiyat xabari
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 32),
            SizedBox(width: 12),
            Text("Success!"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "✅ Your request has been submitted!",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Game: ${item.gameName}"),
                  Text("Amount: ${item.amount} ${item.gameCurrency}"),
                  Text("Player ID: ${idController.text}"),
                  const SizedBox(height: 8),
                  const Text(
                    "⏱️ Your currency will be delivered within 72 hours",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ),

          // Banner container - pastda joylashgan
          Container(
            height: 60,
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: _bannerLoaded && _banner != null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 2),
                        child: Text(
                          "Advertisement",
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(child: AdWidget(ad: _banner!)),
                      ),
                    ],
                  )
                : Center(
                    child: Text(
                      "Ad Space",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // PUBG items
    final pubgItems = [
      ExchangeItem(
        gameName: "PUBG Mobile",
        gameCurrency: "UC",
        amount: 60,
        cost: 3500,
        costType: "coins",
        icon: "🎮",
      ),
      ExchangeItem(
        gameName: "PUBG Mobile",
        gameCurrency: "UC",
        amount: 325,
        cost: 300,
        costType: "gems",
        icon: "🎮",
      ),
      ExchangeItem(
        gameName: "PUBG Mobile",
        gameCurrency: "UC",
        amount: 660,
        cost: 600,
        costType: "gems",
        icon: "🎮",
      ),
    ];

    // Free Fire items
    final ffItems = [
      ExchangeItem(
        gameName: "Free Fire",
        gameCurrency: "Diamonds",
        amount: 50,
        cost: 400,
        costType: "coins",
        icon: "💎",
      ),
      ExchangeItem(
        gameName: "Free Fire",
        gameCurrency: "Diamonds",
        amount: 310,
        cost: 45,
        costType: "gems",
        icon: "💎",
      ),
      ExchangeItem(
        gameName: "Free Fire",
        gameCurrency: "Diamonds",
        amount: 530,
        cost: 75,
        costType: "gems",
        icon: "💎",
      ),
    ];

    // Mobile Legends items
    final mlItems = [
      ExchangeItem(
        gameName: "Mobile Legends",
        gameCurrency: "Diamonds",
        amount: 44,
        cost: 350,
        costType: "coins",
        icon: "⚔️",
      ),
      ExchangeItem(
        gameName: "Mobile Legends",
        gameCurrency: "Diamonds",
        amount: 296,
        cost: 40,
        costType: "gems",
        icon: "⚔️",
      ),
      ExchangeItem(
        gameName: "Mobile Legends",
        gameCurrency: "Diamonds",
        amount: 625,
        cost: 85,
        costType: "gems",
        icon: "⚔️",
      ),
    ];

    // Call of Duty items
    final codItems = [
      ExchangeItem(
        gameName: "Call of Duty",
        gameCurrency: "CP",
        amount: 80,
        cost: 450,
        costType: "coins",
        icon: "🔫",
      ),
      ExchangeItem(
        gameName: "Call of Duty",
        gameCurrency: "CP",
        amount: 560,
        cost: 55,
        costType: "gems",
        icon: "🔫",
      ),
      ExchangeItem(
        gameName: "Call of Duty",
        gameCurrency: "CP",
        amount: 1200,
        cost: 110,
        costType: "gems",
        icon: "🔫",
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          "Game Shop",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: "🎮 PUBG"),
            Tab(text: "💎 Free Fire"),
            Tab(text: "⚔️ ML"),
            Tab(text: "🔫 COD"),
          ],
        ),
      ),
      body: Column(
        children: [
          // Your wallet
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade400, Colors.purple.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.shade200,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  "Your Wallet",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text("💰", style: TextStyle(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text(
                          "$_coins",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          "Coins",
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text("💎", style: TextStyle(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text(
                          "$_gems",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          "Gems",
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Game currencies
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Column(
              children: [
                const Text(
                  "Your Game Currencies",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text("🎮", style: TextStyle(fontSize: 20)),
                        Text(
                          "$_pubgUC UC",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text("💎", style: TextStyle(fontSize: 20)),
                        Text(
                          "$_ffDiamonds FF",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text("⚔️", style: TextStyle(fontSize: 20)),
                        Text(
                          "$_mlDiamonds ML",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text("🔫", style: TextStyle(fontSize: 20)),
                        Text(
                          "$_codCP CP",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildGameTab(pubgItems),
                _buildGameTab(ffItems),
                _buildGameTab(mlItems),
                _buildGameTab(codItems),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameTab(List<ExchangeItem> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  item.costType == "coins"
                      ? Colors.amber.shade50
                      : Colors.purple.shade50,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: item.costType == "coins"
                      ? Colors.amber.shade100
                      : Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(item.icon, style: const TextStyle(fontSize: 28)),
                ),
              ),
              title: Text(
                "${item.amount} ${item.gameCurrency}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: item.costType == "coins"
                            ? Colors.amber.shade200
                            : Colors.purple.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "${item.cost} ${item.costType == 'coins' ? '💰' : '💎'}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _exchangeItem(item),
                child: const Text("Buy"),
              ),
            ),
          ),
        );
      },
    );
  }
}

class ExchangeItem {
  final String gameName;
  final String gameCurrency;
  final int amount;
  final int cost;
  final String costType;
  final String icon;

  ExchangeItem({
    required this.gameName,
    required this.gameCurrency,
    required this.amount,
    required this.cost,
    required this.costType,
    required this.icon,
  });
}
