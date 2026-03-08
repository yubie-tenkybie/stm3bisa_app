import 'dart:async';
import 'package:flutter/material.dart';
import 'package:stm3bisa/pages/main_menu.dart';
// import 'package:stm3bisa/webview_page.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
// import 'package:flutter_windowmanager/flutter_windowmanager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainMenu()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;

    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: orientation == Orientation.portrait
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/images/logo_app.png", height: 120),

                  const SizedBox(height: 20),

                  const Text(
                    "Aplikasi Ujian Siswa",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/images/logo_app.png", height: 100),

                  const SizedBox(width: 20),

                  const Text(
                    "Aplikasi Ujian Siswa",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// class WebPage extends StatefulWidget {
//   const WebPage({super.key});

//   @override
//   State<WebPage> createState() => const();
// }

// class _WebPageState extends State<WebPage> {
//   late final WebViewController controller;

//   bool isLoading = true;
//   bool hasInternet = true;

//   DateTime? lastBackPress;

//   late StreamSubscription<ConnectivityResult> connection;

//   final String url = "https://ujianstm.tenkybie.my.id/student/";

//   @override
//   void initState() {
//     super.initState();

//     controller = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onPageStarted: (url) {
//             setState(() => isLoading = true);
//           },

//           onPageFinished: (url) {
//             setState(() => isLoading = false);
//           },
//         ),
//       )
//       ..loadRequest(Uri.parse(url));

//     connection = Connectivity().onConnectivityChanged.listen((result) {
//       if (result == ConnectivityResult.none) {
//         setState(() => hasInternet = false);
//       } else {
//         if (!hasInternet) {
//           setState(() => hasInternet = true);
//           controller.reload();
//         }
//       }
//     });
//   }

//   @override
//   void dispose() {
//     connection.cancel();
//     super.dispose();
//   }

//   Future<bool> onBackPressed() async {
//     if (await controller.canGoBack()) {
//       controller.goBack();
//       return false;
//     }

//     final now = DateTime.now();

//     if (lastBackPress == null ||
//         now.difference(lastBackPress!) > const Duration(seconds: 2)) {
//       lastBackPress = now;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Tekan BACK sekali lagi untuk keluar")),
//       );

//       return false;
//     }

//     return true;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final orientation = MediaQuery.of(context).orientation;

//     if (orientation == Orientation.landscape) {
//       SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//     } else {
//       SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//     }

//     return WillPopScope(
//       onWillPop: onBackPressed,

//       child: Scaffold(
//         appBar: AppBar(
//           centerTitle: true,

//           title: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Image.asset("assets/images/logo_app.png", height: 28),

//               const SizedBox(width: 8),

//               const Text("Aplikasi Ujian Siswa"),
//             ],
//           ),

//           actions: [
//             IconButton(
//               icon: const Icon(Icons.refresh),
//               onPressed: () {
//                 controller.reload();
//               },
//             ),
//           ],
//         ),

//         body: SafeArea(
//           child: Column(
//             children: [
//               // AppBar sudah ada di Scaffold, jadi WebView bisa langsung expand
//               Expanded(
//                 child: Stack(
//                   children: [
//                     // WebView mengisi semua ruang
//                     WebViewWidget(controller: controller),

//                     // Loading indicator di tengah
//                     if (isLoading)
//                       const Center(child: CircularProgressIndicator()),

//                     // Overlay jika tidak ada internet
//                     if (!hasInternet)
//                       Container(
//                         color: Colors.white,
//                         alignment: Alignment.center,
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Icon(
//                               Icons.wifi_off,
//                               size: 60,
//                               color: Colors.red,
//                             ),
//                             const SizedBox(height: 10),
//                             const Text(
//                               "Tidak ada koneksi internet",
//                               style: TextStyle(fontSize: 18, color: Colors.red),
//                             ),
//                             const SizedBox(height: 15),
//                             ElevatedButton(
//                               onPressed: () => controller.reload(),
//                               child: const Text("Coba Lagi"),
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
