import {execFileSync} from 'node:child_process';
import {readFileSync,writeFileSync, mkdirSync} from 'node:fs';

const api='bbojagp2wjggri2pkdqr7ducua';
const table='RoomLabel-'+api+'-NONE';
const aws=(...args)=>JSON.parse(execFileSync(process.env.AWS_CLI||'aws',[...args,'--profile','geo-connect-espoch','--region','us-east-2','--output','json','--no-cli-pager'],{encoding:'utf8'})||'{}');
const data=JSON.parse(readFileSync('assets/gis/zonas_fie.json','utf8'));
const rows=Object.entries(data).flatMap(([buildingId,plans])=>plans.flatMap(({piso,zonas})=>zonas.map(({id,nombre})=>({id,buildingId,floor:piso,label:nombre}))));
const url=aws('appsync','get-graphql-api','--api-id',api).graphqlApi.uris.GRAPHQL;
const key=aws('appsync','list-api-keys','--api-id',api).apiKeys.find(k=>k.expires>Date.now()/1000)?.id;
if(!key||new URL(url).protocol!=='https:'||!new URL(url).hostname.endsWith('.appsync-api.us-east-2.amazonaws.com'))throw Error('Revisar AppSync');
async function list(){
 let token=null,items=new Map();
 do{
 const res=await fetch(url,{method:'POST',headers:{connection:'close','x-api-key':key,'content-type':'application/json'},body:JSON.stringify({query:'query Salas($token:String){listRoomLabels(limit:500,nextToken:$token){items{id buildingId floor label} nextToken}}',variables:{token}})});
 const json=await res.json();
 if(json.errors||!res.ok)throw Error('Error de lectura AppSync '+res.status);
 const page=json.data.listRoomLabels;
 for(const v of page.items)items.set(v.id,v);
 token=page.nextToken;
 }while(token);
 return items;
}
const before=await list();
const missing=rows.filter(r=>!before.has(r.id));
console.log('Existentes',before.size,'pendientes',missing.length);
mkdirSync('build',{recursive:true});
writeFileSync('build/zonas-aws.json',JSON.stringify({SALAS_URL:url,SALAS_API_KEY:key}));
if(process.argv.includes('--insertar')){
 const date=new Date().toISOString();
 for(let i=0;i<missing.length;i+=90){
 const changes=missing.slice(i,i+90).map(row=>({Put:{TableName:table,ConditionExpression:'attribute_not_exists(id)',Item:Object.fromEntries(Object.entries({...row,__typename:'RoomLabel',createdAt:date,updatedAt:date}).map(([k,v])=>[k,typeof v==='number'?{N:String(v)}:{S:v}]))}}));
 writeFileSync('build/zonas-items.json',JSON.stringify(changes).replace(/[^\x00-\x7f]/g,c=>'\\u'+c.charCodeAt(0).toString(16).padStart(4,'0')));
 aws('dynamodb','transact-write-items','--transact-items','file://build/zonas-items.json');
 }
}
const after=await list();
const ok=rows.filter(r=>Object.keys(r).every(k=>r[k]===after.get(r.id)?.[k]));
console.log('Coincidencias verificadas por AppSync',ok.length,'de',rows.length);
if(ok.length!==rows.length)process.exitCode=1;
