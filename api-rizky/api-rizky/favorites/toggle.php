<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";
require_once __DIR__ . "/../auth/auth_guard.php";

$user_id = require_user_id();
$bike_id = (int)($_POST["bike_id"] ?? 0);
if ($bike_id <= 0) json_fail("bike_id tidak valid");

$pdo = db();

// cek bike ada
$chkBike = $pdo->prepare("SELECT id FROM bikes WHERE id=? LIMIT 1");
$chkBike->execute([$bike_id]);
if (!$chkBike->fetch()) json_fail("Sepeda tidak ditemukan", 404);

// cek sudah favorit?
$chk = $pdo->prepare("SELECT id FROM favorites WHERE user_id=? AND bike_id=? LIMIT 1");
$chk->execute([$user_id, $bike_id]);
$row = $chk->fetch();

if ($row) {
  $del = $pdo->prepare("DELETE FROM favorites WHERE user_id=? AND bike_id=?");
  $del->execute([$user_id, $bike_id]);
  json_ok(["is_favorite" => false], "Dihapus dari favorit");
} else {
  $ins = $pdo->prepare("INSERT INTO favorites(user_id, bike_id) VALUES(?,?)");
  $ins->execute([$user_id, $bike_id]);
  json_ok(["is_favorite" => true], "Ditambahkan ke favorit");
}
