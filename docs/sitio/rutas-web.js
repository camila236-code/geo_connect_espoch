(() => {
  const {puntos, calles, rutas} = guiaCampus;
  const inicio = document.getElementById('desde');
  const destino = document.getElementById('hasta');
  const mapa = document.getElementById('trayecto');
  const acceso = document.getElementById('ver-destino');
  const dibujo = (tipo, attrs, texto) => {
    const nodo = document.createElementNS(mapa.namespaceURI, tipo);
    for (const [k,v] of Object.entries(attrs)) nodo.setAttribute(k,v);
    if (texto) nodo.textContent = texto;
    mapa.append(nodo);
  };
  for (const select of [inicio, destino]) {
    puntos.forEach(({name},i) => select.add(new Option(name,i)));
    select.onchange = mostrar;
  }
  inicio.value = '4';
  destino.value = '0';
  function mostrar() {
    const a = +inicio.value;
    if (a === +destino.value) destino.value = String((a+1)%puntos.length);
    const b = +destino.value;
    for (const o of destino.options) o.disabled = +o.value === a;
    const {camino,metros} = rutas[a][b];
    const linea = [puntos[a].xy, ...camino, puntos[b].xy];
    const xs = linea.map(p=>p[0]), ys = linea.map(p=>p[1]);
    const ancho = Math.max(195, Math.max(...xs)-Math.min(...xs)+95,
      (Math.max(...ys)-Math.min(...ys)+90)*1.4);
    const escala = ancho/535;
    const x = (Math.max(...xs)+Math.min(...xs)-ancho)/2;
    const y = (Math.max(...ys)+Math.min(...ys)-ancho/1.4)/2;
    mapa.replaceChildren();
    mapa.setAttribute('viewBox',[x,y,ancho,ancho/1.4].join(' '));
    mapa.setAttribute('aria-label','De '+puntos[a].name+' a '+puntos[b].name+', aproximadamente '+metros+' metros');
    dibujo('path',{d:calles.map(([p,q])=>'M'+p+'L'+q).join(''),stroke:'#fff','stroke-width':6});
    for (const {points} of campus) {
      dibujo('polygon',{points:points.join(' '),fill:'#d6d5d1',stroke:'#c1c2bf','stroke-width':.75});
    }
    dibujo('polyline',{points:linea.join(' '),stroke:'white','stroke-width':9*escala});
    for (const [tramo,color] of [[camino,'#174bb9'],[linea.slice(0,2),'#c3550a'],[linea.slice(-2),'#c3550a']]) {
      dibujo('polyline',{points:tramo.join(' '),stroke:color,'stroke-width':5*escala,
        'stroke-dasharray':[10*escala,9*escala].join(' ')});
    }
    for (const i of [a,b]) {
      const [cx,cy] = puntos[i].xy;
      dibujo('circle',{cx,cy,r:16*escala,fill:i===a?'#174bb9':'#a51e32',stroke:'white','stroke-width':3*escala});
      dibujo('text',{x:cx,y:cy+5*escala,'text-anchor':'middle','font-size':15*escala,
        'font-weight':700,fill:'white',stroke:'none'},i===a?'A':'B');
    }
    document.getElementById('distancia').textContent = '≈ '+metros+' m';
    acceso.href = 'edificios.html?edificio='+encodeURIComponent(puntos[b].buildingId);
  }
  mostrar();
})();
