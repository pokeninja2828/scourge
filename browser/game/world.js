import {rng,pick,regionOf,hunterFor,clamp} from './model.js';
export const SIZE=29;
const dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
export const tile=(world,x,y)=>world.tiles[Math.floor(y)]?.[Math.floor(x)]||0;
export function walkable(w,x,y){return tile(w,x,y)>0}
export function trace(w,a,b){const d=dist(a,b);for(let i=.25;i<d;i+=.38){if(!walkable(w,a.x+(b.x-a.x)*i/d,a.y+(b.y-a.y)*i/d))return false}return true}
export function generate(c,region,depth,seed=Date.now()^Math.floor(Math.random()*1e9)){
 const r=rng(seed),biome=regionOf(region),boss=depth%10===0,w={region,depth,seed,boss,tiles:Array.from({length:SIZE},()=>Array(SIZE).fill(0)),enemies:[],loot:[],props:[],seen:[],cleared:false,exit:{x:24.5,y:24.5},start:{x:3.5,y:3.5},camp:null,crystal:null,elapsed:0};
 const carve=(x,y)=>{if(x>0&&y>0&&x<SIZE-1&&y<SIZE-1)w.tiles[y][x]=1};
 const room=(x,y,ww,hh)=>{for(let i=x;i<x+ww;i++)for(let j=y;j<y+hh;j++)carve(i,j)};
 const tunnel=(a,b,width=2)=>{let x=a.x,y=a.y;while(x!==b.x){for(let j=0;j<width;j++)carve(x,y+j);x+=Math.sign(b.x-x)}while(y!==b.y){for(let j=0;j<width;j++)carve(x+j,y);y+=Math.sign(b.y-y)}};
 const rooms=[];
 if(boss){room(2,2,25,25);for(let x of [8,20])for(let y of [8,20])w.tiles[y][x]=0;w.start={x:14.5,y:24.5};w.exit={x:14.5,y:3.5};}
 else {
  const centers=[{x:4,y:4},{x:14,y:4},{x:24,y:4},{x:4,y:14},{x:14,y:14},{x:24,y:14},{x:4,y:24},{x:14,y:24},{x:24,y:24}];
  for(let k=0;k<centers.length;k++){const p=centers[k],wide=region==='undead'?9:region==='forest'?5:7;const ww=wide+Math.floor(r()*2),hh=wide+Math.floor(r()*2);room(p.x-Math.floor(ww/2),p.y-Math.floor(hh/2),ww,hh);rooms.push(p)}
  const chain=region==='forest'?[0,1,2,5,4,3,6,7,8]:[0,1,2,5,8,7,6,3,4];for(let i=1;i<chain.length;i++)tunnel(centers[chain[i-1]],centers[chain[i]],region==='undead'?3:2);
  if(region!=='forest'){tunnel(centers[1],centers[4]);tunnel(centers[4],centers[7]);tunnel(centers[3],centers[4]);tunnel(centers[4],centers[5])}
  w.start={x:4.5,y:4.5};w.exit={x:24.5,y:24.5};
 }
 const free=(min=5)=>{for(let k=0;k<500;k++){let p={x:1.5+Math.floor(r()*(SIZE-2)),y:1.5+Math.floor(r()*(SIZE-2))};if(walkable(w,p.x,p.y)&&dist(p,w.start)>min&&dist(p,w.exit)>1.4&&!w.enemies.some(e=>dist(e,p)<.9)&&!w.props.some(e=>dist(e,p)<.7))return p}return {x:14.5,y:14.5}};
 const create=(p,name,role='normal',persistent=null)=>{const power=persistent?.power||depth, max=Math.round((role==='normal'?28:role==='regional'?160:105)+power*(role==='normal'?8:20));return {...p,id:'e'+w.enemies.length+'-'+seed,name,role,persistent:persistent?.id||null,faction:persistent?.faction||biome.faction,title:persistent?.title||'',hp:max,maxHp:max,damage:Math.round((role==='normal'?6:12)+power*2.2),speed:role==='normal'?1.35:1.65,attack:0,wind:0,stun:0,burn:0,slow:0,angle:0,mutation:persistent?.mutation||0,active:false,variant:Math.floor(r()*3)}};
 if(boss){const ruler=c.hunters.find(h=>h.alive&&h.id===c.territories[region]);w.enemies.push(create({x:14.5,y:13.5},ruler?.name||biome.boss,ruler?'overlord':'regional',ruler));}
 else {const count=Math.min(40,9+Math.floor(depth*.8));const near={x:6.5,y:6.5};if(walkable(w,near.x,near.y))w.enemies.push(create(near,biome.mob[0]));for(let i=w.enemies.length;i<count;i++)w.enemies.push(create(free(4.8),pick(biome.mob,r)));
 const hunters=hunterFor(c,region,depth),ward=c.gear.rings.some(x=>x.name==='Ring of Warding');const hunterChance=ward?.035:depth===1?.05:.27;const chosen=r()<hunterChance?pick(hunters,r):null;
 if(chosen){w.enemies.push(create(free(8),chosen.name,'hunter',chosen));}
 else {const guards=c.hunters.filter(h=>h.alive&&h.role==='bodyguard'&&h.master===c.territories[region]);if(guards.length&&r()<.18){const g=pick(guards,r);w.enemies.push(create(free(8),g.name,'bodyguard',g))}}
 const hadMiss=c.campMiss[region]||0;if(depth===1||r()<Math.min(.7,.15+hadMiss*.10)){w.camp={x:14.5,y:14.5};w.crystal={...w.camp};c.campMiss[region]=0;for(const e of w.enemies){if(dist(e,w.camp)<3)Object.assign(e,free(10))}}else c.campMiss[region]=hadMiss+1;
 w.props.push({...free(4),kind:'shrine'});w.props.push({...free(4),kind:'chest'});if(depth===1){w.props.push({x:2.5,y:5.5,kind:'decor',variant:3});w.props.push({x:5.5,y:2.5,kind:'decor',variant:4})}if(biome.hazard)for(let i=0;i<7;i++){const p=free(4);if(!w.camp||dist(p,w.camp)>3)w.props.push({...p,kind:'hazard',name:biome.hazard})}
 }
 for(let i=0;i<22;i++){const p=free(1);if(!w.camp||dist(p,w.camp)>2)w.props.push({...p,kind:'decor',variant:Math.floor(r()*5)})}
 return w;
}
export function moveEntity(w,e,dx,dy,rad=.22){const ok=(x,y)=>walkable(w,x-rad,y-rad)&&walkable(w,x+rad,y-rad)&&walkable(w,x-rad,y+rad)&&walkable(w,x+rad,y+rad);if(ok(e.x+dx,e.y))e.x+=dx;if(ok(e.x,e.y+dy))e.y+=dy}
export function markVisible(w,p,radius){const S=new Set(w.seen);for(let y=Math.max(0,Math.floor(p.y-radius));y<Math.min(SIZE,p.y+radius);y++)for(let x=Math.max(0,Math.floor(p.x-radius));x<Math.min(SIZE,p.x+radius);x++)if(Math.hypot(x+.5-p.x,y+.5-p.y)<radius&&trace(w,p,{x:x+.5,y:y+.5}))S.add(y*SIZE+x);w.seen=[...S]}
