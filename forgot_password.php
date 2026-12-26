<?php
/** Sends a link to set a new password. */
require_once __DIR__ . '/includes/bootstrap.php';
require_once __DIR__ . '/includes/NotificationSender.php';
header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    denyRequest(405, 'Invalid request method.');
}
$email = trim((string)($_POST['email'] ?? ''));
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    denyRequest(400, 'Please enter a valid email address.');
}
if (!checkRateLimit('reset ' . $_SERVER['REMOTE_ADDR'], 5, 900) || !checkRateLimit('reset ' . strtolower($email), 3, 900)) {
    denyRequest(429, 'Too many attempts. Please wait 15 minutes.');
}
$sender = new NotificationSender();
if (!$sender->canSendEmail()) {
    denyRequest(503, 'This site cannot send email yet. Please contact the administrator.');
}
$db = new Database();
$user = $db->fetchOne('SELECT id, email FROM users WHERE email = ? AND is_active = 1', [$email]);
if ($user) {
    $token = bin2hex(random_bytes(32));
    $db->update('UPDATE users SET password_reset_token = ?, reset_token_expires = DATE_ADD(NOW(), INTERVAL 1 HOUR) WHERE id = ?', [hash('sha256', $token), $user['id']]);
    $sender->sendEmail($user['email'], 'Reset your SafeSpace password',
        "Open this link to set a new password:\n\n" . appUrl() . "/reset_password.html?token=$token\n\nIt works for one hour. If you did not ask for it, you can ignore this message.");
}
// The same answer for all addresses: it must not tell who has an account
echo json_encode(['success' => true, 'message' => 'If an account has this address, a link to set a new password is on its way.']);
