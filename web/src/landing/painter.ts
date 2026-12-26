/**
 * Живое полотно мазками, как у Ван Гога.
 * Первый проход рисует крохотную карту: цвет и направление мазка в каждой точке.
 * Второй кладёт по ней три слоя мазков, от широких к мелким, и ведёт их вдоль потока.
 */
export type PaintedScene = 'night' | 'wheat' | 'cafe' | 'portrait' | 'almond';

/** Звёзды и луна: вокруг них краска закручивается кольцами. */
const MAX_HALOS = 8;
const FIELD_HEIGHT = 176;
const MAX_PIXELS = 620_000;
const FRAME_MS = 1000 / 30;
/** Кадр, на котором полотно красиво застывает без анимаций. */
const STILL_TIME = 12;

const VERTEX = `attribute vec2 a; void main() { gl_Position = vec4(a, 0., 1.); }`;

const COMMON = `
precision highp float;
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}`;

/** У каждой сцены: psi — вдоль его линий ложатся мазки, paint — цвет, turn — свой наклон там, где потока нет. */
const SCENES: Record<PaintedScene, string> = {
  night: `
    float hill(float x) { return .13 + .05 * sin(x * 2.1 + .6) + .025 * sin(x * 5.3); }
    float psi(vec2 p) {
      float v = p.y * .9 + .07 * sin(p.x * 2.6 + t * .10) + .035 * sin(p.x * 6. - p.y * 5. - t * .14);
      v += swirl(p, vec2(aspect * .50, .60), .20, .34) - swirl(p, vec2(aspect * .50 + .30, .47), .13, .20);
      v += swirl(p, vec2(aspect * .12, .42), .15, .16) - swirl(p, vec2(aspect * .88, .36), .14, .18);
      return v;
    }
    vec3 paint(vec2 p) {
      if (p.y < hill(p.x)) {
        float n = noise(p * vec2(5., 16.));
        vec3 grass = ramp(n, vec3(.05, .10, .27), vec3(.07, .19, .36), vec3(.12, .30, .38), vec3(.22, .40, .33));
        vec3 snow = ramp(n, vec3(.36, .50, .76), vec3(.56, .69, .87), vec3(.75, .84, .94), vec3(.93, .95, .96));
        return mix(grass, snow, winter);
      }
      float s = .5 + .5 * sin(psi(p) * 26. - t * .22 + noise(p * 5.) * 2.2);
      vec3 c = ramp(s, vec3(.06, .12, .40), vec3(.10, .23, .62), vec3(.21, .42, .79), vec3(.52, .70, .88));
      c = mix(c, vec3(.86, .88, .72), smoothstep(.90, 1., s) * noise(p * 7. + 3.) * .8);
      return mix(c, vec3(.45, .62, .78), .45 * smoothstep(.16, 0., p.y - hill(p.x)));
    }
    float turn(vec2 p, float a) { return p.y < hill(p.x) ? .25 * cos(p.x * 2.1 + .6) + .3 * (noise(p * 8.) - .5) : a; }`,
  wheat: `
    float edge(float x) { return .40 + .03 * sin(x * 2.3 + .4) + .015 * sin(x * 6.); }
    float psi(vec2 p) {
      return p.y + .06 * sin(p.x * 3. + t * .12) + .03 * sin(p.x * 7. - p.y * 6. + t * .1)
        + swirl(p, vec2(aspect * .30, .80), .14, .17) - swirl(p, vec2(aspect * .72, .72), .16, .20);
    }
    vec3 paint(vec2 p) {
      float e = edge(p.x);
      if (p.y > e + .07 * noise(vec2(p.x * 5., 2.))) {
        float s = .5 + .5 * sin(psi(p) * 24. - t * .16 + noise(p * 4.) * 2.);
        return ramp(s, vec3(.40, .66, .82), vec3(.60, .80, .87), vec3(.80, .90, .89), vec3(.96, .96, .90));
      }
      if (p.y > e) return ramp(noise(p * 14.), vec3(.13, .30, .22), vec3(.22, .43, .27), vec3(.38, .55, .28), vec3(.55, .66, .33));
      float wind = .5 + .5 * sin(p.x * 5. + p.y * 9. - t * .7);
      return ramp(noise(p * vec2(9., 5.) + wind * .7) * .75 + wind * .25, vec3(.80, .50, .10), vec3(.93, .66, .14), vec3(.98, .79, .26), vec3(1., .90, .52));
    }
    float turn(vec2 p, float a) { return p.y < edge(p.x) ? 1.35 + .38 * sin(p.x * 5. + p.y * 9. - t * .7) + .3 * (noise(p * 9.) - .5) : a; }`,
  cafe: `
    float psi(vec2 p) { return p.y + .05 * sin(p.x * 3.4 + t * .1) + swirl(p, vec2(aspect * .3, .78), .12, .2) - swirl(p, vec2(aspect * .06, .55), .1, .2); }
    vec3 paint(vec2 p) {
      float lamp = exp(-pow(distance(p, vec2(aspect * .82, .74)) / .75, 2.));
      if (p.y < .27) {
        vec3 stone = ramp(noise(p * vec2(9., 20.)), vec3(.16, .20, .42), vec3(.35, .36, .52), vec3(.62, .52, .45), vec3(.85, .68, .40));
        return mix(stone, vec3(.97, .74, .25), lamp * .75);
      }
      float s = .5 + .5 * sin(psi(p) * 22. - t * .14 + noise(p * 5.) * 2.4);
      vec3 sky = ramp(s, vec3(.04, .08, .30), vec3(.07, .15, .45), vec3(.12, .26, .60), vec3(.24, .42, .72));
      vec3 glow = ramp(s, vec3(.90, .55, .08), vec3(.96, .69, .13), vec3(.99, .80, .27), vec3(1., .91, .55));
      return mix(sky, glow, smoothstep(.34, .62, lamp + .12 * noise(p * 6.)));
    }
    float turn(vec2 p, float a) { return p.y < .27 ? .5 * (noise(p * 9.) - .5) : a; }`,
  portrait: `
    float psi(vec2 p) { return length(p - vec2(aspect * (aspect > 1. ? .28 : .5), aspect > 1. ? .48 : .30)) + .05 * sin(p.x * 5. + t * .16) + .04 * sin(p.y * 7. - t * .12); }
    vec3 paint(vec2 p) {
      float s = .5 + .5 * sin(psi(p) * 30. - t * .3 + noise(p * 5.) * 2.2);
      return ramp(s, vec3(.10, .40, .47), vec3(.23, .58, .60), vec3(.47, .75, .70), vec3(.78, .88, .72));
    }
    float turn(vec2 p, float a) { return a; }`,
  almond: `
    float psi(vec2 p) { return p.y * .8 + p.x * .35 + .05 * sin(p.x * 3. + t * .12) + .03 * sin(p.y * 8. - p.x * 3. + t * .1); }
    vec3 paint(vec2 p) {
      float s = noise(p * vec2(4., 7.) + psi(p) * 3. + t * .03);
      return ramp(s, vec3(.27, .62, .70), vec3(.40, .72, .77), vec3(.54, .81, .82), vec3(.74, .90, .86));
    }
    float turn(vec2 p, float a) { return a + .7 * (noise(p * 6.) - .5); }`,
};

