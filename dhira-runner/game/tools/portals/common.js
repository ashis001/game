const KEY="dhira_runner",IDS=/*IDS*/{};
let tellMute=null,tellHold=null,adOpen=false,away=document.hidden,held=false;
const hush=()=>{try{if(tellMute)tellMute(adOpen||away||held)}catch(e){}};
for(const [n,v] of [["blur",true],["focus",false]])addEventListener(n,()=>{away=v||document.hidden;hush()});
document.addEventListener("visibilitychange",()=>{away=document.hidden;hush()});
const limit=(p,ms)=>Promise.race([p,new Promise((_,no)=>setTimeout(()=>no(Error("late")),ms))]);
const addScript=(src,id)=>new Promise((yes,no)=>{const s=document.createElement("script");s.src=src;if(id)s.id=id;s.onload=yes;s.onerror=()=>no(Error("blocked"));document.head.append(s)});
// One advert. begin() when it really opens, over() when it closes, end() when nothing more will come. An advert that has not opened after 6 s never holds the player back.
const advert=(ask,then)=>{let open=false,done=false;
 const over=()=>{if(open){open=adOpen=false;hush();end()}},end=()=>{if(open){open=adOpen=false;hush()}if(!done){done=true;setTimeout(then,0)}};
 const begin=()=>{open=adOpen=true;hush();if(done&&tellHold)tellHold()};
 setTimeout(()=>{if(!open)end()},6000);try{ask(begin,over,end)}catch(e){end()}};
const link=window.dhira={touch:matchMedia("(pointer:coarse)").matches,play(on){},cheer(){},onMute(f){tellMute=f;hush()},onHold(f){tellHold=f},
 read(){try{return localStorage.getItem(KEY)||""}catch(e){return ""}},keep(s){try{localStorage.setItem(KEY,s)}catch(e){}}};
let progress=p=>{},ready=()=>{};
// The website's own logo or advert can take the keyboard away when it is clicked. Take it back whenever nothing else holds it.
const grab=()=>{const c=document.getElementById("canvas"),a=document.activeElement;if(c&&(!a||a===document.body))c.focus()};
document.addEventListener("focusout",()=>setTimeout(grab,0));addEventListener("focus",()=>setTimeout(grab,0));
addEventListener("keydown",e=>{if(e.target===document.body){grab();document.getElementById("canvas").dispatchEvent(new KeyboardEvent("keydown",e))}},true);
