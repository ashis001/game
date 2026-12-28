// adventurer.mjs: the character alone, matched to the sheet. ./make.sh adventurer.mjs adventurer draft
import {Model} from './kit.mjs';import {character,closeups,match,strokes} from './adventurer_parts.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1);character(M,Q);M.done({strokes,closeups,match,backdrop:[.42,.38,.3]});