const field = (scene: PaintedScene) => `${COMMON}
uniform vec2 size; uniform float t; uniform float aspect;
uniform vec3 halos[${MAX_HALOS}]; uniform vec4 calm; uniform vec4 quiet; uniform vec3 stir; uniform float winter;
float swirl(vec2 p, vec2 c, float r, float k) { vec2 d = (p - c) / r; return k * exp(-dot(d, d)); }
vec3 ramp(float x, vec3 a, vec3 b, vec3 c, vec3 d) {
  x = clamp(x, 0., 1.) * 3.;
  return x < 1. ? mix(a, b, x) : x < 2. ? mix(b, c, x - 1.) : mix(c, d, x - 2.);
}
${SCENES[scene]}
void main() {
  vec2 p = gl_FragCoord.xy / size * vec2(aspect, 1.);
  // Под указателем краска закручивается: там берём точку, повёрнутую вокруг него.
  vec2 away = p - stir.xy;
  float spin = stir.z * exp(-dot(away, away) / .028), c = cos(spin), n = sin(spin);
  vec2 w = stir.xy + vec2(c * away.x - n * away.y, n * away.x + c * away.y);
  float e = .004;
  float dx = psi(w + vec2(e, 0.)) - psi(w - vec2(e, 0.)), dy = psi(w + vec2(0., e)) - psi(w - vec2(0., e));
  float angle = turn(w, atan(-dx, dy)) - spin;
  vec3 color = paint(w);
  for (int i = 0; i < ${MAX_HALOS}; i++) {
    if (halos[i].z <= 0.) continue;
    vec2 d = p - halos[i].xy; float r = length(d) / halos[i].z;
    float near = smoothstep(1.7, 1.15, r);
    if (near <= 0.) continue;
    float ring = .5 + .5 * sin(r * 13. - t * .5 + float(i));
    vec3 glow = ramp(1. - r * .62 + ring * .22 - .1, vec3(.36, .58, .80), vec3(.66, .78, .76), vec3(.98, .83, .33), vec3(1., .95, .70));
    color = mix(color, glow, near * (.60 + .4 * ring) * smoothstep(1.7, .7, r));
    if (near > .35) angle = atan(d.x, -d.y);
  }
  // Под текстом краска спокойнее, чтобы буквы читались.
  vec2 q = max(abs(p - calm.xy) - calm.zw, 0.);
  color = mix(color, quiet.rgb, quiet.a * smoothstep(.16, 0., length(q)));
  gl_FragColor = vec4(color, fract(angle / 3.14159265 + 4.));
}`;

