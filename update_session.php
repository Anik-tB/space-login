<?php
/** Called by open pages now and then, to know which sessions are in use. */
require_once __DIR__ . '/includes/bootstrap.php';
header('Content-Type: application/json');
$userId = requireLogin();
$db = new Database();
$db->update('UPDATE user_sessions SET last_activity = NOW() WHERE session_token = ?', [sessionKey()]);
$db->update('UPDATE user_sessions SET is_active = 0, logout_time = NOW() WHERE user_id = ? AND is_active = 1 AND login_time < DATE_SUB(NOW(), INTERVAL 24 HOUR)', [$userId]);
echo json_encode(['success' => true, 'message' => 'Session updated']);
