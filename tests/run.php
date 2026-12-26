<?php
/**
 * Checks a running copy of SafeSpace with an empty test database:
 *   BASE_URL=http://localhost php tests/run.php
 * It creates and deletes users, so it only runs with TEST_DATABASE=yes.
 */
PHP_SAPI === 'cli' || exit(1);
if (getenv('TEST_DATABASE') !== 'yes') {
    exit("Set TEST_DATABASE=yes, and only with a database that holds nothing of value.\n");
}
require __DIR__ . '/../includes/bootstrap.php';
require __DIR__ . '/../includes/firebase.php';
require __DIR__ . '/../includes/walks.php';
$base = rtrim(getenv('BASE_URL') ?: 'http://localhost', '/');
$failed = $passed = 0;

function check(string $what, bool $ok, $detail = ''): void {
    global $failed, $passed;
    $ok ? $passed++ : $failed++;
    if (!$ok) {
        echo "FAIL  $what" . ($detail !== '' ? '  ' . (is_string($detail) ? substr($detail, 0, 300) : json_encode($detail)) : '') . "\n";
    }
}

/** A browser with its own cookies. */
class Browser {
    private $curl;
    public int $status = 0;
    public string $location = '';
    public string $type = '';
    public function __construct(private string $base) {
        $this->curl = curl_init();
        curl_setopt_array($this->curl, [CURLOPT_COOKIEFILE => '', CURLOPT_RETURNTRANSFER => true]);
    }
    public function send(string $method, string $path, $body = null, array $headers = []): string {
        curl_setopt_array($this->curl, [CURLOPT_URL => "$this->base/$path", CURLOPT_CUSTOMREQUEST => $method,
            CURLOPT_HTTPHEADER => array_merge(['Sec-Fetch-Site: same-origin'], $headers), CURLOPT_POSTFIELDS => $body]);
        if ($body === null) {
            curl_setopt($this->curl, CURLOPT_HTTPGET, true);
        }
        $text = (string)curl_exec($this->curl);
        $this->status = curl_getinfo($this->curl, CURLINFO_HTTP_CODE);
        $this->location = (string)curl_getinfo($this->curl, CURLINFO_REDIRECT_URL);
        $this->type = (string)curl_getinfo($this->curl, CURLINFO_CONTENT_TYPE);
        return $text;
    }
    public function get(string $path): string { return $this->send('GET', $path); }
    public function post(string $path, array $fields): string {
        $files = (bool)array_filter($fields, fn($v) => $v instanceof CURLFile);
        return $this->send('POST', $path, $files ? $fields : http_build_query($fields));
    }
    public function json(string $path, array $data): array {
        return json_decode($this->send('POST', $path, json_encode($data), ['Content-Type: application/json']), true) ?: [];
    }
    public function login(string $email, string $password): bool {
        $this->post('login.php', ['username' => $email, 'password' => $password]);
        return str_ends_with($this->location, 'dashboard.php');
    }
}

$db = new Database();
$models = new SafeSpaceModels($db);
$db->delete("DELETE FROM walk_sessions WHERE user_id IN (SELECT id FROM users WHERE email LIKE '%@test.example')");
$db->delete("DELETE FROM users WHERE email LIKE '%@test.example'");
array_map('unlink', glob(storagePath('rate-limits') . '/*'));
$ids = [];
foreach (['ann' => 0, 'bob' => 0, 'admin.fan' => 0, 'boss' => 1] as $name => $admin) {
    $ids[$name] = $db->insert("INSERT INTO users (username, email, password, display_name, is_admin, email_verified, status, created_at) VALUES (?, ?, ?, ?, ?, 1, 'active', NOW())",
        [$name, "$name@test.example", password_hash('secret123', PASSWORD_DEFAULT), ucfirst($name), $admin]);
}
$guest = new Browser($base);
$ann = new Browser($base);
$bob = new Browser($base);
$boss = new Browser($base);
$fan = new Browser($base);

