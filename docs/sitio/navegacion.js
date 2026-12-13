const theme = document.querySelector('#tema');
const menu = document.querySelector('#menu');
const nav = document.querySelector('nav');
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

function setTheme(light) {
  document.documentElement.classList.toggle('light', light);
  theme.title = light ? 'Activar tema oscuro' : 'Activar tema claro';
  theme.setAttribute('aria-label', theme.title);
  document.dispatchEvent(new Event('tema'));
}
let light = false;
try { light = localStorage.getItem('geo-tema') === 'claro'; } catch {}
setTheme(light);
theme.onclick = () => {
  light = !light;
  setTheme(light);
  try { localStorage.setItem('geo-tema', light ? 'claro' : 'oscuro'); } catch {}
};
