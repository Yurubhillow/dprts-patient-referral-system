<?php
/**
 * Database connection settings.
 * Change these values to match your XAMPP / server setup.
 */
define('DB_HOST', getenv('DB_HOST') ?: 'localhost');
define('DB_USER', getenv('DB_USER') ?: 'root');
define('DB_PASS', getenv('DB_PASS') !== false ? getenv('DB_PASS') : '');
define('DB_NAME', getenv('DB_NAME') ?: 'drts_db');

define('APP_NAME', 'Digital Patient Referral and Transfer System');
define('APP_SHORT', 'DPRTS');
define('SESSION_TIMEOUT', 1800); // 30 minutes of inactivity

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

try {
    $conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
    $conn->set_charset('utf8mb4');
    $conn->query("SET time_zone = '+03:00'"); // East Africa Time
} catch (mysqli_sql_exception $e) {
    http_response_code(500);
    die('<h2 style="font-family:sans-serif;color:#b91c1c">Database connection failed.</h2>'
      . '<p style="font-family:sans-serif">Make sure MySQL is running in XAMPP and that the database <b>'
      . DB_NAME . '</b> has been imported from <code>database/drts_db.sql</code>.</p>');
}
