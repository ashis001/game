// pouch.mjs: this prop alone at the origin. bash web.sh pouch.mjs pouch 1
import {Model} from './kit.mjs';import {pouch} from './props_parts.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1);pouch(M,Q,[0,0,0]);M.done({closeups:[{label:'pouch',at:[0,0,.12],size:.42,high:.2},{label:'pouch back',at:[0,0,.12],size:.42,turn:180,high:.2},{label:'pouch side',at:[0,0,.12],size:.42,turn:90},{label:'pouch top',at:[0,0,.12],size:.42,turn:30,high:1.2}],backdrop:[.42,.38,.3]});
