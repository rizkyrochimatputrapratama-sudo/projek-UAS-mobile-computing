import 'package:flutter/material.dart';
import 'articles.dart';
import 'bikes.dart';
import 'favorites.dart';
import 'profile.dart';
import 'about.dart';

class MainNavPage extends StatefulWidget {
  const MainNavPage({super.key});

  @override
  State<MainNavPage> createState() => _MainNavPageState();
}

class _MainNavPageState extends State<MainNavPage> {
  int idx = 0;
  bool _welcomeShown = false; // ⬅️ supaya cuma muncul sekali

  final pages = const [
    BikesPage(),
    ArticlesPage(),
    FavoritesPage(),
    AboutPage(),
    ProfilePage(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ Welcome message MUNCUL SEKALI SAAT MASUK HALAMAN INI
    if (!_welcomeShown) {
      _welcomeShown = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Selamat datang 👋"),
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Katalog Sepeda")),
      body: pages[idx],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: idx,
        onTap: (v) => setState(() => idx = v),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bike),
            label: "Bikes",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.article),
            label: "Artikel",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favorit",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info),
            label: "About",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profil",
          ),
        ],
      ),
    );
  }
}
