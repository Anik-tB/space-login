<?php
/** Logs in a user who signed in with Google, Facebook, GitHub or an email address at Firebase. */
require_once __DIR__ . '/includes/bootstrap.php';
require_once __DIR__ . '/includes/firebase.php';
header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    denyRequest(405, 'Invalid request method.');
}
if (!checkRateLimit('firebase-login ' . $_SERVER['REMOTE_ADDR'], 30, 300)) {
    denyRequest(429, 'Too many attempts. Please wait a few minutes.');
}
$input = json_decode(file_get_contents('php://input'), true);
$claims = verifyFirebaseToken((string)($input['idToken'] ?? ''), config('FIREBASE_PROJECT_ID', 'space-21c7e'), firebaseCertificates());
if (!$claims || empty($claims['email'])) {
    denyRequest(401, 'The sign-in could not be verified. Please try again.');
}

$db = new Database();
$uid = $claims['sub'];
$email = $claims['email'];
$provider = substr((string)($claims['firebase']['sign_in_provider'] ?? 'firebase'), 0, 32);
$verified = ($claims['email_verified'] ?? false) === true;
$columns = 'id, email, display_name, is_admin, status, is_active, firebase_uid';

$user = $db->fetchOne("SELECT $columns FROM users WHERE firebase_uid = ?", [$uid]);
if (!$user) {
    // Anyone can open a Firebase account with someone else's address, so an
    // existing account is only linked, and a new one only made, if it is confirmed
    if (!$verified) {
        denyRequest(403, 'Please confirm your email address first, then sign in again.');
    }
    $user = $db->fetchOne("SELECT $columns FROM users WHERE email = ?", [$email]);
    if ($user) {
        $db->update('UPDATE users SET firebase_uid = ?, provider = ?, email_verified = 1 WHERE id = ?', [$uid, $provider, $user['id']]);
    } else {
        $id = $db->insert("INSERT INTO users (email, display_name, firebase_uid, provider, created_at, email_verified, status) VALUES (?, ?, ?, ?, NOW(), 1, 'active')",
            [$email, mb_substr((string)($claims['name'] ?? ''), 0, 100), $uid, $provider]);
        $user = $db->fetchOne("SELECT $columns FROM users WHERE id = ?", [$id]);
    }
}
if ($problem = loginProblem($user)) {
    denyRequest(403, $problem);
}
loginUser($db, $user);
echo json_encode(['success' => true, 'message' => 'Logged in']);
