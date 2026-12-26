<?php
/** Makes a user an admin, or takes it back: php scripts/create-admin.php EMAIL [--revoke]. The password is read from the keyboard. */
PHP_SAPI === 'cli' || exit(1);
require __DIR__ . '/../includes/bootstrap.php';
$email = $argv[1] ?? '';
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    exit("Usage: php scripts/create-admin.php EMAIL [--revoke]\n");
}
$db = new Database();
$user = $db->fetchOne('SELECT id FROM users WHERE email = ?', [$email]);
if (in_array('--revoke', $argv, true)) {
    exit($user && $db->update('UPDATE users SET is_admin = 0 WHERE id = ?', [$user['id']]) ? "$email is no longer an admin.\n" : "Nothing to change.\n");
}
if (!$user) {
    echo 'New password: ';
    $password = trim((string)fgets(STDIN));
    if ($problems = validatePassword($password)) {
        exit(implode(' ', $problems) . "\n");
    }
    $db->insert("INSERT INTO users (email, password, display_name, is_admin, email_verified, status, created_at) VALUES (?, ?, 'Administrator', 1, 1, 'active', NOW())",
        [$email, password_hash($password, PASSWORD_DEFAULT)]);
} else {
    $db->update('UPDATE users SET is_admin = 1 WHERE id = ?', [$user['id']]);
}
echo "$email is an admin.\n";
