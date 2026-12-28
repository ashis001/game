// lantern.mjs: this prop alone at the origin. bash web.sh lantern.mjs lantern 1
import {Model} from './kit.mjs';import {lantern} from './props_parts.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1);lantern(M,Q,[0,0,0]);M.done({closeups:[{label:'lantern',at:[0,0,.12],size:.42,high:.2},{label:'lantern back',at:[0,0,.12],size:.42,turn:180,high:.2},{label:'lantern side',at:[0,0,.12],size:.42,turn:90},{label:'lantern top',at:[0,0,.12],size:.42,turn:30,high:1.2}],backdrop:[.42,.38,.3]});
