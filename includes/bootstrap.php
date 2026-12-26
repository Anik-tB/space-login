<?php
/**
 * First line of every page: settings, errors, security headers, the session,
 * and a stop for requests that other websites send in the name of a user.
 */
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/error_handler.php';
require_once __DIR__ . '/security.php';
require_once __DIR__ . '/Database.php';
require_once __DIR__ . '/auth.php';

date_default_timezone_set(config('APP_TIMEZONE', 'Asia/Dhaka'));
startSecureSession();
blockCrossSiteWrites();
