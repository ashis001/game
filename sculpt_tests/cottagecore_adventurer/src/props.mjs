// props.mjs: the three props of the sheet, side by side. ./make.sh props.mjs props draft
import {Model} from './kit.mjs';import {all,KL,KC,KP} from './props_parts.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1),x=[-.27,.03,.27];all(M,Q,x.map(v=>[v,0,0]));
const c=(label,i,z,size,turn=0,high)=>({label,at:[x[i],0,z],size,turn,...(high?{high}:{})}),s='../reference/sheet.png';
M.done({closeups:[c('lantern',0,.15,.36,0,.25),c('lantern turned',0,.15,.36,60,.1),c('lantern roof',0,.24,.17,20,.4),c('can',1,.11,.36,0,.3),c('can turned',1,.11,.36,115,.3),c('can back',1,.11,.36,200,.4),c('pouch',2,.09,.26,0,.15),c('pouch turned',2,.09,.26,70,.15),c('pouch back',2,.09,.26,180,.2)],
 match:[{image:s,crop:[836,564,106,164],k:KL,cx:890.5-x[0]/KL,ground:717},{image:s,crop:[958,594,160,130],k:KC,cx:1053-x[1]/KC,ground:712},{image:s,crop:[1154,600,106,118],k:KP,cx:1186-x[2]/KP,ground:712}],backdrop:[.42,.38,.3]});
