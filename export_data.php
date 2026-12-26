<?php
/** Gives a user everything SafeSpace has stored about them, as a JSON file. */
require_once __DIR__ . '/includes/bootstrap.php';
$userId = requireLogin();
$db = new Database();
$tables = ['user_preferences', 'user_alert_settings', 'emergency_contacts', 'incident_reports', 'disputes', 'panic_alerts', 'walk_sessions', 'notifications',
    'group_members', 'user_area_ratings', 'course_enrollments', 'certificates', 'legal_consultations', 'support_referrals'];
$data = ['exported_at' => date(DATE_ATOM), 'account' => $db->fetchOne('SELECT * FROM users WHERE id = ?', [$userId])];
unset($data['account']['password'], $data['account']['password_reset_token'], $data['account']['reset_token_expires'], $data['account']['verification_token'], $data['account']['firebase_uid']);
foreach ($tables as $table) {
    if ($db->tableExists($table)) {
        $data[$table] = $db->fetchAll("SELECT * FROM `$table` WHERE user_id = ?", [$userId]);
    }
}
foreach ($data['walk_sessions'] ?? [] as $i => $walk) {
    unset($data['walk_sessions'][$i]['session_token']);
}
header('Content-Type: application/json');
header('Content-Disposition: attachment; filename="safespace-data-' . date('Y-m-d') . '.json"');
echo json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
