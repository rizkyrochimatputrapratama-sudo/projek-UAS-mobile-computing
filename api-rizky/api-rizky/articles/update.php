<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$id = (int)($_POST["id"] ?? 0);
$title = trim($_POST["title"] ?? "");
$content = trim($_POST["content"] ?? "");
$image_url = trim($_POST["image_url"] ?? "");

if ($id <= 0) json_fail("ID tidak valid");
if ($title === "" || $content === "") json_fail("Title & content wajib diisi");

$pdo = db();
$stmt = $pdo->prepare("UPDATE articles SET title=?, content=?, image_url=? WHERE id=?");
$stmt->execute([$title, $content, $image_url, $id]);

json_ok([], "Berhasil update artikel");
