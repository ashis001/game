const {headG}=await import(process.cwd()+'/man_head.mjs');
for(const[r,w]of[[205,28.8],[210,27.8],[215,25.5],[220,22.7],[225,19],[230,14.3],[233,9.5]]){let m=0;for(let s=686;s<711;s+=1)for(let x=36;x>0;x-=.25)if(headG(x,s,r)<0){m=Math.max(m,x);break;}console.log(r,'sheet',w,'model',m+.6);}
let b=0;for(let r=225;r<245;r+=.25)if([693,696,699].some(s=>headG(0,s,r)<0))b=r;console.log('chin bottom',b);
