<?php
/** The mysqli connection as $conn, for pages that do not use the Database class. */
require_once __DIR__ . '/includes/Database.php';
$conn = (new Database())->getConnection();
