const fs=require('fs'),z=require('zlib'),crypto=require('crypto');
const names='Nunito|Quicksand|Comfortaa|Fredoka|Baloo 2|Varela Round|M PLUS Rounded 1c|Dosis|Sniglet|Lilita One|DM Sans|Manrope|Inter|Poppins|Outfit|Rubik|Raleway|Montserrat|Space Grotesk|Josefin Sans|Lora|Playfair Display|Fraunces|Bitter|Merriweather|Cormorant Garamond|Bree Serif|Young Serif|DM Serif Display|Libre Baskerville|Caveat|Kalam|Patrick Hand|Dancing Script|Pacifico|Satisfy|Courgette|Sacramento|Indie Flower|Handlee|Bungee|Righteous|Lobster|Chewy|Bangers|Concert One|Bebas Neue|Space Mono|Silkscreen|VT323'.split('|');
fs.mkdirSync('type',{recursive:true});
async function get(url){let r=await fetch(url);if(!r.ok)throw Error(r.status+' '+url);return r}
async function load(name,i){
const file='type/'+i+'.json';if(fs.existsSync(file))return;
const id=name.toLowerCase().replaceAll(' ','-');
const {dist}=await (await get('https://registry.npmjs.org/@fontsource%2F'+id+'/latest')).json();
if(!dist.tarball.startsWith('https://registry.npmjs.org/@fontsource/'))throw Error(id);
let data=Buffer.from(await (await get(dist.tarball)).arrayBuffer());
if('sha512-'+crypto.createHash('sha512').update(data).digest('base64')!==dist.integrity)throw Error(id);
let buf=z.gunzipSync(data),entries={};
for(let p=0;p<buf.length-512;){
const path=buf.toString('utf8',p,p+100).split('\0')[0];if(!path)break;
let n=parseInt(buf.toString('ascii',p+124,p+136),8);if(!Number.isFinite(n)||n<0)throw Error(id);
entries[path]=buf.subarray(p+512,p+512+n);p+=512+Math.ceil(n/512)*512;
}
let font=[600,500,400,700].map(w=>entries['package/files/'+id+'-latin-'+w+'-normal.woff2']).find(Boolean);
let license=entries['package/LICENSE']||entries['package/LICENSE.txt'];
if(!license||!font||font.toString('ascii',0,4)!=='wOF2')throw Error(id+' '+Object.keys(entries).filter(x=>/LICENSE|latin-400-normal.woff2/.test(x)));
fs.writeFileSync(file,JSON.stringify({name,font:font.toString('base64'),license:license.toString()}))
}
let n=0;async function worker(){while(n<names.length){let i=n++;try{await load(names[i],i)}catch(e){console.log(i,e.message);process.exitCode=1}}}
Promise.all(Array.from({length:5},worker)).then(()=>console.log(fs.readdirSync('type').length));
