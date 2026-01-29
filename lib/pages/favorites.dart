import 'package:flutter/material.dart';
import '../services/api.dart';
import '../models/bike.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  bool loading = true;
  List<Bike> items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final raw = await Api.getAuthJson("/favorites/list.php");
      final list = (raw["data"] as List)
          .map((e) => Bike.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      setState(() => items = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal load favorites: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _toggle(int bikeId) async {
    try {
      final res =
      await Api.postAuthForm("/favorites/toggle.php", {"bike_id": bikeId});
      if (res["success"] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(res["message"])));
        _load(); // refresh list (kalau dihapus, hilang)
      } else {
        throw Exception(res["message"]);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Toggle gagal: $e")));
    }
  }

  // ✅ Konfirmasi sebelum hapus favorit
  Future<void> _confirmDelete(int bikeId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Favorit"),
        content: const Text("Yakin ingin menghapus sepedah ini dari favorit?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (ok == true) {
      _toggle(bikeId);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    if (items.isEmpty) {
      return const Center(child: Text("Belum ada favorit"));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final b = items[i];
          return Card(
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: b.imageUrl.isNotEmpty
                    ? Image.network(
                  b.imageUrl,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                )
                    : Image.asset(
                  "assets/logo.png",
                  width: 56,
                  height: 56,
                ),
              ),
              title: Text(b.name),
              subtitle: Text("${b.brand} • Rp ${b.price}"),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _confirmDelete(b.id), // ✅ pakai konfirmasi
              ),
            ),
          );
        },
      ),
    );
  }
}
