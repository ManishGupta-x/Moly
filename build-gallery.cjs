const fs=require('node:fs'),assert=require('node:assert');
let html=fs.readFileSync('gallery.template','utf8')
.replace('SCENES_DATA',fs.readFileSync('scenes.png').toString('base64'))
.replace('POSES_DATA',fs.readFileSync('widgets.png').toString('base64'))
.replace('</style>',`
.hero .pic{height:252px;background-size:304.4% auto}
.drawer{top:232px;gap:15px}
.phone main{padding:0 14px}
.phone .mini .pic{height:48px}
.phone .mini .pose{height:38px}
.phone .widget .pic{height:122px}
.phone .pair small{font-size:10px}
.phone .round .pose{border-radius:40px}
@media(max-width:360px){.back{padding:16px 0}dialog{padding:8px}dialog button{padding:8px 12px}}
</style>`)
.replace("const widget='<div class=\"widget\">'+pose(1,t===3)+'Mira · Missing you'+small('4:20 PM')+'</div>';",
"const w=[1,0,2,1,2][m],wt=['8:15 AM','4:20 PM','11:08 PM'][w],wn='Mira · '+['Awake','Missing you','Sleeping'][w];const widget='<div class=\"widget\">'+pose(w,t===3)+wn+small(wt)+'</div>';")
.replace("pose(1,t===3)+'<div>Mira · Missing you'+small('4:20 PM')","pose(w,t===3)+'<div>'+wn+small(wt)")
.replace("title('Pick a size')","mini('Pick a size',theme)")
.replace("time=['4:20 PM'","time=['4:20 PM'")
.replace('>9:41<',">"+ "'+(l===5?'3:05':l===6||l===7?wt.split(' ')[0]:time.split(' ')[0])+'"+"<");
let nodes={};const document={getElementById:id=>nodes[id]??={showModal(){this.open=true},close(){this.open=false}}};
new Function('document','assert',html.split('<script>')[1].split('</script>')[0]+`
assert.equal(visible.length,50);
assert.equal(new Set(designs.map(phone)).size,50);
assert.equal(new Set(designs.map(d=>d.name)).size,50);
assert(!$('grid').innerHTML.includes('undefined'));
for(let d of designs){show(d.i);assert($('detail').innerHTML.includes(d.name))}
move(1);assert.equal(current,0);favorite(0);choose('Favorites');assert.equal(visible.length,1);
favorite(0);assert.equal(visible.length,0);
for(let f of new Set(layouts.map(x=>x[1]))){choose(f);assert.equal(visible.length,10)}
`)(document,assert);
html=require('./font-studio.cjs')(html);
fs.writeFileSync('Moly-50.html',html);
fs.writeFileSync('Tuck-50.html',html);
console.log('Passed gallery checks',html.length);
