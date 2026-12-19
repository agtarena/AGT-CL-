/* AGT Arena — neve de Natal leve e discreta */
(() => {
  if (window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  if (document.getElementById("agt-snow-layer")) return;

  const canvas = document.createElement("canvas");
  canvas.id = "agt-snow-layer";
  canvas.setAttribute("aria-hidden", "true");
  Object.assign(canvas.style, {
    position: "fixed", inset: "0", width: "100%", height: "100%",
    pointerEvents: "none", zIndex: "9999"
  });
  document.body.appendChild(canvas);

  const ctx = canvas.getContext("2d", { alpha: true });
  if (!ctx) return;
  let w = 0, h = 0, flakes = [], raf = 0;
  const mobile = () => window.innerWidth < 700;
  const count = () => mobile() ? 24 : 48;

  function resize() {
    const dpr = Math.min(window.devicePixelRatio || 1, 1.5);
    w = window.innerWidth; h = window.innerHeight;
    canvas.width = Math.round(w * dpr);
    canvas.height = Math.round(h * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    flakes = Array.from({ length: count() }, (_, i) => ({
      x: Math.random() * w, y: Math.random() * h,
      r: 1 + Math.random() * 2.2,
      speed: .22 + Math.random() * .48,
      drift: -.18 + Math.random() * .36,
      sway: Math.random() * Math.PI * 2,
      alpha: .32 + Math.random() * .5
    }));
  }

  function draw() {
    ctx.clearRect(0, 0, w, h);
    for (const f of flakes) {
      f.sway += .006;
      f.y += f.speed;
      f.x += f.drift + Math.sin(f.sway) * .22;
      if (f.y > h + 5) { f.y = -5; f.x = Math.random() * w; }
      if (f.x < -5) f.x = w + 5;
      if (f.x > w + 5) f.x = -5;
      ctx.beginPath();
      ctx.arc(f.x, f.y, f.r, 0, Math.PI * 2);
      ctx.fillStyle = "rgba(255,255,255," + f.alpha + ")";
      ctx.shadowColor = "rgba(210,225,255,.45)";
      ctx.shadowBlur = 4;
      ctx.fill();
    }
    ctx.shadowBlur = 0;
    raf = requestAnimationFrame(draw);
  }

  resize();
  window.addEventListener("resize", resize, { passive: true });
  document.addEventListener("visibilitychange", () => {
    if (document.hidden) cancelAnimationFrame(raf);
    else if (!raf) draw();
  });
  draw();
})();