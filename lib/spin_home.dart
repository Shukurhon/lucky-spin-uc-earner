import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'currency_manager.dart';
import 'shop_page.dart';
import 'game_config.dart';
import 'connectivity_service.dart';
import 'ad_manager.dart';

class SpinHome extends StatefulWidget {
  const SpinHome({super.key});
  @override
  State<SpinHome> createState() => _SpinHomeState();
}

class _SpinHomeState extends State<SpinHome>
    with SingleTickerProviderStateMixin {
  // ====== Wheel config ======
  // Config fayldan olinadi
  List<String> get prizes =>
      GameConfig.wheelPrizes.map((p) => p.label).toList();

  late final AnimationController _controller;
  late Animation<double> _anim;

  bool _spinning = false;
  int _selectedIndex = 0;

  // ====== 3 bepul spin ======
  static const int totalFreeSpins = 3;
  int _freeSpinsLeft = totalFreeSpins;

  // ====== 30 sekund timer ======
  Timer? _countdownTimer;
  int _secondsLeft = 0;
  bool _canSpin = true;

  // ====== User balance ======
  int _coins = 0;
  int _gems = 0;

  // ====== Ads ======
  final AdManager _adManager = AdManager();
  BannerAd? _banner;
  bool _bannerLoaded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);

    _loadSpinsLeft();
    _loadBalance();
    _loadBanner();
  }

  @override
  void dispose() {
    _controller.dispose();
    _countdownTimer?.cancel();
    _banner?.dispose();
    super.dispose();
  }

  // ---------------- Balance ----------------
  Future<void> _loadBalance() async {
    _coins = await CurrencyManager.getCoins();
    _gems = await CurrencyManager.getGems();
    if (mounted) setState(() {});
  }

  // ---------------- Free spins logic ----------------
  Future<void> _loadSpinsLeft() async {
    final prefs = await SharedPreferences.getInstance();
    _freeSpinsLeft = prefs.getInt('free_spins_left') ?? totalFreeSpins;
    if (mounted) setState(() {});
  }

  Future<void> _decrementFreeSpins() async {
    final prefs = await SharedPreferences.getInstance();
    _freeSpinsLeft = max(0, _freeSpinsLeft - 1);
    await prefs.setInt('free_spins_left', _freeSpinsLeft);
    if (mounted) setState(() {});
  }

  // ---------------- 30 second countdown ----------------
  void _startCountdown() {
    _secondsLeft = 30;
    _canSpin = false;
    setState(() {});

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        _canSpin = true;
        setState(() {});
      }
    });
  }

  // ---------------- Ads ----------------
  void _loadBanner() {
    _banner = _adManager.createBannerAd(
      onAdLoaded: (_) {
        setState(() => _bannerLoaded = true);
        print('✅ Banner ad loaded');
      },
      onAdFailedToLoad: (ad, err) {
        print('❌ Banner failed: $err');
        ad.dispose();
        setState(() => _bannerLoaded = false);

        // 5 soniyadan keyin qayta urinish
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) _loadBanner();
        });
      },
    )..load();
  }

  // ---------------- Spin core ----------------
  Future<void> _spin() async {
    if (_spinning) return;

    final r = Random();
    _selectedIndex = r.nextInt(prizes.length);

    final seg = (2 * pi) / prizes.length;
    // MUHIM: Yuqoridagi arrow pointer ga to'g'ri kelishi uchun
    // Biz clockwise aylantiramiz va index ni teskari yo'nalishda hisoblaymiz
    final targetAngle = (2 * pi * 6) - (seg * _selectedIndex);

    setState(() => _spinning = true);

    _controller.reset();
    _controller.addListener(() => setState(() {}));

    _currentTargetAngle = targetAngle;

    _controller.forward(from: 0).whenComplete(() async {
      setState(() => _spinning = false);

      // G'ildirak to'xtagandan keyin qaysi segment yuqorida ekanini aniq hisoblash
      final normalizedAngle = _currentTargetAngle % (2 * pi);
      final adjustedAngle = (normalizedAngle + (pi / 2)) % (2 * pi);
      final finalIndex =
          ((2 * pi - adjustedAngle) / seg).floor() % prizes.length;

      print('Selected index: $_selectedIndex, Final index: $finalIndex');

      await _processPrize(prizes[finalIndex]);

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: const [
                Text("🎉 "),
                Expanded(
                  child: Text(
                    "Congratulations!",
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    prizes[finalIndex],
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Your Balance",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Row(
                            children: [
                              const Text("💰 ", style: TextStyle(fontSize: 18)),
                              Text(
                                "$_coins",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Text("💎 ", style: TextStyle(fontSize: 18)),
                              Text(
                                "$_gems",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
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
                  child: const Text("OK", style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        );
      }
    });
  }

  Future<void> _processPrize(String prizeLabel) async {
    // Config fayldan sovrinni topish
    final prize = GameConfig.wheelPrizes.firstWhere(
      (p) => p.label == prizeLabel,
      orElse: () => const WheelPrize(label: "Try Again", coins: 0, gems: 0),
    );

    if (prize.coins > 0) {
      await CurrencyManager.addCoins(prize.coins);
    }
    if (prize.gems > 0) {
      await CurrencyManager.addGems(prize.gems);
    }

    await _loadBalance();
  }

  double _currentTargetAngle = 0;

  Future<void> _onSpinPressed() async {
    if (_spinning) return;

    if (_freeSpinsLeft > 0) {
      await _decrementFreeSpins();
      await _spin();
      return;
    }

    if (!_canSpin) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.timer, color: Colors.white),
              const SizedBox(width: 8),
              Text("Wait $_secondsLeft seconds to spin again"),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    // Reklama tayyor emasligini tekshirish
    if (!_adManager.isRewardedReady) {
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text("⏳ Loading Ad..."),
          content: const Text("Please wait, ad is loading..."),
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

    // Rewarded reklamani ko'rsatish
    final ok = await _adManager.showRewardedAd();
    if (!ok) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text("Failed to show ad. Please try again.")),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
      return;
    }

    await _spin();
    _startCountdown();
  }

  // Shop ga o'tish
  Future<void> _navigateToShop() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ShopPage()),
    );

    // Shop dan qaytganda reklama ko'rsatish
    if (_adManager.isInterstitialReady) {
      await _adManager.showInterstitialAd();
    }

    _loadBalance();
  }

  @override
  Widget build(BuildContext context) {
    final angle = _currentTargetAngle * _anim.value;

    String buttonText;
    if (_freeSpinsLeft > 0) {
      buttonText = "🎁 SPIN FREE ($_freeSpinsLeft left)";
    } else if (!_canSpin) {
      buttonText = "⏳ WAIT $_secondsLeft seconds";
    } else {
      buttonText = _adManager.isRewardedReady
          ? "📺 WATCH AD & SPIN"
          : "⏳ Loading Ad...";
    }

    return ConnectivityWrapper(
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          title: const Text(
            "Lucky Wheel",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.shopping_bag, color: Colors.purple),
                onPressed: _navigateToShop,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            const SizedBox(height: 12),
            // Balance display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              margin: const EdgeInsets.symmetric(horizontal: 16),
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
              child: Row(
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
                  Container(width: 2, height: 50, color: Colors.white30),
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
            ),
            const SizedBox(height: 12),

            Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.rotate(
                      angle: angle,
                      child: CustomPaint(
                        size: const Size(320, 320),
                        painter: WheelPainter(prizes: prizes),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_drop_down,
                          size: 48,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: (_spinning || (!_canSpin && _freeSpinsLeft == 0))
                        ? [Colors.grey.shade400, Colors.grey.shade500]
                        : [Colors.green.shade400, Colors.green.shade600],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: (_spinning || (!_canSpin && _freeSpinsLeft == 0))
                          ? Colors.grey.shade300
                          : Colors.green.shade200,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: (_spinning || (!_canSpin && _freeSpinsLeft == 0))
                        ? null
                        : _onSpinPressed,
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Banner container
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
      ),
    );
  }
}

