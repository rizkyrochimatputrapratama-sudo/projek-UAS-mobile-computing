<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";
require_once __DIR__ . "/../config.php";

$email = trim($_POST["email"] ?? "");
$password = $_POST["password"] ?? "";
if ($email === "" || $password === "") json_fail("Email & password wajib diisi");

$pdo = db();
$stmt = $pdo->prepare("SELECT id,name,email,password_hash FROM users WHERE email=? LIMIT 1");
$stmt->execute([$email]);
$user = $stmt->fetch();
if (!$user) json_fail("Akun tidak ditemukan", 401);

if (!password_verify($password, $user["password_hash"])) json_fail("Password salah", 401);

// token sederhana (untuk demo tugas)
$token_raw = $user["id"] . "|" . $user["email"] . "|" . time();
$token = base64_encode(hash_hmac("sha256", $token_raw, TOKEN_SALT, true)) . "." . base64_encode($token_raw);

json_ok([
  "token" => $token,
  "user" => ["id" => $user["id"], "name" => $user["name"], "email" => $user["email"]]
], "Login berhasil");
