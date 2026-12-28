import {Model} from './kit.mjs';import {head} from './man_head.mjs';import {P} from './man_base.mjs';
const M=new Model(process.argv[2]),Q=+(process.argv[3]||1);head(M,Q);const c=P(0,725,178);
M.done({closeups:[{at:P(0,700,192),size:.26,turn:0},{at:P(0,705,192),size:.27,turn:-35},{at:P(0,712,185),size:.27,turn:270},{at:P(0,735,175),size:.3,turn:150}],match:[{image:'../reference/sheet_nobag.png',crop:[285,105,120,140],k:.0028,cx:344.5,ground:760,turn:0},{image:'../reference/sheet_nobag.png',crop:[668,105,120,140],k:.0028,cx:733,ground:760,turn:270}],backdrop:[.42,.4,.36]});