const STROKES = `${COMMON}
uniform sampler2D map; uniform vec2 size; uniform vec2 cells; uniform float t; uniform float unit;
/** Подмалёвок между мазками: только цвет, поэтому его можно сгладить вручную. */
vec3 ground(vec2 uv) {
  vec2 p = uv * cells - .5, i = floor(p), f = smoothstep(0., 1., p - i);
  vec2 a = (i + .5) / cells, b = (i + 1.5) / cells;
  return mix(mix(texture2D(map, a).rgb, texture2D(map, vec2(b.x, a.y)).rgb, f.x), mix(texture2D(map, vec2(a.x, b.y)).rgb, texture2D(map, b).rgb, f.x), f.y);
}
vec3 layer(vec3 under, vec2 at, float cell, float seed, float cover) {
  vec2 g = at / cell, base = floor(g);
  for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
    vec2 id = base + vec2(x, y);
    float h = hash(id + seed), h2 = hash(id * 1.7 + seed + 9.);
    if (h2 > cover) continue;
    vec2 centre = id + .5 + (vec2(h, hash(id + seed + 5.)) - .5) * .5;
    vec4 m = texture2D(map, centre * cell / size);
    float a = m.a * 3.14159265 + (h - .5) * .35;
    vec2 dir = vec2(cos(a), sin(a));
    float phase = fract(t * (.05 + .05 * h) + h2);
    vec2 d = g - centre - dir * (phase - .5) * .5;
    vec2 l = vec2(dot(d, dir), dot(d, vec2(-dir.y, dir.x)));
    l.y += l.x * l.x * (h2 - .5) * .35;
    float hair = noise(vec2(l.x * 3. + h * 40., l.y * 34. + h2 * 40.));
    float len = .72 + .16 * h, wide = .20 + .08 * h2;
    float ends = smoothstep(len, len - .22, abs(l.x) + hair * .16);
    float sides = smoothstep(wide, wide - .06, abs(l.y) + hair * .03);
    float alpha = ends * sides * smoothstep(0., .18, phase) * smoothstep(1., .82, phase);
    // Густая краска: светлый гребень с одного края, тень с другого, следы щетины.
    vec3 c = m.rgb * (.90 + .20 * h) + (hair - .5) * .10 + l.y / wide * .055;
    under = mix(under, c, alpha * .96);
  }
  return under;
}
void main() {
  vec2 at = gl_FragCoord.xy;
  vec3 c = ground(at / size) * .88;
  c = layer(c, at, 58. * unit, 1., 1.);
  c = layer(c, at, 38. * unit, 21., 1.);
  c = layer(c, at, 25. * unit, 47., .8);
  gl_FragColor = vec4(c, 1.);
}`;

/** Цвет спокойного места под текстом и сила, с которой он ложится. */
const QUIET: Record<PaintedScene, [number, number, number, number]> = {
  night: [0.06, 0.13, 0.42, 0.78],
  wheat: [0.87, 0.94, 0.91, 0.86],
  cafe: [0.05, 0.1, 0.35, 0.8],
  portrait: [0.78, 0.9, 0.82, 0.86],
  almond: [0.76, 0.91, 0.88, 0.8],
};

