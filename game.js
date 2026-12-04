(() => {
const canvas=document.getElementById('world'),ctx=canvas.getContext('2d');
const $=id=>document.getElementById(id);
let W=0,H=0,dpr=1,started=false,last=0,toastTimer=0;
const world={w:2200,h:1600};
const player={x:1100,y:800,r:13,speed:225,health:100,cash:2500,angle:0};
const gangs=[
 {name:'THE VULTURES',x:900,y:580,color:'#b64c3d',done:false},
 {name:'IRON SAINTS',x:1370,y:590,color:'#bd9a45',done:false},
 {name:'NIGHT CROWS',x:850,y:1050,color:'#6582a4',done:false},
 {name:'RED SERPENTS',x:1430,y:1050,color:'#8b4b79',done:false}
];
const buildings=[],cars=[],decor=[];
for(let x=120;x<world.w-100;x+=230)for(let y=120;y<world.h-100;y+=220){
 if(Math.abs(x-1100)<155||Math.abs(y-800)<120)continue;
 const w=105+Math.random()*65,h=90+Math.random()*70;
 buildings.push({x,y,w,h,c:['#333c42','#3a3937','#303b3a','#42403b'][Math.floor(Math.random()*4)]});
}
for(let i=0;i<35;i++)cars.push({x:180+Math.random()*(world.w-360),y:180+Math.random()*(world.h-360),c:['#a64c3d','#566a80','#b9b5a8','#252b32'][i%4]});
for(let i=0;i<70;i++)decor.push({x:Math.random()*world.w,y:Math.random()*world.h,r:2+Math.random()*4});
let keys={},stick={x:0,y:0},camera={x:0,y:0};
function resize(){dpr=Math.min(devicePixelRatio||1,2);W=innerWidth;H=innerHeight;canvas.width=Math.floor(W*dpr);canvas.height=Math.floor(H*dpr);ctx.setTransform(dpr,0,0,dpr,0,0)}
addEventListener('resize',resize);resize();
function message(t){$('toast').textContent=t;$('toast').style.opacity=1;clearTimeout(toastTimer);toastTimer=setTimeout(()=>$('toast').style.opacity=0,1900)}
function objective(){const next=gangs.find(g=>!g.done);$('mission').textContent=next?`Find ${next.name} and complete a task to earn their respect.`:'All four gangs know your name. The city is open to you.';$('gangProgress').textContent=`GANG REPUTATION ${gangs.filter(g=>g.done).length} / 4`;$('cash').textContent='₦'+player.cash.toLocaleString('en-NG');$('health').textContent='HEALTH '+player.health+'%'}
function save(){localStorage.setItem('afterlife-save',JSON.stringify({player:{cash:player.cash,health:player.health},gangs:gangs.map(g=>g.done)}));message('GAME SAVED ON THIS DEVICE')}
function load(){try{const d=JSON.parse(localStorage.getItem('afterlife-save'));if(d){player.cash=d.player.cash;player.health=d.player.health;d.gangs.forEach((v,i)=>gangs[i].done=!!v)}}catch(e){}}
function interact(){let near=null,dist=85;for(const g of gangs){let d=Math.hypot(g.x-player.x,g.y-player.y);if(d<dist){near=g;dist=d}}if(near){if(!near.done){near.done=true;player.cash+=1500;message(near.name+' RESPECT EARNED · +₦1,500')}else{player.cash+=250;message('SIDE JOB COMPLETE · +₦250')}objective();save()}else message('MOVE CLOSER TO A GANG CONTACT')}
function attack(){player.angle=player.angle||0;message('YOU THROW A PUNCH');}
function start(){if(started)return;started=true;$('startScreen').style.display='none';$('game').hidden=false;load();objective();resize();requestAnimationFrame(loop)}
$('startBtn').onclick=async()=>{try{if(document.documentElement.requestFullscreen)await document.documentElement.requestFullscreen();if(screen.orientation?.lock)await screen.orientation.lock('landscape')}catch(e){}start()};
$('landscapeBtn').onclick=async()=>{try{if(screen.orientation?.lock)await screen.orientation.lock('landscape')}catch(e){}};
$('interactBtn').onclick=interact;$('attackBtn').onclick=attack;$('saveBtn').onclick=save;
addEventListener('keydown',e=>{keys[e.key.toLowerCase()]=true;if(e.key.toLowerCase()==='e')interact();if(e.code==='Space'){e.preventDefault();attack()}});
addEventListener('keyup',e=>keys[e.key.toLowerCase()]=false);
const stickEl=$('stick'),knob=$('stickKnob');let pointer=null,origin={x:0,y:0};
stickEl.addEventListener('pointerdown',e=>{pointer=e.pointerId;stickEl.setPointerCapture(pointer);const r=stickEl.getBoundingClientRect();origin={x:r.left+r.width/2,y:r.top+r.height/2};moveStick(e)});
stickEl.addEventListener('pointermove',e=>{if(pointer===e.pointerId)moveStick(e)});
function moveStick(e){let dx=e.clientX-origin.x,dy=e.clientY-origin.y,len=Math.hypot(dx,dy),max=37;if(len>max){dx=dx/len*max;dy=dy/len*max}stick.x=dx/max;stick.y=dy/max;knob.style.transform=`translate(${dx}px,${dy}px)`}
function resetStick(){pointer=null;stick.x=stick.y=0;knob.style.transform='translate(0,0)'}
stickEl.addEventListener('pointerup',resetStick);stickEl.addEventListener('pointercancel',resetStick);
function draw(){
 ctx.clearRect(0,0,W,H);camera.x=Math.max(0,Math.min(world.w-W,player.x-W/2));camera.y=Math.max(0,Math.min(world.h-H,player.y-H/2));
 ctx.save();ctx.translate(-camera.x,-camera.y);
 ctx.fillStyle='#202923';ctx.fillRect(0,0,world.w,world.h);
 // street grid
 ctx.fillStyle='#171d20';for(let x=0;x<world.w;x+=230)ctx.fillRect(x-38,0,76,world.h);for(let y=0;y<world.h;y+=220)ctx.fillRect(0,y-34,world.w,68);
 ctx.strokeStyle='#bba86b';ctx.lineWidth=2;ctx.setLineDash([18,18]);for(let x=0;x<world.w;x+=230){ctx.beginPath();ctx.moveTo(x,0);ctx.lineTo(x,world.h);ctx.stroke()}for(let y=0;y<world.h;y+=220){ctx.beginPath();ctx.moveTo(0,y);ctx.lineTo(world.w,y);ctx.stroke()}ctx.setLineDash([]);
 for(const d of decor){ctx.fillStyle='#344239';ctx.beginPath();ctx.arc(d.x,d.y,d.r,0,Math.PI*2);ctx.fill()}
 for(const b of buildings){ctx.fillStyle='#0b0e10';ctx.fillRect(b.x+8,b.y+10,b.w,b.h);ctx.fillStyle=b.c;ctx.fillRect(b.x,b.y,b.w,b.h);ctx.fillStyle='#4b5555';ctx.fillRect(b.x+8,b.y+8,b.w-16,7);ctx.fillStyle='#788078';for(let wx=b.x+13;wx<b.x+b.w-8;wx+=24)for(let wy=b.y+25;wy<b.y+b.h-8;wy+=25)ctx.fillRect(wx,wy,9,9)}
 for(const c of cars){ctx.fillStyle='#0b0c0e';ctx.fillRect(c.x-18,c.y-10,39,24);ctx.fillStyle=c.c;ctx.fillRect(c.x-17,c.y-12,34,22);ctx.fillStyle='#9ba9aa';ctx.fillRect(c.x-9,c.y-9,17,7)}
 for(const g of gangs){ctx.fillStyle=g.done?'#78816f':g.color;ctx.beginPath();ctx.arc(g.x,g.y,14,0,Math.PI*2);ctx.fill();ctx.strokeStyle='#fff';ctx.lineWidth=2;ctx.stroke();ctx.fillStyle='#f1e9d6';ctx.font='bold 10px Arial';ctx.textAlign='center';ctx.fillText(g.name,g.x,g.y-23);if(!g.done){ctx.fillStyle='#e0bf65';ctx.fillText('!',g.x,g.y-34)}}
 // player shadow and character
 ctx.fillStyle='#080a0b88';ctx.beginPath();ctx.ellipse(player.x,player.y+10,13,7,0,0,Math.PI*2);ctx.fill();
 ctx.fillStyle='#d8b65c';ctx.beginPath();ctx.arc(player.x,player.y,12,0,Math.PI*2);ctx.fill();ctx.strokeStyle='#fff1c6';ctx.lineWidth=2;ctx.stroke();
 ctx.fillStyle='#111';ctx.beginPath();ctx.arc(player.x+4,player.y-3,3,0,Math.PI*2);ctx.fill();
 ctx.restore();
 // subtle vignette
 const grad=ctx.createRadialGradient(W/2,H/2,Math.min(W,H)*.2,W/2,H/2,Math.max(W,H)*.75);grad.addColorStop(0,'transparent');grad.addColorStop(1,'#0008');ctx.fillStyle=grad;ctx.fillRect(0,0,W,H);
}
function loop(t){if(!started)return;const dt=Math.min((t-last)/1000||0,.04);last=t;let x=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0)+stick.x;let y=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0)+stick.y;let len=Math.hypot(x,y);if(len>1){x/=len;y/=len}player.x=Math.max(20,Math.min(world.w-20,player.x+x*player.speed*dt));player.y=Math.max(20,Math.min(world.h-20,player.y+y*player.speed*dt));if(len>.1)player.angle=Math.atan2(y,x);draw();requestAnimationFrame(loop)}
objective();
})();