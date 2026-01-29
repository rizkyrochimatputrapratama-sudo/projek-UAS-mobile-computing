import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Image.asset("assets/logo.png", width: 56),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Katalog Sepeda", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text("Aplikasi katalog sepeda + artikel + favorit.\nFlutter + PHP + MySQL"),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Fitur:\n"
                  "- Login/Register\n"
                  "- List Sepeda + Search\n"
                  "- CRUD Sepeda\n"
                  "- Artikel + CRUD Artikel\n"
                  "- Favorite (toggle & list)\n"
                  "- SharedPreferences session\n",
            ),
          ),
        )
      ],
    );
  }
}
