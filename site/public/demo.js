// This preview only uses fixed local artwork and in-memory sample data.
const $ = selector => document.querySelector(selector);
const screenView = $('#screen');
const sheet = $('#sheet');
const heart = $('.heart').outerHTML;
const image = (name, cls = '') => `<img src="art/${name}.webp" class="${cls}" alt="">`;
const button = (action, label, cls = '', attrs = '') =>
  `<button class="${cls}" data-action="${action}" ${attrs}>${label}</button>`;
const paths = {
  Home: '<path d="M3 10 12 3l9 7v9q0 2-2 2h-4v-7H9v7H5q-2 0-2-2Z" fill="currentColor"/>',
  Widgets: [3,14].flatMap(x => [3,14].map(y => `<rect x="${x}" y="${y}" width="7" height="7" rx="2"/>`)).join(''),
  Shop: '<rect x="4" y="7" width="16" height="14" rx="4"/><path d="M9 9V6a3 3 0 0 1 6 0v3"/>',
  Personalize: '<path d="M22 11a9 9 0 0 0-10-9 10 10 0 0 0 0 20c6 0-1-6 5-6q5 0 5-5Z"/><path d="M7 12h.5M10 7h.5M15 7h.5M18 11h.5" stroke-width="3"/>',
  Settings: '<circle cx="12" cy="12" r="3.4"/><path d="m10 2-.6 2.4-2.3 1.3-2.4-.6-2 3.5 1.8 1.8v3.2l-1.8 1.8 2 3.5 2.4-.6 2.3 1.3L10 22h4l.6-2.4 2.3-1.3 2.4.6 2-3.5-1.8-1.8v-3.2l1.8-1.8-2-3.5-2.4.6-2.3-1.3L14 2Z"/>',
  reply: '<path fill="currentColor" d="M10 5 3 12l7 7v-4q8 0 11 4 0-10-11-10Z"/>',
  next: '<path d="m9 5 7 7-7 7"/>',
  back: '<path d="m15 5-7 7 7 7"/>'
};
const icon = key => `<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${paths[key]}</svg>`;
const tours = {
  Home: ['', $('#tip').textContent],
  Streak: ['flame', 'Collect today’s Hearts. Every seventh day adds a little bonus.'],
  Shop: ['gift', 'Pick a look for your character. Try it on and see the two of you together.'],
  Skins: ['bow', 'Add a bow or earmuffs to your look. You can take them off in Personalize.'],
  Achievements: ['trophy', 'See what you’ve earned together and collect a reward for your first moment.'],
  Hearts: ['heart', 'Try a sample reward or a pretend Heart pack. Nothing here costs money.']
};
const moments = [
  ['miss', 'Miss you'], ['hug', 'Hug'], ['call', 'Free to call?'], ['night', 'Good night'],
  ['moment_awake', 'Awake'], ['moment_busy', 'Busy'], ['moment_meeting', 'In a meeting'], ['moment_studying', 'Studying']
];
const items = {
  bunny: ['Berry Bunny', 200], moon: ['Moonbeam', 250], cocoa: ['Cocoa Bear', 150],
  tulip: ['Tulip Days', 180], bow: ['Sweetheart', 50], earmuffs: ['Starry Fluff', 80]
};
const slot = id => ['bow', 'earmuffs'].includes(id) ? 'extra' : 'avatar';
const start = () => ({
  balance: 250, owned: new Set(), avatar: '', extra: '', moment: '', collected: false,
  rewards: 0, nextReward: 0, history: ['Starting balance · 250'], claimed: false
});
let state = start(), page = 'Home', stack = [], noticeTimer;
$('#menu').innerHTML = Object.entries(tours).map(([name, [art]]) =>
  button(name, (art ? image(art) : '') + name)).join('');

