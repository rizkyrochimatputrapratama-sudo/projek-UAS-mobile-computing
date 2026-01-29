import 'package:flutter/material.dart';
import '../services/api.dart';
import '../models/article.dart';
import 'article_form.dart';


class ArticlesPage extends StatefulWidget {
  const ArticlesPage({super.key});

  @override
  State<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends State<ArticlesPage> {
  List<Article> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final raw = await Api.getJson("/articles/list.php");
      final list = (raw["data"] as List)
          .map((e) => Article.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      setState(() => items = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal load artikel: $e")));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _delete(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Hapus artikel ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus")),
        ],
      ),
    );
    if (ok != true) return;

    try {
      final res = await Api.postForm("/articles/delete.php", {"id": id});
      if (res["success"] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res["message"])));
        _load();
      } else {
        throw Exception(res["message"]);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hapus gagal: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const ArticleFormPage()));
          _load();
        },
        icon: const Icon(Icons.add),
        label: const Text("Tambah"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final a = items[i];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(a.title,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (v) async {
                            if (v == "edit") {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => ArticleFormPage(article: a)),
                              );
                              _load();
                            } else if (v == "delete") {
                              _delete(a.id);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: "edit", child: Text("Edit")),
                            PopupMenuItem(value: "delete", child: Text("Hapus")),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (a.imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(a.imageUrl, height: 160, width: double.infinity, fit: BoxFit.cover),
                      ),
                    const SizedBox(height: 8),
                    Text(a.content.length > 120 ? "${a.content.substring(0, 120)}..." : a.content),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
