import 'package:flutter/material.dart';
import '../services/api.dart';
import '../services/session.dart';
import 'main_nav.dart';
import 'register.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (loading) return;
    setState(() => loading = true);

    try {
      final res = await Api.postForm("/auth/login.php", {
        "email": emailC.text.trim(),
        "password": passC.text,
      });

      if (res["success"] == true) {
        final data = res["data"];
        await Session.saveLogin(
          token: data["token"],
          name: data["user"]["name"],
          email: data["user"]["email"],
        );

        if (!mounted) return;

        // SNACKBAR
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res["message"] ?? "Login berhasil")),
        );

        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavPage()));
      } else {
        throw Exception(res["message"] ?? "Login gagal");
      }
    } catch (e) {
      if (!mounted) return;

      // MESSAGE (Dialog)
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Gagal Login"),
          content: Text(e.toString()),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK")),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // CONTAINER
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue.shade100),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Image.asset("assets/logo.png", width: 48),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text("Silakan login untuk melihat katalog sepeda.",
                        style: TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // TEXTFIELD
            TextField(
              controller: emailC,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passC,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),

            // BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : _login,
                child: Text(loading ? "Loading..." : "Login"),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage()));
              },
              child: const Text("Belum punya akun? Register"),
            ),
          ],
        ),
      ),
    );
  }
}
