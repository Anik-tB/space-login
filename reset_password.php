<?php
/** Sets a new password with the link from forgot_password.php. */
require_once __DIR__ . '/includes/bootstrap.php';
header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    denyRequest(405, 'Invalid request method.');
}
if (!checkRateLimit('new-password ' . $_SERVER['REMOTE_ADDR'], 10, 900)) {
    denyRequest(429, 'Too many attempts. Please wait 15 minutes.');
}
$password = trim((string)($_POST['password'] ?? ''));
if ($problems = validatePassword($password)) {
    denyRequest(400, implode(' ', $problems));
}
if ($password !== trim((string)($_POST['confirm_password'] ?? ''))) {
    denyRequest(400, 'Passwords do not match.');
}
$db = new Database();
$user = $db->fetchOne('SELECT id FROM users WHERE password_reset_token = ? AND reset_token_expires > NOW()', [hash('sha256', (string)($_POST['token'] ?? ''))]);
if (!$user) {
    denyRequest(400, 'This link is invalid or has expired. Please ask for a new one.');
}
$db->update('UPDATE users SET password = ?, password_reset_token = NULL, reset_token_expires = NULL WHERE id = ?', [password_hash($password, PASSWORD_DEFAULT), $user['id']]);
endSessions($db, (int)$user['id'], false);
echo json_encode(['success' => true, 'message' => 'Password changed. You can log in now.']);