class WheelPainter extends CustomPainter {
  final List<String> prizes;
  WheelPainter({required this.prizes});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;

    final paint = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    final seg = (2 * pi) / prizes.length;
    double start = -pi / 2;

    final colors = [
      Colors.red.shade400,
      Colors.blue.shade400,
      Colors.green.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.pink.shade400,
      Colors.teal.shade400,
      Colors.amber.shade400,
    ];

    for (int i = 0; i < prizes.length; i++) {
      paint.color = colors[i % colors.length];

      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(rect, start, seg, true, paint);
      canvas.drawArc(rect, start, seg, true, stroke);

      final label = prizes[i];
      final angle = start + seg / 2;
      final labelPos = Offset(
        center.dx + cos(angle) * (radius * 0.62),
        center.dy + sin(angle) * (radius * 0.62),
      );

      textPainter.text = TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          shadows: [Shadow(blurRadius: 3, color: Colors.black45)],
        ),
      );
      textPainter.layout(maxWidth: 100);

      canvas.save();
      canvas.translate(labelPos.dx, labelPos.dy);
      canvas.rotate(angle + pi / 2);
      canvas.translate(-textPainter.width / 2, -textPainter.height / 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();

      start += seg;
    }

    canvas.drawCircle(center, radius * 0.15, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      radius * 0.15,
      Paint()
        ..color = Colors.purple.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
