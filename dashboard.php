<?php
/** The start page of a user. Every number on it is counted in the database. */
require_once __DIR__ . '/includes/bootstrap.php';
$userId = requireLogin();
$bn = ($_SESSION['lang'] ?? 'en') === 'bn';
$t = fn(string $en, string $bangla): string => $bn ? $bangla : $en;
$e = fn($text): string => htmlspecialchars((string)$text);
$db = new Database();

$user = currentUser($db);
$name = $user['display_name'] ?: explode('@', $user['email'])[0];
$contacts = (int)$db->fetchOne('SELECT COUNT(*) AS n FROM emergency_contacts WHERE user_id = ? AND is_active = 1', [$userId])['n'];
$panic = $db->fetchOne("SELECT id, triggered_at, responders_count FROM panic_alerts WHERE user_id = ? AND status IN ('active', 'acknowledged') ORDER BY id DESC LIMIT 1", [$userId]);
$walk = $db->fetchOne("SELECT destination, expected_end FROM walk_sessions WHERE user_id = ? AND status = 'active' ORDER BY id DESC LIMIT 1", [$userId]);
$reports = $db->fetchAll('SELECT id, title, status, severity, reported_date FROM incident_reports WHERE user_id = ? ORDER BY id DESC LIMIT 4', [$userId]);
$notifications = $db->fetchAll('SELECT title, message, action_url, is_read, created_at FROM notifications WHERE user_id = ? ORDER BY id DESC LIMIT 5', [$userId]);
$alerts = $db->fetchAll("SELECT title, location_name, severity, start_time FROM alerts WHERE is_active = 1 AND (end_time IS NULL OR end_time > NOW())
    AND start_time > DATE_SUB(NOW(), INTERVAL 30 DAY) ORDER BY start_time DESC LIMIT 4");
$counts = $db->fetchOne("SELECT
    (SELECT COUNT(*) FROM incident_reports WHERE incident_date >= DATE_SUB(CURDATE(), INTERVAL 29 DAY)) AS now,
    (SELECT COUNT(*) FROM incident_reports WHERE incident_date >= DATE_SUB(CURDATE(), INTERVAL 59 DAY) AND incident_date < DATE_SUB(CURDATE(), INTERVAL 29 DAY)) AS before_now,
    (SELECT COUNT(*) FROM incident_reports WHERE status = 'resolved' AND incident_date >= DATE_SUB(CURDATE(), INTERVAL 29 DAY)) AS resolved,
    (SELECT COUNT(*) FROM safe_spaces WHERE status = 'active') AS places");
$perDay = array_column($db->fetchAll('SELECT DATE(incident_date) AS day, COUNT(*) AS n FROM incident_reports WHERE incident_date >= DATE_SUB(CURDATE(), INTERVAL 29 DAY) GROUP BY day'), 'n', 'day');
$days = [];
for ($i = 29; $i >= 0; $i--) {
    $day = date('Y-m-d', strtotime("-$i days"));
    $days[$day] = (int)($perDay[$day] ?? 0);
}
$categories = $db->fetchAll('SELECT category, COUNT(*) AS n FROM incident_reports WHERE incident_date >= DATE_SUB(CURDATE(), INTERVAL 89 DAY) GROUP BY category ORDER BY n DESC LIMIT 5');

$statusNames = ['pending' => $t('Waiting', 'অপেক্ষায়'), 'under_review' => $t('Under review', 'যাচাই চলছে'), 'investigating' => $t('Investigating', 'তদন্ত চলছে'),
    'resolved' => $t('Resolved', 'সমাধান হয়েছে'), 'closed' => $t('Closed', 'বন্ধ'), 'disputed' => $t('Disputed', 'বিতর্কিত')];
$links = [
    ['community_alerts.php', '🔔', $t('Community alerts', 'কমিউনিটি সতর্কতা')], ['safe_space_map.php', '🗺️', $t('Safety map', 'নিরাপত্তা মানচিত্র')],
    ['safe_space_nearby.php', '🏠', $t('Safe places nearby', 'কাছের নিরাপদ স্থান')], ['emergency_services.php', '🚑', $t('Emergency services', 'জরুরি সেবা')],
    ['community_groups.php', '👥', $t('Groups', 'গ্রুপ')], ['legal_aid.php', '⚖️', $t('Legal aid', 'আইনি সহায়তা')],
    ['medical_support.php', '🩺', $t('Medical support', 'চিকিৎসা সহায়তা')], ['safety_education.php', '🎓', $t('Safety courses', 'নিরাপত্তা কোর্স')],
    ['safety_scores.php', '📊', $t('Area scores', 'এলাকার স্কোর')], ['safety_resources.php', '📚', $t('Resources', 'তথ্যভাণ্ডার')],
    ['dispute_center.php', '📝', $t('Disputes', 'আপত্তি')], ['my_emergencies.php', '🆘', $t('My emergencies', 'আমার জরুরি অবস্থা')],
];
$nearbyText = [
    'title' => $t('Emergency nearby', 'কাছেই জরুরি অবস্থা'), 'off' => $t('See when someone near you needs help. This uses your location.', 'কাছে কারও সাহায্য দরকার হলে দেখুন। এতে আপনার অবস্থান লাগে।'),
    'on' => $t('Turn on', 'চালু করুন'), 'finding' => $t('Finding your location...', 'আপনার অবস্থান খোঁজা হচ্ছে...'), 'denied' => $t('Your location is not available.', 'আপনার অবস্থান পাওয়া যায়নি।'),
    'none' => $t('Nobody near you needs help right now.', 'এখন কাছে কারও সাহায্য লাগছে না।'), 'failed' => $t('Could not load this. Please try again.', 'লোড করা যায়নি। আবার চেষ্টা করুন।'),
    'help' => $t('I can help', 'আমি সাহায্য করতে পারি'), 'coming' => $t('They know you are coming', 'তাকে জানানো হয়েছে'), 'map' => $t('Directions', 'পথ দেখুন'),
    'responders' => $t('%d on the way', '%d জন আসছেন'), 'confirm' => $t('Tell this person that you are coming? Only go if it is safe for you.', 'আপনি আসছেন, তাকে জানাবেন? নিজের জন্য নিরাপদ হলেই যাবেন।'),
];
$change = $counts['before_now'] > 0 ? round(($counts['now'] - $counts['before_now']) / $counts['before_now'] * 100) : null;
$peak = max(1, max($days));
?>
<!DOCTYPE html>
<html lang="<?= $bn ? 'bn' : 'en' ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= $t('Dashboard', 'ড্যাশবোর্ড') ?> - SafeSpace</title>
    <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90'>🛡️</text></svg>">
    <link rel="stylesheet" href="home.css">
    <script>document.documentElement.dataset.theme = localStorage.getItem('safespace-theme') || 'dark';</script>
</head>
<body>
    <header>
        <a class="brand" href="dashboard.php">🛡️ SafeSpace</a>
        <nav>
            <?php if (isAdmin()): ?><a href="admin_dashboard.php"><?= $t('Admin', 'অ্যাডমিন') ?></a><?php endif; ?>
            <a href="set_lang.php?lang=<?= $bn ? 'en' : 'bn' ?>"><?= $bn ? 'English' : 'বাংলা' ?></a>
            <button type="button" id="theme" aria-label="<?= $t('Light or dark', 'আলো বা অন্ধকার') ?>">◐</button>
            <details>
                <summary><?= $e($name) ?></summary>
                <div>
                    <a href="profile.php"><?= $t('Profile', 'প্রোফাইল') ?></a>
                    <a href="settings.php"><?= $t('Settings', 'সেটিংস') ?></a>
                    <a href="logout.php"><?= $t('Log out', 'লগ আউট') ?></a>
                </div>
            </details>
        </nav>
    </header>
    <main>
        <h1><?= $t('Hello', 'হ্যালো') ?>, <?= $e($name) ?></h1>

        <?php if ($panic): ?>
            <p class="notice danger"><strong><?= $t('Your emergency alert is active.', 'আপনার জরুরি সতর্কতা চালু আছে।') ?></strong>
                <?= $e(str_replace('%d', $panic['responders_count'], $nearbyText['responders'])) ?>.
                <a href="panic_button.php?alert=<?= (int)$panic['id'] ?>"><?= $t('Open it', 'দেখুন') ?></a></p>
        <?php endif; ?>
        <?php if ($walk): ?>
            <p class="notice"><strong><?= $t('You are on a walk', 'আপনি পথে আছেন') ?><?= $walk['destination'] ? ': ' . $e($walk['destination']) : '' ?>.</strong>
                <?= $walk['expected_end'] ? $t('Expected by ', 'পৌঁছানোর কথা ') . date('H:i', strtotime($walk['expected_end'])) . '.' : '' ?>
                <a href="walk_with_me.php"><?= $t('Open it', 'দেখুন') ?></a></p>
        <?php endif; ?>
        <?php if (!$contacts): ?>
            <p class="notice"><strong><?= $t('You have no emergency contacts yet.', 'আপনার এখনো কোনো জরুরি যোগাযোগ নেই।') ?></strong>
                <?= $t('An SOS reaches nobody you know without them.', 'তাই SOS দিলে আপনার পরিচিত কেউ জানবে না।') ?>
                <a href="emergency_contacts.php"><?= $t('Add someone', 'যোগ করুন') ?></a></p>
        <?php endif; ?>

        <section class="actions">
            <a class="sos" href="panic_button.php"><b>SOS</b><?= $t('Alert my contacts', 'আমার মানুষদের জানাও') ?></a>
            <a href="walk_with_me.php"><b>🚶</b><?= $t('Walk With Me', 'আমার সাথে হাঁটো') ?></a>
            <a href="fake_call.php"><b>📞</b><?= $t('Fake call', 'নকল কল') ?></a>
            <a href="report_incident.php"><b>✍️</b><?= $t('Report an incident', 'ঘটনা জানান') ?></a>
            <a href="emergency_contacts.php"><b><?= $contacts ?></b><?= $t('Emergency contacts', 'জরুরি যোগাযোগ') ?></a>
            <a href="tel:999"><b>999</b><?= $t('Police, fire, ambulance', 'পুলিশ, ফায়ার, অ্যাম্বুলেন্স') ?></a>
        </section>

        <div class="columns">
            <section class="card">
                <h2><?= $nearbyText['title'] ?></h2>
                <div id="nearby-alerts" aria-live="polite" data-text="<?= $e(json_encode($nearbyText, JSON_UNESCAPED_UNICODE)) ?>"></div>
            </section>

            <section class="card">
                <h2><?= $t('My reports', 'আমার রিপোর্ট') ?></h2>
                <?php if (!$reports): ?><p class="muted"><?= $t('You have not reported anything.', 'আপনি এখনো কিছু জানাননি।') ?></p><?php endif; ?>
                <ul>
                    <?php foreach ($reports as $report): ?>
                        <li><a href="view_report.php?id=<?= (int)$report['id'] ?>"><?= $e($report['title']) ?></a>
                            <span class="tag <?= $e($report['status']) ?>"><?= $e($statusNames[$report['status']] ?? $report['status']) ?></span></li>
                    <?php endforeach; ?>
                </ul>
                <?php if ($reports): ?><a class="more" href="my_reports.php"><?= $t('All my reports', 'আমার সব রিপোর্ট') ?></a><?php endif; ?>
            </section>

            <section class="card">
                <h2><?= $t('Messages', 'বার্তা') ?></h2>
                <?php if (!$notifications): ?><p class="muted"><?= $t('Nothing new.', 'নতুন কিছু নেই।') ?></p><?php endif; ?>
                <ul>
                    <?php foreach ($notifications as $message): $link = preg_match('#^/?([a-z_]+\.php(\?[\w=&-]*)?)$#', (string)$message['action_url'], $m) ? $m[1] : ''; ?>
                        <li><span><?= $link ? '<a href="' . $e($link) . '">' : '' ?><?= $e($message['title']) ?><?= $link ? '</a>' : '' ?>
                            <small><?= $e($message['message']) ?></small></span>
                            <time><?= date('j M', strtotime($message['created_at'])) ?></time></li>
                    <?php endforeach; ?>
                </ul>
            </section>

            <section class="card">
                <h2><?= $t('Alerts of the last 30 days', 'গত ৩০ দিনের সতর্কতা') ?></h2>
                <?php if (!$alerts): ?><p class="muted"><?= $t('No active alerts.', 'কোনো সতর্কতা চালু নেই।') ?></p><?php endif; ?>
                <ul>
                    <?php foreach ($alerts as $alert): ?>
                        <li><span><?= $e($alert['title']) ?><small><?= $e($alert['location_name']) ?></small></span><span class="tag <?= $e($alert['severity']) ?>"><?= $e($alert['severity']) ?></span></li>
                    <?php endforeach; ?>
                </ul>
                <a class="more" href="community_alerts.php"><?= $t('All alerts', 'সব সতর্কতা') ?></a>
            </section>

            <section class="card wide">
                <h2><?= $t('Incidents in the last 30 days', 'গত ৩০ দিনের ঘটনা') ?></h2>
                <div class="numbers">
                    <div><b><?= (int)$counts['now'] ?></b><?= $t('reported', 'জানানো হয়েছে') ?></div>
                    <div><b><?= $change === null ? '–' : ($change > 0 ? '+' : '') . $change . '%' ?></b><?= $t('against the 30 days before', 'আগের ৩০ দিনের তুলনায়') ?></div>
                    <div><b><?= (int)$counts['resolved'] ?></b><?= $t('resolved', 'সমাধান হয়েছে') ?></div>
                    <div><b><?= (int)$counts['places'] ?></b><?= $t('safe places', 'নিরাপদ স্থান') ?></div>
                </div>
                <div class="chart" role="img" aria-label="<?= $e($t("Incidents per day, at most $peak", "প্রতিদিনের ঘটনা, সর্বোচ্চ $peak")) ?>">
                    <?php foreach ($days as $day => $n): ?><i style="height:<?= round($n / $peak * 100) ?>%" title="<?= date('j M', strtotime($day)) ?>: <?= $n ?>"></i><?php endforeach; ?>
                </div>
                <p class="axis"><span><?= date('j M', strtotime('-29 days')) ?></span><span><?= $t('today', 'আজ') ?></span></p>
                <?php foreach ($categories as $category): ?>
                    <p class="bar"><span><?= $e(ucfirst(str_replace('_', ' ', $category['category']))) ?></span><meter max="<?= (int)$categories[0]['n'] ?>" value="<?= (int)$category['n'] ?>"></meter><span><?= (int)$category['n'] ?></span></p>
                <?php endforeach; ?>
                <?php if ($categories): ?><p class="muted"><?= $t('Kinds of incidents in the last 90 days', 'গত ৯০ দিনের ঘটনার ধরন') ?></p><?php endif; ?>
            </section>
        </div>

        <h2><?= $t('More', 'আরও') ?></h2>
        <nav class="links">
            <?php foreach ($links as [$url, $icon, $label]): ?><a href="<?= $url ?>"><span aria-hidden="true"><?= $icon ?></span><?= $label ?></a><?php endforeach; ?>
        </nav>
    </main>
    <script src="js/nearby-alerts.js"></script>
    <script>
        document.getElementById('theme').onclick = () => {
            const root = document.documentElement;
            root.dataset.theme = root.dataset.theme === 'dark' ? 'light' : 'dark';
            localStorage.setItem('safespace-theme', root.dataset.theme);
        };
    </script>
</body>
</html>
