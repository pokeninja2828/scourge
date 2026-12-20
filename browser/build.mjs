/* Creates a self-contained offline edition from the same source modules.
 * The intentionally small module bundler supports this project's imports/exports.
 */
import {readFile,writeFile,mkdir} from 'node:fs/promises';
import path from 'node:path';
const modules=['data','model','world','render','audio','main'];
const blocks=[];
for(const name of modules){
 let code=await readFile('game/'+name+'.js','utf8');
 const exports=[...code.matchAll(/\bexport\s+(?:const|let|function|class)\s+(\w+)/g)].map(m=>m[1]);
 code=code.replace(/import\s+\*\s+as\s+(\w+)\s+from\s+['"]\.\/(\w+)\.js['"];?/g,(_,alias,dep)=>'const '+alias+'=__'+dep+';');
 code=code.replace(/import\s*\{([^}]+)\}\s*from\s*['"]\.\/(\w+)\.js['"];?/g,(_,names,dep)=>'const {'+names.replace(/\s+as\s+/g,':')+'}=__'+dep+';');
 code=code.replace(/\bexport\s+(?=(const|let|function|class)\s)/g,'');
 blocks.push('const __'+name+'=(()=>{\n'+code+'\nreturn {'+exports.join(',')+'};\n})();');
}
let html=await readFile('index.html','utf8'),css=await readFile('style.css','utf8'),image=(await readFile('assets/scorge-title.png')).toString('base64');
css=css.replaceAll('assets/scorge-title.png','data:image/png;base64,'+image);
html=html.replace('<link rel="stylesheet" href="style.css">','<style>'+css+'</style>').replace('<script type="module" src="game/main.js"></script>',()=>'<script>\n'+blocks.join('\n').replaceAll('</script','<\\/script')+'\n</script>');
await mkdir('dist',{recursive:true});await writeFile('dist/Scorge.html',html);await writeFile('dist/.bundle-check.js',blocks.join('\n'));console.log('Built dist/Scorge.html');
