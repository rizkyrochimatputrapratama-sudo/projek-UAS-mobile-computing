import 'package:flutter/material.dart';
import '../services/api.dart';

/// ====== PAKAI INI SEBAGAI HALAMAN AWAL ======
/// MaterialApp(
///   home: const AuthGate(),
/// )
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginPage();
  }
}

/// ================== LOGIN PAGE ==================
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

  bool _isGmail(String email) {
    final e = email.trim().toLowerCase();
    final basicEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return basicEmail.hasMatch(e) && e.endsWith('@gmail.com');
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _login() async {
    if (loading) return;

    final email = emailC.text.trim();
    final pass = passC.text;

    if (email.isEmpty) return _toast("Email wajib diisi");
    if (!_isGmail(email)) return _toast("Login hanya untuk email @gmail.com");
    if (pass.isEmpty) return _toast("Password wajib diisi");

    setState(() => loading = true);

    try {
      final res = await Api.postForm("/auth/login.php", {
        "email": email.toLowerCase(),
        "password": pass,
      });

      if (!mounted) return;

      if (res["success"] == true) {
        _toast(res["message"] ?? "Login berhasil");

        // TODO: arahkan ke halaman utama app kamu
        // contoh:
        // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
      } else {
        _toast(res["message"] ?? "Login gagal");
      }
    } catch (e) {
      if (!mounted) return;
      _toast("Login gagal: $e");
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
            TextField(
              controller: emailC,
              decoration: const InputDecoration(
                labelText: "Email (wajib @gmail.com)",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passC,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => loading ? null : _login(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : _login,
                child: Text(loading ? "Loading..." : "Login"),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Belum punya akun? "),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterPage()),
                    );
                  },
                  child: const Text("Register"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ================== REGISTER PAGE ==================
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  bool _isGmail(String email) {
    final e = email.trim().toLowerCase();
    final basicEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return basicEmail.hasMatch(e) && e.endsWith('@gmail.com');
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _register() async {
    if (loading) return;

    final name = nameC.text.trim();
    final email = emailC.text.trim();
    final pass = passC.text;

    if (name.isEmpty) return _toast("Nama wajib diisi");
    if (email.isEmpty) return _toast("Email wajib diisi");
    if (!_isGmail(email)) return _toast("Hanya email @gmail.com yang diperbolehkan");
    if (pass.isEmpty) return _toast("Password wajib diisi");
    if (pass.length < 6) return _toast("Password minimal 6 karakter");

    setState(() => loading = true);

    try {
      final res = await Api.postForm("/auth/register.php", {
        "name": name,
        "email": email.toLowerCase(),
        "password": pass,
      });

      if (!mounted) return;

      if (res["success"] == true) {
        _toast(res["message"] ?? "Register berhasil");
        Navigator.pop(context); // balik ke login
      } else {
        _toast(res["message"] ?? "Register gagal");
      }
    } catch (e) {
      if (!mounted) return;
      _toast("Register gagal: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(
                labelText: "Nama",
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailC,
              decoration: const InputDecoration(
                labelText: "Email (wajib @gmail.com)",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passC,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => loading ? null : _register(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : _register,
                child: Text(loading ? "Loading..." : "Register"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
