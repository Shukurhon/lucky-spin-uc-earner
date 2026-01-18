import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

// ============================================================================
// 📺 REKLAMA MENEJERI - Barcha reklamalarni boshqaradi
// ============================================================================
// Bu servis reklamalarni OLDINDAN yuklaydi va tezda ko'rsatadi
// ============================================================================

class AdManager {
  static final AdManager _instance = AdManager._internal();
  factory AdManager() => _instance;
  AdManager._internal();

  // ========================================
  // 🆔 REKLAMA ID LARI - Haqiqiy ID larni qo'ying
  // ========================================
  static const String bannerIdAndroid =
      "ca-app-pub-5330822727049634/2365650675";
  static const String rewardedIdAndroid =
      "ca-app-pub-5330822727049634/9733838953";
  static const String interstitialIdAndroid =
      "ca-app-pub-5330822727049634/3642255086";

  // ========================================
  // 📱 REWARDED ADS - Spin uchun
  // ========================================
  RewardedAd? _rewardedAd;
  bool _isRewardedLoading = false;

  RewardedAd? get rewardedAd => _rewardedAd;
  bool get isRewardedLoading => _isRewardedLoading;
  bool get isRewardedReady => _rewardedAd != null;

  // Rewarded reklama yuklash
  void loadRewardedAd() {
    if (_isRewardedLoading || _rewardedAd != null) return;

    _isRewardedLoading = true;
    print('📺 Loading rewarded ad...');

    RewardedAd.load(
      adUnitId: rewardedIdAndroid,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          print('✅ Rewarded ad loaded!');
          _rewardedAd = ad;
          _isRewardedLoading = false;
        },
        onAdFailedToLoad: (err) {
          print('❌ Rewarded ad failed: $err');
          _rewardedAd = null;
          _isRewardedLoading = false;

          // 3 soniyadan keyin qayta urinish
          Future.delayed(const Duration(seconds: 3), () {
            loadRewardedAd();
          });
        },
      ),
    );
  }

  // Rewarded reklamani ko'rsatish
  Future<bool> showRewardedAd() async {
    if (_rewardedAd == null) {
      print('⚠️ Rewarded ad not ready');
      return false;
    }

    bool earned = false;
    final ad = _rewardedAd!;
    _rewardedAd = null; // Darhol null qilamiz

    final completer = Completer<bool>();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        print('📺 Rewarded ad showed');
      },
      onAdDismissedFullScreenContent: (ad) {
        print('✅ Rewarded ad dismissed');
        ad.dispose();
        loadRewardedAd(); // Keyingisini darhol yuklaymiz
        completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        print('❌ Rewarded ad failed to show: $err');
        ad.dispose();
        loadRewardedAd(); // Keyingisini yuklaymiz
        completer.complete(false);
      },
    );

    await ad.show(
      onUserEarnedReward: (_, reward) {
        print('🎁 User earned reward!');
        earned = true;
      },
    );

    return completer.future;
  }

  // ========================================
  // 🎬 INTERSTITIAL ADS - Splash va Shop uchun
  // ========================================
  InterstitialAd? _interstitialAd;
  bool _isInterstitialLoading = false;

  bool get isInterstitialReady => _interstitialAd != null;

  // Interstitial reklama yuklash
  void loadInterstitialAd() {
    if (_isInterstitialLoading || _interstitialAd != null) return;

    _isInterstitialLoading = true;
    print('🎬 Loading interstitial ad...');

    InterstitialAd.load(
      adUnitId: interstitialIdAndroid,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          print('✅ Interstitial ad loaded!');
          _interstitialAd = ad;
          _isInterstitialLoading = false;
        },
        onAdFailedToLoad: (err) {
          print('❌ Interstitial ad failed: $err');
          _interstitialAd = null;
          _isInterstitialLoading = false;

          // 3 soniyadan keyin qayta urinish
          Future.delayed(const Duration(seconds: 3), () {
            loadInterstitialAd();
          });
        },
      ),
    );
  }

  // Interstitial reklamani ko'rsatish
  Future<void> showInterstitialAd() async {
    if (_interstitialAd == null) {
      print('⚠️ Interstitial ad not ready');
      return;
    }

    final ad = _interstitialAd!;
    _interstitialAd = null; // Darhol null qilamiz

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        print('🎬 Interstitial ad showed');
      },
      onAdDismissedFullScreenContent: (ad) {
        print('✅ Interstitial ad dismissed');
        ad.dispose();
        loadInterstitialAd(); // Keyingisini darhol yuklaymiz
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        print('❌ Interstitial ad failed to show: $err');
        ad.dispose();
        loadInterstitialAd(); // Keyingisini yuklaymiz
      },
    );

    await ad.show();
  }

  // ========================================
  // 📰 BANNER ADS
  // ========================================
  BannerAd createBannerAd({
    required Function(Ad) onAdLoaded,
    required Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    return BannerAd(
      size: AdSize.banner,
      adUnitId: bannerIdAndroid,
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
      request: const AdRequest(),
    );
  }

  // ========================================
  // 🚀 INITIALIZATION - Barcha reklamalarni yuklash
  // ========================================
  Future<void> initializeAds() async {
    print('🚀 Initializing ads...');

    // Bir vaqtda barcha reklamalarni yuklaymiz
    loadRewardedAd();
    loadInterstitialAd();

    print('✅ Ads initialization started');
  }

  // ========================================
  // 🧹 CLEANUP
  // ========================================
  void dispose() {
    _rewardedAd?.dispose();
    _interstitialAd?.dispose();
  }
}

// ============================================================================
// 📚 QANDAY ISHLATISH:
// ============================================================================
/*

1️⃣ MAIN.DART DA INITIALIZE QILING:
   void main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await MobileAds.instance.initialize();
     await AdManager().initializeAds(); // ✅ Bu qator
     runApp(const MyApp());
   }

2️⃣ REWARDED AD ISHLATISH (spin_home.dart):
   final adManager = AdManager();
   
   // Ko'rsatish:
   if (adManager.isRewardedReady) {
     final earned = await adManager.showRewardedAd();
     if (earned) {
       // Mukofot berish
     }
   }

3️⃣ INTERSTITIAL AD ISHLATISH:
   final adManager = AdManager();
   
   // Ko'rsatish:
   if (adManager.isInterstitialReady) {
     await adManager.showInterstitialAd();
   }

4️⃣ BANNER AD ISHLATISH:
   final adManager = AdManager();
   
   BannerAd? _banner = adManager.createBannerAd(
     onAdLoaded: (_) => setState(() => _bannerLoaded = true),
     onAdFailedToLoad: (ad, err) => ad.dispose(),
   )..load();

AFZALLIKLARI:
✅ Reklamalar oldindan yuklanadi
✅ Tez ko'rsatiladi
✅ Avtomatik qayta yuklash
✅ Bir joyda boshqarish
✅ Xotira optimizatsiyasi

*/
