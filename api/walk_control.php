<?php
/** Walk With Me: start, location, extend, end, sos. */
require_once __DIR__ . '/../includes/bootstrap.php';
require_once __DIR__ . '/../includes/walks.php';
header('Content-Type: application/json');

$userId = requireLogin();
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    denyRequest(405, 'Invalid request method.');
}
$data = json_decode(file_get_contents('php://input'), true) ?: [];
$token = (string)($data['token'] ?? '');
$db = new Database();
$models = new SafeSpaceModels($db);
$place = is_numeric($data['latitude'] ?? null) && is_numeric($data['longitude'] ?? null) ? [(float)$data['latitude'], (float)$data['longitude']] : null;

if (($data['action'] ?? '') === 'start') {
    $walk = startWalk($db, $userId, trim((string)($data['destination'] ?? '')), (int)($data['duration'] ?? 0));
    $contacts = $models->getUserEmergencyContacts($userId, ['is_active' => 1]);
    echo json_encode(['success' => true, 'contacts_count' => count($contacts)] + $walk);
    exit;
}
$walk = $db->fetchOne('SELECT * FROM walk_sessions WHERE session_token = ? AND user_id = ?', [$token, $userId]);
if (!$walk) {
    denyRequest(404, 'Walk not found.');
}
switch ($data['action'] ?? '') {
    case 'location':
        if (!$place || !updateWalkPosition($db, $userId, $token, ...$place)) {
            denyRequest(400, 'The walk has ended, or the location is not valid.');
        }
        echo json_encode(['success' => true, 'status' => $walk['status']]);
        break;
    case 'extend':
        $minutes = max(1, min(120, (int)($data['minutes'] ?? 10)));
        $db->update("UPDATE walk_sessions SET expected_end = DATE_ADD(GREATEST(NOW(), COALESCE(expected_end, NOW())), INTERVAL ? MINUTE) WHERE id = ? AND status = 'active'", [$minutes, $walk['id']]);
        echo json_encode(['success' => true]);
        break;
    case 'end':
        $db->update("UPDATE walk_sessions SET status = 'completed', end_time = NOW() WHERE id = ?", [$walk['id']]);
        if ($walk['panic_alert_id']) {
            $models->updatePanicAlertStatus($walk['panic_alert_id'], 'resolved');
        }
        echo json_encode(['success' => true]);
        break;
    case 'sos':
        if ($place && updateWalkPosition($db, $userId, $token, ...$place)) {
            [$walk['latitude'], $walk['longitude']] = $place;
        }
        $result = walkEmergency($db, $models, $walk, 'app_button', 'SOS during a walk. ' . mb_substr(trim((string)($data['message'] ?? '')), 0, 500));
        echo json_encode(['success' => true, 'tracking_link' => walkLink($token)] + $result);
        break;
    default:
        denyRequest(400, 'Invalid action.');
}