// --- Login
check('wrong password is refused', !$ann->login('ann@test.example', 'nope') && str_contains($ann->location, 'invalid'), $ann->location);
check('login works', $ann->login('ann@test.example', 'secret123'), $ann->location);
check('login by username works', $bob->login('bob', 'secret123'), $bob->location);
$fan->login('admin.fan@test.example', 'secret123');
$boss->post('admin_login.php', ['email' => 'boss@test.example', 'password' => 'secret123']);
check('admin login works', str_ends_with($boss->location, 'admin_dashboard.php'), $boss->location);
$guest->post('admin_login.php', ['email' => 'ann@test.example', 'password' => 'secret123']);
check('others cannot use the admin login', $guest->status === 200);
$guest->json('firebase_login.php', ['email' => 'ann@test.example', 'uid' => 'x', 'displayName' => 'x']);
check('an email address alone does not log in', $guest->status === 401, $guest->status);

// --- Every page
$public = ['admin_login.php', 'db.php', 'file.php', 'firebase_login.php', 'forgot_password.php', 'lang_bn.php', 'lang_en.php', 'login.php', 'logout.php', 'register.php', 'reset_password.php',
    'router.php', 'set_lang.php', 'track_walk.php', 'verify_certificate.php', 'verify_email.php', 'verify_face.php', 'emergency_services.php', 'safety_resources.php'];
$adminOnly = ['admin_dashboard.php', 'admin_view_all_alerts.php', 'view_all_reports.php', 'setup_notification_system.php', 'admin_alert_handler.php', 'admin_approval_handler.php'];
$log = storagePath('logs') . '/error.log';
$logSize = fn() => (clearstatcache() || true) && is_file($log) ? filesize($log) : 0;
foreach (glob(__DIR__ . '/../*.php') as $file) {
    $page = basename($file);
    if (in_array($page, $public, true)) {
        continue;
    }
    $guest->get($page);
    check("$page is closed to visitors", in_array($guest->status, [302, 401, 403], true), $guest->status);
    $before = $logSize();
    $who = in_array($page, $adminOnly, true) ? $boss : $ann;
    $who->get($page);
    check("$page works", $who->status < 500 && $logSize() === $before, $who->status . ' ' . ($logSize() > $before ? file_get_contents($log, false, null, $before, 400) : ''));
    if (in_array($page, $adminOnly, true)) {
        $fan->get($page);
        check("$page needs more than \"admin\" in an email address", in_array($fan->status, [302, 401, 403], true), $fan->status);
    }
}
foreach (['emergency_services.php', 'safety_resources.php', 'track_walk.php', 'verify_certificate.php', 'verify_email.php', 'index.html', 'login.html', 'register.html', 'api/emergency_services.php?lat=23.8&lng=90.4'] as $page) {
    $before = $logSize();
    $guest->get($page);
    check("$page is open to visitors", $guest->status === 200 && $logSize() === $before, $guest->status . ' ' . ($logSize() > $before ? file_get_contents($log, false, null, $before, 400) : ''));
}
foreach (['.env', '.git/config', 'database/schema.sql', 'includes/Database.php', 'scripts/create-admin.php', 'composer.json', 'README.md', 'storage/logs/error.log', 'tests/run.php'] as $path) {
    $guest->get($path);
    check("$path is not served", in_array($guest->status, [403, 404], true), $guest->status);
}

// --- Requests from other websites
$ann->send('POST', 'emergency_contacts.php', http_build_query(['action' => 'add', 'contact_name' => 'Evil', 'phone_number' => '1']), ['Sec-Fetch-Site: cross-site']);
$first = $ann->status;
check('another website cannot send a form', !$db->fetchOne("SELECT id FROM emergency_contacts WHERE contact_name = 'Evil'"), $first);

