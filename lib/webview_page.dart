import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:stm3bisa/pages/main_menu.dart';

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late InAppWebViewController webViewController;
  late PullToRefreshController pullToRefreshController;
  late StreamSubscription<ConnectivityResult> connection;

  bool isLoading = true;
  bool hasInternet = true;
  bool hasError = false;
  bool showAd = true; // Banner Ad default muncul di luar domain student
  bool allowBack = true; // Back HP default aktif di luar domain student
  bool showLogout = false; // Logout default hilang di luar domain student
  double progress = 0;
  DateTime? lastBackPress;
  BannerAd? bannerAd;

  final String loginUrl = "https://ujianstm.tenkybie.my.id/student/";
  final String mainUrl = "https://ujianstm.tenkybie.my.id/student/";

  @override
  void initState() {
    super.initState();

    MobileAds.instance.initialize();
    loadBannerAd();

    pullToRefreshController = PullToRefreshController(
      options: PullToRefreshOptions(color: Colors.blue),
      onRefresh: () async {
        if (!hasInternet) {
          pullToRefreshController.endRefreshing();
          return;
        }
        setState(() => hasError = false);
        webViewController.reload();
      },
    );

    connection = Connectivity().onConnectivityChanged.listen((result) {
      if (result == ConnectivityResult.none) {
        setState(() {
          hasInternet = false;
          hasError = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("❌ Tidak ada koneksi internet"),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        if (!hasInternet) {
          setState(() {
            hasInternet = true;
            hasError = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✅ Internet terhubung kembali"),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          webViewController.reload();
        }
      }
    });
  }

  void loadBannerAd() {
    bannerAd = BannerAd(
      adUnitId: "ca-app-pub-9861034855469459/9288095672",
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() {}),
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    );
    bannerAd!.load();
  }

  Future<bool> _onBackPressed() async {
    if (!allowBack) return false; // jika back nonaktif
    if (await webViewController.canGoBack()) {
      webViewController.goBack();
      return false;
    }
    final now = DateTime.now();
    if (lastBackPress == null ||
        now.difference(lastBackPress!) > const Duration(seconds: 2)) {
      lastBackPress = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Tekan BACK sekali lagi untuk keluar"),
          duration: Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  void _goToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainMenu()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    connection.cancel();
    bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onBackPressed,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset("assets/images/logo_app.png", height: 28),
              const SizedBox(width: 8),
              const Text("Aplikasi Ujian Siswa"),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: progress < 1
                ? LinearProgressIndicator(value: progress)
                : const SizedBox(),
          ),
          actions: showLogout
              ? [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: _goToLogin,
                    tooltip: "Kembali ke Login",
                  ),
                ]
              : null,
        ),
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      if (!allowBack)
                        return; // matikan refresh di halaman student
                      if (!hasInternet) {
                        pullToRefreshController.endRefreshing();
                        return;
                      }
                      setState(() => hasError = false);
                      webViewController.reload();
                    },
                    child: InAppWebView(
                      initialUrlRequest: URLRequest(url: WebUri(mainUrl)),
                      pullToRefreshController: pullToRefreshController,
                      onWebViewCreated: (controller) {
                        webViewController = controller;
                      },
                      onLoadStart: (controller, url) {
                        setState(() {
                          isLoading = true;

                          if (!url.toString().contains("student")) {
                            showAd = false;
                            allowBack = false;
                            showLogout = true;
                          } else {
                            showAd = true;
                            allowBack = true;
                            showLogout = false;
                          }

                          hasError = false; // reset error saat memulai load
                        });
                      },
                      onLoadStop: (controller, url) async {
                        setState(() => isLoading = false);
                        pullToRefreshController.endRefreshing();
                      },
                      onProgressChanged: (controller, prog) {
                        setState(() => progress = prog / 100);
                      },
                      onLoadError: (controller, url, code, message) {
                        setState(() {
                          hasError = true; // tampilkan overlay
                          isLoading = false;
                          pullToRefreshController.endRefreshing();
                        });
                      },
                      onLoadHttpError:
                          (controller, url, statusCode, description) {
                            setState(() {
                              hasError = true; // tampilkan overlay
                              isLoading = false;
                              pullToRefreshController.endRefreshing();
                            });
                          },
                    ),
                  ),
                ),
                if (showAd && bannerAd != null)
                  SizedBox(
                    height: bannerAd!.size.height.toDouble(),
                    width: bannerAd!.size.width.toDouble(),
                    child: AdWidget(ad: bannerAd!),
                  ),
              ],
            ),

            if (hasError || !hasInternet)
              Container(
                color: Colors.white.withOpacity(0.95),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, size: 50, color: Colors.red),
                    const SizedBox(height: 8),
                    const Text(
                      "❌ Tidak ada koneksi internet",
                      style: TextStyle(fontSize: 18, color: Colors.red),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          hasError = false;
                        });
                        webViewController.reload();
                      },
                      child: const Text("Coba Kembali"),
                    ),
                  ],
                ),
              ),

            if (isLoading) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
