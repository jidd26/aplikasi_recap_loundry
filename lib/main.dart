import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'theme.dart';
import 'screens/splash_screen.dart'; // Import Splash Screen yang baru dibuat
import 'screens/home_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/stock_screen.dart';
import 'screens/cash_screen.dart';
import 'services/laundry_state.dart';
import 'services/sound_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  await Hive.initFlutter();
  await LaundryState().initHive();
  runApp(const CleanRecapApp());
}


class CleanRecapApp extends StatelessWidget {
  const CleanRecapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loundry Comell',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Tampilan awal diubah ke SplashScreen
      home: const SplashScreen(), 
    );
  }
}

/// Main shell with bottom navigation matching Stitch design
/// Tabs: Recap, Sales, Stock, Cash
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SalesScreen(),
    StockScreen(),
    CashScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 👇 BACKGROUND ESTETIK DIPASANG DI SINI 👇
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFB3E5FC), // Biru awan super soft
              Color(0xFFE1F5FE), // Abu-abu keputihan
              Colors.white,      // Putih bersih
            ],
            stops: [0.0, 0.3, 0.9],
          ),
        ),
        child: SafeArea( // Biar konten ga nabrak status bar
          child: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
        ),
      ),
      // 👆 BATAS BACKGROUND 👆
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          border: Border(
            top: BorderSide(color: Color(0xFFE5E5EA), width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.receipt_long_outlined,
                  activeIcon: Icons.receipt_long,
                  label: 'Recap',
                  isActive: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                _NavItem(
                  icon: Icons.shopping_basket_outlined,
                  activeIcon: Icons.shopping_basket,
                  label: 'Sales',
                  isActive: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                _NavItem(
                  icon: Icons.inventory_2_outlined,
                  activeIcon: Icons.inventory_2,
                  label: 'Stock',
                  isActive: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                _NavItem(
                  icon: Icons.account_balance_wallet_outlined,
                  activeIcon: Icons.account_balance_wallet,
                  label: 'Cash',
                  isActive: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom bottom navigation item with active indicator
class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
      // 👇 PASANG SUARA KLIK DI SINI 👇
      SoundService.playClick();
      onTap();
    },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 24,
              color: isActive ? AppColors.primary : AppColors.outline,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.labelCaps.copyWith(
                color: isActive ? AppColors.primary : AppColors.outline,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}