const fs = require('node:fs');
const theme = require('./theme.json');
const { colors:c, typography, postcard, spacing, radius } = theme;
const { x,y,blur,color } = postcard.shadow;
const face = fs.readdirSync('type').filter(f=>f.endsWith('.json'))
  .map(f=>require('./type/'+f)).find(f=>f.name===typography.family);
if(!face) throw Error('Missing font asset for '+typography.family);
const html = `<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Moly · Soft Delivery</title>
<style>
@font-face{font-family:"${face.name}";src:url(data:font/woff2;base64,${face.font}) format("woff2")}
:root{--family:"${face.name}",${typography.fallback}}
*{box-sizing:border-box}
body{margin:0;min-height:100svh;display:grid;place-content:center;background:${theme.preview.canvas};color:${c.onSurface};font:13px/1.3 var(--family)}
main{width:260px;height:526px;position:relative;background:${c.surface};border:4px solid #222;border-radius:34px;box-shadow:0 12px 25px #23160726}
main:after{content:"";position:absolute;bottom:6px;left:86px;width:80px;height:4px;background:currentColor;border-radius:4px}
header,.system{position:absolute;left:16px;right:16px;display:flex;align-items:center;justify-content:space-between}
.system{top:14px;left:18px;right:18px;font:bold 11px system-ui}
header{top:35px;font-size:20px}header span{font:18px system-ui}
figure{position:absolute;top:77px;left:22px;width:208px;height:242px;transform:rotate(${postcard.rotationDegrees}deg);margin:0;background:${c.postcard};color:${c.onPostcard};box-shadow:${x}px ${y}px ${blur}px ${color};display:grid;align-content:end;text-align:center;padding-bottom:10px;font:italic 17px var(--family)}
h1,small,.primary,section{position:absolute;left:14px;right:14px;margin:0}
h1{top:332px;font:23px/1.14 var(--family)}small{top:377px;font-size:11px;opacity:.85}
button{font:inherit;cursor:pointer;background:${c.secondary};border:none;border-radius:${radius.button}px;color:${c.onSecondary}}
.primary{top:408px;height:43px;background:${c.primary};color:${c.onPrimary};font-size:15px}
section{top:467px;display:flex;gap:${spacing.sm}px}section button{flex:1;font-size:10px;height:31px}
button:hover{filter:brightness(.96)}
</style>
<main aria-label="Moly reply preview">
<div class="system"><span>11:08</span><span>▴ ◉ ▰</span></div>
<header>Moly　♡ <span>⚙</span></header>
<figure><figcaption>From Bun ♡</figcaption></figure>
<h1>Sleeping</h1><small aria-live="polite">Shared at 11:08 PM</small>
<button class="primary">Send a kiss</button>
<section><button>Hug</button><button>Kiss</button><button>Busy now</button></section>
</main>
<script>
let timer;
const note=document.querySelector('small');
document.querySelectorAll('button').forEach(button=>button.onclick=()=>{
  clearTimeout(timer);
  note.textContent='Preview · '+(button.textContent==='Send a kiss'?'Kiss':button.textContent);
  timer=setTimeout(()=>note.textContent='Shared at 11:08 PM',1800);
});
</script>
<template id="font-license">${face.license.replaceAll('&','&amp;').replaceAll('<','&lt;')}</template></html>`;
fs.writeFileSync('Moly-Final.html',html);
fs.writeFileSync('Tuck-Final.html',html);
