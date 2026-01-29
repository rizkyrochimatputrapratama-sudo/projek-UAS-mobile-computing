<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$pdo = db(); // ✅ wajib di atas

$q = trim($_GET["q"] ?? "");

if ($q !== "") {
    $stmt = $pdo->prepare("
    SELECT id,name,brand,price,description,image_url,created_at
    FROM bikes
    WHERE name LIKE ? OR brand LIKE ?
    ORDER BY id DESC
  ");
    $like = "%$q%";
    $stmt->execute([$like, $like]);
    json_ok($stmt->fetchAll(), "List bikes (search)");
} else {
    $stmt = $pdo->query("
    SELECT id,name,brand,price,description,image_url,created_at
    FROM bikes
    ORDER BY id DESC
  ");
    json_ok($stmt->fetchAll(), "List bikes");
}
