<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { exit; }

date_default_timezone_set("Asia/Jakarta");


// DB kamu
define("DB_HOST", "localhost");
define("DB_NAME", "tifj4825_db_rizky");
define("DB_USER", "tifj4825_rizky");
define("DB_PASS", "R1zkyGemoy");

// token sederhana (biar aman minimal)
define("TOKEN_SALT", "ganti-dengan-random-string-yang-panjang");
