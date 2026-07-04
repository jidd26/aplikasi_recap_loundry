import 'package:flutter/material.dart';
import 'dart:async'; // Buat timer
import 'dart:math'; // Buat ngacak kata-kata
import '../theme.dart';
import '../main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late String _randomQuote;

 
  final List<String> _quotes = [
    "Selamat pagi! Senyum dulu yuk sebelum mulai 😊 Semangat ya!",
    "Bismillah.. Hari ini pasti lancar. Kamu hebat! Semangat!",
    "Halo andalan! Makasih ya udah bantu di sini. Semangat kerjanya!",
    "Hari ini pasti menyenangkan! Semangat tebar senyum ke customer 😊",
    "Yuk buat customer senang hari ini dengan ramah kamu. Semangat cantik!",
    "Haii! Jangan lupa sarapan ya biar makin semangat ngasirnya 💪",
    "Fokus & Teliti ya hari ini. Kamu pasti bisa! Semangat!",
  ];

  @override
  void initState() {
    super.initState();

    // Pilih kata-kata acak saat splash muncul
    _randomQuote = _quotes[Random().nextInt(_quotes.length)];

    // Animasi logo (fade in & scale)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _controller.forward();

    // TIMER: Tahan 3 detik, lalu pindah ke Home Screen
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        // Pindah halaman dan hapus halaman splash dari stack
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose(); // Bersihin controller animasi
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Pakai warna background utama atau warna primary lu
      backgroundColor: AppColors.surfaceBackground, 
      body: SafeArea(
        child: Stack(
          children: [
            // Konten Tengah (Logo + Nama App)
            Center(
              child: ScaleTransition(
                scale: _animation,
                child: FadeTransition(
                  opacity: _animation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Placeholder Icon (Ganti IconData kalau udah punya icon permanen)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.primaryFixed.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_laundry_service_outlined, // Icon laundry
                          size: 72,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Nama Aplikasi
                      Text(
                        'Loundry Comell',
                        style: AppTheme.headlineLargeMobile.copyWith(
                          color: AppColors.primary,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'POS Kasir Laundry',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppColors.onSurfaceVariant,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Konten Bawah (Kata-kata semangat)
            Positioned(
              bottom: 40,
              left: 24,
              right: 24,
              child: FadeTransition(
                opacity: _animation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    border: Border.all(color: const Color(0xFFE5E5EA)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.wb_sunny_outlined, color: Colors.orange, size: 20),
                      const SizedBox(height: 8),
                      Text(
                        _randomQuote, // Kata-kata acak tadi nampil di sini
                        textAlign: TextAlign.center,
                        style: AppTheme.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                          height: 1.4, // Kasih jarak antar baris teks
                        ),
                      ),
                    ],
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