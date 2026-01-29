<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$title = trim($_POST["title"] ?? "");
$content = trim($_POST["content"] ?? "");
$image_url = trim($_POST["image_url"] ?? "");

if ($title === "" || $content === "") json_fail("Title & content wajib diisi");

$pdo = db();
$stmt = $pdo->prepare("INSERT INTO articles(title, content, image_url) VALUES(?,?,?)");
$stmt->execute([$title, $content, $image_url]);

json_ok([], "Berhasil menambah artikel");
