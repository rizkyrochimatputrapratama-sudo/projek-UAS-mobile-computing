import 'package:flutter/material.dart';
import '../services/api.dart';
import '../models/article.dart';

class ArticleFormPage extends StatefulWidget {
  final Article? article;
  const ArticleFormPage({super.key, this.article});

  @override
  State<ArticleFormPage> createState() => _ArticleFormPageState();
}

class _ArticleFormPageState extends State<ArticleFormPage> {
  final titleC = TextEditingController();
  final contentC = TextEditingController();
  final imgC = TextEditingController();
  bool loading = false;

  bool get isEdit => widget.article != null;

  @override
  void initState() {
    super.initState();
    final a = widget.article;
    if (a != null) {
      titleC.text = a.title;
      contentC.text = a.content;
      imgC.text = a.imageUrl;
    }
  }

  @override
  void dispose() {
    titleC.dispose();
    contentC.dispose();
    imgC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (loading) return;
    setState(() => loading = true);

    try {
      final data = {
        "title": titleC.text.trim(),
        "content": contentC.text.trim(),
        "image_url": imgC.text.trim(),
      };

      Map<String, dynamic> res;
      if (isEdit) {
        res = await Api.postForm("/articles/update.php", {"id": widget.article!.id, ...data});
      } else {
        res = await Api.postForm("/articles/create.php", data);
      }

      if (!mounted) return;

      if (res["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res["message"])));
        Navigator.pop(context);
      } else {
        throw Exception(res["message"]);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Artikel" : "Tambah Artikel")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: titleC, decoration: const InputDecoration(labelText: "Judul")),
          const SizedBox(height: 10),
          TextField(controller: imgC, decoration: const InputDecoration(labelText: "Image URL (opsional)")),
          const SizedBox(height: 10),
          TextField(
            controller: contentC,
            minLines: 5,
            maxLines: null,
            decoration: const InputDecoration(labelText: "Konten"),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: loading ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(loading ? "Menyimpan..." : "Simpan"),
            ),
          ),
        ],
      ),
    );
  }
}
