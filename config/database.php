<?php
declare(strict_types=1);
// Set these environment variables on hosting; use XAMPP defaults locally.
$hostEnv = getenv('DB_HOST');
$dbEnv = getenv('DB_NAME');
$userEnv = getenv('DB_USER');
$passEnv = getenv('DB_PASS');
if ((getenv('APP_ENV') ?: '') === 'production' && (!$hostEnv || !$dbEnv || !$userEnv || $passEnv === false || $passEnv === '')) {
    http_response_code(503);
    exit('بيانات قاعدة البيانات غير مضبوطة على بيئة الإنتاج.');
}
$host = $hostEnv ?: '127.0.0.1';
$db   = $dbEnv ?: 'waleed_store';
$user = $userEnv ?: 'root';
$pass = $passEnv !== false ? $passEnv : '';
$charset = 'utf8mb4';
$dsn = "mysql:host={$host};dbname={$db};charset={$charset}";
try {
    $pdo = new PDO($dsn, $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
} catch (PDOException $e) {
    http_response_code(503);
    exit('تعذر الاتصال بقاعدة البيانات. تحقق من إعدادات التثبيت.');
}
