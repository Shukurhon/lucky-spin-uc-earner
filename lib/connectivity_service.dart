import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

// ============================================================================
// 🌐 INTERNET ULANISHINI TEKSHIRISH SERVISI
// ============================================================================
// Bu servis barcha sahifalarda internet bor-yo'qligini kuzatadi
// ============================================================================

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isConnected = true;
  bool get isConnected => _isConnected;

  // Internet holatini kuzatish uchun Stream
  final StreamController<bool> _connectivityController =
      StreamController<bool>.broadcast();

  Stream<bool> get connectivityStream => _connectivityController.stream;

  // Servisni boshlash
  Future<void> initialize() async {
    // Hozirgi holatni tekshirish
    final result = await _connectivity.checkConnectivity();
    _updateConnectionStatus(result);

    // O'zgarishlarni kuzatish
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      _updateConnectionStatus(result);
    });
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    // Agar biror bir ulanish turi mavjud bo'lsa, internet bor deb hisoblaymiz
    final hasConnection = result.any(
      (element) =>
          element == ConnectivityResult.mobile ||
          element == ConnectivityResult.wifi ||
          element == ConnectivityResult.ethernet,
    );

    if (_isConnected != hasConnection) {
      _isConnected = hasConnection;
      _connectivityController.add(_isConnected);
      print('📡 Internet: ${_isConnected ? "Connected ✅" : "Disconnected ❌"}');
    }
  }

  // Servisni to'xtatish
  void dispose() {
    _subscription?.cancel();
    _connectivityController.close();
  }
}

// ============================================================================
// 🎨 INTERNET YO'Q EKRANI
// ============================================================================

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.red.shade400,
              Colors.red.shade600,
              Colors.red.shade800,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animatsiyali icon
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0.8, end: 1.2),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeInOut,
                builder: (context, double scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: const Icon(
                      Icons.wifi_off_rounded,
                      size: 120,
                      color: Colors.white,
                    ),
                  );
                },
                onEnd: () {
                  // Animatsiyani qayta boshlash uchun
                },
              ),

              const SizedBox(height: 40),

              const Text(
                "No Internet Connection",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "Please check your internet connection\nand try again",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 60),

              // Loading indicator
              const SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 4,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "Waiting for connection...",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 🔧 CONNECTIVITY WRAPPER - Barcha sahifalarda ishlatish uchun
// ============================================================================

class ConnectivityWrapper extends StatefulWidget {
  final Widget child;

  const ConnectivityWrapper({super.key, required this.child});

  @override
  State<ConnectivityWrapper> createState() => _ConnectivityWrapperState();
}

class _ConnectivityWrapperState extends State<ConnectivityWrapper> {
  final ConnectivityService _connectivityService = ConnectivityService();
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _isConnected = _connectivityService.isConnected;

    // Internet holatini kuzatish
    _connectivityService.connectivityStream.listen((isConnected) {
      if (mounted) {
        setState(() {
          _isConnected = isConnected;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isConnected ? widget.child : const NoInternetScreen();
  }
}

// ============================================================================
// 📚 QANDAY ISHLATISH:
// ============================================================================
/*

1️⃣ PUBSPEC.YAML GA QO'SHING:
   dependencies:
     connectivity_plus: ^6.0.5

2️⃣ MAIN.DART DA INITIALIZE QILING:
   void main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await ConnectivityService().initialize();
     runApp(const MyApp());
   }

3️⃣ HAR BIR SAHIFANI O'RANG:
   
   // OLDINGI:
   class SpinHome extends StatefulWidget {
     ...
   }
   
   // YANGI:
   class SpinHome extends StatefulWidget {
     ...
   }
   
   // Build metodida:
   @override
   Widget build(BuildContext context) {
     return ConnectivityWrapper(
       child: Scaffold(
         // ... sizning kodingiz
       ),
     );
   }

4️⃣ YOKI BUTUN ILOVANI O'RANG:
   
   return MaterialApp(
     home: ConnectivityWrapper(
       child: SplashScreen(),
     ),
   );

*/
