<?php
/** Run every minute, e.g. from cron: * * * * * php /path/to/scripts/check-overdue-walks.php */
PHP_SAPI === 'cli' || exit(1);
require __DIR__ . '/../includes/bootstrap.php';
require __DIR__ . '/../includes/walks.php';
$db = new Database();
$late = alertOverdueWalks($db, new SafeSpaceModels($db));
if ($late) {
    echo 'Alerted for walk ' . implode(', ', $late) . "\n";
}
