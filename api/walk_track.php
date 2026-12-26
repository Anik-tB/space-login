<?php
/** What the people with the link to a walk may see. The token is the key, no login is needed. */
require_once __DIR__ . '/../includes/bootstrap.php';
require_once __DIR__ . '/../includes/walks.php';
header('Content-Type: application/json');
header('Cache-Control: no-store');

$db = new Database();
$token = (string)($_GET['token'] ?? '');
if (!preg_match('/^[0-9a-f]{64}$/', $token) || !checkRateLimit('track ' . $_SERVER['REMOTE_ADDR'], 600, 600)) {
    denyRequest(404, 'Walk not found.');
}
alertOverdueWalks($db, new SafeSpaceModels($db));
$walk = $db->fetchOne("SELECT w.status, w.latitude, w.longitude, w.destination, UNIX_TIMESTAMP(w.location_at) AS seen, UNIX_TIMESTAMP(w.expected_end) AS due, u.display_name
    FROM walk_sessions w JOIN users u ON u.id = w.user_id
    WHERE w.session_token = ? AND (w.end_time IS NULL OR w.end_time > DATE_SUB(NOW(), INTERVAL 1 HOUR))", [$token]);
if (!$walk) {
    denyRequest(404, 'This walk has ended.');
}
$arrived = $walk['status'] === 'completed';
echo json_encode(['success' => true, 'status' => $walk['status'], 'name' => $walk['display_name'] ?: 'Someone',
    'destination' => $walk['destination'],
    // Nobody can follow a person who has arrived
    'lat' => $arrived || $walk['latitude'] === null ? null : (float)$walk['latitude'], 'lng' => $arrived || $walk['longitude'] === null ? null : (float)$walk['longitude'],
    'seen' => $walk['seen'] === null ? null : (int)$walk['seen'], 'due' => $walk['due'] === null ? null : (int)$walk['due']]);
