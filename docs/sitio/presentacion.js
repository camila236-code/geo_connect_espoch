const root = document.documentElement;
const stage = document.querySelector('.stage');
const intro = document.querySelector('.intro');
const phone = document.querySelector('.device');
const features = document.querySelector('.features');
const canvas = document.querySelector('canvas');
const theme = document.querySelector('#tema');
const menu = document.querySelector('#menu');
const nav = document.querySelector('nav');
const screenshot = document.querySelector('#captura');
const options = document.querySelectorAll('.options button');
const reduced = matchMedia('(prefers-reduced-motion: reduce)');

function showMenu(open) {
  menu.setAttribute('aria-expanded', open);
  menu.setAttribute('aria-label', open ? 'Cerrar menú' : 'Abrir menú');
  nav.classList.toggle('open', open);
}
menu.onclick = () => showMenu(!nav.classList.contains('open'));
document.addEventListener('click', event => {
  if (!menu.contains(event.target)) showMenu(false);
});
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && nav.classList.contains('open')) {
    showMenu(false);
    menu.focus();
  }
});

// Las curvas comparten alturas con la línea anterior para dibujar el relieve.
function drawTerrain() {
  const w = canvas.clientWidth;
  const h = canvas.clientHeight;
  const scale = Math.min(devicePixelRatio, 2);
  canvas.width = w * scale;
  canvas.height = h * scale;
  const ctx = canvas.getContext('2d');
  ctx.scale(scale, scale);
  const light = root.classList.contains('light');
  const color = light ? '179,27,52' : '252,53,78';
  const glow = ctx.createLinearGradient(0, h * .37, 0, h);
  glow.addColorStop(0, 'transparent');
  glow.addColorStop(.68, 'rgba(' + color + ',.09)');
  glow.addColorStop(1, 'transparent');
  ctx.fillStyle = glow;
  ctx.fillRect(0, 0, w, h);
  const peak = x => Math.exp(-x * x);
  const steps = Math.ceil(w / 5);
  let previous = [];
  for (let row = 0; row <= 84; row++) {
    const depth = row / 84;
    const points = [];
    ctx.beginPath();
    for (let i = 0; i <= steps; i++) {
      const u = i / steps;
      const x = u * w;
      const ridge = .21 * peak((u - .11 - depth * .18) * 7)
        + .24 * peak((u - .89 + depth * .28) * 6)
        + .035 * Math.sin(19 * u + depth * 10)
        + .017 * Math.sin(32 * u - depth * 6);
      const y = h * (.76 + .54 * depth - ridge + .055 * Math.sin(5 * depth + u * 10));
      points.push(y);
      ctx.lineTo(x, y);
    }
    ctx.strokeStyle = 'rgba(' + color + ',' + ((light ? .31 : .64) * (1 - depth) + .07) + ')';
    ctx.lineWidth = .85;
    ctx.stroke();
    if (row > 0) {
      ctx.beginPath();
      for (let i = 0; i <= steps; i += 3) {
        ctx.moveTo(i / steps * w, previous[i]);
        ctx.lineTo(i / steps * w, points[i]);
      }
      ctx.strokeStyle = 'rgba(' + color + ',' + (.16 * (1 - depth)) + ')';
      ctx.stroke();
    }
    previous = points;
  }
}

function setTheme(light) {
  root.classList.toggle('light', light);
  theme.title = light ? 'Activar tema oscuro' : 'Activar tema claro';
  theme.setAttribute('aria-label', theme.title);
  drawTerrain();
}
let light = false;
try { light = localStorage.getItem('geo-tema') === 'claro'; } catch {}
setTheme(light);
theme.onclick = () => {
  light = !light;
  setTheme(light);
  try { localStorage.setItem('geo-tema', light ? 'claro' : 'oscuro'); } catch {}
};

let sticky, travel, initialTop, initialWidth, finalWidth;
const clamp = value => Math.min(1, Math.max(0, value));

function updateStage() {
  if (!sticky) return;
  const progress = clamp(scrollY / travel);
  const top = initialTop + progress * ((stage.clientHeight - finalWidth * 2.12) / 2 - initialTop);
  stage.style.setProperty('--progress', progress);
  phone.style.top = top + 'px';
  phone.style.width = initialWidth + (finalWidth - initialWidth) * progress + 'px';
  phone.style.left = 'calc(50% - ' + Math.min(innerWidth * .21, 290) * progress + 'px)';
  intro.inert = progress > .42;
  features.style.visibility = progress > .48 ? 'visible' : 'hidden';
  features.style.opacity = clamp((progress - .48) / .42);
  features.style.transform = 'translateY(calc(-50% + ' + (1 - progress) * 100 + 'px))';
}

function layout() {
  sticky = getComputedStyle(stage).position === 'sticky';
  phone.removeAttribute('style');
  features.removeAttribute('style');
  intro.inert = false;
  stage.style.removeProperty('--progress');
  const anchor = document.getElementById('funciones');
  if (sticky) {
    stage.after(anchor);
    travel = anchor.offsetTop;
    initialWidth = phone.offsetWidth;
    initialTop = intro.offsetHeight + Math.min(66, stage.clientHeight * .066);
    finalWidth = Math.min(stage.clientHeight * .405, innerWidth * .35, 344);
    updateStage();
  } else {
    features.before(anchor);
  }
  drawTerrain();
}

options.forEach(button => {
  button.onclick = () => {
    options.forEach(item => item.setAttribute('aria-pressed', item === button));
    screenshot.src = 'evidencia/' + button.dataset.file + '.png';
    screenshot.alt = button.dataset.alt;
    if (!reduced.matches) screenshot.animate([{ opacity: .4 }, { opacity: 1 }], 260);
    if (!sticky) phone.scrollIntoView({ block: 'center' });
  };
});
layout();
document.fonts.ready.then(layout);
window.addEventListener('resize', layout);
reduced.addEventListener('change', layout);
window.addEventListener('scroll', updateStage, { passive: true });
