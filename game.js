(()=>{'use strict';
const $=id=>document.getElementById(id);
const publisher=$('publisher'),title=$('title'),charScreen=$('characterScreen'),game=$('game');
setTimeout(()=>{publisher.classList.add('hidden');title.classList.remove('hidden')},3200);
$('beginBtn').onclick=()=>{title.classList.add('hidden');charScreen.classList.remove('hidden')};
const outfits=[
 ['MIDNIGHT BLACK','#17191d'],['CITY GREY','#59616a'],['BURGUNDY HOOD','#54252b'],['OLIVE STREET','#48513b'],['SANDSTONE','#a48a62'],
 ['ROYAL BLUE','#253f68'],['WHITE TEE','#d8d8d2'],['DARK CAMO','#3b4338'],['REDLINE','#87352e'],['GOLD TRIM','#8c7137']
];
let gender='male',outfit=0;
document.querySelectorAll('[data-gender]').forEach(b=>b.onclick=()=>{gender=b.dataset.gender;document.querySelectorAll('[data-gender]').forEach(x=>x.classList.toggle('selected',x===b))});
const outfitGrid=$('outfitGrid');
outfits.forEach((o,i)=>{let b=document.createElement('button');b.className='outfit'+(i===0?' selected':'');b.innerHTML=`<span class="swatch" style="background:${o[1]}"></span><span>${o[0]}</span>`;b.onclick=()=>{outfit=i;document.querySelectorAll('.outfit').forEach(x=>x.classList.remove('selected'));b.classList.add('selected')};outfitGrid.appendChild(b)});
const canvas=$('world'),ctx=canvas.getContext('2d'),mini=$('minimap'),mctx=mini.getContext('2d');
let W=0,H=0,dpr=1;
function resize(){dpr=Math.min(devicePixelRatio||1,2);W=canvas.clientWidth;H=canvas.clientHeight;canvas.width=W*dpr;canvas.height=H*dpr;ctx.setTransform(dpr,0,0,dpr,0,0)}
addEventListener('resize',resize);resize();
const WORLD={w:3600,h:2600};
let player={x:1780,y:1370,angle:0,hp:100,cash:2500,speed:0,vehicle:null,gender:'male',outfit:0,rep:0};
let camera={x:0,y:0},keys={},joy={x:0,y:0,active:false},day=0;
const gangs=[
{name:'THE VULTURES',color:'#b64b3f',x:1700,y:1050,rep:0,members:25,task:'Run a delivery through the old market and return without abandoning the package.'},
{name:'IRON SAINTS',color:'#b6a05b',x:720,y:650,rep:0,members:25,task:'Find the Saints contact and prove you can handle a street race.'},
{name:'NIGHT COBRAS',color:'#4b8c86',x:2780,y:780,rep:0,members:25,task:'Recover a stolen vehicle from the industrial district.'},
{name:'RED JACKALS',color:'#8758a6',x:2600,y:2050,rep:0,members:25,task:'Complete a courier job across rival territory.'}
];
let missionActive=false,missionStep=0,wanted=0,toastTimer=0,paused=false;
const buildings=[];
for(let y=180;y<WORLD.h-150;y+=330){for(let x=160;x<WORLD.w-150;x+=360){if(Math.abs(x-1800)<280&&Math.abs(y-1350)<250)continue;buildings.push({x:x+(Math.random()*35),y:y+(Math.random()*35),w:150+Math.random()*95,h:130+Math.random()*95,z:25+Math.random()*55,c:['#41474a','#343b40','#4a403a','#3b4140'][Math.floor(Math.random()*4)]})}}
const cars=Array.from({length:34},(_,i)=>({x:260+(i*317)%3200,y:280+(i*487)%2200,a:(i%2?0:Math.PI/2),c:['#8d3027','#a7a9a4','#242a31','#b38d42','#334b5d'][i%5],used:false}));
const pedestrians=Array.from({length:38},(_,i)=>({x:250+(i*191)%3100,y:260+(i*271)%2100,a:i*.8,walk:Math.random()*6,color:['#b9a17b','#7f8b8b','#8d4b43','#3f4a5b'][i%4]}));
function toast(t){const el=$('toast');el.textContent=t;el.classList.add('show');clearTimeout(toastTimer);toastTimer=setTimeout(()=>el.classList.remove('show'),2400)}
function save(){localStorage.setItem('afterlife-save',JSON.stringify({player:{...player,vehicle:null},gangs:gangs.map(g=>g.rep),missionActive,missionStep,wanted}));toast('GAME SAVED ON THIS DEVICE')}
function load(){try{let s=JSON.parse(localStorage.getItem('afterlife-save'));if(s){Object.assign(player,s.player);gangs.forEach((g,i)=>g.rep=s.gangs?.[i]||0);missionActive=s.missionActive||false;missionStep=s.missionStep||0;wanted=s.wanted||0}}catch(e){}}
load();
$('cash').textContent='₦'+player.cash.toLocaleString();$('health').textContent=player.hp;
function updateHUD(){ $('cash').textContent='₦'+Math.floor(player.cash).toLocaleString();$('health').textContent=Math.max(0,Math.floor(player.hp));$('wanted').textContent='◆'.repeat(wanted)+'◇'.repeat(5-wanted);$('rep').textContent=gangs.filter(g=>g.rep>0).length+' / 4';$('objectiveText').textContent=missionActive?'Complete the Vultures delivery and return to their contact.':'Find THE VULTURES and complete a task to earn their respect.'}
function drawBuilding(b){let x=b.x-camera.x,y=b.y-camera.y;if(x<-300||y<-300||x>W+300||y>H+300)return;let h=b.z;
ctx.fillStyle='#090c10';ctx.fillRect(x+12,y+12,b.w,b.h);
ctx.fillStyle='#171c20';ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(x+22,y-h);ctx.lineTo(x+b.w+22,y-h);ctx.lineTo(x+b.w,y);ctx.closePath();ctx.fill();
ctx.fillStyle=b.c;ctx.fillRect(x,y,b.w,b.h);
ctx.fillStyle='#62696a';ctx.fillRect(x+7,y+7,b.w-14,8);
for(let wy=y+28;wy<y+b.h-18;wy+=29){for(let wx=x+15;wx<x+b.w-10;wx+=30){ctx.fillStyle=(Math.floor(wx+wy)%4===0)?'#d4b66b':'#737e7e';ctx.globalAlpha=.7;ctx.fillRect(wx,wy,12,13);ctx.globalAlpha=1}}
ctx.fillStyle='#20272b';ctx.fillRect(x+b.w*.42,y+b.h-34,22,34);
}
function road(x,y,w,h){ctx.fillStyle='#20262a';ctx.fillRect(x,y,w,h);ctx.strokeStyle='#c2a95b';ctx.lineWidth=3;ctx.setLineDash([28,25]);ctx.beginPath();if(w>h){ctx.moveTo(x,y+h/2);ctx.lineTo(x+w,y+h/2)}else{ctx.moveTo(x+w/2,y);ctx.lineTo(x+w/2,y+h)}ctx.stroke();ctx.setLineDash([])}
function drawWorld(){ctx.clearRect(0,0,W,H);let grd=ctx.createLinearGradient(0,0,0,H);grd.addColorStop(0,'#1d2926');grd.addColorStop(1,'#111b1b');ctx.fillStyle=grd;ctx.fillRect(0,0,W,H);
for(let x=0;x<WORLD.w;x+=720)road(x-camera.x,0,82,WORLD.h);for(let y=0;y<WORLD.h;y+=660)road(0,y-camera.y,WORLD.w,82);
ctx.fillStyle='#1a2a25';for(let i=0;i<24;i++){let x=(i*397)%WORLD.w-camera.x,y=(i*283)%WORLD.h-camera.y;ctx.fillRect(x,y,150,120)}
buildings.sort((a,b)=>a.y-b.y).forEach(drawBuilding);
gangs.forEach(g=>{let x=g.x-camera.x,y=g.y-camera.y;ctx.globalAlpha=.09;ctx.fillStyle=g.color;ctx.beginPath();ctx.arc(x,y,185,0,Math.PI*2);ctx.fill();ctx.globalAlpha=1;ctx.fillStyle=g.color;ctx.font='bold 11px Arial';ctx.fillText(g.name,x-42,y-145)});
cars.forEach(c=>{let x=c.x-camera.x,y=c.y-camera.y;ctx.save();ctx.translate(x,y);ctx.rotate(c.a);ctx.fillStyle='#080a0c';ctx.fillRect(-21,-10,48,25);ctx.fillStyle=c.c;ctx.fillRect(-24,-13,44,22);ctx.fillStyle='#b8c4c3';ctx.fillRect(-12,-10,18,16);ctx.fillStyle='#d5b75d';ctx.fillRect(18,-8,3,5);ctx.restore()});
pedestrians.forEach(p=>{let x=p.x-camera.x,y=p.y-camera.y;ctx.fillStyle='#080b0e';ctx.beginPath();ctx.ellipse(x,y+8,8,5,0,0,7);ctx.fill();ctx.fillStyle=p.color;ctx.beginPath();ctx.arc(x,y,6,0,7);ctx.fill();ctx.fillStyle='#1a1d20';ctx.fillRect(x-4,y+5,8,12)});
let px=player.x-camera.x,py=player.y-camera.y;
ctx.fillStyle='#050709';ctx.beginPath();ctx.ellipse(px,py+14,17,8,0,0,7);ctx.fill();
ctx.fillStyle=outfits[player.outfit||0][1];ctx.beginPath();ctx.arc(px,py,11,0,7);ctx.fill();ctx.fillStyle='#d2b78a';ctx.beginPath();ctx.arc(px,py-8,6,0,7);ctx.fill();ctx.fillStyle='#151515';ctx.fillRect(px-8,py-3,16,7);
if(player.vehicle){ctx.strokeStyle='#e2c56c';ctx.lineWidth=2;ctx.strokeRect(px-30,py-22,60,44)}
}
function drawMini(){mctx.fillStyle='#11191a';mctx.fillRect(0,0,150,150);mctx.strokeStyle='#58615c';mctx.lineWidth=7;for(let i=0;i<4;i++){mctx.beginPath();mctx.moveTo(i*45,0);mctx.lineTo(i*45,150);mctx.stroke();mctx.beginPath();mctx.moveTo(0,i*45);mctx.lineTo(150,i*45);mctx.stroke()}gangs.forEach(g=>{mctx.fillStyle=g.color;mctx.fillRect(g.x/WORLD.w*150-3,g.y/WORLD.h*150-3,7,7)});mctx.fillStyle='#f5d77b';mctx.beginPath();mctx.arc(player.x/WORLD.w*150,player.y/WORLD.h*150,4,0,7);mctx.fill()}
function nearest(){let best=null,dist=1e9;gangs.forEach(g=>{let d=Math.hypot(g.x-player.x,g.y-player.y);if(d<dist){best=g;dist=d}});let car=null;cars.forEach(c=>{let d=Math.hypot(c.x-player.x,c.y-player.y);if(d<dist){car=c;dist=d}});return {gang:best,car,dist}}
function interact(){let n=nearest();if(n.dist<125&&n.gang){$('modalTitle').textContent=n.gang.name;$('modalText').textContent=n.gang.rep?'You have earned their respect. Their crew has '+n.gang.members+' members.':'They are watching you. Complete their first task to earn respect: '+n.gang.task;$('modalAction').textContent=n.gang.rep?'CREW INFORMATION':'ACCEPT TASK';$('modalAction').onclick=()=>{if(!n.gang.rep){n.gang.rep=1;player.cash+=750;player.rep++;toast('VULTURES RESPECT +1  •  ₦750 EARNED')}else toast(n.gang.name+' • '+n.gang.members+' MEMBERS');$('missionModal').classList.add('hidden');updateHUD()};$('missionModal').classList.remove('hidden');return}
if(player.vehicle){toast('You are in a vehicle. Use ENTER / EXIT VEHICLE to leave.');return}
toast('Nothing to interact with nearby. Find a gang contact or vehicle.')}
function attack(){let p=pedestrians.find(p=>Math.hypot(p.x-player.x,p.y-player.y)<90);if(p){p.x+=180;p.y+=120;wanted=Math.min(5,wanted+1);toast('FIGHT! POLICE ATTENTION INCREASED');updateHUD()}else toast('No target in range.')}
function drive(){if(player.vehicle){player.vehicle=null;toast('You exited the vehicle.');return}let c=cars.find(c=>Math.hypot(c.x-player.x,c.y-player.y)<90);if(c){player.vehicle=c;toast('Vehicle acquired. Use the joystick to drive.')}else toast('Move closer to a vehicle.')}
$('interactBtn').onclick=interact;$('attackBtn').onclick=attack;$('driveBtn').onclick=drive;$('saveBtn').onclick=save;
$('modalClose').onclick=()=>$('missionModal').classList.add('hidden');
$('pauseBtn').onclick=()=>{$('pauseMenu').classList.remove('hidden');paused=true};
$('resumeBtn').onclick=()=>{$('pauseMenu').classList.add('hidden');paused=false};
$('savePauseBtn').onclick=save;
$('startGameBtn').onclick=()=>{player.gender=gender;player.outfit=outfit;charScreen.classList.add('hidden');game.classList.remove('hidden');resize();toast('WELCOME TO THE CITY. FIND THE VULTURES.');updateHUD();requestAnimationFrame(loop)};
const joyEl=$('joystick'),stick=joyEl.querySelector('.stick');
function joyMove(e){let r=joyEl.getBoundingClientRect(),cx=r.left+r.width/2,cy=r.top+r.height/2,dx=e.clientX-cx,dy=e.clientY-cy,len=Math.hypot(dx,dy),max=42;if(len>max){dx=dx/len*max;dy=dy/len*max}joy.x=dx/max;joy.y=dy/max;stick.style.transform=`translate(${dx}px,${dy}px)`}
joyEl.addEventListener('pointerdown',e=>{joy.active=true;joyEl.setPointerCapture(e.pointerId);joyMove(e)});
joyEl.addEventListener('pointermove',e=>{if(joy.active)joyMove(e)});
function joyEnd(){joy.active=false;joy.x=joy.y=0;stick.style.transform='translate(0,0)'}
joyEl.addEventListener('pointerup',joyEnd);joyEl.addEventListener('pointercancel',joyEnd);
addEventListener('keydown',e=>{keys[e.key.toLowerCase()]=true;if(e.key==='Escape'&&!game.classList.contains('hidden'))$('pauseBtn').click();if(e.key.toLowerCase()==='e')interact();if(e.key.toLowerCase()==='f')drive();if(e.key===' ')attack()});
addEventListener('keyup',e=>keys[e.key.toLowerCase()]=false);
let last=0;
function loop(t){if(game.classList.contains('hidden'))return;let dt=Math.min((t-last)/16.67||1,2);last=t;if(!paused){let dx=joy.x+(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0),dy=joy.y+(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0),len=Math.hypot(dx,dy);if(len>1){dx/=len;dy/=len}let speed=player.vehicle?7:3.4;player.x=Math.max(35,Math.min(WORLD.w-35,player.x+dx*speed*dt));player.y=Math.max(35,Math.min(WORLD.h-35,player.y+dy*speed*dt));if(len)player.angle=Math.atan2(dy,dx);if(player.vehicle){player.vehicle.x=player.x;player.vehicle.y=player.y;player.vehicle.a=player.angle}
day=(day+.00004*dt)%1;camera.x=Math.max(0,Math.min(WORLD.w-W,player.x-W/2));camera.y=Math.max(0,Math.min(WORLD.h-H,player.y-H/2));}
drawWorld();drawMini();requestAnimationFrame(loop)}
if('serviceWorker'in navigator){window.addEventListener('load',()=>navigator.serviceWorker.register('./sw.js').catch(()=>{}))}
})();