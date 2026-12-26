<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tracking Walk - SafeSpace</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
    <style>
        body { margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        #map { height: 100vh; width: 100%; }
        .info-panel {
            position: absolute;
            bottom: 20px;
            left: 20px;
            right: 20px;
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
            z-index: 1000;
            max-width: 400px;
            margin: 0 auto;
        }
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.9em;
            font-weight: 600;
            margin-bottom: 10px;
        }
        .status-active { background: #dbeafe; color: #1e40af; }
        .status-completed { background: #dcfce7; color: #166534; }
        .status-emergency { background: #fee2e2; color: #991b1b; animation: pulse 1s infinite; }

        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }
    </style>
</head>
<body>
    <div id="map"></div>
    <div class="info-panel">
        <div id="statusBadge" class="status-badge status-active">Connecting...</div>
        <h2 id="title" style="margin: 0 0 5px 0;">Live Tracking</h2>
        <p id="due" style="margin: 0; color: #64748b; font-size: 0.9em;"></p>
        <p style="margin: 0; color: #64748b; font-size: 0.9em;">Last update: <span id="lastUpdate">Never</span></p>
        <p id="call" hidden style="margin: 10px 0 0;"><a href="tel:999" style="color:#b91c1c;font-weight:700">Call 999</a></p>
    </div>

    <script>
        const urlParams = new URLSearchParams(window.location.search);
        const token = urlParams.get('token');

        const map = L.map('map').setView([0, 0], 2);
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '© OpenStreetMap contributors'
        }).addTo(map);

        const marker = L.marker([0, 0]).addTo(map);
        let firstUpdate = true;
        const time = (seconds) => new Date(seconds * 1000).toLocaleTimeString();

        async function refresh() {
            let walk;
            try {
                walk = await (await fetch('api/walk_track.php?token=' + encodeURIComponent(token))).json();
            } catch (e) {
                document.getElementById('statusBadge').innerText = 'No connection, trying again...';
                return;
            }
            if (!walk.success) {
                document.getElementById('statusBadge').innerText = walk.message;
                clearInterval(timer);
                return;
            }
            document.getElementById('title').innerText = walk.name + (walk.destination ? ' → ' + walk.destination : '');
            document.getElementById('due').innerText = walk.due && walk.status === 'active' ? 'Expected by ' + time(walk.due) : '';
            document.getElementById('call').hidden = walk.status !== 'emergency';
            if (walk.lat !== null) {
                marker.setLatLng([walk.lat, walk.lng]);
                firstUpdate ? map.setView([walk.lat, walk.lng], 16) : map.panTo([walk.lat, walk.lng]);
                firstUpdate = false;
            }
            if (walk.seen) document.getElementById('lastUpdate').innerText = time(walk.seen);
            updateStatus(walk.status);
            if (walk.status === 'completed') clearInterval(timer);
        }
        const timer = setInterval(refresh, 5000);
        refresh();

        function updateStatus(status) {
            const badge = document.getElementById('statusBadge');
            badge.className = 'status-badge';

            if (status === 'active') {
                badge.classList.add('status-active');
                badge.innerText = '● Live Tracking';
            } else if (status === 'completed') {
                badge.classList.add('status-completed');
                badge.innerText = '✓ Arrived Safely';
            } else if (status === 'emergency') {
                badge.classList.add('status-emergency');
                badge.innerText = '⚠ SOS ALERT';
            }
        }
    </script>
</body>
</html>
