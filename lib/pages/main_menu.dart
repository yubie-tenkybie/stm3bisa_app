import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'privacy_page.dart';
import '../webview_page.dart';
import 'panduan_page.dart';
import 'tentang_page.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  BannerAd? bannerAd;

  @override
  void initState() {
    super.initState();
    // Load AdMob banner
    bannerAd = BannerAd(
      adUnitId: "ca-app-pub-9861034855469459/9288095672", // Test Banner
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() {}),
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    );
    bannerAd!.load();
  }

  @override
  void dispose() {
    bannerAd?.dispose();
    super.dispose();
  }

  Widget menuButton(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: const Color(0xfff2f6ff),
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(icon, size: 24),
        label: Text(title, style: const TextStyle(fontSize: 18)),
        onPressed: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f6ff),
      appBar: AppBar(title: const Text("Aplikasi Ujian"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Image.asset("assets/images/logo_app.png", height: 120),
                  const SizedBox(height: 20),
                  const Text(
                    "APLIKASI UJIAN SISWA",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),
                  menuButton(
                    context,
                    Icons.menu_book,
                    "Panduan Ujian",
                    Colors.blue,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PanduanPage(),
                        ),
                      );
                    },
                  ),
                  menuButton(
                    context,
                    Icons.info,
                    "Tentang Aplikasi",
                    Colors.teal,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TentangPage(),
                        ),
                      );
                    },
                  ),
                  menuButton(
                    context,
                    Icons.privacy_tip,
                    "Kebijakan Privasi",
                    Colors.orange,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  menuButton(
                    context,
                    Icons.play_arrow,
                    "Mulai Ujian",
                    Colors.green,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const WebViewPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text("Versi 1.0", style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
          // Banner Ad di bawah halaman
          if (bannerAd != null)
            SizedBox(
              height: bannerAd!.size.height.toDouble(),
              width: bannerAd!.size.width.toDouble(),
              child: AdWidget(ad: bannerAd!),
            ),
        ],
      ),
    );
  }
}
