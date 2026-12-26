<?php
/**
 * Data for the maps, as GeoJSON:
 *   GET  api/map.php/leafnodes?bbox=minLng,minLat,maxLng,maxLat   places with a safety score
 *   GET  api/map.php/leafnodes/search?q=...
 *   GET  api/map.php/leafnodes/stats
 *   GET  api/map.php/incidents/heatmap?bbox=...&days=30
 *   GET  api/map.php/incident-zones?bbox=...
 *   GET  api/map.php/safe-zones
 *   POST api/map.php/safe-zones                                   a new place, an admin approves it
 */
require_once __DIR__ . '/../includes/bootstrap.php';
$userId = requireLogin();
$db = new Database();
header('Content-Type: application/json');

function answer($data, int $status = 200): never {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

/** SQL and values for the visible part of the map. */
function visiblePart(bool $required): array {
    $box = explode(',', (string)($_GET['bbox'] ?? ''));
    if (count($box) !== 4 || count(array_filter($box, 'is_numeric')) !== 4) {
        return $required ? answer(['error' => 'bbox must be minLng,minLat,maxLng,maxLat'], 400) : ['1 = 1', []];
    }
    [$west, $south, $east, $north] = array_map('floatval', $box);
    return ['latitude BETWEEN ? AND ? AND longitude BETWEEN ? AND ?', [$south, $north, $west, $east]];
}

function point($lng, $lat, array $properties): array {
    return ['type' => 'Feature', 'id' => $properties['id'] ?? null, 'geometry' => ['type' => 'Point', 'coordinates' => [(float)$lng, (float)$lat]], 'properties' => $properties];
}

function collection(array $features): never {
    answer(['type' => 'FeatureCollection', 'features' => $features, 'metadata' => ['count' => count($features)]]);
}

function place(array $row): array {
    $row['safety_score'] = (float)$row['safety_score'];
    $row['amenities'] = json_decode($row['amenities'] ?? '[]', true) ?: [];
    return point($row['longitude'], $row['latitude'], array_map(fn($value) => $value ?? '', $row));
}

const PLACE = 'SELECT id, name, category, latitude, longitude, safety_score, status, description, address, contact, hours, amenities FROM leaf_nodes';

switch (trim($_SERVER['PATH_INFO'] ?? '', '/')) {
    case 'leafnodes':
        [$where, $values] = visiblePart(true);
        foreach (['category' => 'category = ?', 'status' => 'status = ?', 'minSafetyScore' => 'safety_score >= ?', 'maxSafetyScore' => 'safety_score <= ?'] as $name => $condition) {
            if (is_string($_GET[$name] ?? null) && $_GET[$name] !== '') {
                $where .= " AND $condition";
                $values[] = str_contains($name, 'Score') ? (float)$_GET[$name] : $_GET[$name];
            }
        }
        $limit = max(1, min((int)($_GET['limit'] ?? 1000), 5000));
        collection(array_map('place', $db->fetchAll(PLACE . " WHERE $where ORDER BY safety_score DESC, id LIMIT $limit", $values)));

    case 'leafnodes/search':
        $text = trim((string)($_GET['q'] ?? ''));
        if (mb_strlen($text) < 2) {
            answer(['error' => 'Type at least 2 characters.'], 400);
        }
        [$where, $values] = visiblePart(false);
        $like = '%' . addcslashes($text, '%_\\') . '%';
        collection(array_map('place', $db->fetchAll(PLACE . " WHERE (name LIKE ? OR address LIKE ? OR description LIKE ?) AND $where ORDER BY safety_score DESC LIMIT 50", [$like, $like, $like, ...$values])));

    case 'leafnodes/stats':
        $all = $db->fetchOne("SELECT COUNT(*) AS total, AVG(safety_score) AS average, MIN(safety_score) AS min, MAX(safety_score) AS max,
            COALESCE(SUM(status = 'safe'), 0) AS safe, COALESCE(SUM(status = 'moderate'), 0) AS moderate, COALESCE(SUM(status = 'unsafe'), 0) AS unsafe FROM leaf_nodes");
        answer([
            'total' => (int)$all['total'],
            'safety_score' => ['average' => (float)$all['average'], 'min' => (float)$all['min'], 'max' => (float)$all['max']],
            'status' => ['safe' => (int)$all['safe'], 'moderate' => (int)$all['moderate'], 'unsafe' => (int)$all['unsafe']],
            'categories' => array_map(fn($row) => ['category' => $row['category'], 'count' => (int)$row['count'], 'avg_score' => (float)$row['score']],
                $db->fetchAll('SELECT category, COUNT(*) AS count, AVG(safety_score) AS score FROM leaf_nodes GROUP BY category ORDER BY count DESC')),
        ]);

    case 'incidents/heatmap':
        // Squares of about one kilometer, so nobody can tell where one report was made
        [$where, $values] = visiblePart(true);
        $days = max(1, min((int)($_GET['days'] ?? 30), 365));
        $rows = $db->fetchAll("SELECT ROUND(latitude, 2) AS lat, ROUND(longitude, 2) AS lng, COUNT(*) AS count, GROUP_CONCAT(DISTINCT category) AS categories,
                SUM(CASE severity WHEN 'critical' THEN 4 WHEN 'high' THEN 3 WHEN 'medium' THEN 2 ELSE 1 END) AS weighted_score
            FROM incident_reports WHERE status != 'disputed' AND $where AND incident_date >= DATE_SUB(NOW(), INTERVAL $days DAY)
            GROUP BY lat, lng ORDER BY weighted_score DESC LIMIT 500", $values);
        collection(array_map(fn($row) => point($row['lng'], $row['lat'], ['count' => (int)$row['count'], 'weighted_score' => (float)$row['weighted_score'], 'categories' => $row['categories']]), $rows));

    case 'incident-zones':
        // The zone has the place of its last report: shown to about 100 meters, and without the address
        [$where, $values] = visiblePart(false);
        $rows = $db->fetchAll("SELECT id, zone_name, zone_name AS area_name, ROUND(latitude, 3) AS latitude, ROUND(longitude, 3) AS longitude, report_count, zone_status, DATE(last_incident_date) AS last_incident_date
            FROM incident_zones WHERE $where ORDER BY report_count DESC LIMIT 1000", $values);
        collection(array_map(fn($row) => point($row['longitude'], $row['latitude'], $row), $rows));

    case 'safe-zones':
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $data = json_decode(file_get_contents('php://input'), true) ?: [];
            $name = is_string($data['name'] ?? null) ? trim($data['name']) : '';
            $corners = [];
            foreach (is_array($data['coordinates'] ?? null) ? $data['coordinates'] : [] as $corner) {
                if (is_array($corner) && is_numeric($corner[0] ?? null) && is_numeric($corner[1] ?? null) && abs($corner[0]) <= 180 && abs($corner[1]) <= 90) {
                    $corners[] = [(float)$corner[0], (float)$corner[1]];
                }
            }
            if ($name === '' || mb_strlen($name) > 200 || count($corners) < 3 || count($corners) > 200) {
                answer(['error' => 'Give a name and an area with at least 3 corners.'], 400);
            }
            if (!checkRateLimit("safe-zone $userId", 10, 3600)) {
                answer(['error' => 'Too many places at once. Please try again later.'], 429);
            }
            $level = in_array($data['safety_level'] ?? '', ['low', 'medium', 'high'], true) ? $data['safety_level'] : 'medium';
            $id = $db->insert("INSERT INTO safe_spaces (name, description, category, address, latitude, longitude, status, created_by, features) VALUES (?, ?, 'other', 'Drawn on the map', ?, ?, 'pending_verification', ?, ?)", [
                $name, is_string($data['description'] ?? null) ? mb_substr($data['description'], 0, 1000) : '',
                array_sum(array_column($corners, 1)) / count($corners), array_sum(array_column($corners, 0)) / count($corners),
                $userId, json_encode(['safety_level' => $level, 'polygon_coordinates' => $corners, 'type' => 'user_drawn_zone']),
            ]);
            answer(['id' => $id, 'status' => 'pending_verification'], 201);
        }
        collection(array_map(function ($row) {
            $features = json_decode($row['features'] ?? '', true) ?: [];
            unset($row['features']);
            $feature = point($row['longitude'], $row['latitude'], $row + ['safety_level' => $features['safety_level'] ?? 'medium']);
            if (is_array($features['polygon_coordinates'] ?? null)) {
                $feature['geometry'] = ['type' => 'Polygon', 'coordinates' => [$features['polygon_coordinates']]];
            }
            return $feature;
        }, $db->fetchAll("SELECT id, name, description, category, latitude, longitude, features FROM safe_spaces WHERE status = 'active' ORDER BY id DESC LIMIT 1000")));

    default:
        answer(['error' => 'Not found'], 404);
}
