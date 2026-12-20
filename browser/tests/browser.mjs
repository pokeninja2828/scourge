import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
const require=createRequire(import.meta.url);
let playwright;try{playwright=require('playwright')}catch{playwright=require('/opt/codex/runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright')}
const browser=await playwright.chromium.launch({...(process.env.CHROMIUM?{executablePath:process.env.CHROMIUM}:{}),headless:true,args:['--no-sandbox']});
const page=await browser.newPage({viewport:{width:1440,height:900}});let errors=[];page.on('pageerror',e=>errors.push(e.message));page.on('console',m=>{if(m.type()==='error')console.log('console error:',m.text())});
const root=process.env.TEST_URL||'http://localhost:5173';
const snap=()=>page.evaluate(()=>window.__scorge.snapshot());
try{
 await page.goto(root+'/?test');await page.waitForSelector('#save-slots button');await page.screenshot({path:'.logs/title.png'});await page.locator('[data-slot="0"]').click();await page.fill('#char-name','Aydin');await page.locator('[data-species="Orc"]').click();await page.locator('[data-class="Warrior"]').click();await page.locator('#create-confirm').click();await page.getByRole('button',{name:'Ready to explore'}).click();assert.equal((await snap()).scene,'town');await page.screenshot({path:'.logs/town.png'});
 await page.locator('[data-region="caverns"]').click();await page.waitForTimeout(450);assert.equal((await snap()).world.depth,1);await page.screenshot({path:'.logs/caverns.png'});
 const start=(await snap()).p;await page.keyboard.down('d');await page.waitForTimeout(600);await page.keyboard.up('d');const moved=(await snap()).p;assert.ok(Math.hypot(start.x-moved.x,start.y-moved.y)>.35,'movement failed');
 await page.keyboard.press('i');assert.equal((await snap()).paused,true);const before=(await snap()).p;await page.keyboard.down('w');await page.waitForTimeout(220);await page.keyboard.up('w');assert.deepEqual((await snap()).p,before);await page.screenshot({path:'.logs/inventory.png'});await page.keyboard.press('Escape');await page.keyboard.press('1');assert.equal((await snap()).c.bag.potion,2);
 await page.keyboard.press('Escape');await page.getByRole('button',{name:'Save & quit',exact:true}).click();await page.locator('[data-slot="0"]').click();let resumed=await snap();assert.equal(resumed.scene,'game');assert.equal(resumed.c.bag.potion,2);assert.equal(resumed.world.depth,1);
 await page.keyboard.press('Escape');await page.getByRole('button',{name:'Save & quit',exact:true}).click();
 await page.reload();await page.locator('[data-slot="0"]').click();assert.equal((await snap()).c.name,'Aydin');assert.equal((await snap()).c.bag.potion,2);
 assert.deepEqual(errors,[]);console.log('PASS: title, creation, town, generated expedition, WASD movement, inventory pause, hotbar, save/quit and reload');
}finally{await browser.close()}
