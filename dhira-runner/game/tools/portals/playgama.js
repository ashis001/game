// Rules: their script starts before the game, saving only through it, no Esc key, no browser storage.
let b=null,saved="",canSave=false,asked=null;
const connect=async()=>{try{if(!window.bridge)return;await limit(bridge.initialize(),10000);b=bridge;
  try{const v=await limit(b.storage.get([KEY]),5000);if(v[0]!=null)saved=String(v[0]);canSave=true}catch(e){}
  let paused=false;const look=()=>{held=paused||b.platform.isAudioEnabled===false;hush();if(paused&&tellHold)tellHold()};
  b.platform.on(b.EVENT_NAME.AUDIO_STATE_CHANGED,look);b.platform.on(b.EVENT_NAME.PAUSE_STATE_CHANGED,p=>{paused=p;look()});
  b.advertisement.on(b.EVENT_NAME.INTERSTITIAL_STATE_CHANGED,s=>{if(!asked)return;if(s==="opened")asked.begin();else if(s==="closed"||s==="failed")asked.end()});look();
 }catch(e){console.log("Bridge off")}finally{document.body.classList.remove("waiting")}};
progress=p=>{if(b)b.setGameLoadingProgress(p)};ready=()=>{if(b)b.platform.sendMessage("game_ready")};
dhira.read=()=>saved;dhira.keep=s=>{saved=s;if(canSave)b.storage.set(KEY,s).catch(()=>{})};
dhira.ad=(first,then)=>{if(first||!b||!b.advertisement.isInterstitialSupported){setTimeout(then,0);return}
 advert((begin,over,end)=>{asked={begin,end};b.advertisement.showInterstitial("run_over")},then)};
addEventListener("keydown",e=>{if(e.key==="Escape")e.stopImmediatePropagation()},true);
