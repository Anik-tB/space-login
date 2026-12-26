<?php
/**
 * Who is logged in, and what they may do.
 */

function startSecureSession(): void {
    if (session_status() !== PHP_SESSION_NONE || PHP_SAPI === 'cli') {
        return;
    }
    $https = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') || str_starts_with(appUrl(), 'https://');
    ini_set('session.use_strict_mode', '1');
    ini_set('session.gc_maxlifetime', '86400');
    session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax', 'secure' => $https, 'path' => '/']);
    session_start();
}

/** True when the request comes from a page of this site, or from outside a browser. */
function isSameOrigin(array $server): bool {
    if (isset($server['HTTP_SEC_FETCH_SITE'])) {
        return in_array($server['HTTP_SEC_FETCH_SITE'], ['same-origin', 'none'], true);
    }
    $from = $server['HTTP_ORIGIN'] ?? $server['HTTP_REFERER'] ?? null;
    if ($from === null) {
        return true;
    }
    $parts = parse_url($from);
    $host = ($parts['host'] ?? '') . (isset($parts['port']) ? ':' . $parts['port'] : '');
    return $host !== '' && strcasecmp($host, $server['HTTP_HOST'] ?? '') === 0;
}

function blockCrossSiteWrites(): void {
    if (in_array($_SERVER['REQUEST_METHOD'] ?? 'GET', ['GET', 'HEAD', 'OPTIONS'], true)) {
        return;
    }
    requireSameOrigin();
}

/** For links that change something, such as joining a group. */
function requireSameOrigin(): void {
    if (!isSameOrigin($_SERVER)) {
        denyRequest(403, 'This request came from another website and was blocked.');
    }
}

function wantsJson(): bool {
    if (str_contains($_SERVER['HTTP_ACCEPT'] ?? '', 'application/json') || str_contains($_SERVER['CONTENT_TYPE'] ?? '', 'application/json')
        || str_contains($_SERVER['SCRIPT_NAME'] ?? '', '/api/')) {
        return true;
    }
    foreach (headers_list() as $header) {
        if (stripos($header, 'content-type: application/json') === 0) {
            return true;
        }
    }
    return false;
}

function denyRequest(int $status, string $message): never {
    http_response_code($status);
    if (wantsJson()) {
        header('Content-Type: application/json');
        echo json_encode(['success' => false, 'message' => $message, 'error' => $message]);
    } else {
        echo '<!DOCTYPE html><meta charset="utf-8"><title>SafeSpace</title><p style="font-family:sans-serif;padding:2rem">'
            . htmlspecialchars($message) . ' <a href="dashboard.php">Back to SafeSpace</a></p>';
    }
    exit;
}

/** Starts a session for a user row (id, display_name, email, is_admin). */
function loginUser(Database $db, array $user): void {
    session_regenerate_id(true);
    $lang = $_SESSION['lang'] ?? null;
    $_SESSION = ['user_id' => (int)$user['id'], 'display_name' => $user['display_name'] ?: $user['email'],
        'email' => $user['email'], 'login_time' => time(), 'session_token' => bin2hex(random_bytes(32))];
    if ($lang) {
        $_SESSION['lang'] = $lang;
    }
    if ((int)($user['is_admin'] ?? 0) === 1) {
        $_SESSION['is_admin'] = true;
        $_SESSION['admin_name'] = $_SESSION['display_name'];
    }
    $agent = substr($_SERVER['HTTP_USER_AGENT'] ?? 'unknown', 0, 500);
    $db->insert('INSERT INTO user_sessions (user_id, session_token, ip_address, user_agent, device_type, is_active) VALUES (?, ?, ?, ?, ?, 1)',
        [$_SESSION['user_id'], sessionKey(), $_SERVER['REMOTE_ADDR'] ?? 'unknown', $agent, deviceType($agent)]);
    $db->update('UPDATE users SET last_login = NOW() WHERE id = ?', [$_SESSION['user_id']]);
}

/** What the database knows of the session token. The token itself is not stored. */
function sessionKey(): string {
    return hash('sha256', $_SESSION['session_token'] ?? '');
}

function deviceType(string $agent): string {
    $agent = strtolower($agent);
    if (str_contains($agent, 'ipad') || str_contains($agent, 'tablet')) {
        return 'tablet';
    }
    return preg_match('/mobile|android|iphone/', $agent) ? 'mobile' : 'desktop';
}

/** Why a user may not log in, or null if they may. */
function loginProblem(array $user): ?string {
    if ((int)($user['is_active'] ?? 1) !== 1) {
        return 'This account has been deactivated.';
    }
    return in_array($user['status'] ?? 'active', ['suspended', 'banned', 'inactive'], true) ? 'This account is suspended.' : null;
}

/** The logged in user's row, or null. Logs out users who were suspended, and sessions that were ended on another device. */
function currentUser(): ?array {
    static $user = false;
    if ($user !== false) {
        return $user;
    }
    $user = null;
    if (empty($_SESSION['user_id'])) {
        return null;
    }
    $db = new Database();
    $row = $db->fetchOne('SELECT u.id, u.email, u.display_name, u.is_admin, u.status, u.is_active FROM users u
        JOIN user_sessions s ON s.user_id = u.id AND s.session_token = ? AND s.is_active = 1 WHERE u.id = ?',
        [sessionKey(), $_SESSION['user_id']]);
    if (!$row || loginProblem($row) !== null || time() - ($_SESSION['login_time'] ?? 0) > 86400) {
        logoutUser($db);
        return null;
    }
    // The database decides who is an admin, not what the session once knew
    if ((int)$row['is_admin'] === 1) {
        $_SESSION['is_admin'] = true;
    } else {
        unset($_SESSION['is_admin'], $_SESSION['admin_name']);
    }
    return $user = $row;
}

function logoutUser(Database $db): void {
    if (!empty($_SESSION['session_token'])) {
        $db->update('UPDATE user_sessions SET is_active = 0, logout_time = NOW() WHERE session_token = ?', [sessionKey()]);
    }
    $_SESSION = [];
    if (session_status() === PHP_SESSION_ACTIVE) {
        session_regenerate_id(true);
    }
}

/** Ends all sessions of a user, except the current one if asked to. */
function endSessions(Database $db, int $userId, bool $keepCurrent): int {
    return $db->update('UPDATE user_sessions SET is_active = 0, logout_time = NOW() WHERE user_id = ? AND is_active = 1 AND session_token != ?',
        [$userId, $keepCurrent ? sessionKey() : '']);
}

/** Stops visitors. Returns the id of the logged in user. */
function requireLogin(): int {
    $user = currentUser();
    if (!$user) {
        if (wantsJson()) {
            denyRequest(401, 'Unauthorized. Please login.');
        }
        header('Location: login.html');
        exit;
    }
    return (int)$user['id'];
}

function isAdmin(): bool {
    return (int)(currentUser()['is_admin'] ?? 0) === 1;
}

/** Stops everyone but admins. */
function requireAdmin(): int {
    if (!isAdmin()) {
        if (wantsJson()) {
            denyRequest(403, 'Admin access required.');
        }
        header('Location: admin_login.php?error=not_authorized');
        exit;
    }
    return (int)currentUser()['id'];
}
