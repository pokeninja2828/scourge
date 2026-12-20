/* Standalone bundle integration smoke test with minimal DOM shims and native Canvas.
 * This is not a substitute for browser end-to-end testing or layout validation.
 */
import {createRequire} from 'node:module';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert/strict';
import {newCharacter} from '../game/model.js';
const require=createRequire(import.meta.url);
let lib;try{lib=require('@napi-rs/canvas')}catch{lib=require('/opt/codex/runtimes/codex-primary-runtime/dependencies/node/node_modules/@napi-rs/canvas')}
const surface=lib.createCanvas(1440,900),map=lib.createCanvas(176,176);
const pointerEvents={};
Object.assign(surface,{clientWidth:1440,clientHeight:900,addEventListener(k,fn){pointerEvents[k]=fn},setPointerCapture(){},hasPointerCapture(){return false},releasePointerCapture(){}});
const nodes=new Map(),docEvents={},winEvents={};
class Node{
 constructor(){this.dataset={};this.innerHTML='';this.classList={add(){},remove(){},toggle(){}};this.style={};this.children=[];this.textContent='';this.disabled=false}
 querySelector(){return this.children[0]||null}
 replaceChildren(...a){this.children=a}
 append(a){this.children.push(a)}
 remove(){}
 addEventListener(){}
 closest(){return this}
}
const doc={querySelector(s){if(s==='#world')return surface;if(s==='#minimap')return map;if(!nodes.has(s))nodes.set(s,new Node());return nodes.get(s)},querySelectorAll(){return []},createElement(type){return type==='canvas'?lib.createCanvas(64,64):new Node()},addEventListener(k,fn){docEvents[k]=fn}};
const initial=newCharacter({name:'Runtime',species:'Orc',cls:'Warrior'});
const store=new Map([['scorge.saves.v1',JSON.stringify([initial,null,null])]]);
let frame=null,t=1000;
const win={addEventListener(k,fn){winEvents[k]=fn}};
const context=vm.createContext({window:win,document:doc,devicePixelRatio:1,localStorage:{getItem:k=>store.get(k)||null,setItem:(k,v)=>store.set(k,v)},performance:{now:()=>t},requestAnimationFrame:fn=>{frame=fn},setTimeout:()=>1,clearTimeout(){},setInterval:()=>1,location:{search:'?test'},URLSearchParams,console,structuredClone});
const html=readFileSync('dist/Scorge.html','utf8');const script=html.match(/<script>\n([\s\S]*)\n<\/script>/)[1];vm.runInContext(script,context);
const click=(dataset)=>{const b=new Node();b.dataset=dataset;docEvents.click({target:b})};
const key=(name,down=true)=>winEvents[down?'keydown':'keyup']({key:name,target:{matches:()=>false},preventDefault(){},repeat:false});
const snap=()=>win.__scorge.snapshot();
assert.equal(snap().scene,'title');click({slot:'0'});assert.equal(snap().scene,'town');click({region:'caverns'});assert.equal(snap().scene,'game');
let target=snap().world.enemies[0];for(let i=0;i<75;i++){t+=16;frame(t)}target=snap().world.enemies[0];const at=win.__scorge.project(target.x,target.y);const event={button:0,offsetX:at.x,offsetY:at.y,pointerId:1};pointerEvents.pointerdown(event);pointerEvents.pointerup(event);assert.ok(snap().world.enemies[0].hp<target.hp,'basic attack damaged nearby enemy');
let before=snap().p;key('d');for(let i=0;i<25;i++){t+=16;frame(t)}key('d',false);let after=snap().p;assert.ok(Math.hypot(before.x-after.x,before.y-after.y)>.3);
key('i');assert.equal(snap().paused,true);before=snap().p;for(let i=0;i<4;i++){t+=16;frame(t)}assert.equal(snap().p.x,before.x);key('Escape');key('1');assert.equal(snap().c.bag.potion,2);
key('Escape');click({act:'quit'});assert.equal(snap().scene,'title');click({slot:'0'});assert.equal(snap().scene,'game');assert.equal(snap().c.bag.potion,2);assert.equal(snap().world.depth,1);console.log('PASS: offline bundle, title, saved-character load, hub, region entry, simulated frames, movement, actual attack, pause, consumable, save/quit/resume (DOM shim, not real browser)');
