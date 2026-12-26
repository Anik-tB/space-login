<?php
/** Hands out a file of uploads/ to those who may see it. The .htaccess file sends all requests for uploads/ here. */
require_once __DIR__ . '/includes/bootstrap.php';
require_once __DIR__ . '/includes/uploads.php';

$userId = requireLogin();
$path = (string)($_GET['path'] ?? '');
$db = new Database();
if (!mayViewFile(new SafeSpaceModels($db), $db, $path, $userId, isAdmin()) || !is_file(__DIR__ . '/' . $path)) {
    denyRequest(404, 'File not found.');
}
session_write_close();
$file = __DIR__ . '/' . $path;
$type = (new finfo(FILEINFO_MIME_TYPE))->file($file);
$shown = isset(UPLOAD_TYPES[$type]) && (UPLOAD_TYPES[$type][1] !== 'document' || $type === 'application/pdf');
header('Content-Type: ' . ($shown ? $type : 'application/octet-stream'));
header('Content-Disposition: ' . ($shown ? 'inline' : 'attachment') . '; filename="' . basename($path) . '"');
header('Content-Length: ' . filesize($file));
header('Cache-Control: private, max-age=300');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; sandbox");
readfile($file);
