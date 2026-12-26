<?php
/** Brings an existing database up to date. Safe to run more than once. */
PHP_SAPI === 'cli' || exit(1);
require __DIR__ . '/../includes/bootstrap.php';
$db = new Database();
$columns = [
    ['user_sessions', 'logout_time', 'DATETIME NULL'],
    ['users', 'profile_picture', 'VARCHAR(255) NULL'],
    ['walk_sessions', 'latitude', 'DECIMAL(10,8) NULL'],
    ['walk_sessions', 'longitude', 'DECIMAL(11,8) NULL'],
    ['walk_sessions', 'location_at', 'DATETIME NULL'],
    ['walk_sessions', 'expected_end', 'DATETIME NULL'],
    ['walk_sessions', 'panic_alert_id', 'INT NULL'],
    ['panic_alerts', 'community_alert_id', 'INT NULL'],
];
foreach ($columns as [$table, $column, $type]) {
    $found = $db->fetchOne('SELECT 1 AS found FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = ? AND column_name = ?', [$table, $column]);
    if (!$found) {
        $db->executeRaw("ALTER TABLE `$table` ADD COLUMN `$column` $type");
        echo "Added $table.$column\n";
    }
}

// These tables took the default of the server, which newer versions have changed.
// Joining their texts with those of other tables then fails.
foreach (['alerts', 'area_safety_scores', 'course_enrollments', 'incident_reports'] as $table) {
    $info = $db->fetchOne('SELECT table_collation AS name FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ?', [$table]);
    if ($info && $info['name'] !== 'utf8mb4_general_ci') {
        $db->executeRaw("ALTER TABLE `$table` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci");
        echo "Converted $table\n";
    }
}

// Triggers that never worked, or did too much. A login failed because of the
// first one, and no user could be deleted because of the second.
$triggers = [
    'trg_after_session_insert' => null,
    'tr_users_after_delete_audit' => "AFTER DELETE ON users FOR EACH ROW INSERT INTO audit_logs (user_id, action, table_name, record_id, old_values, created_at)
        VALUES (NULL, 'DELETE', 'users', OLD.id, JSON_OBJECT('status', OLD.status, 'is_active', OLD.is_active), NOW())",
    'trg_after_report_insert' => "AFTER INSERT ON incident_reports FOR EACH ROW INSERT INTO notifications (user_id, title, message, type, action_url, created_at)
        SELECT id, 'New Incident Report', CONCAT('New ', NEW.category, ' report'), 'report_update', CONCAT('view_report.php?id=', NEW.id), NOW() FROM users WHERE is_admin = 1 AND is_active = 1",
    'trg_after_report_status_update' => "AFTER UPDATE ON incident_reports FOR EACH ROW INSERT INTO notifications (user_id, title, message, type, action_url, created_at)
        SELECT NEW.user_id, 'Report Status Updated', CONCAT('Your report is now: ', REPLACE(NEW.status, '_', ' ')), 'report_update', CONCAT('view_report.php?id=', NEW.id), NOW() FROM DUAL WHERE OLD.status != NEW.status",
    // createPanicAlert() does this now, and ends the community alert when the panic alert ends
    'trg_after_panic_alert_insert' => null,
];
foreach ($triggers as $name => $body) {
    $db->executeRaw("DROP TRIGGER IF EXISTS `$name`");
    if ($body !== null) {
        $db->executeRaw("CREATE TRIGGER `$name` $body");
    }
}
echo "Database is up to date.\n";
