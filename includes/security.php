<?php
declare(strict_types=1);
if (session_status() !== PHP_SESSION_ACTIVE) {
    $secure = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');
    session_set_cookie_params(['httponly'=>true,'secure'=>$secure,'samesite'=>'Lax']);
    session_start();
}
function e(?string $value): string { return htmlspecialchars($value ?? '', ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
function csrf_token(): string { if (empty($_SESSION['_csrf'])) $_SESSION['_csrf'] = bin2hex(random_bytes(32)); return $_SESSION['_csrf']; }
function csrf_field(): string { return '<input type="hidden" name="_csrf" value="'.e(csrf_token()).'">'; }
function verify_csrf(): void {
    $token = $_POST['_csrf'] ?? '';
    if (!is_string($token) || !hash_equals($_SESSION['_csrf'] ?? '', $token)) { http_response_code(419); exit('انتهت صلاحية الطلب. أعد تحميل الصفحة وحاول مجدداً.'); }
}
function redirect(string $url): void { header('Location: '.$url); exit; }
function require_admin(): void { if (empty($_SESSION['admin_id'])) redirect('login.php'); }
function admin_log(PDO $pdo, string $action, string $details=''): void {
    $q=$pdo->prepare('INSERT INTO activity_logs(admin_id,action,details) VALUES(?,?,?)');
    $q->execute([$_SESSION['admin_id'] ?? null,$action,$details]);
}
