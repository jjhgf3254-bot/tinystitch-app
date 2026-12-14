import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const TinyStitchApp());
}

class TinyStitchApp extends StatelessWidget {
  const TinyStitchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TinyStitch Magic',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E63),
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

// شاشة البداية (Splash Screen)
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 64,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'TinyStitch Magic',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF880E4F),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'باترونات الكروشيه والأميجورومي',
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final WebViewController _webController;
  int _selectedIndex = 0;
  int _loadingProgress = 0;
  bool _hasError = false;

  final List<String> _urls = [
    'https://tinystitchmagic.com/',
    'https://tinystitchmagic.com/collections/all',
    'https://tinystitchmagic.com/collections',
    'https://tinystitchmagic.com/cart',
  ];

  @override
  void initState() {
    super.initState();
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            setState(() {
              _loadingProgress = progress;
            });
          },
          onPageStarted: (_) {
            setState(() {
              _hasError = false;
            });
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? true) {
              setState(() {
                _hasError = true;
              });
            }
          },
          onNavigationRequest: (request) async {
            final url = request.url;
            if (url.startsWith('mailto:') ||
                url.startsWith('tel:') ||
                url.toLowerCase().contains('.pdf')) {
              final uri = Uri.parse(url);
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (e) {
                debugPrint('Could not launch $url: $e');
              }
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(_urls[0]));
  }

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index < _urls.length) {
      _webController.loadRequest(Uri.parse(_urls[index]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCounterTab = _selectedIndex == 4;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (!isCounterTab && await _webController.canGoBack()) {
          await _webController.goBack();
        } else if (_selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isCounterTab ? 'عدّاد الكروشيه' : 'TinyStitch Magic',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          leading: !isCounterTab
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () async {
                    if (await _webController.canGoBack()) {
                      await _webController.goBack();
                    }
                  },
                )
              : null,
          actions: [
            if (!isCounterTab) ...[
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  _webController.loadRequest(
                    Uri.parse('https://tinystitchmagic.com/search'),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _webController.reload(),
              ),
            ],
          ],
        ),
        body: IndexedStack(
          index: isCounterTab ? 1 : 0,
          children: [
            Stack(
              children: [
                if (_hasError)
                  _buildErrorView()
                else
                  WebViewWidget(controller: _webController),
                if (_loadingProgress < 100 && !_hasError)
                  LinearProgressIndicator(
                    value: _loadingProgress / 100.0,
                    minHeight: 3,
                  ),
              ],
            ),
            const CrochetCounterView(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          onTap: _onTabTapped,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view),
              label: 'الباترونات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.collections_bookmark_outlined),
              activeIcon: Icon(Icons.collections_bookmark),
              label: 'المجموعات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              activeIcon: Icon(Icons.shopping_cart),
              label: 'السلة',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle),
              label: 'العدّاد',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'تعذر الاتصال بالمتجر',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'يرجى التحقق من اتصال الإنترنت ثم المحاولة مرة أخرى.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() => _hasError = false);
                _webController.reload();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

class CrochetCounterView extends StatefulWidget {
  const CrochetCounterView({super.key});

  @override
  State<CrochetCounterView> createState() => _CrochetCounterViewState();
}

class _CrochetCounterViewState extends State<CrochetCounterView> {
  int _rows = 0;
  int _stitches = 0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _buildCounterCard(
            title: 'عدد الأسطر (Rows)',
            count: _rows,
            onIncrement: () => setState(() => _rows++),
            onDecrement: () => setState(() {
              if (_rows > 0) _rows--;
            }),
            onReset: () => setState(() => _rows = 0),
          ),
          const SizedBox(height: 20),
          _buildCounterCard(
            title: 'عدد الغرز (Stitches)',
            count: _stitches,
            onIncrement: () => setState(() => _stitches++),
            onDecrement: () => setState(() {
              if (_stitches > 0) _stitches--;
            }),
            onReset: () => setState(() => _stitches = 0),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterCard({
    required String title,
    required int count,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    required VoidCallback onReset,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: onReset,
                  child: const Text('تصفير'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onDecrement,
                  icon: const Icon(Icons.remove),
                  label: const Text('نقص'),
                ),
                const SizedBox(width: 20),
                FilledButton.icon(
                  onPressed: onIncrement,
                  icon: const Icon(Icons.add),
                  label: const Text('زيادة'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
