/**
 * Emergencies near the user, in the element #nearby-alerts.
 * The location is only asked for when the user turns this on.
 */
(() => {
  const box = document.getElementById('nearby-alerts');
  if (!box) return;
  const text = JSON.parse(box.dataset.text);
  let position = null;
  let known = null;
  let watching = false;

  function el(tag, content, properties = {}) {
    const element = Object.assign(document.createElement(tag), properties);
    element.append(...[].concat(content));
    return element;
  }

  function say(message, button) {
    box.replaceChildren(el('p', message, { className: 'muted' }), ...(button ? [button] : []));
  }

  async function send(url, data) {
    const response = await fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) });
    return response.json();
  }

  async function help(alert, button) {
    if (!confirm(text.confirm)) return;
    button.disabled = true;
    try {
      const answer = await send('api/respond_to_alert.php', {
        alert_id: alert.id, current_lat: position.latitude, current_lng: position.longitude, eta: Math.max(1, Math.ceil(alert.distance.km * 5)),
      });
      button.textContent = answer.success ? text.coming : answer.error || answer.message;
    } catch {
      button.textContent = text.failed;
      button.disabled = false;
    }
  }

  function card(alert) {
    const button = el('button', text.help, { type: 'button', className: 'button danger' });
    button.onclick = () => help(alert, button);
    return el('article', [
      el('h3', `${alert.distance.display} · ${alert.time_ago}`),
      el('p', alert.location.name || ''),
      ...(alert.message ? [el('p', alert.message, { className: 'muted' })] : []),
      el('p', text.responders.replace('%d', alert.responders_count), { className: 'muted' }),
      el('div', [button, el('a', text.map, {
        className: 'button', target: '_blank', rel: 'noopener',
        href: `https://www.google.com/maps/dir/?api=1&destination=${alert.location.lat},${alert.location.lng}`,
      })], { className: 'row' }),
    ], { className: 'emergency' });
  }

  function announce(alerts) {
    if (known && 'Notification' in window && Notification.permission === 'granted') {
      for (const alert of alerts) {
        if (!known.has(alert.id)) new Notification(text.title, { body: alert.distance.display, tag: `alert-${alert.id}` });
      }
    }
    known = new Set(alerts.map((alert) => alert.id));
  }

  async function refresh() {
    try {
      const response = await fetch(`api/get_nearby_alerts.php?lat=${position.latitude}&lng=${position.longitude}`);
      const answer = await response.json();
      if (!answer.success) throw new Error(answer.error);
      announce(answer.alerts);
      answer.alerts.length ? box.replaceChildren(...answer.alerts.map(card)) : say(answer.message || text.none);
    } catch {
      say(text.failed);
    }
  }

  function start() {
    say(text.finding);
    navigator.geolocation.getCurrentPosition(async ({ coords }) => {
      position = coords;
      localStorage.setItem('safespace-nearby', 'on');
      send('api/update_user_location.php', { lat: coords.latitude, lng: coords.longitude }).catch(() => {});
      await refresh();
      if (!watching) {
        watching = true;
        setInterval(() => document.visibilityState === 'visible' && refresh(), 30000);
        navigator.geolocation.watchPosition(({ coords: now }) => { position = now; }, () => {}, { maximumAge: 60000 });
      }
    }, () => {
      localStorage.removeItem('safespace-nearby');
      say(text.denied, turnOn());
    }, { timeout: 15000, maximumAge: 60000 });
  }

  function turnOn() {
    const button = el('button', text.on, { type: 'button', className: 'button' });
    button.onclick = () => {
      if ('Notification' in window) Notification.requestPermission();
      start();
    };
    return button;
  }

  if (!navigator.geolocation) say(text.denied);
  else if (localStorage.getItem('safespace-nearby')) start();
  else say(text.off, turnOn());
})();
