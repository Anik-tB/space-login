<?php
require_once __DIR__ . '/includes/bootstrap.php';

$database = new Database();
$models = new SafeSpaceModels($database);

$userId = requireLogin();

$action = $_POST['action'] ?? $_GET['action'] ?? '';

switch ($action) {
    case 'create_alert':
        $data = [
            'user_id' => $userId,
            'trigger_method' => 'app_button',
            'location_name' => $_POST['location_name'] ?? null,
            'latitude' => is_numeric($_POST['latitude'] ?? '') ? floatval($_POST['latitude']) : null,
            'longitude' => is_numeric($_POST['longitude'] ?? '') ? floatval($_POST['longitude']) : null,
            'message' => trim($_POST['message'] ?? ''),
            'notify_emergency_contacts' => isset($_POST['emergency_contacts_notified']) && $_POST['emergency_contacts_notified'] == '1'
        ];

        $alertId = $models->createPanicAlert($data);

        if ($alertId) {
            // Get the panic alert details
            $panicAlert = $models->getPanicAlertById($alertId);

            // Notify community members within 5km radius if location is available
            if ($panicAlert && $panicAlert['latitude'] && $panicAlert['longitude']) {
                try {

                    // Find nearby users within 5km (5000 meters)
                    $nearbyCount = (int)$database->fetchOne(
                        'SELECT COUNT(*) AS count FROM users u LEFT JOIN user_alert_settings s ON s.user_id = u.id
                         WHERE u.id != ? AND u.last_location_update > DATE_SUB(NOW(), INTERVAL 1 DAY) AND COALESCE(s.allow_community_alerts, 1) = 1
                           AND ST_Distance_Sphere(POINT(u.current_longitude, u.current_latitude), POINT(?, ?)) <= 5000',
                        [$userId, $panicAlert['longitude'], $panicAlert['latitude']]
                    )['count'];

                    // Log community notification in audit logs
                    $database->insert(
                        "INSERT INTO audit_logs (user_id, action, table_name, record_id, new_values, created_at)
                         VALUES (?, ?, ?, ?, ?, NOW())",
                        [
                            $userId,
                            'community_alert_broadcast',
                            'panic_alerts',
                            $alertId,
                            json_encode([
                                'broadcast_radius' => 5000,
                                'nearby_users_count' => $nearbyCount,
                                'community_alert_id' => $communityAlertId
                            ])
                        ]
                    );

                } catch (Exception $e) {
                    error_log("PANIC ALERT ERROR: " . $e->getMessage());
                    error_log("Stack trace: " . $e->getTraceAsString());
                }
            } else {
                error_log("PANIC ALERT: No location data available for alert ID: " . $alertId);
            }

            header('Location: panic_button.php?alert=' . $alertId);
            exit;
        } else {
            header('Location: panic_button.php?error=1');
            exit;
        }
        break;

    case 'update_status':
        $alertId = intval($_POST['alert_id'] ?? 0);
        $status = $_POST['status'] ?? '';
        $responseTime = !empty($_POST['response_time']) ? intval($_POST['response_time']) : null;

        if ($alertId && in_array($status, ['active', 'acknowledged', 'false_alarm', 'resolved'])) {
            // Verify ownership
            $alert = $models->getPanicAlertById($alertId);

            if ($alert && $alert['user_id'] == $userId) {
                $result = $models->updatePanicAlertStatus($alertId, $status, $responseTime);

                if ($result) {
                    echo json_encode(['success' => true, 'message' => 'Status updated successfully']);
                } else {
                    http_response_code(400);
                    echo json_encode(['success' => false, 'message' => 'Failed to update status']);
                }
            } else {
                http_response_code(403);
                echo json_encode(['success' => false, 'message' => 'Unauthorized']);
            }
        } else {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Invalid parameters']);
        }
        break;

    default:
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Invalid action']);
        break;
}
?>

