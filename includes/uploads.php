<?php
/**
 * Storing uploaded files, and deciding who may see them.
 * Type and extension come from the content of a file, never from its sender.
 */
const UPLOAD_TYPES = [
    'image/jpeg' => ['jpg', 'image', 10], 'image/png' => ['png', 'image', 10], 'image/gif' => ['gif', 'image', 10], 'image/webp' => ['webp', 'image', 10],
    'application/pdf' => ['pdf', 'document', 20], 'text/plain' => ['txt', 'document', 20], 'application/msword' => ['doc', 'document', 20],
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document' => ['docx', 'document', 20],
    'video/mp4' => ['mp4', 'video', 100], 'video/mpeg' => ['mpeg', 'video', 100], 'video/quicktime' => ['mov', 'video', 100],
    'video/x-msvideo' => ['avi', 'video', 100], 'video/webm' => ['webm', 'video', 100], 'video/3gpp' => ['3gp', 'video', 100],
    'video/ogg' => ['ogv', 'video', 100], 'video/x-flv' => ['flv', 'video', 100], 'video/x-ms-asf' => ['wmv', 'video', 100],
];

/**
 * @param array  $file  one file: name, tmp_name, size, error
 * @param string $kind  folder under uploads/
 * @param array  $allow kinds of content to accept: image, document, video
 * @return array path, name, type, category, size, extension, sha256
 */
function storeUpload(array $file, string $kind, array $allow = ['image', 'document', 'video']): array {
    $name = mb_substr(basename((string)$file['name']), 0, 200);
    if ($file['error'] !== UPLOAD_ERR_OK || !is_uploaded_file($file['tmp_name'])) {
        throw new RuntimeException("Could not upload $name.");
    }
    $type = (new finfo(FILEINFO_MIME_TYPE))->file($file['tmp_name']);
    if (!isset(UPLOAD_TYPES[$type]) || !in_array(UPLOAD_TYPES[$type][1], $allow, true)) {
        throw new RuntimeException("File type not allowed: $name");
    }
    [$extension, $category, $maxMb] = UPLOAD_TYPES[$type];
    $size = filesize($file['tmp_name']);
    if ($size > $maxMb * 1024 * 1024) {
        throw new RuntimeException("File too large: $name (max $maxMb MB)");
    }
    $root = dirname(__DIR__);
    if (!is_dir("$root/uploads/$kind")) {
        mkdir("$root/uploads/$kind", 0750, true);
    }
    $path = "uploads/$kind/" . bin2hex(random_bytes(16)) . ".$extension";
    $hash = hash_file('sha256', $file['tmp_name']);
    if (!move_uploaded_file($file['tmp_name'], "$root/$path")) {
        throw new RuntimeException("Could not save $name.");
    }
    return ['path' => $path, 'name' => $name, 'type' => $type, 'category' => $category, 'size' => $size, 'extension' => $extension, 'sha256' => $hash];
}

/** Turns $_FILES['x'] of an <input multiple> into a list of single files, without the empty ones. */
function uploadedFiles(array $files): array {
    $list = [];
    foreach ((array)($files['name'] ?? []) as $i => $name) {
        if ($files['error'][$i] !== UPLOAD_ERR_NO_FILE) {
            $list[] = ['name' => $name, 'tmp_name' => $files['tmp_name'][$i], 'size' => $files['size'][$i], 'error' => $files['error'][$i]];
        }
    }
    return $list;
}

function mayManageReport(array $report, int $userId, bool $isAdmin): bool {
    return $isAdmin || (int)$report['user_id'] === $userId;
}

function mayViewReport(array $report, int $userId, bool $isAdmin): bool {
    return (int)$report['is_public'] === 1 || mayManageReport($report, $userId, $isAdmin);
}

/** Members see everything of a group, others only what a public, active group shares. */
function mayViewGroup(?array $group, bool $isMember, int $userId, bool $isAdmin): bool {
    if (!$group) {
        return false;
    }
    return $isAdmin || $isMember || (int)$group['created_by'] === $userId
        || ($group['status'] === 'active' && $group['privacy_level'] === 'public');
}

function mayViewFile(SafeSpaceModels $models, Database $db, string $path, int $userId, bool $isAdmin): bool {
    if (!preg_match('#^uploads/(evidence|nid|group_media|profile_pictures)/([A-Za-z0-9._-]+)$#', $path, $m) || $m[2][0] === '.') {
        return false;
    }
    switch ($m[1]) {
        case 'profile_pictures':
            return true;
        case 'nid':
            return $isAdmin || (bool)$db->fetchOne('SELECT id FROM users WHERE id = ? AND (nid_front_photo = ? OR nid_back_photo = ?)', [$userId, $path, $path]);
        case 'group_media':
            $media = $db->fetchOne("SELECT group_id FROM group_media WHERE file_path = ? AND status = 'active'", [$path]);
            return $media && mayViewGroup($models->getNeighborhoodGroupById($media['group_id']), (bool)$models->isGroupMember($media['group_id'], $userId), $userId, $isAdmin);
        default:
            // The name is matched as text: "_" must not stand for any character
            $rows = $db->fetchAll('SELECT user_id, is_public FROM incident_reports WHERE INSTR(evidence_files, ?) > 0', [$m[2]]);
            foreach ($rows as $report) {
                if (mayViewReport($report, $userId, $isAdmin)) {
                    return true;
                }
            }
            return false;
    }
}
