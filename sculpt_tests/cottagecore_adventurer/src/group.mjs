// group.mjs: the adventurer with his lantern, watering can and acorn pouch standing beside him. ./make.sh group.mjs group final
import {Model} from './kit.mjs';import {character,strokes} from './adventurer_parts.mjs';import {all} from './props_parts.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1);character(M,Q);all(M,Q,[[-.56,-.12,0],[.6,-.12,0],[.86,-.14,0]]);
M.done({strokes,closeups:[{label:'group',at:[.13,0,.52],size:1.5,high:.12},{label:'group turned',at:[.13,0,.52],size:1.5,turn:-35,high:.25},{label:'props left',at:[-.56,-.12,.16],size:.42,high:.2},{label:'props right',at:[.73,-.12,.13],size:.7,high:.25}],backdrop:[.42,.38,.3]});
