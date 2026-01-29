<?php
require_once __DIR__ . "/../config.php";
require_once __DIR__ . "/../response.php";

/**
 * PHP 7 compatibility: polyfill for str_starts_with
 */
if (!function_exists('str_starts_with')) {
  function str_starts_with($haystack, $needle) {
    return $needle === '' || strpos($haystack, $needle) === 0;
  }
}

function get_bearer_token() {
  $auth = $_SERVER["HTTP_AUTHORIZATION"] ?? "";

  // kadang token masuk di sini pada beberapa hosting/apache
  if ($auth === "" && isset($_SERVER["REDIRECT_HTTP_AUTHORIZATION"])) {
    $auth = $_SERVER["REDIRECT_HTTP_AUTHORIZATION"];
  }

  if (!$auth) return null;
  if (!str_starts_with($auth, "Bearer ")) return null;

  return trim(substr($auth, 7));
}

function require_user_id() {
  $token = get_bearer_token();
  if (!$token) json_fail("Unauthorized", 401);

  $parts = explode(".", $token);
  if (count($parts) !== 2) json_fail("Invalid token", 401);

  $raw = base64_decode($parts[1], true);
  if (!$raw) json_fail("Invalid token", 401);

  $rawParts = explode("|", $raw);
  if (count($rawParts) < 3) json_fail("Invalid token", 401);

  $user_id = (int)$rawParts[0];
  if ($user_id <= 0) json_fail("Invalid token", 401);

  return $user_id;
}
