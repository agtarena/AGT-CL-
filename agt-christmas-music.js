/* AGT ARENA — música natalina original sintetizada no navegador.
   Não usa áudio externo nem arquivo pesado. Reprodução audível depende de interação
   do visitante, conforme as políticas de autoplay dos navegadores. */
(() => {
  if (window.__agtChristmasMusicLoaded) return;
  window.__agtChristmasMusicLoaded = true;

  const style = document.createElement('style');
  style.textContent = `
    #agt-xmas-player{position:fixed;right:16px;bottom:16px;z-index:99999;display:flex;align-items:center;gap:9px;padding:9px 13px;border:1px solid rgba(189,117,255,.65);border-radius:999px;background:rgba(15,8,28,.92);color:#f5eaff;box-shadow:0 0 18px rgba(139,53,255,.28);backdrop-filter:blur(10px);font:600 12px/1.2 system-ui,sans-serif}
    #agt-xmas-player button{border:0;border-radius:50%;width:34px;height:34px;background:linear-gradient(135deg,#8b35ff,#bd75ff);color:white;font-size:15px;cursor:pointer}
    #agt-xmas-player button:focus-visible{outline:2px solid white;outline-offset:3px}
    #agt-xmas-player span{white-space:nowrap}
    #agt-xmas-player input{width:65px;accent-color:#bd75ff}
    @media(max-width:480px){#agt-xmas-player{right:9px;bottom:9px;padding:7px 10px;gap:7px}#agt-xmas-player input{width:48px}#agt-xmas-player span{font-size:11px}}
  `;
  document.head.appendChild(style);

  const player = document.createElement('div');
  player.id = 'agt-xmas-player';
  player.innerHTML = '<button type="button" aria-label="Tocar música natalina" title="Tocar/pausar">▶</button><span id="agt-xmas-status">Música de Natal</span><input aria-label="Volume da música" type="range" min="0" max="0.45" step="0.01" value="0.18" title="Volume">';
  document.body.appendChild(player);

  const button = player.querySelector('button');
  const volume = player.querySelector('input');
  const status = player.querySelector('#agt-xmas-status');
  let autoStartPending = false;
  let ctx = null, master = null, timer = null, nextBeat = 0, beat = 0, playing = false;
  const bpm = 80, beatDur = 60 / bpm;
  const chords = [
    [261.63,329.63,392.00], [196.00,246.94,392.00],
    [220.00,261.63,329.63], [174.61,220.00,261.63]
  ];
  const melody = [
    [659.25,null,587.33,523.25,392,null,440,523.25],
    [587.33,null,523.25,392,493.88,null,392,329.63],
    [440,null,523.25,587.33,659.25,null,587.33,523.25],
    [523.25,null,440,392,349.23,null,392,523.25]
  ];

  function tone(freq, start, duration, kind, gain, pan=0) {
    const osc = ctx.createOscillator(), amp = ctx.createGain(), p = ctx.createStereoPanner();
    osc.type = kind; osc.frequency.setValueAtTime(freq, start);
    p.pan.setValueAtTime(pan, start);
    amp.gain.setValueAtTime(0.0001, start);
    amp.gain.exponentialRampToValueAtTime(Math.max(0.0002,gain), start + (kind==='sine'?0.035:0.012));
    amp.gain.exponentialRampToValueAtTime(0.0001, start + duration);
    osc.connect(amp); amp.connect(p); p.connect(master);
    osc.start(start); osc.stop(start + duration + 0.04);
  }

  function scheduleBeat(n, t) {
    const bar = Math.floor(n / 16) % 4;
    const inBar = n % 16;
    const chord = chords[bar];
    // Piano macio: notas quebradas em oitavas alternadas.
    if (inBar % 4 === 0) {
      chord.forEach((f,i) => tone(f/2, t, 1.65, 'triangle', 0.035, (i-1)*0.22));
      tone(chord[0], t, 1.15, 'sine', 0.025, -0.15);
    }
    const arpeggio = [chord[0]*2,chord[1]*2,chord[2]*2,chord[1]*2];
    tone(arpeggio[inBar%4], t, 0.62, 'sine', 0.026, (inBar%2?0.18:-0.18));
    // Pequenos sinos natalinos sobre a melodia.
    const note = melody[bar][Math.floor(inBar/2)];
    if (inBar % 2 === 0 && note) {
      tone(note, t, 1.05, 'sine', 0.075, 0.12);
      tone(note*2, t+0.018, 0.72, 'sine', 0.014, -0.12);
    }
  }

  function scheduler() {
    if (!playing || !ctx) return;
    while (nextBeat < ctx.currentTime + 0.12) {
      scheduleBeat(beat, nextBeat);
      nextBeat += beatDur;
      beat = (beat + 1) % 64;
    }
  }

  async function start() {
    if (!ctx) {
      const AudioContext = window.AudioContext || window.webkitAudioContext;
      if (!AudioContext) { button.title = 'Este navegador não oferece áudio Web'; return; }
      ctx = new AudioContext();
      master = ctx.createGain();
      master.gain.value = Number(volume.value);
      master.connect(ctx.destination);
    }
    await ctx.resume();
    if (playing) return;
    playing = true;
    nextBeat = ctx.currentTime + 0.06;
    timer = window.setInterval(scheduler, 45);
    scheduler();
    button.textContent = 'Ⅱ';
    status.textContent = 'Música de Natal';
    button.setAttribute('aria-label','Pausar música natalina');
    try { localStorage.setItem('agt-xmas-music','on'); } catch(e) {}
  }

  async function pause() {
    playing = false;
    if (timer) window.clearInterval(timer);
    timer = null;
    if (ctx && ctx.state === 'running') await ctx.suspend();
    button.textContent = '▶';
    status.textContent = 'Música de Natal';
    button.setAttribute('aria-label','Tocar música natalina');
    try { localStorage.setItem('agt-xmas-music','off'); } catch(e) {}
  }

  button.addEventListener('click', () => playing ? pause() : start().catch(()=>{ status.textContent = 'Toque para ativar a música'; }));
  volume.addEventListener('input', () => { if (master) master.gain.setTargetAtTime(Number(volume.value),ctx.currentTime,0.08); });
  // Autoplay é tentado em toda visita, mas o navegador pode exigir interação.
  let preference = null;
  try { preference = localStorage.getItem('agt-xmas-music'); } catch(e) {}
  autoStartPending = preference !== 'off';
  if (autoStartPending) {
    start().catch(() => {
      button.textContent = '▶';
      status.textContent = 'Toque para ativar a música';
    });
    const unlockOnInteraction = () => {
      if (!autoStartPending || playing) return;
      autoStartPending = false;
      start().catch(() => { status.textContent = 'Clique em ▶ para ouvir'; });
    };
    document.addEventListener('pointerdown', unlockOnInteraction, { once: true, capture: true });
    document.addEventListener('keydown', unlockOnInteraction, { once: true, capture: true });
  }
})();