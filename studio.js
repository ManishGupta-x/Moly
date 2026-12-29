let picks=new Set(),selected=0,onlySaved=false;
try{picks=new Set(JSON.parse(localStorage.getItem('tuckFontPicks')||'[]'))}catch{}
const designLabel=d=>num(d.i)+' · '+d.name;
$('which').innerHTML=designs.map(d=>'<option value="'+d.i+'">'+designLabel(d)+'</option>').join('');
function enterStudio(i){
  selected=i??[...saved][0]??0;
  $('original').hidden=true;$('studio').hidden=false;
  $('tip').textContent=saved.size?'Choose a favorite below. Heart fonts separately for each design.':'Choose a design by number or heart designs in the gallery to pin them here.';
  onlySaved=false;$('family').value='-1';drawFonts();window.scrollTo(0,0)
}
function leaveStudio(){$('original').hidden=false;$('studio').hidden=true;window.scrollTo(0,0)}
function pickKey(j){return selected+'-'+j}
function toggleFont(j){
  const key=pickKey(j);if(picks.has(key))picks.delete(key);else picks.add(key);
  try{localStorage.setItem('tuckFontPicks',JSON.stringify([...picks]))}catch{}
  drawFonts()
}
function drawFonts(){
  $('which').value=selected;
  $('tabs').innerHTML=[...saved].map(i=>'<button class="'+(selected===i?'on':'')+'" onclick="switchDesign('+i+')">'+designLabel(designs[i])+'</button>').join('');
  const group=Number($('family').value);
  let shown=faces.map((name,j)=>j).filter(j=>(group<0||Math.floor(j/10)===group)&&(!onlySaved||picks.has(pickKey(j))));
  const count=faces.filter((_,j)=>picks.has(pickKey(j))).length;
  $('shortlist').className=onlySaved?'on':'';
  $('shortlist').textContent='♥ Saved fonts · '+count;
  $('summary').textContent=shown.length+' of 50 fonts · '+designLabel(designs[selected]);
  $('fonts').innerHTML=shown.map(j=>{
    const on=picks.has(pickKey(j));
    return '<article class="typed '+$('scope').value+'" style="--face:F'+j+'"><footer><div><b>'+num(j)+' · '+faces[j]+'</b></div><button aria-label="Save '+faces[j]+'" aria-pressed="'+on+'" class="'+(on?'saved':'')+'" onclick="toggleFont('+j+')">'+(on?'♥':'♡')+'</button></footer><div class="sample">Missing you</div>'+phone(designs[selected])+'</article>';
  }).join('')||'<p>No fonts saved in this view. Turn off Saved fonts to browse.</p>';
  requestAnimationFrame(()=>document.fonts.ready.then(fitText));
}
function fitText(){
  const root=$('fonts');
  for(const node of root.querySelectorAll('.btn,.top,.title,.pair small,.strip>div,.widget,.eyebrow,.sample')){
    if(node.scrollWidth<=node.clientWidth+1)continue;
    const size=parseFloat(getComputedStyle(node).fontSize);
    node.style.fontSize=Math.max(10,Math.floor(size*node.clientWidth/node.scrollWidth))+'px';
    node.style.overflowWrap='anywhere';
  }
  for(const box of root.querySelectorAll('.drawer,.phone main')){
    const end=box.closest('.phone').getBoundingClientRect().bottom-12;
    const last=box.lastElementChild;
    if(!last||last.classList.contains('drawer'))continue;
    if(last.getBoundingClientRect().bottom>end){
      box.style.gap='3px';
      for(const el of box.querySelectorAll('.btn,.panel,.soft,.pair,.rows>div'))el.style.paddingBlock='7px';
    }
  }
}
function switchDesign(i){selected=i;drawFonts();window.scrollTo(0,0)}
$('which').onchange=e=>switchDesign(Number(e.target.value));
for(const key of ['family','scope'])$(key).onchange=()=>{drawFonts();window.scrollTo(0,0)};
$('shortlist').onclick=()=>{onlySaved=!onlySaved;$('family').value='-1';drawFonts();window.scrollTo(0,0)};
$('export').onclick=()=>{
  let rows=designs.flatMap(d=>faces.map((name,j)=>picks.has(d.i+'-'+j)?designLabel(d)+' / '+num(j)+' · '+name:'').filter(Boolean));
  if(!rows.length){$('summary').textContent='Heart a font first to export your picks.';return}
  let link=document.createElement('a');link.href=URL.createObjectURL(new Blob([rows.join('\n')],{type:'text/plain'}));link.download='Moly-font-picks.txt';link.click();setTimeout(()=>URL.revokeObjectURL(link.href),1000)
};
enterStudio();
