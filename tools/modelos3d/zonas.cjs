const fs = require('node:fs');
const pages = require('../../build/planos-fie/campos.json');
// Altura del acabado de cada planta en metros, medida en los GLB.
const models = [
 ['bldg_139',[.30,4,7.70]], ['ciencias_basicas',[.25,4.21,8.17,12.13]],
 ['bldg_120',[.15,3.75,7.35]], ['abejita',[.12,3.42,6.72]],
 ['diseno_grafico',[.12,3.32]], ['bldg_121',[.12]], ['bldg_118',[.12]], ['cafeteria_fie',[1.60]]
];
// En el edificio principal los rótulos son anotaciones libres. Índice de
// contorno o límites aproximados en la lámina de 900x636 recortada en (60,100).
const principal = [
 [3,4,2,0,[471,197,518,221],7,9,5,[389,267,418,298],[321,280,343,310],
 [381,300,415,333],[376,335,410,369],[311,338,344,365],[346,335,375,366],
 [345,282,371,312],[154,87,195,154],[116,87,153,154]],
 [[129,81,225,161],7,8,6,4,2,1,0,[408,356,463,400]],
 [6,4,3,1,2,0,[410,376,446,417],[452,377,492,421],[497,393,538,430],
 [512,333,548,366],[419,311,444,348],[448,309,482,348],[512,265,553,285],
 [204,53,253,120],[148,54,199,124]]
];
function box(a,b,c,d){return [[a,b],[c,b],[c,d],[a,d]]}
function transform(i,x,y){
 let a=x-595.2756,b=420.945-y;
 function rotate(x,z,deg){const r=deg*Math.PI/180;return [x*Math.cos(r)-z*Math.sin(r),x*Math.sin(r)+z*Math.cos(r)]}
 if(i<3){
   const [left,top,width]=[[445.39,628.37,385.6],[489.46,640.43,436.5],[556.01,686.32,511.35]][i];
   return rotate(-15.25+(x-left)*39/width,-19.2+(top-y)*39/width,-40.5);
 }
 if(i<7)return [a*.0501,b*.0501+.12];
 if(i<10)return [a*.0436,b*.0436];
 if(i<13)return [-b*.0565,a*.0565];
 if(i<15)return [a*.0315,b*.0315-.58];
 if(i===15)return [a*.0346,b*.0346];
 if(i===16)return [a*.0366,b*.0366];
 const [dx,dz]=rotate((x-462.8)*.0217,b*.0217,-100.5);
 return [1.18+dx,1.87+dz];
}
function contiene(path, x, y) {
 let dentro=false;
 for(let i=0,j=path.length-1;i<path.length;j=i++){
  const [a,b]=path[i],[c,d]=path[j];
  if((b>y)!=(d>y)&&x<(c-a)*(y-b)/(d-b)+a)dentro=!dentro;
 }
 return dentro;
}
const modular=[[6,10,1,9,5],[null,1,2,null,9],[null,1,3,null,9]];
let i=0;
const planos={};
for(const [id,levels] of models){
 planos[id]=levels.map((altura,piso)=>{
  const page=pages[i];
  const [nombre,planta]=page.fields[0].key.split('|');
  const zonas=(i<3?page.rotulos:page.fields).flatMap(({key,value,rect},index)=>{
    const n=i<3?index+1:Number(key.split('|').at(-1));
    if(!n||!value?.trim()||/^por validar$/i.test(value.trim()))return [];
    let x=(rect[0]+rect[2])/2,y=(rect[1]+rect[3])/2;
    let path=page.paths.find(p=>contiene(p,x,y));
    if(i<3){
      const area=principal[i][index];
      path=Array.isArray(area)?box(...area).map(([x,y])=>[(x+60)*page.box[2]/900,(536-y)*page.box[3]/636]):page.paths[area];
      [x,y]=[0,1].map(k=>{let v=path.map(p=>p[k]);return (Math.min(...v)+Math.max(...v))/2});
    }
    if(i===10&&n===8)path=box(490,342,593,453);
    if(!path||!contiene(path,x,y))throw Error(value);
    const point=([a,b])=>transform(i,a,b).map(t=>+t.toFixed(3));
    const old=id==='bldg_120'&&modular[piso][n-1];
    const code=old?'fie_b45_f'+piso+'_'+String(old).padStart(2,'0'):'fie_'+id+'_p'+piso+'_z'+String(n).padStart(2,'0');
    return [{id:code,numero:n,nombre:value.trim(),centro:point([x,y]),contorno:path.map(point)}];
  });
  i++;
  return {piso,nombre,planta,altura,zonas};
 });
}
const all=Object.values(planos).flat().flatMap(p=>p.zonas);
if(new Set(all.map(z=>z.id)).size!==159||all.length!==159)throw Error('Revisar etiquetas');
fs.writeFileSync('assets/gis/zonas_fie.json',JSON.stringify(planos,null,2)+'\n');