// --- Reports and files
$png = tempnam(sys_get_temp_dir(), 'png');
file_put_contents($png, base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='));
$php = tempnam(sys_get_temp_dir(), 'php');
file_put_contents($php, '<?php echo "owned";');
$report = ['action' => 'report_incident', 'title' => 'Followed on the way home', 'description' => str_repeat('Someone followed me home. ', 4), 'category' => 'stalking', 'severity' => 'high',
    'incident_date' => date('Y-m-d\TH:i'), 'location_name' => 'Dhanmondi', 'latitude' => '23.7461', 'longitude' => '90.3742', 'address' => 'Dhanmondi, Dhaka', 'is_anonymous' => '1', 'witness_count' => '0'];
$ann->post('report_incident.php', $report + ['evidence_files[0]' => new CURLFile($php, 'image/png', 'photo.png')]);
check('a script with a false type is refused', !$db->fetchOne('SELECT id FROM incident_reports WHERE user_id = ?', [$ids['ann']]));
$ann->post('report_incident.php', $report + ['evidence_files[0]' => new CURLFile($png, 'text/html', 'x.php')]);
$row = $db->fetchOne('SELECT * FROM incident_reports WHERE user_id = ?', [$ids['ann']]);
check('a report is saved', (bool)$row);
$file = json_decode($row['evidence_files'] ?? '[]', true)[0] ?? ['path' => 'none', 'sha256' => ''];
check('evidence gets a safe name and a hash', str_ends_with($file['path'], '.png') && $file['sha256'] === hash_file('sha256', $png), $file);
$ann->get($file['path']);
check('the owner sees the evidence', $ann->status === 200 && $ann->type === 'image/png', $ann->status . $ann->type);
$bob->get($file['path']);
check('others do not see the evidence', $bob->status === 404, $bob->status);
$guest->get($file['path']);
check('visitors do not see the evidence', in_array($guest->status, [302, 401], true), $guest->status);
$boss->get($file['path']);
check('an admin sees the evidence', $boss->status === 200, $boss->status);
foreach (['view_report.php', 'view_public_reports.php', 'edit_report.php'] as $page) {
    $before = $logSize();
    check("$page opens for the owner", str_contains($ann->get("$page?id={$row['id']}"), 'Followed on the way home') && $logSize() === $before, $ann->status . ($logSize() > $before ? file_get_contents($log, false, null, $before, 400) : ''));
    $bob->get("$page?id={$row['id']}");
    check("$page is closed to others", $bob->status === 302, $bob->status);
}
$bob->post("view_public_reports.php?id={$row['id']}", ['action' => 'update_status', 'status' => 'closed']);
$ann->post("view_report.php?id={$row['id']}", ['action' => 'update_status', 'status' => 'investigating']);
check('only an admin can say a report is investigated', $db->fetchOne('SELECT status FROM incident_reports WHERE id = ?', [$row['id']])['status'] === 'pending');
$ann->post("edit_report.php?id={$row['id']}", ['title' => 'A better title', 'description' => $report['description'], 'incident_date' => $report['incident_date'], 'category' => 'harassment', 'severity' => 'low', 'location_name' => 'Mirpur', 'address' => '', 'is_public' => '1']);
$row = $db->fetchOne('SELECT * FROM incident_reports WHERE id = ?', [$row['id']]);
check('an edited report is really changed', $row['title'] === 'A better title' && $row['category'] === 'harassment' && (int)$row['is_public'] === 1 && $row['latitude'] === null, $row);
check('a public report opens for others', str_contains($bob->get("view_public_reports.php?id={$row['id']}"), 'A better title'));

// --- Emergency contacts and the panic button
$ann->post('emergency_contacts.php', ['action' => 'add', 'contact_name' => 'Ammu', 'phone_number' => '+8801700000000', 'priority' => 1, 'notification_methods' => ['sms']]);
$contact = $db->fetchOne('SELECT * FROM emergency_contacts WHERE user_id = ?', [$ids['ann']]);
check('a contact is saved', (bool)$contact);
$bob->post('emergency_contacts.php', ['action' => 'update', 'contact_id' => $contact['id'], 'contact_name' => 'Hacked', 'phone_number' => '666']);
check('others cannot change it', $db->fetchOne('SELECT contact_name FROM emergency_contacts WHERE id = ?', [$contact['id']])['contact_name'] === 'Ammu');
$bob->json('api/update_user_location.php', ['lat' => 23.7470, 'lng' => 90.3750]);
check('a location is saved', $bob->status === 200, $bob->status);
$ann->post('emergency_handler.php', ['action' => 'create_alert', 'latitude' => '23.7461', 'longitude' => '90.3742', 'location_name' => 'Dhanmondi', 'emergency_contacts_notified' => '1']);
$alert = $db->fetchOne('SELECT * FROM panic_alerts WHERE user_id = ?', [$ids['ann']]);
check('a panic alert is saved', (bool)$alert);
check('nobody is counted as told when nothing was sent', (int)$alert['emergency_contacts_notified'] === 0 && (int)$alert['police_notified'] === 0, $alert);
$page = $ann->get(ltrim(parse_url($ann->location, PHP_URL_PATH), '/') . '?' . parse_url($ann->location, PHP_URL_QUERY));
check('the page says so, and offers an SMS from the phone', str_contains($page, 'no contact could be reached') && str_contains($page, 'sms:+8801700000000?body=EMERGENCY'), substr($page, 0, 100));
$near = json_decode($bob->get('api/get_nearby_alerts.php?lat=23.7470&lng=90.3750'), true);
check('people nearby see the alert', ($near['count'] ?? 0) === 1, $near);
$help = $bob->json('api/respond_to_alert.php', ['alert_id' => $alert['id'], 'current_lat' => 23.747, 'current_lng' => 90.375, 'eta' => 5]);
check('they can say they come to help', ($help['success'] ?? false) && ($help['alert']['responders_count'] ?? 0) === 1, $help);
check('the person in need is told', (bool)$db->fetchOne("SELECT id FROM notifications WHERE user_id = ? AND message LIKE 'Bob is coming%'", [$ids['ann']]));
check('alert settings are saved', $bob->json('api/update_alert_settings.php', ['alert_radius' => 3000])['success'] ?? false, $bob->status);

// --- Walk With Me
$walk = $ann->json('api/walk_control.php', ['action' => 'start', 'destination' => 'Home', 'duration' => 30]);
check('a walk starts', $walk['success'] ?? false, $walk);
$token = $walk['token'] ?? '';
$ann->json('api/walk_control.php', ['action' => 'location', 'token' => $token, 'latitude' => 23.75, 'longitude' => 90.38]);
$seen = json_decode($guest->get("api/walk_track.php?token=$token"), true);
check('the link shows where they are', ($seen['lat'] ?? 0) === 23.75 && $seen['name'] === 'Ann' && $seen['status'] === 'active', $seen);
$bob->json('api/walk_control.php', ['action' => 'end', 'token' => $token]);
check('others cannot end the walk', $bob->status === 404, $bob->status);
$db->update('UPDATE walk_sessions SET expected_end = DATE_SUB(NOW(), INTERVAL 2 MINUTE) WHERE session_token = ?', [$token]);
check('a few minutes late is fine', alertOverdueWalks($db, $models) === []);
$db->update('UPDATE walk_sessions SET expected_end = DATE_SUB(NOW(), INTERVAL 6 MINUTE) WHERE session_token = ?', [$token]);
check('too late raises the alarm', count(alertOverdueWalks($db, $models)) === 1);
check('and only once', alertOverdueWalks($db, $models) === []);
$seen = json_decode($guest->get("api/walk_track.php?token=$token"), true);
check('the link shows the emergency', ($seen['status'] ?? '') === 'emergency', $seen);
$ann->json('api/walk_control.php', ['action' => 'end', 'token' => $token]);
$seen = json_decode($guest->get("api/walk_track.php?token=$token"), true);
check('nobody can follow someone who arrived', ($seen['status'] ?? '') === 'completed' && $seen['lat'] === null, $seen);
$walk = $ann->json('api/walk_control.php', ['action' => 'start']);
$sos = $ann->json('api/walk_control.php', ['action' => 'sos', 'token' => $walk['token'] ?? '', 'latitude' => 23.7, 'longitude' => 90.4]);
check('SOS during a walk works', ($sos['success'] ?? false) && $sos['panic_alert_id'] > 0 && $sos['contacts_notified'] === 0, $sos);

// --- Map
$places = json_decode($ann->get('api/map.php/leafnodes?bbox=90.2,23.6,90.6,24.0'), true);
check('the map has places', count($places['features'] ?? []) > 5, $ann->status);
check('the map needs a visible part', $ann->get('api/map.php/leafnodes') !== '' && $ann->status === 400, $ann->status);
check('search finds a place', count(json_decode($ann->get('api/map.php/leafnodes/search?q=dha'), true)['features'] ?? []) > 0);
check('statistics are counted', (json_decode($ann->get('api/map.php/leafnodes/stats'), true)['total'] ?? 0) > 5);
$zones = json_decode($ann->get('api/map.php/incident-zones'), true);
$own = array_values(array_filter($zones['features'] ?? [], fn($zone) => $zone['properties']['zone_name'] === 'Dhanmondi'));
check('a zone does not show the exact place or address of a report', $own && $own[0]['geometry']['coordinates'] === [90.374, 23.746] && !str_contains(json_encode($own), 'Dhanmondi, Dhaka'), $own);
$heat = json_decode($ann->get('api/map.php/incidents/heatmap?bbox=90.2,23.6,90.6,24.0'), true);
check('the heat map works', isset($heat['features']), $ann->status);
$zone = $bob->json('api/map.php/safe-zones', ['name' => 'Library', 'coordinates' => [[90.1, 23.1], [90.2, 23.1], [90.2, 23.2]], 'created_by' => $ids['ann']]);
$saved = $db->fetchOne('SELECT status, created_by FROM safe_spaces WHERE id = ?', [$zone['id'] ?? 0]);
check('a drawn place waits for approval, under the name of its author', $saved && $saved['status'] === 'pending_verification' && (int)$saved['created_by'] === $ids['bob'], $saved);
$db->delete('DELETE FROM safe_spaces WHERE id = ?', [$zone['id'] ?? 0]);
$bob->json('api/map.php/safe-zones', ['name' => 'x', 'coordinates' => 'y']);
check('a wrong drawing is refused', $bob->status === 400, $bob->status);
$guest->get('api/map.php/incident-zones');
check('the map is closed to visitors', in_array($guest->status, [302, 401], true), $guest->status);

// --- Groups
$group = ['action' => 'create_group', 'group_name' => 'Dhanmondi night watch', 'area_name' => 'Dhanmondi', 'district' => 'Dhaka', 'privacy_level' => 'private'];
$ann->post('create_group.php', $group);
$groupId = $db->fetchOne('SELECT id FROM neighborhood_groups WHERE created_by = ?', [$ids['ann']])['id'] ?? 0;
check('a group is created', $groupId > 0, $ann->status);
$boss->post('admin_approval_handler.php', ['action' => 'approve', 'item_type' => 'community_group', 'item_id' => $groupId, 'status' => 'approved']);
check('an admin approves it', ($db->fetchOne('SELECT status FROM neighborhood_groups WHERE id = ?', [$groupId])['status'] ?? '') === 'active', $boss->status);
$ann->post("group_detail.php?id=$groupId", ['action' => 'upload_media', 'media_files[0]' => new CURLFile($png, 'image/png', 'street.png')]);
$media = $db->fetchOne('SELECT * FROM group_media WHERE group_id = ?', [$groupId]);
check('a member shares a picture', (bool)$media);
$bob->get($media['file_path'] ?? 'uploads/x');
check('others do not see it in a private group', $bob->status === 404, $bob->status);
$bob->get("group_handler.php?action=join&group_id=$groupId");
check('and cannot just join', !$models->isGroupMember($groupId, $ids['bob']));

// --- Sessions and account
$second = new Browser($base);
$second->login('ann@test.example', 'secret123');
$ann->post('settings.php', ['action' => 'end_sessions']);
$second->get('dashboard.php');
check('other devices can be logged out', $second->status === 302, $second->status);
$ann->get('dashboard.php');
check('this device stays logged in', $ann->status === 200, $ann->status);
$export = json_decode($ann->get('export_data.php'), true);
check('data can be downloaded, without the password', count($export['incident_reports'] ?? []) === 1 && !isset($export['account']['password']), array_keys($export ?? []));
$path = dirname(__DIR__) . '/' . $file['path'];
$ann->post('deactivate_account.php', ['action' => 'delete', 'confirm' => 'wrong']);
check('deleting needs the password', (bool)$db->fetchOne('SELECT id FROM users WHERE id = ?', [$ids['ann']]));
$ann->post('deactivate_account.php', ['action' => 'delete', 'confirm' => 'secret123']);
check('an account is deleted with its reports', !$db->fetchOne('SELECT id FROM users WHERE id = ?', [$ids['ann']]) && !$db->fetchOne('SELECT id FROM incident_reports WHERE user_id = ?', [$ids['ann']]), $ann->status);
clearstatcache();
check('and its files', !is_file($path));
$db->update("UPDATE users SET status = 'suspended' WHERE id = ?", [$ids['bob']]);
$bob->get('dashboard.php');
check('a suspended user is out at once', $bob->status === 302, $bob->status);
for ($i = 0; $i < 6; $i++) {
    (new Browser($base))->login('boss@test.example', 'guess' . $i);
}
$new = new Browser($base);
$new->login('boss@test.example', 'secret123');
check('guessing passwords is stopped, also without cookies', str_contains($new->location, 'limit'), $new->location);

// --- Password reset
$reset = bin2hex(random_bytes(32));
$db->update('UPDATE users SET password_reset_token = ?, reset_token_expires = DATE_ADD(NOW(), INTERVAL 1 HOUR) WHERE id = ?', [hash('sha256', $reset), $ids['admin.fan']]);
$guest->post('reset_password.php', ['token' => $reset, 'password' => 'brandnew1', 'confirm_password' => 'brandnew1']);
check('a password is reset', $guest->status === 200 && password_verify('brandnew1', $db->fetchOne('SELECT password FROM users WHERE id = ?', [$ids['admin.fan']])['password']), $guest->status);
$guest->post('reset_password.php', ['token' => $reset, 'password' => 'brandnew2', 'confirm_password' => 'brandnew2']);
check('a link works once', $guest->status === 400, $guest->status);

// --- Firebase tokens
$key = openssl_pkey_new(['private_key_bits' => 2048]);
$certificate = openssl_csr_sign(openssl_csr_new(['commonName' => 'test'], $key), null, $key, 1);
openssl_x509_export($certificate, $pem);
$token = function (array $claims, array $header = ['alg' => 'RS256', 'kid' => 'k']) use ($key) {
    $encode = fn($text) => rtrim(strtr(base64_encode($text), '+/', '-_'), '=');
    $text = $encode(json_encode($header)) . '.' . $encode(json_encode($claims));
    openssl_sign($text, $signature, $key, OPENSSL_ALGO_SHA256);
    return $text . '.' . $encode($signature);
};
$good = ['aud' => 'p', 'iss' => 'https://securetoken.google.com/p', 'exp' => time() + 60, 'iat' => time() - 5, 'sub' => 'uid'];
check('a good token is accepted', verifyFirebaseToken($token($good), 'p', ['k' => $pem]) !== null);
check('an expired one is not', verifyFirebaseToken($token(['exp' => time() - 1] + $good), 'p', ['k' => $pem]) === null);
check('one for another project is not', verifyFirebaseToken($token(['aud' => 'q'] + $good), 'p', ['k' => $pem]) === null);
check('a changed one is not', verifyFirebaseToken(str_replace('.', '.A', $token($good)), 'p', ['k' => $pem]) === null);
check('one without a signature is not', verifyFirebaseToken($token($good, ['alg' => 'none', 'kid' => 'k']), 'p', ['k' => $pem]) === null);

$db->delete("DELETE FROM users WHERE email LIKE '%@test.example'");
echo "$passed passed, $failed failed\n";
exit($failed ? 1 : 0);
