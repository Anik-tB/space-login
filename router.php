<?php
/** Does the work of .htaccess for the built-in server: php -S localhost:8000 router.php */
$path = rawurldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));
if (preg_match('#^/uploads/.+#', $path)) {
    $_GET['path'] = ltrim($path, '/');
    require __DIR__ . '/file.php';
} elseif (preg_match('#^/(\.|includes/|database/|scripts/|storage/|logs/|tests/|vendor/|venv/|node_modules/)|\.(sql|py|sh|bat|md|lock|log|whl|txt)$|^/(composer|notification_config|leafnode)\.json$#', $path)) {
    http_response_code(403);
    echo 'Forbidden';
} else {
    return false;
}
