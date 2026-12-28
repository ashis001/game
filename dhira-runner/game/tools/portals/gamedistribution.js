let heard=null;
window.GD_OPTIONS={gameId:IDS.gameId,onEvent(e){if(!heard)return;if(e.name==="SDK_GAME_PAUSE")heard.begin();else if(e.name==="SDK_GAME_START")heard.over()}};
const connect=()=>limit(addScript("https://html5.api.gamedistribution.com/main.min.js","gamedistribution-jssdk"),6000).catch(e=>console.log("SDK off"));
dhira.ad=(first,then)=>{if(typeof gdsdk==="undefined"||!gdsdk.showAd){setTimeout(then,0);return}
 advert((begin,over,end)=>{heard={begin,over};const p=gdsdk.showAd();if(p&&p.then)p.then(end,end)},then)};
