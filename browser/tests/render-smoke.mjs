import {createRequire} from 'node:module';
import {writeFileSync} from 'node:fs';
const require=createRequire(import.meta.url);
let lib;try{lib=require('@napi-rs/canvas')}catch{lib=require('/opt/codex/runtimes/codex-primary-runtime/dependencies/node/node_modules/@napi-rs/canvas')}
const surface=lib.createCanvas(1440,900),map=lib.createCanvas(176,176);
surface.clientWidth=1440;surface.clientHeight=900;
globalThis.devicePixelRatio=1;globalThis.window={addEventListener(){}};
globalThis.document={querySelector(s){return s==='#world'?surface:map},createElement(){return lib.createCanvas(64,64)}};
const {newCharacter}=await import('../game/model.js');
const {generate,markVisible}=await import('../game/world.js');
const {camera,draw,drawMap,resize}=await import('../game/render.js');
const c=newCharacter({name:'Render test',species:'Human',cls:'Warrior'}),w=generate(c,'caverns',1,222);
c.current={region:w.region};const p={...w.start,angle:.3,moving:false};camera.x=p.x;camera.y=p.y;markVisible(w,p,6);resize();draw(w,c,p,[],[],1);drawMap(w,p,c);writeFileSync('.logs/dungeon-render.png',surface.toBuffer('image/png'));writeFileSync('.logs/minimap-render.png',map.toBuffer('image/png'));console.log('PASS: real Canvas 2D rendering and minimap snapshot (not browser UI)');
