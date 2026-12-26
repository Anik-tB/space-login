<?php
require_once __DIR__ . '/includes/bootstrap.php';

if (isset($_GET['lang']) && in_array($_GET['lang'], ['en', 'bn'])) {
    $_SESSION['lang'] = $_GET['lang'];
}
// Back to the page the user came from, but never to another website
$ref = parse_url($_SERVER['HTTP_REFERER'] ?? '', PHP_URL_HOST) === parse_url('http://' . ($_SERVER['HTTP_HOST'] ?? ''), PHP_URL_HOST)
    ? $_SERVER['HTTP_REFERER'] : 'dashboard.php';
header('Location: ' . $ref);
exit;