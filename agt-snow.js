/* AGT Arena — neve natalina variada, cristais e animação leve */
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
  const count = () => mobile() ? 19 : 36;

  function makeFlake() {
    const crystal = Math.random() < 0.24;
    return {
      x: Math.random() * w,
      y: Math.random() * h,
      type: crystal ? "crystal" : "snow",
      size: crystal ? 2.8 + Math.random() * 2.5 : 0.7 + Math.random() * 2.1,
      speed: 0.11 + Math.random() * 0.22,
      drift: -0.09 + Math.random() * 0.18,
      sway: Math.random() * Math.PI * 2,
      rotation: Math.random() * Math.PI,
      spin: (Math.random() - 0.5) * 0.0025,
      alpha: 0.34 + Math.random() * 0.52
    };
  }

  function resize() {
    const dpr = Math.min(window.devicePixelRatio || 1, 1.5);
    w = window.innerWidth;
    h = window.innerHeight;
    canvas.width = Math.round(w * dpr);
    canvas.height = Math.round(h * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    flakes = Array.from({ length: count() }, makeFlake);
  }

  function drawCrystal(f) {
    ctx.save();
    ctx.translate(f.x, f.y);
    ctx.rotate(f.rotation);
    ctx.strokeStyle = "rgba(232,244,255," + f.alpha + ")";
    ctx.lineWidth = 0.75;
    ctx.lineCap = "round";
    ctx.shadowColor = "rgba(190,220,255,.65)";
    ctx.shadowBlur = 5;

    for (let arm = 0; arm < 6; arm++) {
      ctx.save();
      ctx.rotate(arm * Math.PI / 3);
      ctx.beginPath();
      ctx.moveTo(0, 0);
      ctx.lineTo(0, -f.size * 1.65);
      ctx.moveTo(0, -f.size * 0.78);
      ctx.lineTo(-f.size * 0.38, -f.size * 1.13);
      ctx.moveTo(0, -f.size * 0.78);
      ctx.lineTo(f.size * 0.38, -f.size * 1.13);
      ctx.stroke();
      ctx.restore();
    }
    ctx.restore();
  }

  function draw() {
    ctx.clearRect(0, 0, w, h);

    for (const f of flakes) {
      f.sway += 0.003;
      f.y += f.speed;
      f.x += f.drift + Math.sin(f.sway) * 0.10;
      f.rotation += f.spin;

      if (f.y > h + 12) {
        f.y = -12;
        f.x = Math.random() * w;
      }
      if (f.x < -12) f.x = w + 12;
      if (f.x > w + 12) f.x = -12;

      if (f.type === "crystal") {
        drawCrystal(f);
      } else {
        const shimmer = 0.88 + Math.sin(f.sway * 2) * 0.12;
        ctx.beginPath();
        ctx.arc(f.x, f.y, f.size, 0, Math.PI * 2);
        ctx.fillStyle = "rgba(255,255,255," + (f.alpha * shimmer) + ")";
        ctx.shadowColor = "rgba(218,232,255,.55)";
        ctx.shadowBlur = f.size > 1.8 ? 5 : 2;
        ctx.fill();
      }
    }

    ctx.shadowBlur = 0;
    raf = requestAnimationFrame(draw);
  }

  resize();
  window.addEventListener("resize", resize, { passive: true });
  document.addEventListener("visibilitychange", () => {
    if (document.hidden) {
      cancelAnimationFrame(raf);
      raf = 0;
    } else if (!raf) {
      draw();
    }
  });
  draw();
})();
