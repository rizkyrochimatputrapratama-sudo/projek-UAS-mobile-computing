<?php
require_once __DIR__ . "/../db.php";
require_once __DIR__ . "/../response.php";

$pdo = db();
$q = $pdo->query("SELECT id,title,content,image_url,created_at FROM articles ORDER BY id DESC");
json_ok($q->fetchAll(), "List articles");
