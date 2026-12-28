// man.mjs: the man in the dark suit, matched to ../reference/sheet_nobag.png.  ./web.sh man.mjs man 1
import {Model} from './kit.mjs';import {P,k} from './man_base.mjs';import {head} from './man_head.mjs';import {suit} from './man_suit.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1);head(M,Q);suit(M,Q);const I='../reference/sheet_nobag.png',f=P(0,712,180);
M.done({closeups:[{label:'face',at:f,size:.4},{label:'face three quarter',at:f,size:.4,turn:-38},{label:'collar and lapels',at:P(0,700,300),size:.5},{label:'back',at:P(0,770,340),size:.8,turn:180},{label:'left hand',at:P(190,738,450),size:.32},{label:'left hand outside',at:P(190,738,450),size:.32,turn:180},{label:'belt',at:P(0,690,430),size:.5},{label:'shoes',at:P(0,730,735),size:.45,turn:-50}],
 match:[{image:I,crop:[100,105,490,472],k,cx:344.5,ground:760},{image:I,crop:[650,105,160,668],k,cx:733,ground:760,turn:270},{image:I,crop:[885,105,450,475],k,cx:1111,ground:760,turn:180}],backdrop:[.4,.4,.42]});
