const {headG}=await import(process.cwd()+'/man_head.mjs');
for(const r of[182,188,194,200,205])console.log(r,[722,726,729,733,738,743].map(s=>{for(let x=46;x>0;x-=.1)if(headG(x,s,r)<0)return x.toFixed(1);}).join(' '));
