<?php
/** Pausing an account, or deleting it with everything that belongs to it. */
require_once __DIR__ . '/includes/bootstrap.php';
$userId = requireLogin();
$db = new Database();
$user = $db->fetchOne('SELECT email, password, nid_front_photo, nid_back_photo, profile_picture FROM users WHERE id = ?', [$userId]);
$error = '';

/** The files of a user: evidence, ID photos, picture and what they shared in groups. */
function filesOfUser(Database $db, int $userId, array $user): array {
    $files = [$user['nid_front_photo'], $user['nid_back_photo'], $user['profile_picture']];
    foreach ($db->fetchAll('SELECT evidence_files FROM incident_reports WHERE user_id = ? AND evidence_files IS NOT NULL', [$userId]) as $report) {
        foreach (json_decode($report['evidence_files'], true) ?: [] as $file) {
            $files[] = is_array($file) ? ($file['path'] ?? '') : $file;
        }
    }
    foreach ($db->fetchAll('SELECT file_path FROM group_media WHERE uploaded_by = ?', [$userId]) as $media) {
        $files[] = $media['file_path'];
    }
    return array_filter($files, fn($path) => preg_match('#^uploads/[a-z_]+/[A-Za-z0-9._-]+$#', (string)$path));
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // Accounts that only use Google or GitHub have no password: they type their email address
    $confirmed = $user['password'] ? password_verify(trim((string)($_POST['confirm'] ?? '')), $user['password'])
        : strcasecmp(trim((string)($_POST['confirm'] ?? '')), $user['email']) === 0;
    if (!checkRateLimit("delete-account $userId", 5, 900)) {
        $error = 'Too many attempts. Please wait 15 minutes.';
    } elseif (!$confirmed) {
        $error = $user['password'] ? 'Password is incorrect.' : 'The email address does not match.';
    } elseif (($_POST['action'] ?? '') === 'deactivate') {
        $db->update('UPDATE users SET is_active = 0, is_online = 0 WHERE id = ?', [$userId]);
        endSessions($db, $userId, false);
        logoutUser($db);
        header('Location: login.html');
        exit;
    } elseif (($_POST['action'] ?? '') === 'delete') {
        $files = filesOfUser($db, $userId, $user);
        $db->beginTransaction();
        try {
            $db->delete('DELETE FROM walk_sessions WHERE user_id = ?', [$userId]);
            $db->delete('DELETE FROM group_media WHERE uploaded_by = ?', [$userId]);
            $db->delete('DELETE FROM incident_reports WHERE user_id = ?', [$userId]);
            $db->delete('DELETE FROM alerts WHERE source_user_id = ?', [$userId]);
            // The audit log keeps copies of the rows it saw
            $db->delete("DELETE FROM audit_logs WHERE user_id = ? OR (table_name = 'users' AND record_id = ?)", [$userId, $userId]);
            $db->delete('DELETE FROM users WHERE id = ?', [$userId]);
            $db->commit();
        } catch (Exception $e) {
            $db->rollback();
            error_log('Account deletion failed: ' . $e->getMessage());
            $error = 'The account could not be deleted. Please contact the administrator.';
        }
        if (!$error) {
            foreach ($files as $path) {
                @unlink(__DIR__ . '/' . $path);
            }
            $_SESSION = [];
            header('Location: register.html');
            exit;
        }
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your account - SafeSpace</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="design-system.css">
    <link rel="stylesheet" href="dashboard-styles.css">
</head>
<body class="bg-gradient-to-br from-slate-900 via-purple-900 to-slate-900 min-h-screen flex items-center justify-center p-4">
    <main class="card card-glass max-w-md w-full p-6 text-white">
        <h1 class="text-xl font-bold mb-2">Pause or delete your account</h1>
        <p class="text-sm text-white/70 mb-4">A paused account keeps its data, but nobody can log in until an administrator opens it again.
            Deleting removes your reports, contacts, evidence and ID photos for good. You can <a class="underline" href="export_data.php">download your data</a> first.</p>
        <?php if ($error): ?><p class="text-red-300 mb-4" role="alert"><?= htmlspecialchars($error) ?></p><?php endif; ?>
        <form method="post" class="space-y-4">
            <label class="block text-sm"><?= $user['password'] ? 'Your password' : 'Type your email address to confirm' ?>
                <input type="<?= $user['password'] ? 'password' : 'email' ?>" name="confirm" required class="form-input mt-2 w-full" autocomplete="off">
            </label>
            <button type="submit" name="action" value="deactivate" class="btn btn-outline w-full">Pause my account</button>
            <button type="submit" name="action" value="delete" class="btn w-full bg-red-600 text-white" onclick="return confirm('Delete everything? This cannot be undone.')">Delete everything for good</button>
        </form>
        <p class="mt-4 text-sm"><a class="underline" href="settings.php">Back to settings</a></p>
    </main>
</body>
</html>