function program(gl: WebGLRenderingContext, fragment: string): WebGLProgram {
  const result = gl.createProgram()!;
  for (const [type, source] of [[gl.VERTEX_SHADER, VERTEX], [gl.FRAGMENT_SHADER, fragment]] as const) {
    const shader = gl.createShader(type)!;
    gl.shaderSource(shader, source);
    gl.compileShader(shader);
    gl.attachShader(result, shader);
  }
  gl.bindAttribLocation(result, 0, 'a');
  gl.linkProgram(result);
  if (!gl.getProgramParameter(result, gl.LINK_STATUS) && !gl.isContextLost()) {
    throw new Error(gl.getAttachedShaders(result)!.map((s) => gl.getShaderInfoLog(s)).join('\n'));
  }
  return result;
}

interface Box { x: number; y: number; w: number; h: number }
/** Вихрь под указателем: место в долях высоты холста и сила. */
export interface Stir { x: number; y: number; force: number }

/** Программы и текстуры одного контекста. После потери контекста создаётся заново. */
function createBrush(gl: WebGLRenderingContext, scene: PaintedScene, winter: boolean) {
  const { canvas } = gl;
  const fieldProgram = program(gl, field(scene));
  const strokes = program(gl, STROKES);
  const at = (p: WebGLProgram, name: string) => gl.getUniformLocation(p, name);
  const f = { size: at(fieldProgram, 'size'), t: at(fieldProgram, 't'), aspect: at(fieldProgram, 'aspect'), halos: at(fieldProgram, 'halos'), calm: at(fieldProgram, 'calm'), quiet: at(fieldProgram, 'quiet'), stir: at(fieldProgram, 'stir'), winter: at(fieldProgram, 'winter') };
  const s = { size: at(strokes, 'size'), cells: at(strokes, 'cells'), t: at(strokes, 't'), unit: at(strokes, 'unit') };

  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0);
  gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
  const texture = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, texture);
  // NEAREST: в альфе лежит угол, усреднять его нельзя.
  for (const key of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D, key, gl.NEAREST);
  for (const key of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, key, gl.CLAMP_TO_EDGE);
  const target = gl.createFramebuffer();
  const map = { width: 0, height: FIELD_HEIGHT };

  return {
    resize(aspect: number): void {
      map.width = Math.max(1, Math.round(FIELD_HEIGHT * aspect));
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, map.width, map.height, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
      gl.bindFramebuffer(gl.FRAMEBUFFER, target);
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, texture, 0);
    },
    draw(time: number, aspect: number, unit: number, halos: Float32Array, calm: Box, stir: Stir): void {
      gl.bindFramebuffer(gl.FRAMEBUFFER, target);
      gl.viewport(0, 0, map.width, map.height);
      gl.useProgram(fieldProgram);
      gl.uniform2f(f.size, map.width, map.height);
      gl.uniform1f(f.t, time);
      gl.uniform1f(f.aspect, aspect);
      gl.uniform3fv(f.halos, halos);
      gl.uniform4f(f.calm, calm.x, calm.y, calm.w, calm.h);
      gl.uniform4f(f.quiet, ...QUIET[scene]);
      gl.uniform3f(f.stir, stir.x, stir.y, stir.force);
      gl.uniform1f(f.winter, winter ? 1 : 0);
      gl.drawArrays(gl.TRIANGLES, 0, 3);

      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      gl.viewport(0, 0, canvas.width, canvas.height);
      gl.useProgram(strokes);
      gl.uniform2f(s.size, canvas.width, canvas.height);
      gl.uniform2f(s.cells, map.width, map.height);
      gl.uniform1f(s.t, time);
      gl.uniform1f(s.unit, unit);
      gl.drawArrays(gl.TRIANGLES, 0, 3);
    },
  };
}

const MAX_STIR = 1.5;

/** Следит за указателем над `root`: чем резче движение, тем сильнее вихрь; потом он затихает. */
function trackPointer(root: HTMLElement, canvas: HTMLCanvasElement, signal: AbortSignal) {
  const stir: Stir = { x: 0, y: 0, force: 0 };
  let goal = 0;
  const follow = (e: PointerEvent, push: number) => {
    const box = canvas.getBoundingClientRect();
    if (!box.height) return;
    const x = (e.clientX - box.left) / box.height;
    const y = 1 - (e.clientY - box.top) / box.height;
    if (Math.abs(stir.force) < 0.05) Object.assign(stir, { x, y });
    else Object.assign(stir, { x: stir.x + (x - stir.x) * 0.35, y: stir.y + (y - stir.y) * 0.35 });
    goal = Math.max(-MAX_STIR, Math.min(MAX_STIR, goal + push));
  };
  root.addEventListener('pointermove', (e) => follow(e, (e.movementX - e.movementY) * 0.02), { signal, passive: true });
  root.addEventListener('pointerdown', (e) => follow(e, MAX_STIR), { signal, passive: true });
  return () => {
    goal *= 0.965;
    stir.force += (goal - stir.force) * 0.12;
    return stir;
  };
}

