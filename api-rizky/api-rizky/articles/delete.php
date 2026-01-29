<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$id = (int)($_POST["id"] ?? 0);
if ($id <= 0) json_fail("ID tidak valid");

$pdo = db();
$stmt = $pdo->prepare("DELETE FROM articles WHERE id=?");
$stmt->execute([$id]);

json_ok([], "Berhasil hapus artikel");
