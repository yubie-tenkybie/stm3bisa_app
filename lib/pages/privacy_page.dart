import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});

  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {
  late InAppWebViewController webViewController;
  late PullToRefreshController pullToRefreshController;
  late StreamSubscription<ConnectivityResult> connection;

  bool isLoading = true;
  bool hasInternet = true;
  bool hasError = false; // <-- track error
  double progress = 0;
  DateTime? lastBackPress;

  BannerAd? bannerAd;
  bool showAd = true;

  final String mainUrl =
      "https://tenkybie.my.id/COPYRIGHT/Privacy_Policy_STM3BISA.html";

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
        hasError = false; // reset error
        webViewController.reload();
      },
    );

    connection = Connectivity().onConnectivityChanged.listen((result) {
      if (result == ConnectivityResult.none) {
        setState(() {
          hasInternet = false;
          hasError = true; // treat as error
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
    if (!hasError && await webViewController.canGoBack()) {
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

  @override
  void dispose() {
    bannerAd?.dispose();
    connection.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onBackPressed,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Aplikasi Ujian Siswa"),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: progress < 1
                ? LinearProgressIndicator(value: progress)
                : const SizedBox(),
          ),
        ),
        body: Stack(
          children: [
            // hanya tampilkan WebView jika tidak ada error
            if (!hasError)
              Column(
                children: [
                  Expanded(
                    child: InAppWebView(
                      initialUrlRequest: URLRequest(url: WebUri(mainUrl)),
                      pullToRefreshController: pullToRefreshController,
                      onWebViewCreated: (controller) {
                        webViewController = controller;
                      },
                      onLoadStart: (controller, url) {
                        setState(() {
                          isLoading = true;
                          hasError = false;
                        });
                      },
                      onLoadStop: (controller, url) {
                        setState(() {
                          isLoading = false;
                        });
                        pullToRefreshController.endRefreshing();
                      },
                      onLoadError: (controller, url, code, message) {
                        setState(() {
                          hasError = true;
                          isLoading = false;
                        });
                        pullToRefreshController.endRefreshing();
                      },
                      onLoadHttpError:
                          (controller, url, statusCode, description) {
                            setState(() {
                              hasError = true;
                              isLoading = false;
                            });
                            pullToRefreshController.endRefreshing();
                          },
                      onProgressChanged: (controller, progressValue) {
                        setState(() {
                          progress = progressValue / 100;
                        });
                      },
                    ),
                  ),
                  if (bannerAd != null)
                    SizedBox(
                      height: bannerAd!.size.height.toDouble(),
                      width: bannerAd!.size.width.toDouble(),
                      child: AdWidget(ad: bannerAd!),
                    ),
                ],
              ),

            // overlay saat error / offline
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
                          hasError = false; // reset error
                        });
                        webViewController.reload();
                      },
                      child: const Text("Coba Kembali"),
                    ),
                  ],
                ),
              ),

            if (isLoading && !hasError)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