interface PaintingOptions {
  /** Холмы под снегом. */
  winter?: boolean;
  /** Полотно нарисовано или пропало: без него под холстом виден цвет сцены. */
  onChange: (painted: boolean) => void;
}

/** Оживляет холст; вокруг `[data-halo]` в той же секции краска светится, под `[data-calm]` — стихает. Возвращает остановку. */
export function startPainting(canvas: HTMLCanvasElement, scene: PaintedScene, { winter = false, onChange }: PaintingOptions): () => void {
  const gl = canvas.getContext('webgl', { alpha: false, antialias: false, depth: false, powerPreference: 'low-power' });
  if (!gl) return () => undefined;
  const root = canvas.parentElement!.parentElement!;
  const still = matchMedia('(prefers-reduced-motion: reduce)');
  const stop = new AbortController();
  const stirred = trackPointer(root, canvas, stop.signal);
  let brush: ReturnType<typeof createBrush> | undefined = createBrush(gl, scene, winter);
  let unit = 1;

  function resize(): void {
    const { clientWidth: width, clientHeight: height } = canvas;
    if (!width || !height || !brush) return;
    const scale = Math.min(devicePixelRatio, 1.25, Math.sqrt(MAX_PIXELS / (width * height)));
    canvas.width = Math.round(width * scale);
    canvas.height = Math.round(height * scale);
    // На телефоне мазки мельче: иначе картина рассыпается на пятна.
    unit = scale * Math.min(1, Math.max(0.62, width / 1100));
    brush.resize(width / height);
    draw();
    onChange(true);
  }

  function draw(): void {
    const box = canvas.getBoundingClientRect();
    if (!box.height || !brush) return;
    const time = still.matches ? STILL_TIME : STILL_TIME + performance.now() / 1000;
    const place = (e: Element): Box => {
      const r = e.getBoundingClientRect();
      return { x: (r.left + r.width / 2 - box.left) / box.height, y: 1 - (r.top + r.height / 2 - box.top) / box.height, w: r.width / 2 / box.height, h: r.height / 2 / box.height };
    };
    const halos = new Float32Array(MAX_HALOS * 3);
    [...root.querySelectorAll<HTMLElement>('[data-halo]')].slice(0, MAX_HALOS).forEach((e, i) => {
      const { x, y, w } = place(e);
      halos.set([x, y, w * Number(e.dataset.halo || 1)], i * 3);
    });
    const text = root.querySelector('[data-calm]');
    const calm = text ? place(text) : { x: -9, y: -9, w: 0, h: 0 };
    brush.draw(time, box.width / box.height, unit, halos, calm, still.matches ? { x: 0, y: 0, force: 0 } : stirred());
  }

  let visible = false;
  let frame = 0;
  let last = 0;
  function tick(now: number): void {
    frame = requestAnimationFrame(tick);
    if (now - last < FRAME_MS - 2) return;
    last = now;
    draw();
  }
  /** Кадры идут, только пока холст видно и анимации не выключены. */
  function sync(): void {
    cancelAnimationFrame(frame);
    if (!visible || !brush) return;
    if (still.matches) draw();
    else frame = requestAnimationFrame(tick);
  }
  const seen = new IntersectionObserver(([entry]) => {
    visible = entry!.isIntersecting;
    sync();
  }, { rootMargin: '80px' });
  const sized = new ResizeObserver(resize);
  seen.observe(canvas);
  sized.observe(canvas);
  still.addEventListener('change', sync, { signal: stop.signal });
  // Браузер забирает контекст, когда вкладка долго в фоне или мало памяти.
  canvas.addEventListener('webglcontextlost', (e) => {
    e.preventDefault();
    brush = undefined;
    onChange(false);
    sync();
  }, { signal: stop.signal });
  canvas.addEventListener('webglcontextrestored', () => {
    brush = createBrush(gl, scene, winter);
    resize();
    sync();
  }, { signal: stop.signal });

  return () => {
    stop.abort();
    cancelAnimationFrame(frame);
    seen.disconnect();
    sized.disconnect();
    gl.getExtension('WEBGL_lose_context')?.loseContext();
  };
}