function modal(title, body) {
  $('#title').textContent = title;
  $('#content').innerHTML = body;
  sheet.showModal();
}
function notify(text) {
  clearTimeout(noticeTimer);
  $('#notice').textContent = text;
  noticeTimer = setTimeout(() => $('#notice').textContent = '', 2600);
}
function go(next) {
  if (next === 'Home') stack = [];
  else if (next !== page) stack.push(page);
  page = next;
  render();
}
function credit(amount, reason) {
  state.balance += amount;
  state.history.unshift(reason + ' · ' + (amount > 0 ? '+' : '') + amount);
}
function row(action, art, title, subtitle, end = icon('next')) {
  return button(action, image(art) + `<span>${title}<small>${subtitle}</small></span>${end}`, 'row');
}
function portrait() {
  return image(state.avatar || 'you', 'ava me') + (state.extra ? image(state.extra, 'extra') : '');
}
function home() {
  const dressed = state.extra || state.avatar;
  const scene = dressed ? image('juno', 'ava') + portrait() : '';
  const daily = state.collected ? '6-day streak' : '5-day streak';
  const status = state.collected ? 'Collected today' : '+10 Hearts today';
  return `<div class="room ${dressed ? 'dressed' : ''}">${scene}
    ${topbar()}<span class="bubble"><b>♥</b> Missing you</span></div>
    <div class="people"><div>Juno<small>2 minutes ago</small></div><div>You<small>${state.moment || 'No moment yet'}</small></div></div>
    <div class="actions">
      ${button('reply', icon('reply') + 'Reply to Juno', 'primary')}
      <div class="spread"><h2>Share a moment</h2>${button('all', 'See all', 'link')}</div>
      <div class="moments">${momentButtons(4)}</div>
      ${row('Streak','flame',daily,status,'<span class="progress">♥♥♥♥♥' + (state.collected?'♥':'♡') + '</span>' + image('gift') + icon('next'))}
    </div>`;
}
function momentButtons(count) {
  return moments.slice(0,count).map(([art, name], i) => button('send-'+i, image(art) + name, count === 4 ? '' : 'option')).join('');
}
function topbar() {
  const wallet = button('Hearts',image('heart') + state.balance + '<b>+</b>','wallet',`aria-label="${state.balance} Hearts"`);
  const circle = (action, symbol, label) => button(action, icon(symbol), 'circle', 'aria-label="'+label+'"');
  const content = page === 'Home'
    ? wallet + '<div class="brand">Moly'+heart+'</div>' + circle('settings','Settings','Settings')
    : circle('back','back','Back') + '<h3>'+page+'</h3>' + (page === 'Hearts' ? button('history','History','link') : wallet);
  return '<div class="topbar">'+content+'</div>';
}
function streak() {
  const days = state.collected ? 6 : 5;
  const week = [1,2,3,4,5,6].map(n=>n<=days ? '<i class="done">✓</i>' : '<i>6</i>').join('');
  return `${image('flame','hero-icon')}<div class="card"><h2>${days} days in a row!</h2>
    <div class="week">${week}${image('gift')}</div>
    <p>30 bonus Hearts on day 7</p>
    ${state.collected ? '✓ Collected today' : button('daily','Collect 10 Hearts','primary')}</div>
    ${row('Achievements','trophy','Achievements','See your milestones')}
    ${row('Shop','gift','Shop','Avatars and skins')}`;
}
function shop() {
  const tabs = [['Shop','Avatars'],['Skins','Skins'],['Hearts','Hearts']].map(([key,label]) =>
    button(key,label,'',`aria-pressed="${page===key}"`)).join('');
  const cards = Object.entries(items).filter(([id]) => (slot(id)==='extra') === (page==='Skins'))
    .map(([id,[name,cost]]) => {
      const price = state.owned.has(id) ? (state[slot(id)]===id ? 'Wearing' : 'Owned') : image('heart','coin')+cost;
      return button('item-'+id, image(id)+name+'<span class="price">'+price+'</span>','card');
    }).join('');
  return `<div class="tabs">${tabs}</div><div class="spread"><h3>Pick a new look</h3>
    ${button('Personalize','My collection','link')}</div><div class="items">${cards}</div>`;
}
function achievements() {
  return `${image('trophy','hero-icon')}<h2>1 of 5 unlocked</h2>
    ${row('claim','miss','First hello','Share your first moment',state.claimed?'✓ Collected':'Claim +10')}
    ${row('reply','hug','Warm wishes','Send a hug on 3 days','2 / 3')}
    ${row('Streak','flame','One sweet week','Visit 7 days in a row',state.collected?'6 / 7':'5 / 7')}
    ${row('send-3','night','Night owl','Say good night on 5 days','1 / 5')}
    ${row('all','heart','Close at heart','Share 30 moments','12 / 30')}`;
}
function hearts() {
  const remaining = Math.ceil((state.nextReward-Date.now())/60000);
  const offer = state.rewards >= 3 ? 'Daily limit reached' : remaining > 0 ? 'Available in '+remaining+' min' : 'Try a reward · +5 Hearts';
  return `${image('trio','hero-icon')}<div class="card"><h2>${state.balance} Hearts</h2><p>Sample balance</p>
    ${button('reward',offer,'primary',state.rewards>=3 || remaining>0?'disabled':'')}</div>
    <h3>Try a demo pack</h3>${[100,350,700].map(n=>row('pack-'+n,'pouch',n+' Hearts','Simulated purchase')).join('')}`;
}
function widgets() {
  return `<h2>On your home screen</h2><div class="widget">${image('juno')}<h3>Juno ♥</h3>
    <p>I miss you<small>2 minutes ago</small></p>${button('send-1','Send a hug')}</div>
    <div class="card"><h3>A little note from Juno</h3><p>Try sending a hug straight from the wide widget. This preview stays in your browser.</p>${button('Home','Back home','primary')}</div>`;
}
function personalize() {
  return `<h2>My collection</h2><div class="card"><div class="preview">${portrait()}</div>
    <h3>${state.avatar ? items[state.avatar][0] : 'Your character'}</h3>
    <p>${state.extra ? items[state.extra][0] : 'Choose a new look in the shop.'}</p>
    ${button('Shop','Browse the shop','primary')}</div>
    ${state.owned.size ? button('collection','Wear an unlocked item','row') : ''}
    ${state.extra || state.avatar ? button('remove','Restore original look','link') : ''}`;
}
const views = {Streak:streak, Shop:shop, Skins:shop, Hearts:hearts, Achievements:achievements, Widgets:widgets, Personalize:personalize};
function render() {
  const active = page === 'Skins' ? 'Shop' : page;
  const tabs = ['Home','Widgets','Shop','Personalize'].map(name =>
    button(name,icon(name)+name,'',`aria-pressed="${active===name}"`)).join('');
  screenView.className = page==='Home'?'home':'';
  screenView.setAttribute('aria-label',page);
  screenView.innerHTML = (page === 'Home' ? home() : topbar()+'<div class="panel '+(page==='Achievements'?'achievement':'')+'">'+views[page]()+'</div>') +
    '<nav aria-label="App tabs" class="tabbar">'+tabs+'</nav>';
  $('#tip').textContent = tours[page]?.[1] || (page==='Widgets' ? 'Tap Send a hug in the widget to try a one-tap reply.' : 'Put on your favorite look, then see it on Home.');
  for (const el of $('#menu').children) el.setAttribute('aria-pressed', el.dataset.action===page);
  notify('');
}
function preview(id) {
  const [name,cost] = items[id];
  const owned = state.owned.has(id);
  const afford = state.balance >= cost;
  const label = owned ? 'Wear on Home' : afford ? 'Unlock and wear · '+cost+' Hearts' : 'Get more Hearts';
  modal(name,image(id,'big')+'<p>'+(owned?'In your collection':cost+' Hearts · You have '+state.balance)+'</p>'+
    button(owned||afford?'wear-'+id:'Hearts',label,'primary'));
}
function handle(action) {
  if(sheet.open) sheet.close();
  if(action==='Home' || Object.hasOwn(views,action)) return go(action);
  const [verb,id] = action.split('-');
  switch(verb) {
    case 'back': page=stack.pop() || 'Home'; render(); break;
    case 'settings': modal('Demo settings',button('Personalize','Personalize','option')+button('reset','Reset demo','option')); break;
    case 'reset': state=start(); go('Home'); notify('Demo reset'); break;
    case 'all':
    case 'reply': modal(action==='all'?'Share a moment':'Reply to Juno','<div class="emoji">'+momentButtons(8)+'</div>'); break;
    case 'send':
      if(id!=='1') state.moment=moments[id][1];
      go('Home'); notify(id==='1'?'Hug sent to Juno ♥':'Shared with Juno · '+state.moment); break;
    case 'daily':
      if(!state.collected){state.collected=true;credit(10,'Daily check-in');render();notify('Collected 10 Hearts');} break;
    case 'claim':
      if(!state.claimed){state.claimed=true;credit(10,'First hello');render();notify('Collected 10 Hearts');}
      else notify('Reward already collected'); break;
    case 'item': preview(id); break;
    case 'wear':
      if(!state.owned.has(id)){
        const [name,cost]=items[id];
        if(state.balance<cost) return go('Hearts');
        credit(-cost,name);state.owned.add(id);
      }
      state[slot(id)]=id;go('Home');notify('Wearing '+items[id][0]);break;
    case 'collection': modal('My collection',[...state.owned].map(key=>button('item-'+key,image(key)+items[key][0],'option')).join(''));break;
    case 'remove': state.avatar=state.extra='';render();break;
    case 'history': modal('Heart history',state.history.map(line=>'<p>'+line+'</p>').join(''));break;
    case 'reward': modal('Try a rewarded ad','<p>This simulates a completed ad. No ad will play.</p>'+button('earn','Collect 5 Hearts','primary'));break;
    case 'earn':
      if(state.rewards<3 && Date.now()>=state.nextReward){
        state.rewards++;state.nextReward=Date.now()+1800000;credit(5,'Sample reward');render();notify('Collected 5 Hearts');
      }break;
    case 'pack':modal('Try '+id+' Hearts','<p>This is a demo purchase. You won’t be charged.</p>'+button('buy-'+id,'Simulate purchase','primary'));break;
    case 'buy':credit(Number(id),'Demo pack');render();notify('Added '+id+' Hearts');break;
  }
}
document.addEventListener('click',event=>{
  const control = event.target.closest('[data-action]');
  if(!control) return;
  const inPhone = screenView.contains(control) || sheet.contains(control);
  handle(control.dataset.action);
  if(inPhone && !sheet.open && !control.isConnected) screenView.focus({preventScroll:true});
  if(!inPhone && matchMedia('(max-width:740px)').matches) $('.phone').scrollIntoView({block:'center'});
});
$('#reset').dataset.action='reset';
setInterval(()=>{if(page==='Hearts' && !sheet.open && state.nextReward && state.rewards<3) render();},60000);
render();
