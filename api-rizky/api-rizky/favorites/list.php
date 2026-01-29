<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";
require_once __DIR__ . "/../auth/auth_guard.php";

$user_id = require_user_id();

$pdo = db();
$sql = "
  SELECT
    f.id as favorite_id,
    f.created_at as favorited_at,
    b.id,
    b.name,
    b.brand,
    b.price,
    b.description,
    b.image_url,
    b.created_at
  FROM favorites f
  JOIN bikes b ON b.id = f.bike_id
  WHERE f.user_id = ?
  ORDER BY f.id DESC
";
$stmt = $pdo->prepare($sql);
$stmt->execute([$user_id]);

json_ok($stmt->fetchAll(), "List favorites");
