<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$name = trim($_POST["name"] ?? "");
$brand = trim($_POST["brand"] ?? "");
$price = (int)($_POST["price"] ?? 0);
$description = trim($_POST["description"] ?? "");
$image_url = trim($_POST["image_url"] ?? "");

if ($name==="" || $brand==="" || $price<=0) json_fail("Nama, brand, price wajib diisi");

$pdo = db();
$stmt = $pdo->prepare("INSERT INTO bikes(name,brand,price,description,image_url) VALUES(?,?,?,?,?)");
$stmt->execute([$name,$brand,$price,$description,$image_url]);

json_ok([], "Berhasil menambah sepeda");
