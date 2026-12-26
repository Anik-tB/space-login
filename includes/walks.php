<?php
/** Walk With Me: live tracking, SOS, and an alert when someone does not arrive in time. */
const WALK_GRACE_MINUTES = 5;

function startWalk(Database $db, int $userId, string $destination, int $minutes): array {
    // One walk at a time: an old one must not raise an alarm later
    $db->update("UPDATE walk_sessions SET status = 'completed', end_time = NOW() WHERE user_id = ? AND status = 'active'", [$userId]);
    $token = bin2hex(random_bytes(32));
    $minutes = max(0, min(720, $minutes));
    $id = $db->insert("INSERT INTO walk_sessions (user_id, session_token, destination, estimated_duration_minutes, expected_end, status)
        VALUES (?, ?, ?, ?, IF(? > 0, DATE_ADD(NOW(), INTERVAL ? MINUTE), NULL), 'active')",
        [$userId, $token, mb_substr($destination, 0, 255), $minutes ?: null, $minutes, $minutes]);
    return ['session_id' => $id, 'token' => $token, 'link' => walkLink($token)];
}

function walkLink(string $token): string {
    return appUrl() . "/track_walk.php?token=$token";
}

function updateWalkPosition(Database $db, int $userId, string $token, float $lat, float $lng): bool {
    if (abs($lat) > 90 || abs($lng) > 180) {
        return false;
    }
    $db->update("UPDATE walk_sessions SET latitude = ?, longitude = ?, location_at = NOW() WHERE session_token = ? AND user_id = ? AND status != 'completed'",
        [$lat, $lng, $token, $userId]);
    return (bool)$db->fetchOne("SELECT id FROM walk_sessions WHERE session_token = ? AND user_id = ? AND status != 'completed'", [$token, $userId]);
}

/** Raises the alarm for a walk. Returns the panic alert and how many contacts a message really reached. */
function walkEmergency(Database $db, SafeSpaceModels $models, array $walk, string $method, string $text): array {
    // Only the first call wins, so a second click or the timer does not alert twice
    $won = $db->update("UPDATE walk_sessions SET status = 'emergency' WHERE id = ? AND status = 'active'", [$walk['id']]);
    if ($won) {
        $alertId = $models->createPanicAlert([
            'user_id' => $walk['user_id'], 'trigger_method' => $method,
            'location_name' => $walk['destination'] ?: 'During a walk',
            'latitude' => $walk['latitude'], 'longitude' => $walk['longitude'],
            'message' => "$text Live tracking: " . walkLink($walk['session_token']),
        ]);
        $db->update('UPDATE walk_sessions SET panic_alert_id = ? WHERE id = ?', [$alertId, $walk['id']]);
        $models->createNotification(['user_id' => $walk['user_id'], 'title' => 'SOS alert - Walk With Me', 'message' => $text, 'type' => 'emergency', 'action_url' => 'panic_button.php']);
    }
    $alert = $db->fetchOne('SELECT p.id, p.emergency_contacts_notified FROM walk_sessions w JOIN panic_alerts p ON p.id = w.panic_alert_id WHERE w.id = ?', [$walk['id']]);
    return ['new' => $won > 0, 'panic_alert_id' => (int)($alert['id'] ?? 0), 'contacts_notified' => (int)($alert['emergency_contacts_notified'] ?? 0)];
}

/** Alerts the contacts of everyone who should have arrived by now. Returns the ids of the walks. */
function alertOverdueWalks(Database $db, SafeSpaceModels $models): array {
    $late = $db->fetchAll("SELECT * FROM walk_sessions WHERE status = 'active' AND expected_end < DATE_SUB(NOW(), INTERVAL " . WALK_GRACE_MINUTES . ' MINUTE)');
    $done = [];
    foreach ($late as $walk) {
        if (walkEmergency($db, $models, $walk, 'automated', 'Did not confirm a safe arrival in time.')['new']) {
            $done[] = (int)$walk['id'];
        }
    }
    return $done;
}
