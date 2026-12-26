<?php
/** Login with an email address or username, and a password. */
require_once __DIR__ . '/includes/bootstrap.php';

function backToLogin(string $error): never {
    header('Location: index.html?error=' . $error);
    exit;
}

if (currentUser()) {
    header('Location: dashboard.php');
    exit;
}
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: index.html');
    exit;
}
$name = trim((string)($_POST['username'] ?? ''));
// Earlier versions cut spaces off the password before storing it
$password = trim((string)($_POST['password'] ?? ''));
if ($name === '' || $password === '') {
    backToLogin('missing');
}
$limit = 'login ' . strtolower($name) . ' ' . $_SERVER['REMOTE_ADDR'];
if (!checkRateLimit($limit, 5, 300) || !checkRateLimit('login ' . $_SERVER['REMOTE_ADDR'], 50, 300)) {
    backToLogin('limit');
}
try {
    $db = new Database();
    $user = $db->fetchOne('SELECT id, email, display_name, is_admin, status, is_active, password FROM users WHERE username = ? OR email = ? LIMIT 1', [$name, $name]);
    // Always check a password, so the time does not tell which accounts exist
    $hash = ($user['password'] ?? '') ?: '$2y$10$abcdefghijklmnopqrstuuCAjsZkOTEpR0fYzIYEXWSZJ3E9l5RLe';
    if (!password_verify($password, $hash) || !$user) {
        backToLogin('invalid');
    }
    if (loginProblem($user)) {
        backToLogin('inactive');
    }
    clearRateLimit($limit);
    if (password_needs_rehash($hash, PASSWORD_DEFAULT)) {
        $db->update('UPDATE users SET password = ? WHERE id = ?', [password_hash($password, PASSWORD_DEFAULT), $user['id']]);
    }
    loginUser($db, $user);
} catch (Exception $e) {
    error_log('Login error: ' . $e->getMessage());
    backToLogin('db');
}
header('Location: dashboard.php');
