/* AGT Arena — neve e cristais de gelo visíveis, com baixo custo gráfico */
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

  let w = 0, h = 0, particles = [], raf = 0;
  const mobile = () => window.innerWidth < 700;
  const count = () => mobile() ? 42 : 72;

  function makeParticle() {
    const crystal = Math.random() < (mobile() ? 0.08 : 0.18);
    return {
      x: Math.random() * w,
      y: Math.random() * h,
      type: crystal ? "crystal" : "snow",
      size: crystal ? (mobile() ? 2.2 + Math.random() * 1.5 : 3.2 + Math.random() * 2) : 0.9 + Math.random() * 2.2,
      speed: crystal ? 0.25 + Math.random() * 0.30 : 0.16 + Math.random() * 0.28,
      drift: (Math.random() - 0.5) * (crystal ? 0.22 : 0.16),
      sway: Math.random() * Math.PI * 2,
      rotation: Math.random() * Math.PI,
      spin: (Math.random() - 0.5) * (crystal ? 0.006 : 0.002),
      alpha: crystal ? 0.72 + Math.random() * 0.25 : 0.38 + Math.random() * 0.48
    };
  }

  function resize() {
    const dpr = Math.min(window.devicePixelRatio || 1, 1.5);
    w = window.innerWidth;
    h = window.innerHeight;
    canvas.width = Math.round(w * dpr);
    canvas.height = Math.round(h * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    particles = Array.from({ length: count() }, makeParticle);
  }

  function drawCrystal(p) {
    ctx.save();
    ctx.translate(p.x, p.y);
    ctx.rotate(p.rotation);
    ctx.strokeStyle = "rgba(239,248,255," + p.alpha + ")";
    ctx.fillStyle = "rgba(255,255,255," + Math.min(1, p.alpha + 0.12) + ")";
    ctx.lineWidth = mobile() ? 0.8 : 1.0;
    ctx.lineCap = "round";
    ctx.shadowColor = "rgba(166,213,255,.95)";
    ctx.shadowBlur = 9;

    // Cristal de seis braços com ramificações e núcleo brilhante.
    for (let arm = 0; arm < 6; arm++) {
      ctx.save();
      ctx.rotate(arm * Math.PI / 3);
      ctx.beginPath();
      ctx.moveTo(0, 0);
      ctx.lineTo(0, -p.size * 1.65);
      ctx.moveTo(0, -p.size * 0.78);
      ctx.lineTo(-p.size * 0.48, -p.size * 1.20);
      ctx.moveTo(0, -p.size * 0.78);
      ctx.lineTo(p.size * 0.48, -p.size * 1.20);
      ctx.stroke();
      ctx.restore();
    }
    ctx.beginPath();
    ctx.arc(0, 0, 1.65, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  }

  function draw() {
    ctx.clearRect(0, 0, w, h);

    for (const p of particles) {
      p.sway += 0.004;
      p.y += p.speed;
      p.x += p.drift + Math.sin(p.sway) * (p.type === "crystal" ? 0.16 : 0.10);
      p.rotation += p.spin;

      if (p.y > h + 22) {
        p.y = -22;
        p.x = Math.random() * w;
      }
      if (p.x < -22) p.x = w + 22;
      if (p.x > w + 22) p.x = -22;

      if (p.type === "crystal") {
        drawCrystal(p);
      } else {
        const shimmer = 0.88 + Math.sin(p.sway * 2) * 0.12;
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.size, 0, Math.PI * 2);
        ctx.fillStyle = "rgba(255,255,255," + (p.alpha * shimmer) + ")";
        ctx.shadowColor = "rgba(218,232,255,.65)";
        ctx.shadowBlur = p.size > 1.8 ? 5 : 2;
        ctx.fill();
      }
    }

    ctx.shadowBlur = 0;
    raf = requestAnimationFrame(draw);
  }

  // Neve acumulada em elementos de interface, inclusive nos itens criados pelo ranking.
  function addFrostCaps(root) {
    const selector = [
      ".card", ".panel", ".profile-card", ".stat", ".player",
      ".agt-ranking-item", ".score-item", ".podium-card",
      ".performance-card", ".patent-panel", ".patent-rank-item",
      ".achievement", ".community-panel", ".month-card",
      ".ranking-card", ".rank-card", ".empty", ".agt-ranking-empty"
    ].join(",");
    const nodes = [];
    if (root.nodeType === 1 && root.matches?.(selector)) nodes.push(root);
    if (root.querySelectorAll) nodes.push(...root.querySelectorAll(selector));

    nodes.forEach(el => {
      if (el.dataset.agtFrosted === "1") return;
      const rect = el.getBoundingClientRect();
      if (rect.width < 115 || rect.height < 38) return;
      el.dataset.agtFrosted = "1";
      if (getComputedStyle(el).position === "static") el.style.position = "relative";
      el.classList.add("agt-frosted");
      const cap = document.createElement("span");
      cap.className = "agt-frost-cap";
      cap.setAttribute("aria-hidden", "true");
      el.appendChild(cap);
    });
  }

  function initFrost() {
    addFrostCaps(document);
    const observer = new MutationObserver(records => {
      records.forEach(record => record.addedNodes.forEach(node => {
        if (node.nodeType === 1) addFrostCaps(node);
      }));
    });
    observer.observe(document.body, { childList: true, subtree: true });
  }

  resize();
  window.addEventListener("resize", resize, { passive: true });
  document.addEventListener("DOMContentLoaded", initFrost, { once: true });
  if (document.readyState !== "loading") initFrost();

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
