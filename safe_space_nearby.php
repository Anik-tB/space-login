<?php
require_once __DIR__ . '/includes/bootstrap.php';

$lang = $_SESSION['lang'] ?? 'en';
$lang_file = $lang === 'bn' ? 'lang_bn.php' : 'lang_en.php';
$L = include($lang_file);

// Get user ID from session
$userId = requireLogin();

// Redirect to the main safe space map
header('Location: safe_space_map.php');
exit;
?>

