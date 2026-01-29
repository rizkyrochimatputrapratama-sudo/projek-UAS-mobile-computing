<?php
function json_ok($data = [], $message = "OK") {
  echo json_encode(["success" => true, "message" => $message, "data" => $data]);
  exit;
}
function json_fail($message = "FAILED", $code = 400) {
  http_response_code($code);
  echo json_encode(["success" => false, "message" => $message]);
  exit;
}
