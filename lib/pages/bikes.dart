import 'package:flutter/material.dart';
import '../services/api.dart';
import '../models/bike.dart';
import 'bike_form.dart';


class BikesPage extends StatefulWidget {
  const BikesPage({super.key});

  @override
  State<BikesPage> createState() => _BikesPageState();
}

class _BikesPageState extends State<BikesPage> {
  final searchC = TextEditingController();
  List<Bike> all = [];
  List<Bike> filtered = [];
  Set<int> favoriteIds = {}; // id sepeda favorit

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
    searchC.addListener(_applyFilter);
  }

  @override
  void dispose() {
    searchC.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final q = searchC.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => filtered = List.from(all));
      return;
    }
    setState(() {
      filtered = all.where((b) {
        return b.name.toLowerCase().contains(q) || b.brand.toLowerCase().contains(q);
      }).toList();
    });
  }

  Future<void> _loadAll() async {
    setState(() => loading = true);
    try {
      // 1) load bikes
      final bikesRaw = await Api.getJson("/bikes/list.php");
      final bikesList = (bikesRaw["data"] as List)
          .map((e) => Bike.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      // 2) load favorites (butuh token)
      final favRaw = await Api.getAuthJson("/favorites/list.php");
      final favList = (favRaw["data"] as List).cast<dynamic>();
      final favIds = favList
          .map((e) => int.tryParse("${(e as Map)["id"]}") ?? 0)
          .where((id) => id > 0)
          .toSet();

      setState(() {
        all = bikesList;
        filtered = List.from(bikesList);
        favoriteIds = favIds;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal load: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _toggleFav(int bikeId) async {
    try {
      final res = await Api.postAuthForm("/favorites/toggle.php", {"bike_id": bikeId});
      if (res["success"] == true) {
        final isFav = res["data"]["is_favorite"] == true;
        setState(() {
          if (isFav) {
            favoriteIds.add(bikeId);
          } else {
            favoriteIds.remove(bikeId);
          }
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res["message"])));
      } else {
        throw Exception(res["message"]);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Favorite gagal: $e")));
    }
  }

  Future<void> _deleteBike(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Hapus sepeda ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus")),
        ],
      ),
    );

    if (ok != true) return;

    try {
      final res = await Api.postForm("/bikes/delete.php", {"id": id});
      if (res["success"] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res["message"])));
        _loadAll();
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
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const BikeFormPage()));
          _loadAll();
        },
        icon: const Icon(Icons.add),
        label: const Text("Tambah"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: searchC,
              decoration: InputDecoration(
                hintText: "Cari sepeda (nama/brand)...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchC.text.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => searchC.clear()),
                ),
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? const Center(child: Text("Tidak ada data"))
                : RefreshIndicator(
              onRefresh: _loadAll,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final b = filtered[i];
                  final isFav = favoriteIds.contains(b.id);

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: b.imageUrl.isNotEmpty
                                ? Image.network(b.imageUrl, width: 72, height: 72, fit: BoxFit.cover)
                                : Image.asset("assets/logo.png", width: 72, height: 72),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(b.brand),
                                const SizedBox(height: 6),
                                Text("Rp ${b.price}", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                            onPressed: () => _toggleFav(b.id),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == "edit") {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => BikeFormPage(bike: b)),
                                );
                                _loadAll();
                              } else if (v == "delete") {
                                _deleteBike(b.id);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: "edit", child: Text("Edit")),
                              PopupMenuItem(value: "delete", child: Text("Hapus")),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}
