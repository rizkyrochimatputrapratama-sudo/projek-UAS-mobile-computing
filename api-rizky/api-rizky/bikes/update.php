<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$id = (int)($_POST["id"] ?? 0);
$name = trim($_POST["name"] ?? "");
$brand = trim($_POST["brand"] ?? "");
$price = (int)($_POST["price"] ?? 0);
$description = trim($_POST["description"] ?? "");
$image_url = trim($_POST["image_url"] ?? "");

if ($id<=0) json_fail("ID tidak valid");
if ($name==="" || $brand==="" || $price<=0) json_fail("Nama, brand, price wajib diisi");

$pdo = db();
$stmt = $pdo->prepare("UPDATE bikes SET name=?,brand=?,price=?,description=?,image_url=? WHERE id=?");
$stmt->execute([$name,$brand,$price,$description,$image_url,$id]);

json_ok([], "Berhasil update sepeda");
