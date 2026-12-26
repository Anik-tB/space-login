<?php
/**
 * Admin Navigation Helper
 * Checks if user is admin and returns admin navigation link
 */
function getAdminNavLink() {
    try {
        if (isAdmin()) {
            return '<a href="admin_dashboard.php" class="text-white/70 hover:text-white transition-colors duration-200 flex items-center gap-2">
                        <i data-lucide="shield-check" class="w-4 h-4"></i>
                        <span>Admin Panel</span>
                    </a>';
        }
    } catch (Exception $e) {
        // Silently fail
    }

    return '';
}
?>

