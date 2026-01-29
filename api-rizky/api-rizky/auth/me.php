<?php
require_once __DIR__ . "/../response.php";
require_once __DIR__ . "/../config.php";

$auth = $_SERVER["HTTP_AUTHORIZATION"] ?? "";
if (!str_starts_with($auth, "Bearer ")) json_fail("Unauthorized", 401);

$token = trim(substr($auth, 7));
$parts = explode(".", $token);
if (count($parts) !== 2) json_fail("Invalid token", 401);

$raw = base64_decode($parts[1], true);
if (!$raw) json_fail("Invalid token", 401);

list($id, $email, $ts) = explode("|", $raw);
json_ok(["id" => (int)$id, "email" => $email], "OK");
