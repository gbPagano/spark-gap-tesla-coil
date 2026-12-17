"use strict";

(() => {
  const VW = 1200;
  const VH = 470;
  const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");

  // Editorial UFU-aligned palette for physics visualization (no UI gradients)
  const C = {
    bg: "#15141a",
    panel: "#1c1a24",
    panelAlt: "#23202e",
    grid: "rgba(199, 194, 202, 0.075)",
    axis: "rgba(199, 194, 202, 0.22)",
    rule: "#383447",
    text: "#faf9f6",
    muted: "#b7b1bf",
    dim: "#7c768a",
    violet: "#9d90d6",
    violetBright: "#c8bef5",
    violetDeep: "#4a3f87",
    copper: "#dfa16a",
    copperBright: "#ffd6ad",
    copperDeep: "#7a4d28",
    metal: "#484457",
    metalHi: "#8d879e",
    metalDark: "#292634",
    white: "#ffffff",
  };

  const FONT_SANS = '"Google Sans Flex", "Zed Sans", "Segoe UI", "Liberation Sans", sans-serif';
  const FONT_MONO = '"JetBrainsMono Nerd Font Mono", "Cascadia Mono", ui-monospace, Consolas, monospace';

  function clamp(v, lo, hi) {
    return Math.max(lo, Math.min(hi, v));
  }

  function lerp(a, b, t) {
    return a + (b - a) * t;
  }

  function smoothstep(edge0, edge1, x) {
    const t = clamp((x - edge0) / (edge1 - edge0), 0, 1);
    return t * t * (3 - 2 * t);
  }

  function roundRect(ctx, x, y, w, h, r) {
    const rr = Math.min(r, w / 2, h / 2);
    ctx.beginPath();
    ctx.moveTo(x + rr, y);
    ctx.arcTo(x + w, y, x + w, y + h, rr);
    ctx.arcTo(x + w, y + h, x, y + h, rr);
    ctx.arcTo(x, y + h, x, y, rr);
    ctx.arcTo(x, y, x + w, y, rr);
    ctx.closePath();
  }

  function drawDotGrid(ctx, x, y, w, h, step = 28) {
    ctx.save();
    ctx.fillStyle = "rgba(199, 194, 202, 0.08)";
    for (let gx = x + step / 2; gx < x + w; gx += step) {
      for (let gy = y + step / 2; gy < y + h; gy += step) {
        ctx.fillRect(gx - 0.75, gy - 0.75, 1.5, 1.5);
      }
    }
    ctx.restore();
  }

  function drawPanel(ctx, x, y, w, h, title, rightLabel) {
    ctx.save();
    roundRect(ctx, x, y, w, h, 10);
    ctx.fillStyle = C.panel;
    ctx.fill();
    ctx.strokeStyle = C.rule;
    ctx.lineWidth = 1;
    ctx.stroke();

    if (title) {
      ctx.font = `600 11.5px ${FONT_MONO}`;
      ctx.fillStyle = C.muted;
      ctx.textAlign = "left";
      ctx.textBaseline = "middle";
      ctx.fillText(title.toUpperCase(), x + 16, y + 18);
    }
    if (rightLabel) {
      ctx.font = `600 11.5px ${FONT_MONO}`;
      ctx.fillStyle = C.dim;
      ctx.textAlign = "right";
      ctx.textBaseline = "middle";
      ctx.fillText(rightLabel, x + w - 16, y + 18);
    }
    ctx.restore();
  }

  function drawStatusPill(ctx, x, y, text, color, active = false) {
    ctx.save();
    ctx.font = `600 12px ${FONT_MONO}`;
    const padX = 14;
    const textW = ctx.measureText(text).width;
    const w = textW + padX * 2 + 14;
    const h = 28;
    roundRect(ctx, x, y, w, h, 14);
    ctx.fillStyle = active ? "rgba(157, 144, 214, 0.22)" : "rgba(35, 32, 46, 0.94)";
    ctx.fill();
    ctx.strokeStyle = active ? color : C.rule;
    ctx.lineWidth = active ? 1.4 : 1;
    ctx.stroke();

    ctx.beginPath();
    ctx.arc(x + 14, y + h / 2, 4, 0, Math.PI * 2);
    ctx.fillStyle = color;
    ctx.fill();

    ctx.fillStyle = active ? C.text : C.muted;
    ctx.textAlign = "left";
    ctx.textBaseline = "middle";
    ctx.fillText(text, x + 24, y + h / 2 + 0.5);
    ctx.restore();
    return w;
  }

  function drawArrowHead(ctx, x, y, angle, size, color) {
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(angle);
    ctx.beginPath();
    ctx.moveTo(size, 0);
    ctx.lineTo(-size * 0.65, -size * 0.58);
    ctx.lineTo(-size * 0.35, 0);
    ctx.lineTo(-size * 0.65, size * 0.58);
    ctx.closePath();
    ctx.fillStyle = color;
    ctx.fill();
    ctx.restore();
  }

  function hashNoise(seed) {
    const s = Math.sin(seed * 127.1 + 311.7) * 43758.5453123;
    return s - Math.floor(s);
  }

  function buildFractalPolyline(x1, y1, x2, y2, seed, jitter, depth = 4) {
    let pts = [[x1, y1], [x2, y2]];
    let amp = jitter;
    for (let d = 0; d < depth; d++) {
      const next = [pts[0]];
      for (let i = 0; i < pts.length - 1; i++) {
        const [ax, ay] = pts[i];
        const [bx, by] = pts[i + 1];
        const mx = (ax + bx) / 2;
        const my = (ay + by) / 2;
        const dx = bx - ax;
        const dy = by - ay;
        const len = Math.hypot(dx, dy) || 1;
        const nx = -dy / len;
        const ny = dx / len;
        const n = (hashNoise(seed + d * 41.7 + i * 13.3) - 0.5) * 2;
        next.push([mx + nx * n * amp, my + ny * n * amp]);
        next.push([bx, by]);
      }
      pts = next;
      amp *= 0.56;
    }
    return pts;
  }

  function strokePlasmaPath(ctx, pts, intensity, widthScale = 1.0) {
    if (intensity <= 0.02 || pts.length < 2) return;
    ctx.save();
    ctx.lineCap = "round";
    ctx.lineJoin = "round";

    // Outer UFU-violet ionized halo
    ctx.beginPath();
    pts.forEach(([px, py], idx) => (idx === 0 ? ctx.moveTo(px, py) : ctx.lineTo(px, py)));
    ctx.strokeStyle = `rgba(157, 144, 214, ${0.38 * intensity})`;
    ctx.lineWidth = 11 * widthScale * intensity;
    ctx.shadowColor = C.violetBright;
    ctx.shadowBlur = 18 * intensity;
    ctx.stroke();

    // Electric lavender sheath
    ctx.beginPath();
    pts.forEach(([px, py], idx) => (idx === 0 ? ctx.moveTo(px, py) : ctx.lineTo(px, py)));
    ctx.strokeStyle = `rgba(212, 203, 255, ${0.86 * intensity})`;
    ctx.lineWidth = 3.8 * widthScale * intensity;
    ctx.shadowBlur = 7 * intensity;
    ctx.stroke();

    // Hot white plasma core
    ctx.beginPath();
    pts.forEach(([px, py], idx) => (idx === 0 ? ctx.moveTo(px, py) : ctx.lineTo(px, py)));
    ctx.strokeStyle = `rgba(255, 255, 255, ${0.98 * intensity})`;
    ctx.lineWidth = 1.65 * widthScale * intensity;
    ctx.shadowBlur = 0;
    ctx.stroke();
    ctx.restore();
  }

  function drawLightningArc(ctx, x1, y1, x2, y2, seed, intensity, jitterScale = 9, withBranches = true) {
    if (intensity <= 0.02) return;
    const mainPts = buildFractalPolyline(x1, y1, x2, y2, seed, jitterScale * intensity, 4);
    strokePlasmaPath(ctx, mainPts, intensity, 1.0);

    if (withBranches) {
      const dx = x2 - x1;
      const dy = y2 - y1;
      const len = Math.hypot(dx, dy) || 1;
      const nx = -dy / len;
      const ny = dx / len;
      const midIdx = Math.floor(mainPts.length * 0.45);
      const mid = mainPts[midIdx];
      const forkDir = hashNoise(seed + 91.3) > 0.5 ? 1 : -1;
      const fx = mid[0] + dx * 0.24 + nx * forkDir * (len * 0.22);
      const fy = mid[1] + dy * 0.24 + ny * forkDir * (len * 0.22);
      const branchPts = buildFractalPolyline(mid[0], mid[1], fx, fy, seed + 57.1, jitterScale * 0.55 * intensity, 3);
      strokePlasmaPath(ctx, branchPts, intensity * 0.68, 0.55);
    }
  }

  function setupCanvas(canvas, virtualWidth = VW) {
    const rect = canvas.getBoundingClientRect();
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const w = Math.max(300, Math.round((rect.width || virtualWidth) * dpr));
    const h = Math.max(140, Math.round((rect.height || VH) * dpr));
    if (canvas.width !== w || canvas.height !== h) {
      canvas.width = w;
      canvas.height = h;
    }
    const ctx = canvas.getContext("2d");
    ctx.setTransform(1, 0, 0, 1, 0, 0);
    ctx.clearRect(0, 0, w, h);

    ctx.fillStyle = C.bg;
    ctx.fillRect(0, 0, w, h);

    const scale = Math.min(w / virtualWidth, h / VH);
    const ox = (w - virtualWidth * scale) / 2;
    const oy = (h - VH * scale) / 2;
    ctx.translate(ox, oy);
    ctx.scale(scale, scale);
    return { ctx, scale, ox, oy, dpr };
  }

  // =========================================================================
  // LAB 1: PRIMARY LC CIRCUIT OSCILLATION (Slide 04)
  // =========================================================================
  function createPrimaryLab(slide) {
    const canvas = slide.querySelector("#canvas-primary");
    if (!canvas) return null;

    const btnPlay = slide.querySelector('[data-action="play"]');
    const btnSlow = slide.querySelector('[data-action="slow"]');
    const btnPulse = slide.querySelector('[data-action="pulse"]');
    const modeButtons = Array.from(slide.querySelectorAll('[data-mode]'));

    const state = {
      running: false,
      pausedByUser: false,
      mode: "ideal",
      slow: false,
      time: 0.65,
      omega: 1.6,
      damp: 0.24,
      chargeOffset: 0,
    };

    function evalPrimary(t) {
      const env = state.mode === "damped" ? (t < 0 ? 0 : Math.exp(-state.damp * t)) : 1;
      const phi = state.omega * t;
      const v = env * Math.cos(phi);
      const i = env * Math.sin(phi);
      return { v, i, env, phi };
    }

    const capX = 176;
    const coilX = 520;
    const topY = 122;
    const botY = 400;
    const loopSegments = [
      { x1: capX, y1: 226, x2: capX, y2: topY },
      { x1: capX, y1: topY, x2: coilX, y2: topY },
      { x1: coilX, y1: topY, x2: coilX, y2: 176 },
      { x1: coilX, y1: 176, x2: coilX, y2: 338 },
      { x1: coilX, y1: 338, x2: coilX, y2: botY },
      { x1: coilX, y1: botY, x2: capX, y2: botY },
      { x1: capX, y1: botY, x2: capX, y2: 288 },
    ];
    const segLengths = loopSegments.map((s) => Math.hypot(s.x2 - s.x1, s.y2 - s.y1));
    const totalWireLen = segLengths.reduce((a, b) => a + b, 0);

    function pointOnWire(dist) {
      let d = ((dist % totalWireLen) + totalWireLen) % totalWireLen;
      for (let idx = 0; idx < loopSegments.length; idx++) {
        const len = segLengths[idx];
        if (d <= len) {
          const s = loopSegments[idx];
          const f = d / len;
          return {
            x: lerp(s.x1, s.x2, f),
            y: lerp(s.y1, s.y2, f),
            angle: Math.atan2(s.y2 - s.y1, s.x2 - s.x1),
            inCoil: idx === 3,
          };
        }
        d -= len;
      }
      return { x: capX, y: topY, angle: 0, inCoil: false };
    }

    function draw() {
      const { ctx } = setupCanvas(canvas, 752);
      drawDotGrid(ctx, 10, 10, 732, VH - 20, 28);

      const { v, i, env, phi } = evalPrimary(state.time);
      const modPhi = ((phi % (Math.PI * 2)) + Math.PI * 2) % (Math.PI * 2);

      let phaseText = "";
      let phaseColor = C.violetBright;
      if (state.mode === "damped" && env < 0.08) {
        phaseText = "OSCILAÇÃO AMORTECIDA · ENERGIA DISSIPADA";
        phaseColor = C.dim;
      } else if (modPhi < Math.PI * 0.25 || modPhi >= Math.PI * 1.75) {
        phaseText = "1/4 · ENERGIA NO CAPACITOR (CAMPO ELÉTRICO MÁXIMO)";
        phaseColor = C.violetBright;
      } else if (modPhi < Math.PI * 0.75) {
        phaseText = "2/4 · CORRENTE MÁXIMA NA BOBINA (CAMPO MAGNÉTICO)";
        phaseColor = C.copperBright;
      } else if (modPhi < Math.PI * 1.25) {
        phaseText = "3/4 · POLARIDADE INVERTIDA NO CAPACITOR (−V MÁX)";
        phaseColor = C.violetBright;
      } else {
        phaseText = "4/4 · RETORNO DA CORRENTE PELA BOBINA (−I MÁX)";
        phaseColor = C.copperBright;
      }

      const p1 = { x: 18, y: 16, w: 716, h: 438 };
      drawPanel(ctx, p1.x, p1.y, p1.w, p1.h, "Malha primária LC", state.mode === "ideal" ? "SEM PERDAS" : "COM PERDAS");
      drawStatusPill(ctx, 34, 48, phaseText, phaseColor, true);

      ctx.save();
      roundRect(ctx, p1.x + 2, p1.y + 36, p1.w - 4, p1.h - 38, 8);
      ctx.clip();

      const iAbs = Math.abs(i);
      ctx.strokeStyle = "#4c475c";
      ctx.lineWidth = 4;
      ctx.lineCap = "round";
      ctx.lineJoin = "round";
      ctx.beginPath();
      ctx.moveTo(capX, 226);
      ctx.lineTo(capX, topY);
      ctx.lineTo(coilX, topY);
      ctx.lineTo(coilX, 176);
      ctx.moveTo(coilX, 338);
      ctx.lineTo(coilX, botY);
      ctx.lineTo(capX, botY);
      ctx.lineTo(capX, 288);
      ctx.stroke();

      if (iAbs > 0.03) {
        ctx.strokeStyle = `rgba(223, 161, 106, ${0.42 * iAbs})`;
        ctx.lineWidth = 6.5;
        ctx.stroke();
      }

      const swX = (capX + coilX) / 2;
      ctx.fillStyle = C.panel;
      ctx.fillRect(swX - 32, topY - 12, 64, 24);
      ctx.strokeStyle = C.violetBright;
      ctx.lineWidth = 2.6;
      ctx.beginPath();
      ctx.moveTo(swX - 22, topY);
      ctx.lineTo(swX + 22, topY);
      ctx.stroke();
      for (const sx of [swX - 22, swX + 22]) {
        ctx.beginPath();
        ctx.arc(sx, topY, 4.8, 0, Math.PI * 2);
        ctx.fillStyle = C.text;
        ctx.fill();
      }
      ctx.font = `600 10.5px ${FONT_MONO}`;
      ctx.fillStyle = C.muted;
      ctx.textAlign = "center";
      ctx.fillText("CENTELHADOR FECHADO", swX, topY - 15);

      const numDots = 24;
      const spacing = totalWireLen / numDots;
      for (let d = 0; d < numDots; d++) {
        const pos = pointOnWire(d * spacing + state.chargeOffset);
        if (pos.inCoil) continue;
        const speedAlpha = clamp(0.28 + iAbs * 0.72, 0.25, 1);
        const dirAngle = i >= 0 ? pos.angle : pos.angle + Math.PI;

        if (iAbs > 0.14) {
          const tailLen = 14 * iAbs;
          ctx.beginPath();
          ctx.moveTo(pos.x, pos.y);
          ctx.lineTo(pos.x - Math.cos(dirAngle) * tailLen, pos.y - Math.sin(dirAngle) * tailLen);
          ctx.strokeStyle = `rgba(255, 214, 173, ${0.42 * iAbs})`;
          ctx.lineWidth = 3.2;
          ctx.lineCap = "round";
          ctx.stroke();
        }

        ctx.beginPath();
        ctx.arc(pos.x, pos.y, 3.3 + iAbs * 1.3, 0, Math.PI * 2);
        ctx.fillStyle = iAbs > 0.18 ? C.copperBright : "#9e97ad";
        ctx.globalAlpha = speedAlpha;
        ctx.fill();
      }
      ctx.globalAlpha = 1;

      if (iAbs > 0.12) {
        const sign = i >= 0 ? 1 : -1;
        drawArrowHead(ctx, capX + 86, topY, sign > 0 ? 0 : Math.PI, 8, C.copperBright);
        drawArrowHead(ctx, coilX - 86, topY, sign > 0 ? 0 : Math.PI, 8, C.copperBright);
        drawArrowHead(ctx, swX, botY, sign > 0 ? Math.PI : 0, 8, C.copperBright);
      }

      // Capacitor Cp
      const plateW = 124;
      const plateH = 11;
      const topPlateY = 226;
      const botPlateY = 288;
      const vAbs = Math.abs(v);

      if (vAbs > 0.03) {
        ctx.fillStyle = `rgba(157, 144, 214, ${0.24 * vAbs})`;
        ctx.fillRect(capX - plateW / 2 + 4, topPlateY + plateH, plateW - 8, botPlateY - topPlateY - plateH);

        const numArrows = 5;
        const down = v >= 0;
        ctx.strokeStyle = `rgba(200, 190, 245, ${0.35 + 0.65 * vAbs})`;
        ctx.lineWidth = 1.6 + vAbs * 1.1;
        for (let a = 0; a < numArrows; a++) {
          const ax = capX - plateW * 0.36 + (a / (numArrows - 1)) * (plateW * 0.72);
          const ay1 = topPlateY + plateH + 6;
          const ay2 = botPlateY - 6;
          ctx.beginPath();
          ctx.moveTo(ax, ay1);
          ctx.lineTo(ax, ay2);
          ctx.stroke();
          drawArrowHead(
            ctx,
            ax,
            down ? ay2 - 2 : ay1 + 2,
            down ? Math.PI / 2 : -Math.PI / 2,
            5.5 * (0.65 + 0.35 * vAbs),
            C.violetBright
          );
        }
      }

      for (const [py, isTop] of [[topPlateY, true], [botPlateY, false]]) {
        roundRect(ctx, capX - plateW / 2, py, plateW, plateH, 3);
        ctx.fillStyle = C.metal;
        ctx.fill();
        ctx.strokeStyle = vAbs > 0.15 ? C.violetBright : C.metalHi;
        ctx.lineWidth = 1.6;
        ctx.stroke();

        if (vAbs > 0.06) {
          const positive = isTop ? v > 0 : v < 0;
          const chargeCount = Math.max(1, Math.round(vAbs * 5));
          const spanW = (chargeCount - 1) * 20;
          const cy = isTop ? py - 12 : py + plateH + 13;
          ctx.font = `700 13px ${FONT_MONO}`;
          ctx.textAlign = "center";
          ctx.textBaseline = "middle";
          ctx.fillStyle = positive ? C.violetBright : C.copperBright;
          ctx.globalAlpha = clamp(vAbs * 1.2, 0.2, 1);
          for (let q = 0; q < chargeCount; q++) {
            ctx.fillText(positive ? "+" : "−", capX - spanW / 2 + q * 20, cy);
          }
          ctx.globalAlpha = 1;
        }
      }

      ctx.textAlign = "center";
      ctx.font = `700 18px ${FONT_SANS}`;
      ctx.fillStyle = C.text;
      ctx.fillText("Cp", 68, 244);
      ctx.font = `500 12.5px ${FONT_SANS}`;
      ctx.fillStyle = C.muted;
      ctx.fillText("Capacitor", 68, 264);
      ctx.fillText("primário", 68, 280);

      ctx.font = `600 12px ${FONT_MONO}`;
      ctx.fillStyle = C.violetBright;
      ctx.globalAlpha = 0.45 + 0.55 * vAbs;
      ctx.fillText("Campo E", capX + 88, 263);
      ctx.globalAlpha = 1;

      // Inductor Lp
      const coilTop = 180;
      const coilBot = 334;
      const turns = 5;
      const turnH = (coilBot - coilTop) / turns;
      const coilR = 25;

      if (iAbs > 0.03) {
        const upField = i >= 0;
        const loops = [1, 2, 3];
        loops.forEach((tier, idx) => {
          const rx = (24 + tier * 20) * (0.68 + 0.36 * iAbs);
          const ry = (58 + tier * 19) * (0.74 + 0.30 * iAbs);
          const alpha = clamp((0.68 - idx * 0.18) * iAbs, 0, 0.75);

          for (const side of [-1, 1]) {
            const cx = coilX + side * (coilR + rx * 0.54);
            const cy = (coilTop + coilBot) / 2;
            ctx.beginPath();
            ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2);
            ctx.strokeStyle = `rgba(223, 161, 106, ${alpha})`;
            ctx.lineWidth = tier === 1 ? 2.1 : 1.35;
            ctx.setLineDash([7, 6]);
            ctx.lineDashOffset = (upField ? -1 : 1) * side * state.time * 42;
            ctx.stroke();
            ctx.setLineDash([]);

            const arrowX = cx + side * rx;
            const arrowAngle = upField ? Math.PI / 2 : -Math.PI / 2;
            drawArrowHead(ctx, arrowX, cy, arrowAngle, 5.2, `rgba(255, 214, 173, ${alpha + 0.15})`);
          }
        });
      }

      for (let t = 0; t < turns; t++) {
        const ty = coilTop + t * turnH + turnH / 2;
        ctx.beginPath();
        ctx.ellipse(coilX, ty, coilR, 9.5, 0, Math.PI, Math.PI * 2);
        ctx.strokeStyle = C.copperDeep;
        ctx.lineWidth = 6.5;
        ctx.stroke();
      }
      for (let t = 0; t < turns; t++) {
        const ty = coilTop + t * turnH + turnH / 2;
        ctx.beginPath();
        ctx.ellipse(coilX, ty, coilR, 9.5, 0, 0, Math.PI);
        ctx.strokeStyle = C.copper;
        ctx.lineWidth = 7.5;
        ctx.lineCap = "round";
        ctx.stroke();

        ctx.beginPath();
        ctx.ellipse(coilX, ty - 1.5, coilR - 3, 7, 0, 0.25, Math.PI - 0.25);
        ctx.strokeStyle = iAbs > 0.2 ? C.copperBright : "rgba(255, 214, 173, 0.55)";
        ctx.lineWidth = 1.8;
        ctx.stroke();
      }

      ctx.textAlign = "center";
      ctx.font = `700 18px ${FONT_SANS}`;
      ctx.fillStyle = C.text;
      ctx.fillText("Lp", 684, 244);
      ctx.font = `500 12.5px ${FONT_SANS}`;
      ctx.fillStyle = C.muted;
      ctx.fillText("Indutor", 684, 264);
      ctx.fillText("primário", 684, 280);

      ctx.font = `600 12px ${FONT_MONO}`;
      ctx.fillStyle = C.copperBright;
      ctx.globalAlpha = 0.45 + 0.55 * iAbs;
      ctx.fillText("Campo B", coilX - 88, 263);
      ctx.restore();
    }

    function step(dt) {
      const speed = state.slow ? 0.35 : 1.0;
      const dts = dt * speed;
      state.time += dts;
      const { i } = evalPrimary(state.time);
      state.chargeOffset += i * dts * 170;

      if (state.mode === "damped" && state.time > 13.5) {
        state.time = 0;
      }
    }

    function syncControls() {
      if (btnPlay) btnPlay.textContent = state.running ? "Pausar" : "Reproduzir";
      if (btnSlow) btnSlow.setAttribute("aria-pressed", String(state.slow));
      modeButtons.forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.mode === state.mode)));
      if (btnPulse) btnPulse.hidden = state.mode !== "damped";
    }

    if (btnPlay) {
      btnPlay.addEventListener("click", () => {
        state.running = !state.running;
        state.pausedByUser = !state.running;
        syncControls();
      });
    }

    if (btnSlow) {
      btnSlow.addEventListener("click", () => {
        state.slow = !state.slow;
        syncControls();
      });
    }

    if (btnPulse) {
      btnPulse.addEventListener("click", () => {
        state.time = 0;
        state.running = !reducedMotion.matches;
        state.pausedByUser = false;
        syncControls();
        draw();
      });
    }

    modeButtons.forEach((btn) => {
      btn.addEventListener("click", () => {
        state.mode = btn.dataset.mode;
        state.time = reducedMotion.matches ? 0.65 : (state.mode === "damped" ? 0 : state.time);
        syncControls();
        draw();
      });
    });

    syncControls();
    draw();

    return {
      slide,
      isRunning: () => state.running,
      activate() {
        if (!reducedMotion.matches && !state.pausedByUser) state.running = true;
        syncControls();
        draw();
      },
      deactivate() {
        state.running = false;
        syncControls();
      },
      step,
      draw,
      seek(sec) {
        state.time = sec;
        state.chargeOffset = (1 - Math.cos(state.omega * sec)) * 110;
        draw();
      },
    };
  }

  // =========================================================================
  // LAB 2: RESONANT FREQUENCY & TUNING (Slide 05)
  // =========================================================================
  function createResonanceLab(slide) {
    const canvas = slide.querySelector("#canvas-resonance");
    if (!canvas) return null;

    const btnPlay = slide.querySelector('[data-action="play"]');
    const presetButtons = Array.from(slide.querySelectorAll('[data-preset]'));
    const freqSlider = slide.querySelector("#res-freq-slider");
    const freqReadout = slide.querySelector("#res-freq-readout");

    const Q = 6.5;
    const omega0 = 5.4;
    const SCOPE_SPAN = 4.6;
    const SCOPE_SAMPLES = 180;
    const SAMPLE_DT = SCOPE_SPAN / SCOPE_SAMPLES;

    const state = {
      running: false,
      pausedByUser: false,
      preset: "sweep",
      ratio: 1.0,
      sweepPhase: 0,
      drivePhase: 0,
      displayAmp: 1.0,
      displayLag: Math.PI / 2,
      sampleAcc: 0,
      waveHistory: [],
      driveHistory: [],
      draggingGraph: false,
    };

    function lorentzGain(r) {
      return 1 / Math.sqrt((1 - r * r) ** 2 + (r / Q) ** 2);
    }

    function lorentzPhaseLag(r) {
      return Math.atan2(r / Q, 1 - r * r);
    }

    function resetWaveToSteady(r) {
      const maxGain = lorentzGain(1);
      const normAmp = lorentzGain(r) / maxGain;
      const lag = lorentzPhaseLag(r);
      state.displayAmp = normAmp;
      state.displayLag = lag;
      state.sampleAcc = 0;
      state.waveHistory = [];
      state.driveHistory = [];
      for (let k = 0; k <= SCOPE_SAMPLES; k++) {
        const dt = k * SAMPLE_DT;
        const ph = r * omega0 * dt;
        state.driveHistory.push(Math.cos(ph));
        state.waveHistory.push(normAmp * Math.cos(ph - lag));
      }
      state.drivePhase = r * omega0 * SCOPE_SPAN;
    }

    const graphBox = { x: 702, y: 76, w: 444, h: 278, rMin: 0.5, rMax: 1.5 };

    function setRatioFromPointer(clientX, clientY) {
      const rect = canvas.getBoundingClientRect();
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      const cw = canvas.width;
      const ch = canvas.height;
      const scale = Math.min(cw / VW, ch / VH);
      const ox = (cw - VW * scale) / 2;
      const oy = (ch - VH * scale) / 2;
      const vx = ((clientX - rect.left) * dpr - ox) / scale;
      const vy = ((clientY - rect.top) * dpr - oy) / scale;
      if (vx >= graphBox.x - 16 && vx <= graphBox.x + graphBox.w + 16 &&
          vy >= graphBox.y - 20 && vy <= graphBox.y + graphBox.h + 24) {
        const f = clamp((vx - graphBox.x) / graphBox.w, 0, 1);
        state.ratio = Number((graphBox.rMin + f * (graphBox.rMax - graphBox.rMin)).toFixed(2));
        state.preset = "manual";
        if (reducedMotion.matches || !state.running) resetWaveToSteady(state.ratio);
        syncControls();
        draw();
        return true;
      }
      return false;
    }

    canvas.addEventListener("pointerdown", (e) => {
      if (setRatioFromPointer(e.clientX, e.clientY)) {
        state.draggingGraph = true;
        canvas.setPointerCapture(e.pointerId);
      }
    });
    canvas.addEventListener("pointermove", (e) => {
      if (state.draggingGraph) setRatioFromPointer(e.clientX, e.clientY);
    });
    canvas.addEventListener("pointerup", () => {
      state.draggingGraph = false;
    });

    function draw() {
      const { ctx } = setupCanvas(canvas);
      drawDotGrid(ctx, 10, 10, VW - 20, VH - 20, 28);

      const r = state.ratio;
      const gain = lorentzGain(r);
      const maxGain = lorentzGain(1);
      const gainNorm = clamp(gain / maxGain, 0, 1);
      const inResonance = Math.abs(r - 1) <= 0.055;

      drawPanel(ctx, 18, 16, 622, 438, "Resposta do ressonador", "f₀ = 1 / (2π√LC)");

      const pillText = inResonance
        ? "EM RESSONÂNCIA · PULSOS EM FASE (AMPLITUDE MÁXIMA)"
        : r < 1
          ? "ABAIXO DE f₀ · EXCITAÇÃO FORA DE FASE"
          : "ACIMA DE f₀ · EXCITAÇÃO FORA DE FASE";
      drawStatusPill(ctx, 34, 48, pillText, inResonance ? C.violetBright : C.copper, inResonance);

      const drvX = 94;
      const drvY = 204;
      const drvVal = Math.cos(state.drivePhase);

      ctx.save();
      for (let k = 0; k < 3; k++) {
        const ringPhase = ((state.drivePhase / (Math.PI * 2)) + k / 3) % 1;
        const rad = 16 + ringPhase * 68;
        const alpha = (1 - ringPhase) * 0.42;
        ctx.beginPath();
        ctx.arc(drvX + 18, drvY, rad, -0.78, 0.78);
        ctx.strokeStyle = `rgba(223, 161, 106, ${alpha})`;
        ctx.lineWidth = 2;
        ctx.stroke();
      }

      roundRect(ctx, drvX - 28, drvY - 68, 56, 136, 10);
      ctx.fillStyle = C.panelAlt;
      ctx.fill();
      ctx.strokeStyle = C.copper;
      ctx.lineWidth = 1.6;
      ctx.stroke();

      const drvDotY = drvY - drvVal * 40;
      ctx.strokeStyle = "rgba(223, 161, 106, 0.35)";
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(drvX, drvY - 44);
      ctx.lineTo(drvX, drvY + 44);
      ctx.stroke();

      ctx.beginPath();
      ctx.arc(drvX, drvDotY, 8, 0, Math.PI * 2);
      ctx.fillStyle = C.copperBright;
      ctx.fill();

      ctx.font = `700 12px ${FONT_MONO}`;
      ctx.fillStyle = C.copper;
      ctx.textAlign = "center";
      ctx.fillText("EXCITAÇÃO", drvX, drvY + 86);
      ctx.font = `600 13px ${FONT_MONO}`;
      ctx.fillStyle = C.text;
      ctx.fillText(`f = ${r.toFixed(2).replace(".", ",")} f₀`, drvX, drvY + 104);
      ctx.restore();

      const chX = 188;
      const chY = 92;
      const chW = 434;
      const chH = 224;
      const headerH = 30;
      const waveTop = chY + headerH + 6;
      const waveBot = chY + chH - 10;
      const chMidY = (waveTop + waveBot) / 2;
      const maxWaveH = (waveBot - waveTop) * 0.44;

      ctx.save();
      roundRect(ctx, chX, chY, chW, chH, 10);
      ctx.fillStyle = "#16141d";
      ctx.fill();
      ctx.strokeStyle = inResonance ? C.violet : C.rule;
      ctx.lineWidth = inResonance ? 1.6 : 1;
      ctx.stroke();

      ctx.fillStyle = "#1d1a26";
      roundRect(ctx, chX + 1, chY + 1, chW - 2, headerH, 9);
      ctx.fill();
      ctx.strokeStyle = "rgba(199, 194, 202, 0.1)";
      ctx.lineWidth = 1;
      ctx.beginPath();
      ctx.moveTo(chX, chY + headerH);
      ctx.lineTo(chX + chW, chY + headerH);
      ctx.stroke();

      ctx.font = `600 11px ${FONT_MONO}`;
      ctx.textAlign = "left";
      ctx.textBaseline = "middle";
      ctx.fillStyle = C.copper;
      ctx.fillText("— — excitação (f)", chX + 14, chY + headerH / 2 + 0.5);
      ctx.fillStyle = C.violetBright;
      ctx.fillText("━━━ resposta no ressonador", chX + 168, chY + headerH / 2 + 0.5);

      ctx.beginPath();
      ctx.rect(chX + 2, chY + headerH + 1, chW - 4, chH - headerH - 3);
      ctx.clip();

      ctx.strokeStyle = C.axis;
      ctx.lineWidth = 1;
      ctx.beginPath();
      ctx.moveTo(chX + 12, chMidY);
      ctx.lineTo(chX + chW - 12, chMidY);
      ctx.stroke();

      if (state.displayAmp > 0.35) {
        const glowH = maxWaveH * state.displayAmp;
        ctx.fillStyle = `rgba(157, 144, 214, ${0.11 * state.displayAmp})`;
        ctx.fillRect(chX + 2, chMidY - glowH, chW - 4, glowH * 2);
      }

      const nw = state.waveHistory.length;
      if (nw > 2) {
        ctx.beginPath();
        for (let k = 0; k < nw; k++) {
          const px = chX + 14 + (k / (nw - 1)) * (chW - 28);
          const py = chMidY - state.driveHistory[k] * 18;
          if (k === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.strokeStyle = "rgba(223, 161, 106, 0.58)";
        ctx.lineWidth = 1.6;
        ctx.setLineDash([5, 5]);
        ctx.stroke();
        ctx.setLineDash([]);

        ctx.beginPath();
        for (let k = 0; k < nw; k++) {
          const px = chX + 14 + (k / (nw - 1)) * (chW - 28);
          const py = chMidY - clamp(state.waveHistory[k], -1.04, 1.04) * maxWaveH;
          if (k === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.strokeStyle = inResonance ? "rgba(182, 168, 250, 0.38)" : "rgba(157, 144, 214, 0.22)";
        ctx.lineWidth = inResonance ? 8.5 : 5;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";
        ctx.stroke();

        ctx.beginPath();
        for (let k = 0; k < nw; k++) {
          const px = chX + 14 + (k / (nw - 1)) * (chW - 28);
          const py = chMidY - clamp(state.waveHistory[k], -1.04, 1.04) * maxWaveH;
          if (k === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.strokeStyle = inResonance ? C.violetBright : C.violet;
        ctx.lineWidth = 2.6;
        ctx.stroke();

        const lastY = chMidY - clamp(state.waveHistory[nw - 1], -1.04, 1.04) * maxWaveH;
        ctx.beginPath();
        ctx.arc(chX + chW - 14, lastY, inResonance ? 6 : 4.5, 0, Math.PI * 2);
        ctx.fillStyle = inResonance ? C.white : C.violetBright;
        ctx.fill();
      }
      ctx.restore();

      const stripY = 334;
      ctx.save();
      roundRect(ctx, 34, stripY, 588, 102, 8);
      ctx.fillStyle = C.panelAlt;
      ctx.fill();
      ctx.strokeStyle = C.rule;
      ctx.lineWidth = 1;
      ctx.stroke();

      ctx.font = `600 12px ${FONT_MONO}`;
      ctx.fillStyle = C.muted;
      ctx.textAlign = "left";
      ctx.fillText("GANHO DE AMPLITUDE", 52, stripY + 24);

      ctx.font = `700 24px ${FONT_MONO}`;
      ctx.fillStyle = inResonance ? C.violetBright : C.text;
      ctx.fillText(`${gain.toFixed(1).replace(".", ",")}×`, 52, stripY + 56);

      const gbX = 160;
      const gbW = 442;
      roundRect(ctx, gbX, stripY + 42, gbW, 16, 8);
      ctx.fillStyle = C.bg;
      ctx.fill();

      const gFill = Math.max(8, gbW * gainNorm);
      roundRect(ctx, gbX, stripY + 42, gFill, 16, 8);
      ctx.fillStyle = inResonance ? C.violetBright : C.violet;
      ctx.fill();

      ctx.font = `500 12.5px ${FONT_SANS}`;
      ctx.fillStyle = C.muted;
      const explainLine = inResonance
        ? "Sintonia (f = f₀): cada ciclo reforça a oscilação anterior e eleva a tensão."
        : "Fora de f₀: o sinal chega fora de compasso e cancela parte da energia acumulada.";
      ctx.fillText(explainLine, 52, stripY + 84);
      ctx.restore();

      drawPanel(ctx, 660, 16, 522, 438, "Curva de ressonância", "ARRASTE PARA SINTONIZAR");

      const gx = graphBox.x;
      const gy = graphBox.y;
      const gw = graphBox.w;
      const gh = graphBox.h;

      ctx.save();
      ctx.strokeStyle = C.grid;
      ctx.lineWidth = 1;
      for (let i = 0; i <= 4; i++) {
        const y = gy + (i / 4) * gh;
        ctx.beginPath();
        ctx.moveTo(gx, y);
        ctx.lineTo(gx + gw, y);
        ctx.stroke();
      }
      for (let i = 0; i <= 4; i++) {
        const x = gx + (i / 4) * gw;
        ctx.beginPath();
        ctx.moveTo(x, gy);
        ctx.lineTo(x, gy + gh);
        ctx.stroke();
      }

      const peakX = gx + ((1.0 - graphBox.rMin) / (graphBox.rMax - graphBox.rMin)) * gw;
      ctx.strokeStyle = "rgba(157, 144, 214, 0.45)";
      ctx.setLineDash([5, 5]);
      ctx.beginPath();
      ctx.moveTo(peakX, gy);
      ctx.lineTo(peakX, gy + gh);
      ctx.stroke();
      ctx.setLineDash([]);

      const samples = 160;
      ctx.beginPath();
      ctx.moveTo(gx, gy + gh);
      for (let s = 0; s <= samples; s++) {
        const rr = graphBox.rMin + (s / samples) * (graphBox.rMax - graphBox.rMin);
        const norm = lorentzGain(rr) / maxGain;
        const px = gx + (s / samples) * gw;
        const py = gy + gh - norm * (gh - 18);
        ctx.lineTo(px, py);
      }
      ctx.lineTo(gx + gw, gy + gh);
      ctx.closePath();
      ctx.fillStyle = "rgba(157, 144, 214, 0.16)";
      ctx.fill();

      ctx.beginPath();
      for (let s = 0; s <= samples; s++) {
        const rr = graphBox.rMin + (s / samples) * (graphBox.rMax - graphBox.rMin);
        const norm = lorentzGain(rr) / maxGain;
        const px = gx + (s / samples) * gw;
        const py = gy + gh - norm * (gh - 18);
        if (s === 0) ctx.moveTo(px, py);
        else ctx.lineTo(px, py);
      }
      ctx.strokeStyle = C.violet;
      ctx.lineWidth = 2.8;
      ctx.stroke();

      ctx.strokeStyle = C.axis;
      ctx.lineWidth = 1.4;
      ctx.beginPath();
      ctx.moveTo(gx, gy);
      ctx.lineTo(gx, gy + gh);
      ctx.lineTo(gx + gw, gy + gh);
      ctx.stroke();

      ctx.font = `700 12px ${FONT_MONO}`;
      ctx.fillStyle = C.violetBright;
      ctx.textAlign = "center";
      ctx.fillText("PICO · f = f₀", peakX, gy - 10);

      const curX = gx + ((r - graphBox.rMin) / (graphBox.rMax - graphBox.rMin)) * gw;
      const curY = gy + gh - gainNorm * (gh - 18);

      ctx.strokeStyle = inResonance ? C.violetBright : C.copper;
      ctx.lineWidth = 1.2;
      ctx.setLineDash([3, 4]);
      ctx.beginPath();
      ctx.moveTo(curX, gy + gh);
      ctx.lineTo(curX, curY);
      ctx.lineTo(gx, curY);
      ctx.stroke();
      ctx.setLineDash([]);

      ctx.beginPath();
      ctx.arc(curX, curY, inResonance ? 14 : 10, 0, Math.PI * 2);
      ctx.fillStyle = inResonance ? "rgba(200, 190, 245, 0.28)" : "rgba(223, 161, 106, 0.24)";
      ctx.fill();

      ctx.beginPath();
      ctx.arc(curX, curY, 6, 0, Math.PI * 2);
      ctx.fillStyle = inResonance ? C.white : C.copperBright;
      ctx.fill();
      ctx.strokeStyle = inResonance ? C.violetBright : C.copper;
      ctx.lineWidth = 2;
      ctx.stroke();

      ctx.font = `600 11.5px ${FONT_MONO}`;
      ctx.textAlign = "center";
      for (const tick of [0.5, 0.75, 1.0, 1.25, 1.5]) {
        const tx = gx + ((tick - graphBox.rMin) / (graphBox.rMax - graphBox.rMin)) * gw;
        ctx.fillStyle = tick === 1.0 ? C.violetBright : C.muted;
        ctx.fillText(tick === 1.0 ? "1,0 f₀" : `${tick.toFixed(2).replace(".", ",")}`, tx, gy + gh + 20);
      }

      ctx.font = `500 12px ${FONT_SANS}`;
      ctx.fillStyle = C.dim;
      ctx.fillText("Frequência aplicada (f / f₀)", gx + gw / 2, gy + gh + 40);

      roundRect(ctx, 680, 406, 482, 32, 6);
      ctx.fillStyle = C.panelAlt;
      ctx.fill();
      ctx.font = `500 12px ${FONT_SANS}`;
      ctx.fillStyle = C.text;
      ctx.textAlign = "center";
      ctx.textBaseline = "middle";
      ctx.fillText("Na bobina de Tesla, sintonizamos primário e secundário na mesma f₀.", 921, 422);
      ctx.restore();
    }

    function step(dt) {
      if (state.preset === "sweep") {
        const period = 11.5;
        state.sweepPhase = (state.sweepPhase + dt) % period;
        const p = state.sweepPhase / period;
        let r;
        if (p < 0.28) {
          const u = p / 0.28;
          r = lerp(0.60, 1.00, u * u * (3 - 2 * u));
        } else if (p < 0.60) {
          r = 1.00;
        } else if (p < 0.85) {
          const u = (p - 0.60) / 0.25;
          r = lerp(1.00, 1.40, u * u * (3 - 2 * u));
        } else {
          const u = (p - 0.85) / 0.15;
          r = lerp(1.40, 0.60, u * u * (3 - 2 * u));
        }
        state.ratio = r;
        freqSlider.value = String(Math.round(r * 100));
        freqReadout.textContent = `${r.toFixed(2).replace(".", ",")} f₀`;
      }

      const maxGain = lorentzGain(1);
      const targetAmp = lorentzGain(state.ratio) / maxGain;
      const targetLag = lorentzPhaseLag(state.ratio);
      const w = state.ratio * omega0;

      // Fixed-timebase oscilloscope sampling with responsive envelope settling (~0.4s)
      state.sampleAcc += dt;
      while (state.sampleAcc >= SAMPLE_DT) {
        state.sampleAcc -= SAMPLE_DT;
        const settle = 1 - Math.exp(-SAMPLE_DT * 3.8);
        state.displayAmp = lerp(state.displayAmp, targetAmp, settle);
        state.displayLag = lerp(state.displayLag, targetLag, settle);
        state.drivePhase += w * SAMPLE_DT;
        state.driveHistory.push(Math.cos(state.drivePhase));
        state.waveHistory.push(state.displayAmp * Math.cos(state.drivePhase - state.displayLag));
        if (state.waveHistory.length > SCOPE_SAMPLES + 1) {
          state.waveHistory.shift();
          state.driveHistory.shift();
        }
      }
    }

    function syncControls() {
      btnPlay.textContent = state.running ? "Pausar" : "Reproduzir";
      presetButtons.forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.preset === state.preset)));
      freqSlider.value = String(Math.round(state.ratio * 100));
      freqReadout.textContent = `${state.ratio.toFixed(2).replace(".", ",")} f₀`;
    }

    btnPlay.addEventListener("click", () => {
      state.running = !state.running;
      state.pausedByUser = !state.running;
      syncControls();
    });

    presetButtons.forEach((btn) => {
      btn.addEventListener("click", () => {
        state.preset = btn.dataset.preset;
        if (state.preset === "off") state.ratio = 0.65;
        else if (state.preset === "on") state.ratio = 1.00;
        else if (state.preset === "sweep") state.sweepPhase = 0;
        if (reducedMotion.matches || !state.running) resetWaveToSteady(state.ratio);
        syncControls();
        draw();
      });
    });

    freqSlider.addEventListener("input", () => {
      state.preset = "manual";
      state.ratio = Number(freqSlider.value) / 100;
      if (reducedMotion.matches || !state.running) resetWaveToSteady(state.ratio);
      syncControls();
      draw();
    });

    resetWaveToSteady(1.0);
    syncControls();
    draw();

    return {
      slide,
      isRunning: () => state.running,
      activate() {
        if (!reducedMotion.matches && !state.pausedByUser) state.running = true;
        syncControls();
        draw();
      },
      deactivate() {
        state.running = false;
        syncControls();
      },
      step,
      draw,
      seek(ratio) {
        state.preset = "manual";
        state.ratio = ratio;
        resetWaveToSteady(ratio);
        syncControls();
        draw();
      },
    };
  }

  // =========================================================================
  // LAB 3: ROTARY SPARK GAP (Slide 06) — modeled after real prototype hardware
  // =========================================================================
  function createSparkGapLab(slide) {
    const canvas = slide.querySelector("#canvas-sparkgap");
    if (!canvas) return null;

    const btnPlay = slide.querySelector('[data-action="play"]');
    const speedButtons = Array.from(slide.querySelectorAll('[data-speed]'));

    const speedPresets = {
      slow: {
        omega: 0.46,
        label: "Câmara lenta · visualize recarga, ruptura e extinção",
        rateTag: "MODO DIDÁTICO",
      },
      half: {
        omega: 0.94,
        label: "Ajuste 50% · menor cadência (protótipo: ≈ 160 disparos/s)",
        rateTag: "50% · ≈ 160 /s",
      },
      full: {
        omega: 1.92,
        label: "Ajuste 100% · maior cadência (protótipo: ≈ 350 disparos/s)",
        rateTag: "100% · ≈ 350 /s",
      },
    };

    const NUM_FIXED = 8;
    const SECTOR = (Math.PI * 2) / NUM_FIXED;
    const FIRE_WINDOW = 0.088;
    const SCOPE_SAMPLES = 220;
    const SAMPLE_DT = 1 / 45; // constant 45 Hz oscilloscope sample rate

    const state = {
      running: false,
      pausedByUser: false,
      speedKey: "half",
      angle: 0,
      time: 0,
      vCap: 1.0,
      arcEnergy: 1.0,
      burstPhase: 0,
      inWindow: false,
      flashPulse: 0.45,
      sampleAcc: 0,
      vHistory: [],
      pulseHistory: [],
    };

    function angleToNearestAlignment(angle) {
      const mod = ((angle % SECTOR) + SECTOR) % SECTOR;
      return Math.min(mod, SECTOR - mod);
    }

    function stepFixedSample(dt) {
      const preset = speedPresets[state.speedKey];
      state.time += dt;
      state.angle = (state.angle + preset.omega * dt) % (Math.PI * 2);

      const dist = angleToNearestAlignment(state.angle);
      const isAligned = dist < FIRE_WINDOW;

      if (isAligned) {
        if (!state.inWindow) {
          state.inWindow = true;
          state.burstPhase = 0;
          state.flashPulse = 1.0;
        }
        state.burstPhase += dt * 42;
        const winNorm = 1 - dist / FIRE_WINDOW;
        state.arcEnergy = clamp(winNorm * 1.45, 0.22, 1.0);
        const ring = Math.exp(-state.burstPhase * 0.16) * Math.cos(state.burstPhase * 1.75);
        state.vCap = ring;
        state.vHistory.push(ring);
        state.pulseHistory.push(1);
      } else {
        if (state.inWindow) {
          state.inWindow = false;
          state.vCap = 0.04;
        }
        state.arcEnergy = Math.max(0, state.arcEnergy - dt * 10);
        const chargeRate = preset.omega * 3.2;
        state.vCap = clamp(state.vCap + (1.02 - state.vCap) * chargeRate * dt, 0, 0.99);
        state.vHistory.push(state.vCap);
        state.pulseHistory.push(0);
      }

      state.flashPulse = Math.max(0, state.flashPulse - dt * 3.2);
      if (state.vHistory.length > SCOPE_SAMPLES) {
        state.vHistory.shift();
        state.pulseHistory.shift();
      }
    }

    function step(dt) {
      state.sampleAcc += dt;
      while (state.sampleAcc >= SAMPLE_DT) {
        state.sampleAcc -= SAMPLE_DT;
        stepFixedSample(SAMPLE_DT);
      }
    }

    function simulateToTargetAngle(targetAngle) {
      const preset = speedPresets[state.speedKey];
      const startAngle = (((targetAngle - preset.omega * SAMPLE_DT * SCOPE_SAMPLES) % (Math.PI * 2)) + Math.PI * 2) % (Math.PI * 2);
      state.angle = startAngle;
      state.time = 0;
      state.vCap = 0.25;
      state.arcEnergy = 0;
      state.inWindow = false;
      state.flashPulse = 0;
      state.sampleAcc = 0;
      state.vHistory = [];
      state.pulseHistory = [];
      for (let k = 0; k < SCOPE_SAMPLES; k++) {
        stepFixedSample(SAMPLE_DT);
      }
    }

    function draw() {
      const { ctx } = setupCanvas(canvas, 602);
      drawDotGrid(ctx, 10, 10, 582, VH - 20, 28);

      const arc = state.arcEnergy;
      const firing = arc > 0.08;
      const quenching = !firing && state.vCap < 0.28;

      drawPanel(ctx, 18, 16, 566, 438, "Centelhador rotativo (vista superior)", "8 ELETRODOS FIXOS");

      let statusText = "1 · RECARGA DO CAPACITOR (CHAVE ABERTA)";
      let statusCol = C.copper;
      if (firing) {
        statusText = "2 · ALINHAMENTO E DISPARO (ARCO · MALHA FECHADA)";
        statusCol = C.violetBright;
      } else if (quenching) {
        statusText = "3 · AFASTAMENTO E EXTINÇÃO DO ARCO (QUENCHING)";
        statusCol = C.violet;
      }
      drawStatusPill(ctx, 34, 48, statusText, statusCol, firing);

      const cx = 301;
      const cy = 250;
      const diskR = 142;

      ctx.save();
      ctx.strokeStyle = firing ? C.violetBright : "#514b63";
      ctx.lineWidth = firing ? 3.5 : 2.5;
      ctx.beginPath();
      ctx.moveTo(42, cy);
      ctx.lineTo(cx - diskR, cy);
      ctx.moveTo(cx + diskR, cy);
      ctx.lineTo(560, cy);
      ctx.stroke();

      ctx.font = `700 12px ${FONT_MONO}`;
      ctx.textAlign = "center";
      ctx.fillStyle = C.muted;
      ctx.fillText("BANCO Cp", 92, cy - 14);
      ctx.fillText("BOBINA Lp", 510, cy - 14);

      // Circular insulating base disk
      ctx.beginPath();
      ctx.arc(cx, cy, diskR, 0, Math.PI * 2);
      ctx.fillStyle = "#221f2c";
      ctx.fill();
      ctx.strokeStyle = firing ? "rgba(182, 168, 250, 0.58)" : "#4a455a";
      ctx.lineWidth = 2;
      ctx.stroke();

      // Subtle collector busbars linking left 4 electrodes to Cp and right 4 electrodes to Lp
      ctx.strokeStyle = firing ? "rgba(182, 168, 250, 0.45)" : "rgba(135, 128, 154, 0.25)";
      ctx.lineWidth = 2.2;
      ctx.beginPath();
      ctx.arc(cx, cy, 126, Math.PI * 0.52, Math.PI * 1.48);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(cx, cy, 126, -Math.PI * 0.48, Math.PI * 0.48);
      ctx.stroke();

      ctx.beginPath();
      ctx.arc(cx, cy, 92, 0, Math.PI * 2);
      ctx.strokeStyle = "rgba(199, 194, 202, 0.14)";
      ctx.lineWidth = 1;
      ctx.setLineDash([4, 6]);
      ctx.stroke();
      ctx.setLineDash([]);

      if (state.flashPulse > 0.02) {
        const pulseR = 82 + (1 - state.flashPulse) * 56;
        ctx.beginPath();
        ctx.arc(cx, cy, pulseR, 0, Math.PI * 2);
        ctx.strokeStyle = `rgba(200, 190, 245, ${0.42 * state.flashPulse})`;
        ctx.lineWidth = 2.2;
        ctx.stroke();
      }

      const nearestIndex = Math.round(((state.angle % Math.PI) + Math.PI) % Math.PI / SECTOR) % 4;
      for (let k = 0; k < NUM_FIXED; k++) {
        const theta = k * SECTOR;
        const isActivePair = firing && (k % 4 === nearestIndex);
        ctx.save();
        ctx.translate(cx, cy);
        ctx.rotate(theta);

        roundRect(ctx, 106, -10, 22, 20, 3);
        ctx.fillStyle = isActivePair ? "#4f4769" : C.metalDark;
        ctx.fill();
        ctx.strokeStyle = isActivePair ? C.violetBright : "#69637a";
        ctx.lineWidth = 1.4;
        ctx.stroke();

        ctx.fillStyle = isActivePair ? C.text : C.metalHi;
        ctx.fillRect(88, -3, 22, 6);

        roundRect(ctx, 84, -5, 5.5, 10, 1.5);
        ctx.fillStyle = isActivePair ? C.white : "#b5b0c2";
        ctx.fill();

        if (isActivePair) {
          ctx.beginPath();
          ctx.arc(84, 0, 9.5 * arc, 0, Math.PI * 2);
          ctx.fillStyle = `rgba(200, 190, 245, ${0.38 * arc})`;
          ctx.fill();
        }
        ctx.restore();
      }

      ctx.save();
      ctx.translate(cx, cy);
      ctx.rotate(state.angle);

      ctx.fillStyle = firing ? C.violetBright : C.copper;
      ctx.fillRect(-74, -3.2, 148, 6.4);

      for (const side of [-1, 1]) {
        roundRect(ctx, side > 0 ? 70 : -76, -4.2, 6, 8.4, 2);
        ctx.fillStyle = firing ? C.white : C.copperBright;
        ctx.fill();
      }

      ctx.fillStyle = C.metalHi;
      ctx.fillRect(-24, -6, 6.5, 12);
      ctx.fillRect(17.5, -6, 6.5, 12);

      roundRect(ctx, -17.5, -17.5, 35, 35, 5);
      ctx.fillStyle = "#e6e2dc";
      ctx.fill();
      ctx.strokeStyle = "#8d879e";
      ctx.lineWidth = 1.5;
      ctx.stroke();

      ctx.beginPath();
      ctx.arc(0, 0, 5, 0, Math.PI * 2);
      ctx.fillStyle = C.panel;
      ctx.fill();
      ctx.restore();

      ctx.save();
      ctx.strokeStyle = "rgba(199, 194, 202, 0.35)";
      ctx.lineWidth = 1.5;
      ctx.beginPath();
      ctx.arc(cx, cy, 40, -0.9, 0.5);
      ctx.stroke();
      drawArrowHead(ctx, cx + 40 * Math.cos(0.5), cy + 40 * Math.sin(0.5), 0.5 + Math.PI / 2, 4.8, "rgba(199, 194, 202, 0.5)");
      ctx.restore();

      if (firing) {
        const pairTheta = nearestIndex * SECTOR;
        const rodTheta = state.angle;
        const seedBase = Math.floor(state.time * 36) * 19.3;

        for (const side of [0, Math.PI]) {
          const rx = cx + Math.cos(rodTheta + side) * 74;
          const ry = cy + Math.sin(rodTheta + side) * 74;
          const fx = cx + Math.cos(pairTheta + side) * 85;
          const fy = cy + Math.sin(pairTheta + side) * 85;
          drawLightningArc(ctx, rx, ry, fx, fy, seedBase + side * 11, arc, 7, true);
        }
      }

      const gX = 36;
      const gY = 422;
      ctx.font = `600 11px ${FONT_MONO}`;
      ctx.fillStyle = C.muted;
      ctx.textAlign = "left";
      ctx.fillText("CARGA EM Cp", gX, gY - 8);
      roundRect(ctx, gX, gY, 122, 12, 6);
      ctx.fillStyle = C.panelAlt;
      ctx.fill();
      roundRect(ctx, gX, gY, Math.max(4, 122 * clamp(Math.abs(state.vCap), 0, 1)), 12, 6);
      ctx.fillStyle = firing ? C.violetBright : C.copper;
      ctx.fill();

      ctx.textAlign = "right";
      ctx.font = `600 11.5px ${FONT_MONO}`;
      ctx.fillStyle = C.dim;
      ctx.fillText("2 arcos em série por disparo", 566, 430);
      ctx.restore();

    }

    function syncControls() {
      if (btnPlay) btnPlay.textContent = state.running ? "Pausar" : "Reproduzir";
      speedButtons.forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.speed === state.speedKey)));
    }

    if (btnPlay) {
      btnPlay.addEventListener("click", () => {
        state.running = !state.running;
        state.pausedByUser = !state.running;
        syncControls();
      });
    }

    speedButtons.forEach((btn) => {
      btn.addEventListener("click", () => {
        state.speedKey = btn.dataset.speed;
        syncControls();
        draw();
      });
    });

    simulateToTargetAngle(0.015);
    syncControls();
    draw();

    return {
      slide,
      isRunning: () => state.running,
      activate() {
        if (!reducedMotion.matches && !state.pausedByUser) state.running = true;
        syncControls();
        draw();
      },
      deactivate() {
        state.running = false;
        syncControls();
      },
      step,
      draw,
      seek(angleRad) {
        simulateToTargetAngle(angleRad);
        draw();
      },
    };
  }

  // =========================================================================
  // LAB 4: COMPLETE TESLA COIL COUPLED TRANSFER & PLASMA DISCHARGE (Slide 07)
  // =========================================================================
  function createTeslaCoilLab(slide) {
    const canvas = slide.querySelector("#canvas-coil");
    if (!canvas) return null;

    const btnPlay = slide.querySelector('[data-action="play"]');
    const btnSlow = slide.querySelector('[data-action="slow"]');
    const phaseButtons = Array.from(slide.querySelectorAll('[data-phase]'));
    const cycleSlider = slide.querySelector("#coil-cycle-slider");
    const cycleReadout = slide.querySelector("#coil-cycle-readout");

    const CYCLE_DURATION = 7.6; // seconds per full cinematic coupled-transfer cycle
    const PHASE_MARKS = { "1": 0.11, "2": 0.36, "3": 0.59, "4": 0.78 };

    const state = {
      running: false,
      pausedByUser: false,
      slow: false,
      u: 0.78, // hero frame on load / print: full plasma discharge + visible waveforms!
      clock: 0,
    };

    // Coupled-mode envelopes (trigonometric cos/sin beat transfer with realistic ~12% ohmic loss + primary quenching)
    function evalCoil(u) {
      // Phase 1 (0.00..0.20): Spark gap fires -> primary tank bursts into oscillation
      const sparkFlash = smoothstep(0.01, 0.05, u) * (1 - smoothstep(0.11, 0.22, u));
      const pRise = smoothstep(0.02, 0.08, u);
      const lossFactor = Math.exp(-0.22 * clamp(u, 0, 0.65));

      // Beat angle theta advances from 0 to pi/2 across the transfer window (u: 0.14..0.64)
      const beatFrac = smoothstep(0.14, 0.64, u);
      const theta = beatFrac * (Math.PI / 2);

      // Primary drains along cos(theta) and stays quenched at 0 after u = 0.64
      const pEnv = pRise * Math.cos(theta) * lossFactor * (1 - smoothstep(0.62, 0.68, u));

      // Magnetic coupling flux peaks when both coils share energy (~sin(2*theta))
      const coupling = Math.sin(theta * 2) * (1 - smoothstep(0.60, 0.68, u));

      // Secondary climbs along sin(theta) to ~86% energy peak at breakout, then decays during discharge
      const sDecay = 1 - 0.88 * smoothstep(0.70, 0.96, u);
      const sEnv = pRise * Math.sin(theta) * lossFactor * sDecay;

      // Plasma breakout from toroid once secondary reaches breakdown threshold (~0.63)
      const arcReach = smoothstep(0.63, 0.71, u);
      const arcFade = 1 - smoothstep(0.84, 0.97, u);
      const arcIntensity = arcReach * arcFade;

      const quenched = u >= 0.62;
      const phase = u < 0.22 ? 1 : u < 0.48 ? 2 : u < 0.64 ? 3 : 4;
      return {
        sparkFlash,
        pEnv,
        sEnv,
        pEnergy: pEnv * pEnv,
        sEnergy: sEnv * sEnv,
        coupling,
        arcReach,
        arcIntensity,
        quenched,
        phase,
      };
    }

    function draw() {
      const { ctx } = setupCanvas(canvas);
      drawDotGrid(ctx, 10, 10, VW - 20, VH - 20, 28);

      const u = state.u;
      const ev = evalCoil(u);
      const oscPhase = u * 72 + state.clock * 8;

      // ---- LEFT STAGE: 3D-PERSPECTIVE TESLA COIL + FIELDS + PLASMA ----
      const p1 = { x: 18, y: 16, w: 716, h: 438 };
      drawPanel(ctx, p1.x, p1.y, p1.w, p1.h, "Bobina de Tesla · conjunto acoplado", "k ≈ 0,15 · SINTONIZADO");

      const phaseMeta = {
        1: ["1/4 · DISPARO NO CENTELHADOR E OSCILAÇÃO NO PRIMÁRIO", C.copperBright, true],
        2: ["2/4 · TRANSFERÊNCIA DE ENERGIA POR CAMPO MAGNÉTICO", C.violetBright, true],
        3: ["3/4 · ELEVAÇÃO DE TENSÃO NO SECUNDÁRIO E TOROIDE", C.violetBright, true],
        4: ["4/4 · RUPTURA DO AR NO TOPO E EXTINÇÃO NO PRIMÁRIO", C.white, true],
      }[ev.phase];
      drawStatusPill(ctx, 34, 48, phaseMeta[0], phaseMeta[1], phaseMeta[2]);

      ctx.save();
      roundRect(ctx, p1.x + 2, p1.y + 36, p1.w - 4, p1.h - 38, 8);
      ctx.clip();

      const cx = 256;
      const baseY = 382;

      // Ambient stage illumination during plasma discharge
      if (ev.arcIntensity > 0.05) {
        const glow = ctx.createRadialGradient(365, 134, 8, 430, 145, 290);
        glow.addColorStop(0, `rgba(176, 162, 245, ${0.24 * ev.arcIntensity})`);
        glow.addColorStop(0.55, `rgba(110, 96, 185, ${0.09 * ev.arcIntensity})`);
        glow.addColorStop(1, "rgba(21, 20, 26, 0)");
        ctx.fillStyle = glow;
        ctx.fillRect(p1.x, p1.y + 36, p1.w, p1.h - 38);
      }

      // Subtle architectural perspective ground plane
      ctx.strokeStyle = "rgba(199, 194, 202, 0.11)";
      ctx.lineWidth = 1;
      for (const gy of [356, 378, 404, 434]) {
        ctx.beginPath();
        ctx.moveTo(42, gy);
        ctx.lineTo(710, gy);
        ctx.stroke();
      }
      ctx.beginPath();
      ctx.ellipse(cx, baseY + 14, 156, 26, 0, 0, Math.PI * 2);
      ctx.fillStyle = "#191722";
      ctx.fill();
      ctx.strokeStyle = "rgba(199, 194, 202, 0.18)";
      ctx.stroke();

      // Insulated plinth under coil
      ctx.fillStyle = "#262332";
      ctx.strokeStyle = "#5b556e";
      ctx.lineWidth = 1.4;
      ctx.beginPath();
      ctx.ellipse(cx, baseY + 8, 128, 22, 0, 0, Math.PI);
      ctx.lineTo(cx - 128, baseY - 2);
      ctx.ellipse(cx, baseY - 2, 128, 22, 0, Math.PI, 0, true);
      ctx.closePath();
      ctx.fill();
      ctx.stroke();

      ctx.beginPath();
      ctx.ellipse(cx, baseY - 2, 128, 22, 0, 0, Math.PI * 2);
      ctx.fillStyle = "#2f2b3d";
      ctx.fill();
      ctx.stroke();

      // ---- MINI SPARK GAP EXCITER FEED AT BASE LEFT ----
      const sgX = 88;
      const sgY = 398;
      ctx.save();
      ctx.strokeStyle = ev.pEnv > 0.08 ? C.copper : "#4f4a61";
      ctx.lineWidth = 2.4;
      ctx.beginPath();
      ctx.moveTo(sgX + 18, sgY);
      ctx.lineTo(cx - 112, baseY - 6);
      ctx.stroke();

      roundRect(ctx, sgX - 38, sgY - 18, 58, 36, 6);
      ctx.fillStyle = C.panelAlt;
      ctx.fill();
      ctx.strokeStyle = ev.sparkFlash > 0.1 ? C.violetBright : C.rule;
      ctx.lineWidth = 1.3;
      ctx.stroke();

      // Electrodes inside mini spark gap
      ctx.fillStyle = C.metalHi;
      ctx.fillRect(sgX - 30, sgY - 3, 12, 6);
      ctx.fillRect(sgX, sgY - 3, 12, 6);
      if (ev.sparkFlash > 0.05) {
        drawLightningArc(ctx, sgX - 18, sgY, sgX, sgY, Math.floor(u * 180) * 7.3, ev.sparkFlash, 4.5, false);
      }
      ctx.font = `600 10.5px ${FONT_MONO}`;
      ctx.fillStyle = ev.sparkFlash > 0.1 ? C.violetBright : C.muted;
      ctx.textAlign = "center";
      ctx.fillText(ev.quenched ? "EXTINTO" : "CENTELHADOR", sgX - 9, sgY + 30);
      ctx.restore();

      // ---- PRIMARY FLAT COPPER SPIRAL (4 perspective turns) ----
      const spiralTurns = [
        { rx: 116, ry: 21, y: baseY - 12 },
        { rx: 98, ry: 17.5, y: baseY - 15 },
        { rx: 80, ry: 14, y: baseY - 18 },
        { rx: 62, ry: 11, y: baseY - 21 },
      ];

      // Draw back halves of primary spiral behind secondary
      spiralTurns.forEach((t) => {
        ctx.beginPath();
        ctx.ellipse(cx, t.y, t.rx, t.ry, 0, Math.PI, Math.PI * 2);
        ctx.strokeStyle = C.copperDeep;
        ctx.lineWidth = 4.2;
        ctx.stroke();
      });

      // ---- MAGNETIC COUPLING FIELD LINES (sweeping from primary into secondary!) ----
      if (ev.coupling > 0.03) {
        ctx.save();
        for (const side of [-1, 1]) {
          for (let tier = 0; tier < 3; tier++) {
            const xStart = cx + side * (78 + tier * 20);
            const yStart = baseY - 18;
            const xCtrl = cx + side * (112 + tier * 32);
            const yCtrl = 266 - tier * 24;
            const xEnd = cx + side * 44;
            const yEnd = 228 - tier * 28;

            ctx.beginPath();
            ctx.moveTo(xStart, yStart);
            ctx.quadraticCurveTo(xCtrl, yCtrl, xEnd, yEnd);
            ctx.strokeStyle = `rgba(176, 162, 245, ${(0.72 - tier * 0.16) * ev.coupling})`;
            ctx.lineWidth = tier === 0 ? 2.2 : 1.4;
            ctx.setLineDash([7, 7]);
            ctx.lineDashOffset = -u * 380 - tier * 18;
            ctx.stroke();
            ctx.setLineDash([]);

            // Energy transfer arrow midpoint
            const mt = 0.52;
            const mx = (1 - mt) ** 2 * xStart + 2 * (1 - mt) * mt * xCtrl + mt * mt * xEnd;
            const my = (1 - mt) ** 2 * yStart + 2 * (1 - mt) * mt * yCtrl + mt * mt * yEnd;
            const tx = 2 * (1 - mt) * (xCtrl - xStart) + 2 * mt * (xEnd - xCtrl);
            const ty = 2 * (1 - mt) * (yCtrl - yStart) + 2 * mt * (yEnd - yCtrl);
            drawArrowHead(ctx, mx, my, Math.atan2(ty, tx), 5.2, `rgba(200, 190, 245, ${0.85 * ev.coupling})`);
          }
        }
        ctx.restore();
      }

      // ---- VERTICAL SECONDARY COIL COLUMN ----
      const secW = 78;
      const secX = cx - secW / 2;
      const secTop = 152;
      const secBot = baseY - 22;
      const secH = secBot - secTop;

      ctx.save();
      // Cylindrical copper body
      ctx.beginPath();
      ctx.moveTo(secX, secTop);
      ctx.lineTo(secX, secBot);
      ctx.ellipse(cx, secBot, secW / 2, 11, 0, Math.PI, 0, true);
      ctx.lineTo(secX + secW, secTop);
      ctx.closePath();
      ctx.fillStyle = "#352626";
      ctx.fill();
      ctx.strokeStyle = C.copper;
      ctx.lineWidth = 1.6;
      ctx.stroke();

      // Fine dense copper windings along secondary height
      const numWindings = 32;
      for (let w = 0; w < numWindings; w++) {
        const f = w / (numWindings - 1);
        const wy = secTop + 6 + f * (secH - 12);
        // Quarter-wave standing voltage distribution (brighter toward the top as secondary charges!)
        const heightWeight = Math.sin((1 - f) * (Math.PI / 2));
        const glowAmt = ev.sEnv * heightWeight;

        ctx.beginPath();
        ctx.moveTo(secX + 1.5, wy);
        ctx.quadraticCurveTo(cx, wy + 7, secX + secW - 1.5, wy);
        ctx.strokeStyle = glowAmt > 0.35
          ? `rgba(190, 178, 248, ${0.35 + 0.55 * glowAmt})`
          : "rgba(223, 161, 106, 0.65)";
        ctx.lineWidth = 1.45;
        ctx.stroke();
      }

      // Rising electromagnetic standing-wave bands on secondary column
      if (ev.sEnv > 0.06) {
        for (let b = 0; b < 4; b++) {
          const bf = (1 - ((u * 4.5 + b * 0.25) % 1));
          const by = secTop + 10 + bf * (secH - 22);
          const intensity = ev.sEnv * Math.sin((1 - bf) * Math.PI * 0.5);
          ctx.beginPath();
          ctx.moveTo(secX + 2, by);
          ctx.quadraticCurveTo(cx, by + 9, secX + secW - 2, by);
          ctx.strokeStyle = `rgba(214, 206, 255, ${0.72 * intensity})`;
          ctx.lineWidth = 3.2;
          ctx.stroke();
        }
      }
      ctx.restore();

      // Front halves of primary copper spiral (in front of secondary base!) + live RF current pulse
      spiralTurns.forEach((t, idx) => {
        ctx.beginPath();
        ctx.ellipse(cx, t.y, t.rx, t.ry, 0, 0, Math.PI);
        ctx.strokeStyle = C.copper;
        ctx.lineWidth = 4.6;
        ctx.stroke();

        // Luminous RF current surge on front copper turns
        if (ev.pEnv > 0.04) {
          const pulse = 0.65 + 0.35 * Math.sin(oscPhase + idx * 0.9);
          ctx.beginPath();
          ctx.ellipse(cx, t.y, t.rx, t.ry, 0, 0, Math.PI);
          ctx.strokeStyle = `rgba(255, 224, 186, ${0.88 * ev.pEnv * pulse})`;
          ctx.lineWidth = 3.2;
          ctx.setLineDash([18, 16]);
          ctx.lineDashOffset = -u * 560;
          ctx.stroke();
          ctx.setLineDash([]);
        }
      });

      // ---- TOP-LOAD METALLIC TOROID ----
      const torY = 132;
      const torRx = 96;
      const torRy = 29;

      // Electric field corona arcs around toroid as voltage builds up
      if (ev.sEnv > 0.12) {
        ctx.save();
        for (let ring = 1; ring <= 2; ring++) {
          ctx.beginPath();
          ctx.ellipse(cx, torY, torRx + ring * 18, torRy + ring * 14, 0, 0, Math.PI * 2);
          ctx.strokeStyle = `rgba(176, 162, 245, ${(0.42 - ring * 0.14) * ev.sEnv})`;
          ctx.lineWidth = 1.5;
          ctx.setLineDash([6, 8]);
          ctx.lineDashOffset = -u * 260 * ring;
          ctx.stroke();
          ctx.setLineDash([]);
        }
        ctx.restore();
      }

      // 3D Toroid body
      ctx.save();
      ctx.beginPath();
      ctx.ellipse(cx, torY + 8, torRx, torRy, 0, 0, Math.PI);
      ctx.lineTo(cx - torRx, torY);
      ctx.ellipse(cx, torY, torRx, torRy, 0, Math.PI, 0, true);
      ctx.closePath();
      ctx.fillStyle = "#2b2837";
      ctx.fill();

      ctx.beginPath();
      ctx.ellipse(cx, torY, torRx, torRy, 0, 0, Math.PI * 2);
      ctx.fillStyle = "#3c384a";
      ctx.fill();
      ctx.strokeStyle = ev.sEnv > 0.35 ? C.violetBright : C.metalHi;
      ctx.lineWidth = 1.8 + ev.sEnv * 1.1;
      ctx.stroke();

      // Inner toroid hole
      ctx.beginPath();
      ctx.ellipse(cx, torY, 44, 13, 0, 0, Math.PI * 2);
      ctx.fillStyle = "#1d1a26";
      ctx.fill();
      ctx.strokeStyle = "#6c667f";
      ctx.lineWidth = 1.3;
      ctx.stroke();

      // Specular metallic highlight arc on front rim
      ctx.beginPath();
      ctx.ellipse(cx, torY + 2, torRx - 9, torRy - 5, 0, 0.25, Math.PI - 0.25);
      ctx.strokeStyle = `rgba(218, 210, 255, ${0.28 + 0.65 * ev.sEnv})`;
      ctx.lineWidth = 2.4;
      ctx.stroke();
      ctx.restore();

      // ---- REALISTIC MULTI-BRANCH FRACTAL PLASMA DISCHARGE FROM TOROID ----
      const bx = cx + torRx - 4;
      const by = torY + 2;

      // Pre-breakdown tiny corona wisp right before full breakout (Phase 3)
      if (ev.sEnv > 0.62 && ev.arcIntensity <= 0.12) {
        const pre = clamp((ev.sEnv - 0.62) / 0.35, 0, 1);
        const seed = Math.floor((u * 80 + state.clock * 20)) * 9.7;
        drawLightningArc(ctx, bx, by, bx + 42 * pre, by - 14 * pre, seed, pre * 0.65, 6, false);
      }

      // Full multi-branch high-voltage plasma streamer (Phase 4)
      if (ev.arcIntensity > 0.03) {
        const reach = ev.arcReach;
        const seedFrame = Math.floor(u * 95 + state.clock * 24) * 17.3;

        // Breakout root plasma ball
        ctx.save();
        ctx.beginPath();
        ctx.arc(bx, by, 7 * ev.arcIntensity, 0, Math.PI * 2);
        ctx.fillStyle = C.white;
        ctx.shadowColor = C.violetBright;
        ctx.shadowBlur = 16;
        ctx.fill();
        ctx.restore();

        // Main dramatic leader reaching across the stage
        const tx1 = lerp(bx, 686, reach);
        const ty1 = lerp(by, 82, reach);
        const mainPts = buildFractalPolyline(bx, by, tx1, ty1, seedFrame, 28 * ev.arcIntensity, 5);
        strokePlasmaPath(ctx, mainPts, ev.arcIntensity, 1.15);

        // Secondary lower leader branching off mid-channel
        const midA = mainPts[Math.floor(mainPts.length * 0.34)];
        const midB = mainPts[Math.floor(mainPts.length * 0.62)];
        const midC = mainPts[Math.floor(mainPts.length * 0.48)];

        const b1End = [lerp(midA[0], 592, reach), lerp(midA[1], 196, reach)];
        const b2End = [lerp(midB[0], 668, reach), lerp(midB[1], 162, reach)];
        const b3End = [lerp(midC[0], 568, reach), lerp(midC[1], 56, reach)];

        strokePlasmaPath(ctx, buildFractalPolyline(midA[0], midA[1], b1End[0], b1End[1], seedFrame + 23.1, 18 * ev.arcIntensity, 4), ev.arcIntensity * 0.78, 0.65);
        strokePlasmaPath(ctx, buildFractalPolyline(midB[0], midB[1], b2End[0], b2End[1], seedFrame + 51.7, 15 * ev.arcIntensity, 4), ev.arcIntensity * 0.72, 0.58);
        strokePlasmaPath(ctx, buildFractalPolyline(midC[0], midC[1], b3End[0], b3End[1], seedFrame + 79.4, 14 * ev.arcIntensity, 3), ev.arcIntensity * 0.62, 0.50);

        // Tertiary fine plasma fork off lower branch
        const subPts = buildFractalPolyline(b1End[0] - 42 * reach, b1End[1] - 18 * reach, b1End[0] + 24 * reach, b1End[1] + 28 * reach, seedFrame + 113.2, 10 * ev.arcIntensity, 3);
        strokePlasmaPath(ctx, subPts, ev.arcIntensity * 0.52, 0.42);
      }

      // ---- CRISP COMPONENT LABELS (Left-aligned, zero overlap with discharge!) ----
      ctx.save();
      function drawCallout(px, py, lx, ly, label, align = "right") {
        ctx.strokeStyle = "rgba(199, 194, 202, 0.38)";
        ctx.lineWidth = 1.2;
        ctx.beginPath();
        ctx.moveTo(px, py);
        ctx.lineTo(lx, ly);
        ctx.stroke();

        ctx.beginPath();
        ctx.arc(px, py, 3, 0, Math.PI * 2);
        ctx.fillStyle = C.violetBright;
        ctx.fill();

        ctx.font = `600 12.5px ${FONT_SANS}`;
        ctx.fillStyle = C.text;
        ctx.textAlign = align;
        ctx.textBaseline = "middle";
        ctx.fillText(label, align === "right" ? lx - 8 : lx + 8, ly);
      }

      drawCallout(cx - torRx + 2, torY + 4, 102, 136, "Toroide", "right");
      drawCallout(secX + 2, 232, 128, 232, "Secundário", "right");
      drawCallout(cx - 108, baseY - 12, 114, 336, "Primário", "right");

      // Subtle breakout annotation on right during Phase 4
      if (ev.arcIntensity > 0.25) {
        ctx.font = `600 11.5px ${FONT_MONO}`;
        ctx.fillStyle = C.violetBright;
        ctx.textAlign = "right";
        ctx.globalAlpha = ev.arcIntensity;
        ctx.fillText("IONIZAÇÃO DO AR · DESCARGA NO TOPO", 710, 260);
        ctx.globalAlpha = 1;
      }
      ctx.restore();

      ctx.restore(); // end left panel clip

      // ---- RIGHT PANEL 1: COUPLED ENERGY TRANSFER METERS ----
      const rX = 752;
      const rW = 430;
      drawPanel(ctx, rX, 16, rW, 152, "Transferência acoplada", "Ep → Es");
      const barX = rX + 18;
      const barW = rW - 36;

      function drawEnergyRow(y, label, val, color) {
        const pct = Math.round(val * 100);
        ctx.save();
        ctx.font = `600 12.5px ${FONT_SANS}`;
        ctx.fillStyle = C.text;
        ctx.textAlign = "left";
        ctx.textBaseline = "middle";
        ctx.fillText(label, barX, y);

        ctx.font = `700 13px ${FONT_MONO}`;
        ctx.fillStyle = color;
        ctx.textAlign = "right";
        ctx.fillText(`${pct}%`, barX + barW, y);

        roundRect(ctx, barX, y + 12, barW, 13, 6.5);
        ctx.fillStyle = C.panelAlt;
        ctx.fill();

        const fillW = Math.max(0, barW * clamp(val, 0, 1));
        if (fillW > 2) {
          roundRect(ctx, barX, y + 12, fillW, 13, 6.5);
          ctx.fillStyle = color;
          ctx.fill();
        }
        ctx.restore();
      }

      drawEnergyRow(56, "Energia no primário (Lp · Cp)", ev.pEnergy, C.copper);
      drawEnergyRow(104, "Energia no secundário (Ls · Ct)", ev.sEnergy, C.violet);

      ctx.save();
      ctx.font = `500 11.5px ${FONT_SANS}`;
      ctx.fillStyle = ev.quenched ? C.violetBright : C.muted;
      ctx.textAlign = "left";
      ctx.fillText(
        ev.quenched
          ? "Centelhador extinto: energia permanece no secundário até a descarga."
          : "Com f₀p ≈ f₀s, o campo magnético transfere a energia ciclo a ciclo.",
        barX,
        150
      );
      ctx.restore();

      // ---- RIGHT PANEL 2: DUAL-CHANNEL COUPLED ENVELOPE SCOPE ----
      drawPanel(ctx, rX, 184, rW, 270, "Transitório acoplado", "SEM ESCALA");

      const sx = rX + 18;
      const sw = rW - 36;
      const pMidY = 258;
      const sMidY = 368;
      const traceAmp = 34;

      ctx.save();
      // Scope grid
      ctx.strokeStyle = C.grid;
      ctx.lineWidth = 1;
      for (let gx = 0; gx <= 4; gx++) {
        const px = sx + (gx / 4) * sw;
        ctx.beginPath();
        ctx.moveTo(px, 218);
        ctx.lineTo(px, 416);
        ctx.stroke();
      }

      // Discharge highlight window (u: 0.63..0.94)
      const dx1 = sx + 0.63 * sw;
      const dx2 = sx + 0.94 * sw;
      ctx.fillStyle = "rgba(157, 144, 214, 0.09)";
      ctx.fillRect(dx1, 322, dx2 - dx1, 92);

      // Center axes
      ctx.strokeStyle = C.axis;
      for (const my of [pMidY, sMidY]) {
        ctx.beginPath();
        ctx.moveTo(sx, my);
        ctx.lineTo(sx + sw, my);
        ctx.stroke();
      }

      // Channel labels
      ctx.font = `600 10.5px ${FONT_MONO}`;
      ctx.textAlign = "left";
      ctx.fillStyle = C.copper;
      ctx.fillText("PRIMÁRIO Vp(t)", sx, 222);
      ctx.fillStyle = C.violetBright;
      ctx.fillText("SECUNDÁRIO Vs(t)", sx, 330);

      ctx.textAlign = "right";
      ctx.fillStyle = C.dim;
      ctx.fillText("DESCARGA", dx2 - 4, 330);

      // Draw full background dimmed preview + lit active portion up to current u!
      const totalPts = 260;
      function traceChannel(isSecondary, maxU, strokeStyle, lineWidth) {
        const endIdx = Math.max(1, Math.round(maxU * totalPts));
        const midY = isSecondary ? sMidY : pMidY;
        ctx.beginPath();
        for (let k = 0; k <= endIdx; k++) {
          const ku = k / totalPts;
          const kev = evalCoil(ku);
          const env = isSecondary ? kev.sEnv : kev.pEnv;
          const wave = Math.sin(ku * 138 + (isSecondary ? 1.5 : 0));
          const px = sx + ku * sw;
          const py = midY - env * wave * traceAmp;
          if (k === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.strokeStyle = strokeStyle;
        ctx.lineWidth = lineWidth;
        ctx.stroke();
      }

      // Faint full preview
      traceChannel(false, 1, "rgba(223, 161, 106, 0.18)", 1.2);
      traceChannel(true, 1, "rgba(157, 144, 214, 0.20)", 1.2);

      // Active traced curves up to playhead u
      traceChannel(false, u, C.copper, 2.0);
      traceChannel(true, u, C.violetBright, 2.2);

      // Playhead vertical cursor
      const curX = sx + u * sw;
      ctx.strokeStyle = "rgba(250, 249, 246, 0.65)";
      ctx.lineWidth = 1.2;
      ctx.beginPath();
      ctx.moveTo(curX, 216);
      ctx.lineTo(curX, 418);
      ctx.stroke();

      // Playhead dots
      const curPy = pMidY - ev.pEnv * Math.sin(u * 138) * traceAmp;
      const curSy = sMidY - ev.sEnv * Math.sin(u * 138 + 1.5) * traceAmp;
      ctx.beginPath();
      ctx.arc(curX, curPy, 4, 0, Math.PI * 2);
      ctx.fillStyle = C.copperBright;
      ctx.fill();
      ctx.beginPath();
      ctx.arc(curX, curSy, 4.5, 0, Math.PI * 2);
      ctx.fillStyle = ev.arcIntensity > 0.2 ? C.white : C.violetBright;
      ctx.fill();

      // Bottom axis legend
      ctx.font = `500 11.5px ${FONT_SANS}`;
      ctx.fillStyle = C.muted;
      ctx.textAlign = "left";
      ctx.fillText("O pico no secundário coincide com o esvaziamento do primário.", sx, 438);
      ctx.restore();
    }

    function syncControls() {
      const ev = evalCoil(state.u);
      btnPlay.textContent = state.running ? "Pausar" : "Reproduzir";
      btnSlow.setAttribute("aria-pressed", String(state.slow));
      phaseButtons.forEach((b) => b.setAttribute("aria-pressed", String(Number(b.dataset.phase) === ev.phase)));
      const pct = Math.round(state.u * 100);
      cycleSlider.value = String(pct);
      cycleReadout.textContent = `${pct}%`;
    }

    function step(dt) {
      const speed = state.slow ? 0.38 : 1.0;
      state.clock += dt;
      state.u = (state.u + (dt * speed) / CYCLE_DURATION) % 1;
      syncControls();
    }

    btnPlay.addEventListener("click", () => {
      state.running = !state.running;
      state.pausedByUser = !state.running;
      syncControls();
    });

    btnSlow.addEventListener("click", () => {
      state.slow = !state.slow;
      syncControls();
    });

    phaseButtons.forEach((btn) => {
      btn.addEventListener("click", () => {
        state.u = PHASE_MARKS[btn.dataset.phase] ?? 0.78;
        syncControls();
        draw();
      });
    });

    cycleSlider.addEventListener("input", () => {
      state.u = Number(cycleSlider.value) / 100;
      state.running = false;
      state.pausedByUser = true;
      syncControls();
      draw();
    });

    syncControls();
    draw();

    return {
      slide,
      isRunning: () => state.running,
      activate() {
        if (!reducedMotion.matches && !state.pausedByUser) state.running = true;
        syncControls();
        draw();
      },
      deactivate() {
        state.running = false;
        syncControls();
      },
      step,
      draw,
      seek(uVal) {
        state.u = clamp(uVal, 0, 1);
        syncControls();
        draw();
      },
    };
  }

  // =========================================================================
  // CONTROLLER & 60 FPS RAF SCHEDULER
  // =========================================================================
  const labs = new Map();
  let activeLab = null;
  let rafId = 0;
  let lastTs = 0;

  function tick(ts) {
    rafId = 0;
    if (!activeLab || !activeLab.isRunning()) return;
    const dt = lastTs ? Math.min(0.05, (ts - lastTs) / 1000) : 1 / 60;
    lastTs = ts;
    activeLab.step(dt);
    activeLab.draw();
    rafId = requestAnimationFrame(tick);
  }

  function ensureLoop() {
    if (activeLab && activeLab.isRunning() && !rafId) {
      lastTs = 0;
      rafId = requestAnimationFrame(tick);
    }
  }

  function initLabs() {
    const definitions = [
      ["lab-primary", createPrimaryLab],
      ["lab-resonance", createResonanceLab],
      ["lab-sparkgap", createSparkGapLab],
    ];
    definitions.forEach(([id, factory]) => {
      const slide = document.getElementById(id);
      if (!slide) return;
      const lab = factory(slide);
      if (!lab) return;
      labs.set(id, lab);

      slide.addEventListener("click", () => {
        if (activeLab === lab) ensureLoop();
      });
    });

    window.addEventListener("resize", () => {
      if (activeLab) activeLab.draw();
    });

    window.addEventListener("beforeprint", () => {
      labs.forEach((lab) => lab.draw());
    });
  }

  let initialized = false;
  function ensureInit() {
    if (initialized) return;
    initialized = true;
    initLabs();
  }

  window.defesaLabs = {
    onSlideChange(slide) {
      ensureInit();
      if (activeLab && activeLab.slide !== slide) {
        activeLab.deactivate();
        activeLab = null;
      }
      if (rafId) {
        cancelAnimationFrame(rafId);
        rafId = 0;
      }
      if (slide && labs.has(slide.id)) {
        activeLab = labs.get(slide.id);
        activeLab.activate();
        ensureLoop();
      }
    },
    seek(id, value) {
      ensureInit();
      const lab = labs.get(id);
      if (lab) {
        lab.deactivate();
        lab.seek(value);
      }
    },
    redrawAll() {
      ensureInit();
      labs.forEach((lab) => lab.draw());
    },
  };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", ensureInit);
  } else {
    ensureInit();
  }
})();
