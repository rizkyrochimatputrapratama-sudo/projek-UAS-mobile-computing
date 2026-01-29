<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$name = trim($_POST["name"] ?? "");
$email = trim($_POST["email"] ?? "");
$password = $_POST["password"] ?? "";

if ($name === "" || $email === "" || $password === "") json_fail("Semua field wajib diisi");

$pdo = db();
$stmt = $pdo->prepare("SELECT id FROM users WHERE email=? LIMIT 1");
$stmt->execute([$email]);
if ($stmt->fetch()) json_fail("Email sudah terdaftar");

$hash = password_hash($password, PASSWORD_BCRYPT);
$stmt = $pdo->prepare("INSERT INTO users(name,email,password_hash) VALUES(?,?,?)");
$stmt->execute([$name, $email, $hash]);

json_ok([], "Register berhasil, silakan login");
