<?php
require_once __DIR__ . '/includes/bootstrap.php';
try {
    logoutUser(new Database());
} catch (Exception $e) {
    error_log('Logout error: ' . $e->getMessage());
    $_SESSION = [];
}
header('Location: index.html');
