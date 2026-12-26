<?php
/** A fake incoming call: a reason to leave a situation that does not feel right. */
require_once __DIR__ . '/includes/bootstrap.php';
requireLogin();
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Phone</title>
    <style>
        * { box-sizing: border-box; margin: 0; }
        body { font-family: system-ui, sans-serif; background: #0f172a; color: #fff; min-height: 100dvh; display: grid; place-items: center; padding: 1rem; }
        section { width: 100%; max-width: 24rem; }
        [hidden] { display: none !important; }
        label { display: block; margin: 1rem 0 .4rem; font-size: .9rem; color: #cbd5e1; }
        input, select, button { width: 100%; padding: .8rem; border-radius: .7rem; border: 1px solid #334155; background: #1e293b; color: #fff; font: inherit; }
        button { cursor: pointer; background: #2563eb; border: 0; margin-top: 1.2rem; font-weight: 600; }
        a { color: #93c5fd; display: block; margin-top: 1rem; text-align: center; }
        #call { text-align: center; min-height: 90dvh; display: flex; flex-direction: column; justify-content: space-between; padding: 3rem 0; }
        #avatar { width: 7rem; height: 7rem; border-radius: 50%; background: #475569; display: grid; place-items: center; font-size: 3rem; margin: 0 auto 1.2rem; }
        #call h1 { font-weight: 500; font-size: 2rem; }
        .round { width: 4.6rem; height: 4.6rem; border-radius: 50%; font-size: 1.7rem; margin: 0; }
        .row { display: flex; justify-content: space-around; }
        #waiting { text-align: center; color: #1e293b; }
    </style>
</head>
<body>
    <section id="setup">
        <h1>Fake call</h1>
        <p style="color:#94a3b8;margin-top:.5rem">Your phone will ring as if someone calls. Keep this page open.</p>
        <label for="name">Who is calling?</label>
        <input id="name" value="Ammu" maxlength="30">
        <label for="delay">When?</label>
        <select id="delay"><option value="3">In 3 seconds</option><option value="15" selected>In 15 seconds</option><option value="60">In 1 minute</option><option value="300">In 5 minutes</option></select>
        <button id="start">Start</button>
        <a href="panic_button.php">In danger? Go to the panic button</a>
        <a href="dashboard.php">Back to dashboard</a>
    </section>
    <section id="waiting" hidden>Tap to cancel</section>
    <section id="call" hidden>
        <div><div id="avatar"></div><h1 id="caller"></h1><p id="state" style="margin-top:.6rem;color:#cbd5e1">Incoming call</p></div>
        <div class="row">
            <button class="round" id="end" style="background:#dc2626" aria-label="Decline or hang up">✕</button>
            <button class="round" id="answer" style="background:#16a34a" aria-label="Answer">✆</button>
        </div>
    </section>
    <script>
        const $ = (id) => document.getElementById(id);
        let audio, timer, ringing, clock;
        function show(id) { for (const s of ['setup', 'waiting', 'call']) $(s).hidden = s !== id; }
        function ring() {
            for (const start of [0, 0.5]) for (const tone of [440, 480]) {
                const o = audio.createOscillator(), g = audio.createGain();
                o.frequency.value = tone; g.gain.value = 0.12;
                o.connect(g).connect(audio.destination);
                o.start(audio.currentTime + start); o.stop(audio.currentTime + start + 0.35);
            }
            navigator.vibrate?.([400, 150, 400]);
        }
        function stop() { clearTimeout(timer); clearInterval(ringing); clearInterval(clock); navigator.vibrate?.(0); }
        $('start').onclick = () => {
            audio ??= new AudioContext(); // allowed only after a tap, so it is made here
            show('waiting');
            timer = setTimeout(() => {
                const name = $('name').value.trim() || 'Unknown';
                $('caller').textContent = name; $('avatar').textContent = name[0].toUpperCase();
                $('state').textContent = 'Incoming call'; $('answer').hidden = false;
                show('call'); ring(); ringing = setInterval(ring, 2500);
            }, $('delay').value * 1000);
        };
        $('waiting').onclick = $('end').onclick = () => { stop(); show('setup'); };
        $('answer').onclick = () => {
            stop(); $('answer').hidden = true;
            let seconds = 0;
            const tick = () => { $('state').textContent = String(Math.floor(seconds / 60)).padStart(2, '0') + ':' + String(seconds++ % 60).padStart(2, '0'); };
            tick(); clock = setInterval(tick, 1000);
        };
    </script>
</body>
</html>
