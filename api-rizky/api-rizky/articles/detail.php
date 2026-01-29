<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$id = (int)($_GET["id"] ?? 0);
if ($id <= 0) json_fail("ID tidak valid");

$pdo = db();
$stmt = $pdo->prepare("SELECT * FROM articles WHERE id=? LIMIT 1");
$stmt->execute([$id]);
$row = $stmt->fetch();
if (!$row) json_fail("Artikel tidak ditemukan", 404);

json_ok($row, "Detail artikel");
