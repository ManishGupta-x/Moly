module.exports=html=>{
const fonts=Array.from({length:50},(_,i)=>require('./type/'+i+'.json'));
if(new Set(fonts.map(x=>x.font)).size!==50)throw Error('duplicate font');
const css=fonts.map(({font},i)=>'@font-face{font-family:F'+i+';src:url(data:font/woff2;base64,'+font+') format("woff2");font-weight:100 900;font-display:swap}').join('\n');
const licenses=fonts.map(x=>x.name+'\n'+x.license).join('\n\n').replaceAll('&','&amp;').replaceAll('<','&lt;');
return html.replace('</style>',css+`
[hidden]{display:none!important}
#studio{padding-top:24px}
#studio h2{font:normal clamp(34px,4vw,60px)/1.1 Georgia;margin:8px 0;letter-spacing:-.04em}
#studio select{font:inherit;border:1px solid #c8c3ba;border-radius:14px;color:inherit;background:white;padding:11px;max-width:100%}
#tools{display:flex;align-items:center;flex-wrap:wrap;gap:10px;position:sticky;top:0;background:#f5f3ed;z-index:5;padding:12px 0;border-bottom:1px solid #d6d1c7}
#tools button,#tools select{font-size:14px}
#fonts{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,286px),1fr));gap:20px 16px;padding:18px 0}
#fonts article{border:1px solid #ddd7cc;border-radius:24px;background:#fffdf8;overflow:hidden}
#fonts footer{margin:12px 15px}
#fonts .back{cursor:default;border-radius:0;padding:20px 6px}
.sample{font:normal 30px/1.45 var(--face);text-align:center;padding:10px 0}
.typed .phone .top,.typed .phone .title,.typed .phone .post,.typed .phone .btn,.typed .phone .eyebrow,.typed.full .phone,.typed.full .phone small{font-family:var(--face),system-ui;font-weight:400;letter-spacing:normal}
.typed .phone .top{font-size:20px}
.typed .phone .title{font-size:23px;line-height:1.14}
.typed .phone .eyebrow{font-size:11px;text-transform:none}
.typed .phone .btn{font-size:15px}
.typed .phone .bar,.typed .phone .top span{font-family:system-ui}
.typed .phone .drawer{gap:12px}
.typed.full .phone .pair small{font-size:10px}
.typed.full .phone .strip>*{font-size:10px}
#tabs{display:flex;gap:8px;flex-wrap:wrap;margin:10px 0}
#fonts footer button{min-width:46px}
#studio p{margin-bottom:12px}
#lic pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:12px}
@media(max-width:650px){#tools{position:static}}
</style>`).replace('<h1>',`<div id="studio" hidden>
<button onclick="leaveStudio()">← All designs</button>
<h2>50 fonts for two</h2>
<p id="tip"></p><div id="tabs"></div>
<div id="tools">
<select id="which" aria-label="Design"></select>
<select id="family" aria-label="Style"><option value="-1">All styles</option><option value="0">Rounded</option><option value="1">Modern</option><option value="2">Serif</option><option value="3">Handwritten</option><option value="4">Display &amp; retro</option></select>
<select id="scope" aria-label="Apply font to"><option value="full">Whole screen</option><option value="accent">Headings &amp; buttons</option></select>
<button id="shortlist">Saved fonts</button><button id="export">Export picks ↓</button>
</div>
<div id="summary"></div><div id="fonts"></div>
<details id="lic"><summary>Font credits and licenses · Fontsource</summary><pre>`+licenses+`</pre></details></div>
<div id="original"><div style="padding-top:22px"><button class="on" onclick="enterStudio()">Compare 50 fonts →</button></div><h1>`)
.replace('<div id="grid"></div>','<div id="grid"></div></div>')
.replace("+'</small></div>'+heart(d.i)", "+'</small></div><button style=\"font-size:14px\" onclick=\"enterStudio('+d.i+')\">Aa</button>'+heart(d.i)")
.replace('</script>',()=> 'const faces='+JSON.stringify(fonts.map(x=>x.name))+';\n'+require('fs').readFileSync('studio.js','utf8')+'</script>');
};
