import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api.dart';
import '../models/bike.dart';

class BikeFormPage extends StatefulWidget {
  final Bike? bike; // null = create, ada = edit
  const BikeFormPage({super.key, this.bike});

  @override
  State<BikeFormPage> createState() => _BikeFormPageState();
}

class _BikeFormPageState extends State<BikeFormPage> {
  final nameC = TextEditingController();
  final brandC = TextEditingController();
  final priceC = TextEditingController();
  final descC = TextEditingController();
  final imgC = TextEditingController();
  bool loading = false;

  bool get isEdit => widget.bike != null;

  // ✅ banner welcome state
  bool _showWelcome = true;
  Timer? _welcomeTimer;

  @override
  void initState() {
    super.initState();

    // ✅ PASTI tampil (karena bagian dari widget halaman)
    _welcomeTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _showWelcome = false);
    });

    final b = widget.bike;
    if (b != null) {
      nameC.text = b.name;
      brandC.text = b.brand;
      priceC.text = b.price.toString();
      descC.text = b.description;
      imgC.text = b.imageUrl;
    }
  }

  @override
  void dispose() {
    _welcomeTimer?.cancel();
    nameC.dispose();
    brandC.dispose();
    priceC.dispose();
    descC.dispose();
    imgC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (loading) return;
    setState(() => loading = true);

    try {
      final data = {
        "name": nameC.text.trim(),
        "brand": brandC.text.trim(),
        "price": int.tryParse(priceC.text.trim()) ?? 0,
        "description": descC.text.trim(),
        "image_url": imgC.text.trim(),
      };

      Map<String, dynamic> res;
      if (isEdit) {
        res = await Api.postForm("/bikes/update.php", {"id": widget.bike!.id, ...data});
      } else {
        res = await Api.postForm("/bikes/create.php", data);
      }

      if (!mounted) return;

      if (res["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res["message"])),
        );
        Navigator.pop(context);
      } else {
        throw Exception(res["message"]);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Sepeda" : "Tambah Sepeda")),

      // ✅ body dibungkus Stack, form tidak berubah
      body: Stack(
        children: [
          // === FORM ASLI KAMU (tidak diubah) ===
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(controller: nameC, decoration: const InputDecoration(labelText: "Nama")),
              const SizedBox(height: 10),
              TextField(controller: brandC, decoration: const InputDecoration(labelText: "Brand")),
              const SizedBox(height: 10),
              TextField(
                controller: priceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Harga"),
              ),
              const SizedBox(height: 10),
              TextField(controller: imgC, decoration: const InputDecoration(labelText: "Image URL (opsional)")),
              const SizedBox(height: 10),
              TextField(
                controller: descC,
                minLines: 3,
                maxLines: null,
                decoration: const InputDecoration(labelText: "Deskripsi"),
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

          // === BANNER "Selamat datang" (tidak menggeser layout) ===
          if (_showWelcome)
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: IgnorePointer(
                ignoring: true, // ✅ tidak mengganggu klik/scroll user
                child: AnimatedOpacity(
                  opacity: _showWelcome ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "Selamat datang 👋",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
