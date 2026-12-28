var So="187";var _u=0,fc=1,yu=2;var hs=1,vu=2,Js=3,qi=0,fn=1,xn=2,us=0,Ks=1,Gn=2,pc=3,mc=4,Mu=5;var ds=100,Su=101,bu=102,wu=103,Eu=104,Tu=200,Au=201,Ru=202,Cu=203,gc=204,xc=205,Iu=206,Pu=207,Lu=208,Du=209,Nu=210,Uu=211,Fu=212,Ou=213,Bu=214,qa=0,Ya=1,$a=2,Os=3,Za=4,Ja=5,Ka=6,ja=7,_c=0,ku=1,zu=2,ai=0,yc=1,vc=2,Mc=3,fs=4,Sc=5,bc=6,wc=7;var Ec=300,ps=301,js=302,bo=303,wo=304,Bs=1e3,ii=1001,Qa=1002,qe=1003,Hu=1004;var Xr=1005;var un=1006,Eo=1007;var Ei=1008;var _n=1009,Tc=1010,Ac=1011,Qs=1012,To=1013,Kn=1014,Vn=1015,jn=1016,Ao=1017,Ro=1018,ms=1020,Rc=35902,Cc=35899,Ic=1021,Pc=1022,Qn=1023,vi=1026,Ti=1027,Co=1028,Io=1029,Yi=1030,Po=1031;var Lo=1033,qr=33776,Yr=33777,$r=33778,Zr=33779,Do=35840,No=35841,Uo=35842,Fo=35843,Oo=36196,Bo=37492,ko=37496,zo=37488,Ho=37489,Jr=37490,Go=37491,Vo=37808,Wo=37809,Xo=37810,qo=37811,Yo=37812,$o=37813,Zo=37814,Jo=37815,Ko=37816,jo=37817,Qo=37818,tl=37819,el=37820,nl=37821,il=36492,sl=36494,rl=36495,al=36283,ol=36284,Kr=36285,ll=36286;var wr=2300,to=2301,Wa=2302,sc=2303,rc=2400,ac=2401,oc=2402;var Gu=3200;var cl=0,Vu=1,Ai="",Xe="srgb",Er="srgb-linear",Tr="linear",ue="srgb";var Xa=7680;var Wu=519,Xu=512,qu=513,Yu=514,Lc=515,$u=516,Zu=517,Dc=518,Nc=519,Ju=35044,hl=35048;var Uc="300 es",Fn=2e3,ks=2001;function ip(i){for(let t=i.length-1;t>=0;--t)if(i[t]>=65535)return!0;return!1}function sp(i){return ArrayBuffer.isView(i)&&!(i instanceof DataView)}function Ar(i){return document.createElementNS("http://www.w3.org/1999/xhtml",i)}function Ku(){let i=Ar("canvas");return i.style.display="block",i}var Gh={},zs=null;function Fc(...i){let t="THREE."+i.shift();zs?zs("log",t,...i):console.log(t,...i)}function ju(i){let t=i[0];if(typeof t=="string"&&t.startsWith("TSL:")){let e=i[1];e&&e.isStackTrace?i[0]+=" "+e.getLocation():i[1]='Stack trace not available. Enable "THREE.Node.captureStackTrace" to capture stack traces.'}return i}function Ht(...i){i=ju(i);let t="THREE."+i.shift();if(zs)zs("warn",t,...i);else{let e=i[0];e&&e.isStackTrace?console.warn(e.getError(t)):console.warn(t,...i)}}function Wt(...i){i=ju(i);let t="THREE."+i.shift();if(zs)zs("error",t,...i);else{let e=i[0];e&&e.isStackTrace?console.error(e.getError(t)):console.error(t,...i)}}function Mr(...i){let t=i.join(" ");t in Gh||(Gh[t]=!0,Ht(...i))}function Qu(i,t,e){return new Promise(function(n,s){function r(){switch(i.clientWaitSync(t,i.SYNC_FLUSH_COMMANDS_BIT,0)){case i.WAIT_FAILED:s();break;case i.TIMEOUT_EXPIRED:setTimeout(r,e);break;default:n()}}setTimeout(r,e)})}var td={[qa]:qa,[$a]:Ka,[Za]:Za,[Os]:Ja,[Ya]:Ya,[Ka]:$a,[ja]:ja,[Ja]:Os},si=class{addEventListener(t,e){this._listeners===void 0&&(this._listeners={});let n=this._listeners;n[t]===void 0&&(n[t]=[]),n[t].indexOf(e)===-1&&n[t].push(e)}hasEventListener(t,e){let n=this._listeners;return n===void 0?!1:n[t]!==void 0&&n[t].indexOf(e)!==-1}removeEventListener(t,e){let n=this._listeners;if(n===void 0)return;let s=n[t];if(s!==void 0){let r=s.indexOf(e);r!==-1&&s.splice(r,1)}}dispatchEvent(t){let e=this._listeners;if(e===void 0)return;let n=e[t.type];if(n!==void 0){t.target=this;let s=n.slice(0);for(let r=0,a=s.length;r<a;r++)s[r].call(this,t);t.target=null}}},sn=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],Vh=1234567,Sr=Math.PI/180,Hs=180/Math.PI;function tr(){let i=Math.random()*4294967295|0,t=Math.random()*4294967295|0,e=Math.random()*4294967295|0,n=Math.random()*4294967295|0;return(sn[i&255]+sn[i>>8&255]+sn[i>>16&255]+sn[i>>24&255]+"-"+sn[t&255]+sn[t>>8&255]+"-"+sn[t>>16&15|64]+sn[t>>24&255]+"-"+sn[e&63|128]+sn[e>>8&255]+"-"+sn[e>>16&255]+sn[e>>24&255]+sn[n&255]+sn[n>>8&255]+sn[n>>16&255]+sn[n>>24&255]).toLowerCase()}function se(i,t,e){return Math.max(t,Math.min(e,i))}function Oc(i,t){return(i%t+t)%t}function rp(i,t,e,n,s){return n+(i-t)*(s-n)/(e-t)}function ap(i,t,e){return i!==t?(e-i)/(t-i):0}function br(i,t,e){return(1-e)*i+e*t}function op(i,t,e,n){return br(i,t,1-Math.exp(-e*n))}function lp(i,t=1){return t-Math.abs(Oc(i,t*2)-t)}function cp(i,t,e){return i<=t?0:i>=e?1:(i=(i-t)/(e-t),i*i*(3-2*i))}function hp(i,t,e){return i<=t?0:i>=e?1:(i=(i-t)/(e-t),i*i*i*(i*(i*6-15)+10))}function up(i,t){return i+Math.floor(Math.random()*(t-i+1))}function dp(i,t){return i+Math.random()*(t-i)}function fp(i){return i*(.5-Math.random())}function pp(i){i!==void 0&&(Vh=i);let t=Vh+=1831565813;return t=Math.imul(t^t>>>15,t|1),t^=t+Math.imul(t^t>>>7,t|61),((t^t>>>14)>>>0)/4294967296}function mp(i){return i*Sr}function gp(i){return i*Hs}function xp(i){return i>0&&Number.isInteger(i)&&2**Math.round(Math.log2(i))===i}function _p(i){return Math.pow(2,Math.ceil(Math.log(i)/Math.LN2))}function Bc(i){return Math.pow(2,Math.floor(Math.log(i)/Math.LN2))}function yp(i,t,e,n,s){let r=Math.cos,a=Math.sin,o=r(e/2),l=a(e/2),c=r((t+n)/2),h=a((t+n)/2),d=r((t-n)/2),u=a((t-n)/2),f=r((n-t)/2),m=a((n-t)/2);switch(s){case"XYX":i.set(o*h,l*d,l*u,o*c);break;case"YZY":i.set(l*u,o*h,l*d,o*c);break;case"ZXZ":i.set(l*d,l*u,o*h,o*c);break;case"XZX":i.set(o*h,l*m,l*f,o*c);break;case"YXY":i.set(l*f,o*h,l*m,o*c);break;case"ZYZ":i.set(l*m,l*f,o*h,o*c);break;default:Ht("MathUtils: .setQuaternionFromProperEuler() encountered an unknown order: "+s)}}function kc(i){switch(i.constructor){case Uint32Array:return 4294967295;case Uint16Array:return 65535;case Uint8Array:case Uint8ClampedArray:return 255;case Int32Array:return 2147483647;case Int16Array:return 32767;case Int8Array:return 127;default:return}}function ed(i,t){if(t.constructor===Float32Array)return i;let e=kc(t);if(e===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.max(i/e,-1)}function nd(i,t){if(t.constructor===Float32Array)return i;let e=kc(t);if(e===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.round(i*e)}var In={DEG2RAD:Sr,RAD2DEG:Hs,generateUUID:tr,clamp:se,euclideanModulo:Oc,mapLinear:rp,inverseLerp:ap,lerp:br,damp:op,pingpong:lp,smoothstep:cp,smootherstep:hp,randInt:up,randFloat:dp,randFloatSpread:fp,seededRandom:pp,degToRad:mp,radToDeg:gp,isPowerOfTwo:xp,ceilPowerOfTwo:_p,floorPowerOfTwo:Bc,setQuaternionFromProperEuler:yp,normalize:nd,denormalize:ed},Wc=class Wc{constructor(t=0,e=0){this.x=t,this.y=e}get width(){return this.x}set width(t){this.x=t}get height(){return this.y}set height(t){this.y=t}set(t,e){return this.x=t,this.y=e,this}setScalar(t){return this.x=t,this.y=t,this}setX(t){return this.x=t,this}setY(t){return this.y=t,this}setComponent(t,e){switch(t){case 0:this.x=e;break;case 1:this.y=e;break;default:throw new Error("THREE.Vector2: index is out of range: "+t)}return this}getComponent(t){switch(t){case 0:return this.x;case 1:return this.y;default:throw new Error("THREE.Vector2: index is out of range: "+t)}}clone(){return new this.constructor(this.x,this.y)}copy(t){return this.x=t.x,this.y=t.y,this}add(t){return this.x+=t.x,this.y+=t.y,this}addScalar(t){return this.x+=t,this.y+=t,this}addVectors(t,e){return this.x=t.x+e.x,this.y=t.y+e.y,this}addScaledVector(t,e){return this.x+=t.x*e,this.y+=t.y*e,this}sub(t){return this.x-=t.x,this.y-=t.y,this}subScalar(t){return this.x-=t,this.y-=t,this}subVectors(t,e){return this.x=t.x-e.x,this.y=t.y-e.y,this}multiply(t){return this.x*=t.x,this.y*=t.y,this}multiplyScalar(t){return this.x*=t,this.y*=t,this}divide(t){return this.x/=t.x,this.y/=t.y,this}divideScalar(t){return this.multiplyScalar(1/t)}applyMatrix3(t){let e=this.x,n=this.y,s=t.elements;return this.x=s[0]*e+s[3]*n+s[6],this.y=s[1]*e+s[4]*n+s[7],this}min(t){return this.x=Math.min(this.x,t.x),this.y=Math.min(this.y,t.y),this}max(t){return this.x=Math.max(this.x,t.x),this.y=Math.max(this.y,t.y),this}clamp(t,e){return this.x=se(this.x,t.x,e.x),this.y=se(this.y,t.y,e.y),this}clampScalar(t,e){return this.x=se(this.x,t,e),this.y=se(this.y,t,e),this}clampLength(t,e){let n=this.length();return this.divideScalar(n||1).multiplyScalar(se(n,t,e))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(t){return this.x*t.x+this.y*t.y}cross(t){return this.x*t.y-this.y*t.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(t){let e=Math.sqrt(this.lengthSq()*t.lengthSq());if(e===0)return Math.PI/2;let n=this.dot(t)/e;return Math.acos(se(n,-1,1))}distanceTo(t){return Math.sqrt(this.distanceToSquared(t))}distanceToSquared(t){let e=this.x-t.x,n=this.y-t.y;return e*e+n*n}manhattanDistanceTo(t){return Math.abs(this.x-t.x)+Math.abs(this.y-t.y)}setLength(t){return this.normalize().multiplyScalar(t)}lerp(t,e){return this.x+=(t.x-this.x)*e,this.y+=(t.y-this.y)*e,this}lerpVectors(t,e,n){return this.x=t.x+(e.x-t.x)*n,this.y=t.y+(e.y-t.y)*n,this}equals(t){return t.x===this.x&&t.y===this.y}fromArray(t,e=0){return this.x=t[e],this.y=t[e+1],this}toArray(t=[],e=0){return t[e]=this.x,t[e+1]=this.y,t}fromBufferAttribute(t,e){return this.x=t.getX(e),this.y=t.getY(e),this}rotateAround(t,e){let n=Math.cos(e),s=Math.sin(e),r=this.x-t.x,a=this.y-t.y;return this.x=r*n-a*s+t.x,this.y=r*s+a*n+t.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}};Wc.prototype.isVector2=!0;var Zt=Wc,gn=class{constructor(t=0,e=0,n=0,s=1){this.isQuaternion=!0,this._x=t,this._y=e,this._z=n,this._w=s}static slerpFlat(t,e,n,s,r,a,o){let l=n[s+0],c=n[s+1],h=n[s+2],d=n[s+3],u=r[a+0],f=r[a+1],m=r[a+2],_=r[a+3];if(d!==_||l!==u||c!==f||h!==m){let p=l*u+c*f+h*m+d*_;p<0&&(u=-u,f=-f,m=-m,_=-_,p=-p);let g=1-o;if(p<.9995){let y=Math.acos(p),T=Math.sin(y);g=Math.sin(g*y)/T,o=Math.sin(o*y)/T,l=l*g+u*o,c=c*g+f*o,h=h*g+m*o,d=d*g+_*o}else{l=l*g+u*o,c=c*g+f*o,h=h*g+m*o,d=d*g+_*o;let y=1/Math.sqrt(l*l+c*c+h*h+d*d);l*=y,c*=y,h*=y,d*=y}}t[e]=l,t[e+1]=c,t[e+2]=h,t[e+3]=d}static multiplyQuaternionsFlat(t,e,n,s,r,a){let o=n[s],l=n[s+1],c=n[s+2],h=n[s+3],d=r[a],u=r[a+1],f=r[a+2],m=r[a+3];return t[e]=o*m+h*d+l*f-c*u,t[e+1]=l*m+h*u+c*d-o*f,t[e+2]=c*m+h*f+o*u-l*d,t[e+3]=h*m-o*d-l*u-c*f,t}get x(){return this._x}set x(t){this._x=t,this._onChangeCallback()}get y(){return this._y}set y(t){this._y=t,this._onChangeCallback()}get z(){return this._z}set z(t){this._z=t,this._onChangeCallback()}get w(){return this._w}set w(t){this._w=t,this._onChangeCallback()}set(t,e,n,s){return this._x=t,this._y=e,this._z=n,this._w=s,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(t){return this._x=t.x,this._y=t.y,this._z=t.z,this._w=t.w,this._onChangeCallback(),this}setFromEuler(t,e=!0){let n=t._x,s=t._y,r=t._z,a=t._order,o=Math.cos,l=Math.sin,c=o(n/2),h=o(s/2),d=o(r/2),u=l(n/2),f=l(s/2),m=l(r/2);switch(a){case"XYZ":this._x=u*h*d+c*f*m,this._y=c*f*d-u*h*m,this._z=c*h*m+u*f*d,this._w=c*h*d-u*f*m;break;case"YXZ":this._x=u*h*d+c*f*m,this._y=c*f*d-u*h*m,this._z=c*h*m-u*f*d,this._w=c*h*d+u*f*m;break;case"ZXY":this._x=u*h*d-c*f*m,this._y=c*f*d+u*h*m,this._z=c*h*m+u*f*d,this._w=c*h*d-u*f*m;break;case"ZYX":this._x=u*h*d-c*f*m,this._y=c*f*d+u*h*m,this._z=c*h*m-u*f*d,this._w=c*h*d+u*f*m;break;case"YZX":this._x=u*h*d+c*f*m,this._y=c*f*d+u*h*m,this._z=c*h*m-u*f*d,this._w=c*h*d-u*f*m;break;case"XZY":this._x=u*h*d-c*f*m,this._y=c*f*d-u*h*m,this._z=c*h*m+u*f*d,this._w=c*h*d+u*f*m;break;default:Ht("Quaternion: .setFromEuler() encountered an unknown order: "+a)}return e===!0&&this._onChangeCallback(),this}setFromAxisAngle(t,e){let n=e/2,s=Math.sin(n);return this._x=t.x*s,this._y=t.y*s,this._z=t.z*s,this._w=Math.cos(n),this._onChangeCallback(),this}setFromRotationMatrix(t){let e=t.elements,n=e[0],s=e[4],r=e[8],a=e[1],o=e[5],l=e[9],c=e[2],h=e[6],d=e[10],u=n+o+d;if(u>0){let f=.5/Math.sqrt(u+1);this._w=.25/f,this._x=(h-l)*f,this._y=(r-c)*f,this._z=(a-s)*f}else if(n>o&&n>d){let f=2*Math.sqrt(1+n-o-d);this._w=(h-l)/f,this._x=.25*f,this._y=(s+a)/f,this._z=(r+c)/f}else if(o>d){let f=2*Math.sqrt(1+o-n-d);this._w=(r-c)/f,this._x=(s+a)/f,this._y=.25*f,this._z=(l+h)/f}else{let f=2*Math.sqrt(1+d-n-o);this._w=(a-s)/f,this._x=(r+c)/f,this._y=(l+h)/f,this._z=.25*f}return this._onChangeCallback(),this}setFromUnitVectors(t,e){let n=t.dot(e)+1;return n<1e-8?(n=0,Math.abs(t.x)>Math.abs(t.z)?(this._x=-t.y,this._y=t.x,this._z=0,this._w=n):(this._x=0,this._y=-t.z,this._z=t.y,this._w=n)):(this._x=t.y*e.z-t.z*e.y,this._y=t.z*e.x-t.x*e.z,this._z=t.x*e.y-t.y*e.x,this._w=n),this.normalize()}angleTo(t){return 2*Math.acos(Math.abs(se(this.dot(t),-1,1)))}rotateTowards(t,e){let n=this.angleTo(t);if(n===0)return this;let s=Math.min(1,e/n);return this.slerp(t,s),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(t){return this._x*t._x+this._y*t._y+this._z*t._z+this._w*t._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let t=this.length();return t===0?(this._x=0,this._y=0,this._z=0,this._w=1):(t=1/t,this._x=this._x*t,this._y=this._y*t,this._z=this._z*t,this._w=this._w*t),this._onChangeCallback(),this}multiply(t){return this.multiplyQuaternions(this,t)}premultiply(t){return this.multiplyQuaternions(t,this)}multiplyQuaternions(t,e){let n=t._x,s=t._y,r=t._z,a=t._w,o=e._x,l=e._y,c=e._z,h=e._w;return this._x=n*h+a*o+s*c-r*l,this._y=s*h+a*l+r*o-n*c,this._z=r*h+a*c+n*l-s*o,this._w=a*h-n*o-s*l-r*c,this._onChangeCallback(),this}slerp(t,e){let n=t._x,s=t._y,r=t._z,a=t._w,o=this.dot(t);o<0&&(n=-n,s=-s,r=-r,a=-a,o=-o);let l=1-e;if(o<.9995){let c=Math.acos(o),h=Math.sin(c);l=Math.sin(l*c)/h,e=Math.sin(e*c)/h,this._x=this._x*l+n*e,this._y=this._y*l+s*e,this._z=this._z*l+r*e,this._w=this._w*l+a*e,this._onChangeCallback()}else this._x=this._x*l+n*e,this._y=this._y*l+s*e,this._z=this._z*l+r*e,this._w=this._w*l+a*e,this.normalize();return this}slerpQuaternions(t,e,n){return this.copy(t).slerp(e,n)}random(){let t=2*Math.PI*Math.random(),e=2*Math.PI*Math.random(),n=Math.random(),s=Math.sqrt(1-n),r=Math.sqrt(n);return this.set(s*Math.sin(t),s*Math.cos(t),r*Math.sin(e),r*Math.cos(e))}equals(t){return t._x===this._x&&t._y===this._y&&t._z===this._z&&t._w===this._w}fromArray(t,e=0){return this._x=t[e],this._y=t[e+1],this._z=t[e+2],this._w=t[e+3],this._onChangeCallback(),this}toArray(t=[],e=0){return t[e]=this._x,t[e+1]=this._y,t[e+2]=this._z,t[e+3]=this._w,t}fromBufferAttribute(t,e){return this._x=t.getX(e),this._y=t.getY(e),this._z=t.getZ(e),this._w=t.getW(e),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(t){return this._onChangeCallback=t,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}},Xc=class Xc{constructor(t=0,e=0,n=0){this.x=t,this.y=e,this.z=n}set(t,e,n){return n===void 0&&(n=this.z),this.x=t,this.y=e,this.z=n,this}setScalar(t){return this.x=t,this.y=t,this.z=t,this}setX(t){return this.x=t,this}setY(t){return this.y=t,this}setZ(t){return this.z=t,this}setComponent(t,e){switch(t){case 0:this.x=e;break;case 1:this.y=e;break;case 2:this.z=e;break;default:throw new Error("THREE.Vector3: index is out of range: "+t)}return this}getComponent(t){switch(t){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("THREE.Vector3: index is out of range: "+t)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(t){return this.x=t.x,this.y=t.y,this.z=t.z,this}add(t){return this.x+=t.x,this.y+=t.y,this.z+=t.z,this}addScalar(t){return this.x+=t,this.y+=t,this.z+=t,this}addVectors(t,e){return this.x=t.x+e.x,this.y=t.y+e.y,this.z=t.z+e.z,this}addScaledVector(t,e){return this.x+=t.x*e,this.y+=t.y*e,this.z+=t.z*e,this}sub(t){return this.x-=t.x,this.y-=t.y,this.z-=t.z,this}subScalar(t){return this.x-=t,this.y-=t,this.z-=t,this}subVectors(t,e){return this.x=t.x-e.x,this.y=t.y-e.y,this.z=t.z-e.z,this}multiply(t){return this.x*=t.x,this.y*=t.y,this.z*=t.z,this}multiplyScalar(t){return this.x*=t,this.y*=t,this.z*=t,this}multiplyVectors(t,e){return this.x=t.x*e.x,this.y=t.y*e.y,this.z=t.z*e.z,this}applyEuler(t){return this.applyQuaternion(Wh.setFromEuler(t))}applyAxisAngle(t,e){return this.applyQuaternion(Wh.setFromAxisAngle(t,e))}applyMatrix3(t){let e=this.x,n=this.y,s=this.z,r=t.elements;return this.x=r[0]*e+r[3]*n+r[6]*s,this.y=r[1]*e+r[4]*n+r[7]*s,this.z=r[2]*e+r[5]*n+r[8]*s,this}applyNormalMatrix(t){return this.applyMatrix3(t).normalize()}applyMatrix4(t){let e=this.x,n=this.y,s=this.z,r=t.elements,a=1/(r[3]*e+r[7]*n+r[11]*s+r[15]);return this.x=(r[0]*e+r[4]*n+r[8]*s+r[12])*a,this.y=(r[1]*e+r[5]*n+r[9]*s+r[13])*a,this.z=(r[2]*e+r[6]*n+r[10]*s+r[14])*a,this}applyQuaternion(t){let e=this.x,n=this.y,s=this.z,r=t.x,a=t.y,o=t.z,l=t.w,c=2*(a*s-o*n),h=2*(o*e-r*s),d=2*(r*n-a*e);return this.x=e+l*c+a*d-o*h,this.y=n+l*h+o*c-r*d,this.z=s+l*d+r*h-a*c,this}project(t){return this.applyMatrix4(t.matrixWorldInverse).applyMatrix4(t.projectionMatrix)}unproject(t){return this.applyMatrix4(t.projectionMatrixInverse).applyMatrix4(t.matrixWorld)}transformDirection(t){let e=this.x,n=this.y,s=this.z,r=t.elements;return this.x=r[0]*e+r[4]*n+r[8]*s,this.y=r[1]*e+r[5]*n+r[9]*s,this.z=r[2]*e+r[6]*n+r[10]*s,this.normalize()}divide(t){return this.x/=t.x,this.y/=t.y,this.z/=t.z,this}divideScalar(t){return this.multiplyScalar(1/t)}min(t){return this.x=Math.min(this.x,t.x),this.y=Math.min(this.y,t.y),this.z=Math.min(this.z,t.z),this}max(t){return this.x=Math.max(this.x,t.x),this.y=Math.max(this.y,t.y),this.z=Math.max(this.z,t.z),this}clamp(t,e){return this.x=se(this.x,t.x,e.x),this.y=se(this.y,t.y,e.y),this.z=se(this.z,t.z,e.z),this}clampScalar(t,e){return this.x=se(this.x,t,e),this.y=se(this.y,t,e),this.z=se(this.z,t,e),this}clampLength(t,e){let n=this.length();return this.divideScalar(n||1).multiplyScalar(se(n,t,e))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(t){return this.x*t.x+this.y*t.y+this.z*t.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(t){return this.normalize().multiplyScalar(t)}lerp(t,e){return this.x+=(t.x-this.x)*e,this.y+=(t.y-this.y)*e,this.z+=(t.z-this.z)*e,this}lerpVectors(t,e,n){return this.x=t.x+(e.x-t.x)*n,this.y=t.y+(e.y-t.y)*n,this.z=t.z+(e.z-t.z)*n,this}cross(t){return this.crossVectors(this,t)}crossVectors(t,e){let n=t.x,s=t.y,r=t.z,a=e.x,o=e.y,l=e.z;return this.x=s*l-r*o,this.y=r*a-n*l,this.z=n*o-s*a,this}projectOnVector(t){let e=t.lengthSq();if(e===0)return this.set(0,0,0);let n=t.dot(this)/e;return this.copy(t).multiplyScalar(n)}projectOnPlane(t){return Bl.copy(this).projectOnVector(t),this.sub(Bl)}reflect(t){return this.sub(Bl.copy(t).multiplyScalar(2*this.dot(t)))}angleTo(t){let e=Math.sqrt(this.lengthSq()*t.lengthSq());if(e===0)return Math.PI/2;let n=this.dot(t)/e;return Math.acos(se(n,-1,1))}distanceTo(t){return Math.sqrt(this.distanceToSquared(t))}distanceToSquared(t){let e=this.x-t.x,n=this.y-t.y,s=this.z-t.z;return e*e+n*n+s*s}manhattanDistanceTo(t){return Math.abs(this.x-t.x)+Math.abs(this.y-t.y)+Math.abs(this.z-t.z)}setFromSpherical(t){return this.setFromSphericalCoords(t.radius,t.phi,t.theta)}setFromSphericalCoords(t,e,n){let s=Math.sin(e)*t;return this.x=s*Math.sin(n),this.y=Math.cos(e)*t,this.z=s*Math.cos(n),this}setFromCylindrical(t){return this.setFromCylindricalCoords(t.radius,t.theta,t.y)}setFromCylindricalCoords(t,e,n){return this.x=t*Math.sin(e),this.y=n,this.z=t*Math.cos(e),this}setFromMatrixPosition(t){let e=t.elements;return this.x=e[12],this.y=e[13],this.z=e[14],this}setFromMatrixScale(t){let e=this.setFromMatrixColumn(t,0).length(),n=this.setFromMatrixColumn(t,1).length(),s=this.setFromMatrixColumn(t,2).length();return this.x=e,this.y=n,this.z=s,this}setFromMatrixColumn(t,e){return this.fromArray(t.elements,e*4)}setFromMatrix3Column(t,e){return this.fromArray(t.elements,e*3)}setFromEuler(t){return this.x=t._x,this.y=t._y,this.z=t._z,this}setFromColor(t){return this.x=t.r,this.y=t.g,this.z=t.b,this}equals(t){return t.x===this.x&&t.y===this.y&&t.z===this.z}fromArray(t,e=0){return this.x=t[e],this.y=t[e+1],this.z=t[e+2],this}toArray(t=[],e=0){return t[e]=this.x,t[e+1]=this.y,t[e+2]=this.z,t}fromBufferAttribute(t,e){return this.x=t.getX(e),this.y=t.getY(e),this.z=t.getZ(e),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){let t=Math.random()*Math.PI*2,e=Math.random()*2-1,n=Math.sqrt(1-e*e);return this.x=n*Math.cos(t),this.y=e,this.z=n*Math.sin(t),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}};Xc.prototype.isVector3=!0;var O=Xc,Bl=new O,Wh=new gn,qc=class qc{constructor(t,e,n,s,r,a,o,l,c){this.elements=[1,0,0,0,1,0,0,0,1],t!==void 0&&this.set(t,e,n,s,r,a,o,l,c)}set(t,e,n,s,r,a,o,l,c){let h=this.elements;return h[0]=t,h[1]=s,h[2]=o,h[3]=e,h[4]=r,h[5]=l,h[6]=n,h[7]=a,h[8]=c,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(t){let e=this.elements,n=t.elements;return e[0]=n[0],e[1]=n[1],e[2]=n[2],e[3]=n[3],e[4]=n[4],e[5]=n[5],e[6]=n[6],e[7]=n[7],e[8]=n[8],this}extractBasis(t,e,n){return t.setFromMatrix3Column(this,0),e.setFromMatrix3Column(this,1),n.setFromMatrix3Column(this,2),this}setFromMatrix4(t){let e=t.elements;return this.set(e[0],e[4],e[8],e[1],e[5],e[9],e[2],e[6],e[10]),this}multiply(t){return this.multiplyMatrices(this,t)}premultiply(t){return this.multiplyMatrices(t,this)}multiplyMatrices(t,e){let n=t.elements,s=e.elements,r=this.elements,a=n[0],o=n[3],l=n[6],c=n[1],h=n[4],d=n[7],u=n[2],f=n[5],m=n[8],_=s[0],p=s[3],g=s[6],y=s[1],T=s[4],M=s[7],w=s[2],E=s[5],x=s[8];return r[0]=a*_+o*y+l*w,r[3]=a*p+o*T+l*E,r[6]=a*g+o*M+l*x,r[1]=c*_+h*y+d*w,r[4]=c*p+h*T+d*E,r[7]=c*g+h*M+d*x,r[2]=u*_+f*y+m*w,r[5]=u*p+f*T+m*E,r[8]=u*g+f*M+m*x,this}multiplyScalar(t){let e=this.elements;return e[0]*=t,e[3]*=t,e[6]*=t,e[1]*=t,e[4]*=t,e[7]*=t,e[2]*=t,e[5]*=t,e[8]*=t,this}determinant(){let t=this.elements,e=t[0],n=t[1],s=t[2],r=t[3],a=t[4],o=t[5],l=t[6],c=t[7],h=t[8];return e*a*h-e*o*c-n*r*h+n*o*l+s*r*c-s*a*l}invert(){let t=this.elements,e=t[0],n=t[1],s=t[2],r=t[3],a=t[4],o=t[5],l=t[6],c=t[7],h=t[8],d=h*a-o*c,u=o*l-h*r,f=c*r-a*l,m=e*d+n*u+s*f;if(m===0)return this.set(0,0,0,0,0,0,0,0,0);let _=1/m;return t[0]=d*_,t[1]=(s*c-h*n)*_,t[2]=(o*n-s*a)*_,t[3]=u*_,t[4]=(h*e-s*l)*_,t[5]=(s*r-o*e)*_,t[6]=f*_,t[7]=(n*l-c*e)*_,t[8]=(a*e-n*r)*_,this}transpose(){let t,e=this.elements;return t=e[1],e[1]=e[3],e[3]=t,t=e[2],e[2]=e[6],e[6]=t,t=e[5],e[5]=e[7],e[7]=t,this}getNormalMatrix(t){return this.setFromMatrix4(t).invert().transpose()}transposeIntoArray(t){let e=this.elements;return t[0]=e[0],t[1]=e[3],t[2]=e[6],t[3]=e[1],t[4]=e[4],t[5]=e[7],t[6]=e[2],t[7]=e[5],t[8]=e[8],this}setUvTransform(t,e,n,s,r,a,o){let l=Math.cos(r),c=Math.sin(r);return this.set(n*l,n*c,-n*(l*a+c*o)+a+t,-s*c,s*l,-s*(-c*a+l*o)+o+e,0,0,1),this}scale(t,e){return Mr("Matrix3: .scale() is deprecated. Use .makeScale() instead."),this.premultiply(kl.makeScale(t,e)),this}rotate(t){return Mr("Matrix3: .rotate() is deprecated. Use .makeRotation() instead."),this.premultiply(kl.makeRotation(-t)),this}translate(t,e){return Mr("Matrix3: .translate() is deprecated. Use .makeTranslation() instead."),this.premultiply(kl.makeTranslation(t,e)),this}makeTranslation(t,e){return t.isVector2?this.set(1,0,t.x,0,1,t.y,0,0,1):this.set(1,0,t,0,1,e,0,0,1),this}makeRotation(t){let e=Math.cos(t),n=Math.sin(t);return this.set(e,-n,0,n,e,0,0,0,1),this}makeScale(t,e){return this.set(t,0,0,0,e,0,0,0,1),this}equals(t){let e=this.elements,n=t.elements;for(let s=0;s<9;s++)if(e[s]!==n[s])return!1;return!0}fromArray(t,e=0){for(let n=0;n<9;n++)this.elements[n]=t[n+e];return this}toArray(t=[],e=0){let n=this.elements;return t[e]=n[0],t[e+1]=n[1],t[e+2]=n[2],t[e+3]=n[3],t[e+4]=n[4],t[e+5]=n[5],t[e+6]=n[6],t[e+7]=n[7],t[e+8]=n[8],t}clone(){return new this.constructor().fromArray(this.elements)}};qc.prototype.isMatrix3=!0;var Yt=qc,kl=new Yt,Xh=new Yt().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),qh=new Yt().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function vp(){let i={enabled:!0,workingColorSpace:Er,spaces:{},convert:function(s,r,a){return this.enabled===!1||r===a||!r||!a||(this.spaces[r].transfer===ue&&(s.r=yi(s.r),s.g=yi(s.g),s.b=yi(s.b)),this.spaces[r].primaries!==this.spaces[a].primaries&&(s.applyMatrix3(this.spaces[r].toXYZ),s.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===ue&&(s.r=Fs(s.r),s.g=Fs(s.g),s.b=Fs(s.b))),s},workingToColorSpace:function(s,r){return this.convert(s,this.workingColorSpace,r)},colorSpaceToWorking:function(s,r){return this.convert(s,r,this.workingColorSpace)},getPrimaries:function(s){return this.spaces[s].primaries},getTransfer:function(s){return s===Ai?Tr:this.spaces[s].transfer},getToneMappingMode:function(s){return this.spaces[s].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(s,r=this.workingColorSpace){return s.fromArray(this.spaces[r].luminanceCoefficients)},define:function(s){Object.assign(this.spaces,s)},_getMatrix:function(s,r,a){return s.copy(this.spaces[a].fromXYZ).multiply(this.spaces[r].toXYZ)},_getDrawingBufferColorSpace:function(s){return this.spaces[s].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(s=this.workingColorSpace){return this.spaces[s].workingColorSpaceConfig.unpackColorSpace}},t=[.64,.33,.3,.6,.15,.06],e=[.2126,.7152,.0722],n=[.3127,.329];return i.define({[Er]:{primaries:t,whitePoint:n,transfer:Tr,toXYZ:Xh,fromXYZ:qh,luminanceCoefficients:e,workingColorSpaceConfig:{unpackColorSpace:Xe},outputColorSpaceConfig:{drawingBufferColorSpace:Xe}},[Xe]:{primaries:t,whitePoint:n,transfer:ue,toXYZ:Xh,fromXYZ:qh,luminanceCoefficients:e,outputColorSpaceConfig:{drawingBufferColorSpace:Xe}}}),i}var ie=vp();function yi(i){return i<.04045?i*.0773993808:Math.pow(i*.9478672986+.0521327014,2.4)}function Fs(i){return i<.0031308?i*12.92:1.055*Math.pow(i,.41666)-.055}var Ss,eo=class{static getDataURL(t,e="image/png"){if(/^data:/i.test(t.src)||typeof HTMLCanvasElement>"u")return t.src;let n;if(t instanceof HTMLCanvasElement)n=t;else{Ss===void 0&&(Ss=Ar("canvas")),Ss.width=t.width,Ss.height=t.height;let s=Ss.getContext("2d");t instanceof ImageData?s.putImageData(t,0,0):s.drawImage(t,0,0,t.width,t.height),n=Ss}return n.toDataURL(e)}static sRGBToLinear(t){if(typeof HTMLImageElement<"u"&&t instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&t instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&t instanceof ImageBitmap){let e=Ar("canvas");e.width=t.width,e.height=t.height;let n=e.getContext("2d");n.drawImage(t,0,0,t.width,t.height);let s=n.getImageData(0,0,t.width,t.height),r=s.data;for(let a=0;a<r.length;a++)r[a]=yi(r[a]/255)*255;return n.putImageData(s,0,0),e}else if(t.data){let e=t.data.slice(0);for(let n=0;n<e.length;n++)e instanceof Uint8Array||e instanceof Uint8ClampedArray?e[n]=Math.floor(yi(e[n]/255)*255):e[n]=yi(e[n]);return{data:e,width:t.width,height:t.height}}else return Ht("ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),t}},Mp=0,Gs=class{constructor(t=null){this.isTextureSource=!0,Object.defineProperty(this,"id",{value:Mp++}),this.uuid=tr(),this.data=t,this.dataReady=!0,this.version=0}getSize(t){let e=this.data;return typeof HTMLVideoElement<"u"&&e instanceof HTMLVideoElement?t.set(e.videoWidth,e.videoHeight,0):typeof VideoFrame<"u"&&e instanceof VideoFrame?t.set(e.displayWidth,e.displayHeight,0):e!==null?t.set(e.width||0,e.height||0,e.depth||0):t.set(0,0,0),t}set needsUpdate(t){t===!0&&this.version++}toJSON(t){let e=t===void 0||typeof t=="string";if(!e&&t.images[this.uuid]!==void 0)return t.images[this.uuid];let n={uuid:this.uuid,url:""},s=this.data;if(s!==null){let r;if(Array.isArray(s)){r=[];for(let a=0,o=s.length;a<o;a++)s[a].isDataTexture?r.push(zl(s[a].image)):r.push(zl(s[a]))}else r=zl(s);n.url=r}return e||(t.images[this.uuid]=n),n}};function zl(i){return typeof HTMLImageElement<"u"&&i instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&i instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&i instanceof ImageBitmap?eo.getDataURL(i):i.data?{data:Array.from(i.data),width:i.width,height:i.height,type:i.data.constructor.name}:(Ht("Texture: Unable to serialize Texture."),{})}var Sp=0,Hl=new O,dn=class i extends si{constructor(t=i.DEFAULT_IMAGE,e=i.DEFAULT_MAPPING,n=ii,s=ii,r=un,a=Ei,o=Qn,l=_n,c=i.DEFAULT_ANISOTROPY,h=Ai){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:Sp++}),this.uuid=tr(),this.name="",this.source=new Gs(t),this.mipmaps=[],this.mapping=e,this.channel=0,this.wrapS=n,this.wrapT=s,this.magFilter=r,this.minFilter=a,this.anisotropy=c,this.format=o,this.internalFormat=null,this.type=l,this.offset=new Zt(0,0),this.repeat=new Zt(1,1),this.center=new Zt(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new Yt,this.generateMipmaps=!0,this.mipmapsAutoUpdate=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=h,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(t&&t.depth&&t.depth>1),this.pmremVersion=0,this.isPMREMTexture=!1,this.normalized=!1}get width(){return this.source.getSize(Hl).x}get height(){return this.source.getSize(Hl).y}get depth(){return this.source.getSize(Hl).z}get image(){return this.source.data}set image(t){this.source.data=t}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(t,e){this.updateRanges.push({start:t,count:e})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(t){return this.name=t.name,this.source=t.source,this.mipmaps=t.mipmaps.slice(0),this.mapping=t.mapping,this.channel=t.channel,this.wrapS=t.wrapS,this.wrapT=t.wrapT,this.magFilter=t.magFilter,this.minFilter=t.minFilter,this.anisotropy=t.anisotropy,this.format=t.format,this.internalFormat=t.internalFormat,this.type=t.type,this.normalized=t.normalized,this.offset.copy(t.offset),this.repeat.copy(t.repeat),this.center.copy(t.center),this.rotation=t.rotation,this.matrixAutoUpdate=t.matrixAutoUpdate,this.matrix.copy(t.matrix),this.generateMipmaps=t.generateMipmaps,this.mipmapsAutoUpdate=t.mipmapsAutoUpdate,this.premultiplyAlpha=t.premultiplyAlpha,this.flipY=t.flipY,this.unpackAlignment=t.unpackAlignment,this.colorSpace=t.colorSpace,this.renderTarget=t.renderTarget,this.isRenderTargetTexture=t.isRenderTargetTexture,this.isPMREMTexture=t.isPMREMTexture,this.isArrayTexture=t.isArrayTexture,this.userData=JSON.parse(JSON.stringify(t.userData)),this.needsUpdate=!0,this}setValues(t){for(let e in t){let n=t[e];if(n===void 0){Ht(`Texture.setValues(): parameter '${e}' has value of undefined.`);continue}let s=this[e];if(s===void 0){Ht(`Texture.setValues(): property '${e}' does not exist.`);continue}s&&n&&s.isVector2&&n.isVector2||s&&n&&s.isVector3&&n.isVector3||s&&n&&s.isMatrix3&&n.isMatrix3?s.copy(n):this[e]=n}}toJSON(t){let e=t===void 0||typeof t=="string";if(!e&&t.textures[this.uuid]!==void 0)return t.textures[this.uuid];let n={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(t).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,normalized:this.normalized,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,mipmapsAutoUpdate:this.mipmapsAutoUpdate,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(n.userData=this.userData),e||(t.textures[this.uuid]=n),n}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(t){if(this.mapping!==Ec)return t;if(t.applyMatrix3(this.matrix),t.x<0||t.x>1)switch(this.wrapS){case Bs:t.x=t.x-Math.floor(t.x);break;case ii:t.x=t.x<0?0:1;break;case Qa:Math.abs(Math.floor(t.x)%2)===1?t.x=Math.ceil(t.x)-t.x:t.x=t.x-Math.floor(t.x);break}if(t.y<0||t.y>1)switch(this.wrapT){case Bs:t.y=t.y-Math.floor(t.y);break;case ii:t.y=t.y<0?0:1;break;case Qa:Math.abs(Math.floor(t.y)%2)===1?t.y=Math.ceil(t.y)-t.y:t.y=t.y-Math.floor(t.y);break}return this.flipY&&(t.y=1-t.y),t}set needsUpdate(t){t===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(t){t===!0&&this.pmremVersion++}};dn.DEFAULT_IMAGE=null;dn.DEFAULT_MAPPING=Ec;dn.DEFAULT_ANISOTROPY=1;var Yc=class Yc{constructor(t=0,e=0,n=0,s=1){this.x=t,this.y=e,this.z=n,this.w=s}get width(){return this.z}set width(t){this.z=t}get height(){return this.w}set height(t){this.w=t}set(t,e,n,s){return this.x=t,this.y=e,this.z=n,this.w=s,this}setScalar(t){return this.x=t,this.y=t,this.z=t,this.w=t,this}setX(t){return this.x=t,this}setY(t){return this.y=t,this}setZ(t){return this.z=t,this}setW(t){return this.w=t,this}setComponent(t,e){switch(t){case 0:this.x=e;break;case 1:this.y=e;break;case 2:this.z=e;break;case 3:this.w=e;break;default:throw new Error("THREE.Vector4: index is out of range: "+t)}return this}getComponent(t){switch(t){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("THREE.Vector4: index is out of range: "+t)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(t){return this.x=t.x,this.y=t.y,this.z=t.z,this.w=t.w!==void 0?t.w:1,this}add(t){return this.x+=t.x,this.y+=t.y,this.z+=t.z,this.w+=t.w,this}addScalar(t){return this.x+=t,this.y+=t,this.z+=t,this.w+=t,this}addVectors(t,e){return this.x=t.x+e.x,this.y=t.y+e.y,this.z=t.z+e.z,this.w=t.w+e.w,this}addScaledVector(t,e){return this.x+=t.x*e,this.y+=t.y*e,this.z+=t.z*e,this.w+=t.w*e,this}sub(t){return this.x-=t.x,this.y-=t.y,this.z-=t.z,this.w-=t.w,this}subScalar(t){return this.x-=t,this.y-=t,this.z-=t,this.w-=t,this}subVectors(t,e){return this.x=t.x-e.x,this.y=t.y-e.y,this.z=t.z-e.z,this.w=t.w-e.w,this}multiply(t){return this.x*=t.x,this.y*=t.y,this.z*=t.z,this.w*=t.w,this}multiplyScalar(t){return this.x*=t,this.y*=t,this.z*=t,this.w*=t,this}applyMatrix4(t){let e=this.x,n=this.y,s=this.z,r=this.w,a=t.elements;return this.x=a[0]*e+a[4]*n+a[8]*s+a[12]*r,this.y=a[1]*e+a[5]*n+a[9]*s+a[13]*r,this.z=a[2]*e+a[6]*n+a[10]*s+a[14]*r,this.w=a[3]*e+a[7]*n+a[11]*s+a[15]*r,this}divide(t){return this.x/=t.x,this.y/=t.y,this.z/=t.z,this.w/=t.w,this}divideScalar(t){return this.multiplyScalar(1/t)}setAxisAngleFromQuaternion(t){this.w=2*Math.acos(t.w);let e=Math.sqrt(1-t.w*t.w);return e<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=t.x/e,this.y=t.y/e,this.z=t.z/e),this}setAxisAngleFromRotationMatrix(t){let e,n,s,r,l=t.elements,c=l[0],h=l[4],d=l[8],u=l[1],f=l[5],m=l[9],_=l[2],p=l[6],g=l[10];if(Math.abs(h-u)<.01&&Math.abs(d-_)<.01&&Math.abs(m-p)<.01){if(Math.abs(h+u)<.1&&Math.abs(d+_)<.1&&Math.abs(m+p)<.1&&Math.abs(c+f+g-3)<.1)return this.set(1,0,0,0),this;e=Math.PI;let T=(c+1)/2,M=(f+1)/2,w=(g+1)/2,E=(h+u)/4,x=(d+_)/4,b=(m+p)/4;return T>M&&T>w?T<.01?(n=0,s=.707106781,r=.707106781):(n=Math.sqrt(T),s=E/n,r=x/n):M>w?M<.01?(n=.707106781,s=0,r=.707106781):(s=Math.sqrt(M),n=E/s,r=b/s):w<.01?(n=.707106781,s=.707106781,r=0):(r=Math.sqrt(w),n=x/r,s=b/r),this.set(n,s,r,e),this}let y=Math.sqrt((p-m)*(p-m)+(d-_)*(d-_)+(u-h)*(u-h));return Math.abs(y)<.001&&(y=1),this.x=(p-m)/y,this.y=(d-_)/y,this.z=(u-h)/y,this.w=Math.acos((c+f+g-1)/2),this}setFromMatrixPosition(t){let e=t.elements;return this.x=e[12],this.y=e[13],this.z=e[14],this.w=e[15],this}min(t){return this.x=Math.min(this.x,t.x),this.y=Math.min(this.y,t.y),this.z=Math.min(this.z,t.z),this.w=Math.min(this.w,t.w),this}max(t){return this.x=Math.max(this.x,t.x),this.y=Math.max(this.y,t.y),this.z=Math.max(this.z,t.z),this.w=Math.max(this.w,t.w),this}clamp(t,e){return this.x=se(this.x,t.x,e.x),this.y=se(this.y,t.y,e.y),this.z=se(this.z,t.z,e.z),this.w=se(this.w,t.w,e.w),this}clampScalar(t,e){return this.x=se(this.x,t,e),this.y=se(this.y,t,e),this.z=se(this.z,t,e),this.w=se(this.w,t,e),this}clampLength(t,e){let n=this.length();return this.divideScalar(n||1).multiplyScalar(se(n,t,e))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(t){return this.x*t.x+this.y*t.y+this.z*t.z+this.w*t.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(t){return this.normalize().multiplyScalar(t)}lerp(t,e){return this.x+=(t.x-this.x)*e,this.y+=(t.y-this.y)*e,this.z+=(t.z-this.z)*e,this.w+=(t.w-this.w)*e,this}lerpVectors(t,e,n){return this.x=t.x+(e.x-t.x)*n,this.y=t.y+(e.y-t.y)*n,this.z=t.z+(e.z-t.z)*n,this.w=t.w+(e.w-t.w)*n,this}equals(t){return t.x===this.x&&t.y===this.y&&t.z===this.z&&t.w===this.w}fromArray(t,e=0){return this.x=t[e],this.y=t[e+1],this.z=t[e+2],this.w=t[e+3],this}toArray(t=[],e=0){return t[e]=this.x,t[e+1]=this.y,t[e+2]=this.z,t[e+3]=this.w,t}fromBufferAttribute(t,e){return this.x=t.getX(e),this.y=t.getY(e),this.z=t.getZ(e),this.w=t.getW(e),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}};Yc.prototype.isVector4=!0;var Ee=Yc,no=class extends si{constructor(t=1,e=1,n={}){super(),n=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:un,depthBuffer:!0,stencilBuffer:!1,resolveColorBuffer:!0,resolveDepthBuffer:!0,resolveStencilBuffer:!0,storeMultisampledColorBuffer:!0,storeMultisampledDepthBuffer:!0,storeMultisampledStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1,useArrayDepthTexture:!1},n),this.isRenderTarget=!0,this.width=t,this.height=e,this.depth=n.depth,this.scissor=new Ee(0,0,t,e),this.scissorTest=!1,this.viewport=new Ee(0,0,t,e),this.textures=[];let s=n.count;for(let r=0;r<s;r++)this.textures[r]=new dn({width:t,height:e,depth:n.depth}),this.textures[r].isRenderTargetTexture=!0,this.textures[r].renderTarget=this;this._setTextureOptions(n),this.depthBuffer=n.depthBuffer,this.stencilBuffer=n.stencilBuffer,this.resolveColorBuffer=n.resolveColorBuffer,this.resolveDepthBuffer=n.resolveDepthBuffer,this.resolveStencilBuffer=n.resolveStencilBuffer,this.storeMultisampledColorBuffer=n.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=n.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=n.storeMultisampledStencilBuffer,this._depthTexture=null,this.depthTexture=n.depthTexture,this.samples=n.samples,this.multiview=n.multiview,this.useArrayDepthTexture=n.useArrayDepthTexture}_setTextureOptions(t={}){let e={minFilter:un,generateMipmaps:!1,flipY:!1,internalFormat:null};t.mapping!==void 0&&(e.mapping=t.mapping),t.wrapS!==void 0&&(e.wrapS=t.wrapS),t.wrapT!==void 0&&(e.wrapT=t.wrapT),t.wrapR!==void 0&&(e.wrapR=t.wrapR),t.magFilter!==void 0&&(e.magFilter=t.magFilter),t.minFilter!==void 0&&(e.minFilter=t.minFilter),t.format!==void 0&&(e.format=t.format),t.type!==void 0&&(e.type=t.type),t.anisotropy!==void 0&&(e.anisotropy=t.anisotropy),t.colorSpace!==void 0&&(e.colorSpace=t.colorSpace),t.flipY!==void 0&&(e.flipY=t.flipY),t.generateMipmaps!==void 0&&(e.generateMipmaps=t.generateMipmaps),t.mipmapsAutoUpdate!==void 0&&(e.mipmapsAutoUpdate=t.mipmapsAutoUpdate),t.internalFormat!==void 0&&(e.internalFormat=t.internalFormat);for(let n=0;n<this.textures.length;n++)this.textures[n].setValues(e)}get texture(){return this.textures[0]}set texture(t){this.textures[0]=t}set depthTexture(t){this._depthTexture!==null&&this._depthTexture.renderTarget===this&&(this._depthTexture.renderTarget=null),t!==null&&t.renderTarget===null&&(t.renderTarget=this),this._depthTexture=t}get depthTexture(){return this._depthTexture}setSize(t,e,n=1){if(this.width!==t||this.height!==e||this.depth!==n){this.width=t,this.height=e,this.depth=n;for(let s=0,r=this.textures.length;s<r;s++)this.textures[s].image.width=t,this.textures[s].image.height=e,this.textures[s].image.depth=n,this.textures[s].isData3DTexture!==!0&&(this.textures[s].isArrayTexture=this.textures[s].image.depth>1);this.dispose()}this.viewport.set(0,0,t,e),this.scissor.set(0,0,t,e)}clone(){return new this.constructor().copy(this)}copy(t){this.width=t.width,this.height=t.height,this.depth=t.depth,this.scissor.copy(t.scissor),this.scissorTest=t.scissorTest,this.viewport.copy(t.viewport),this.textures.length=0;for(let e=0,n=t.textures.length;e<n;e++){this.textures[e]=t.textures[e].clone(),this.textures[e].isRenderTargetTexture=!0,this.textures[e].renderTarget=this;let s=Object.assign({},t.textures[e].image);this.textures[e].source=new Gs(s)}if(this.depthBuffer=t.depthBuffer,this.stencilBuffer=t.stencilBuffer,this.resolveColorBuffer=t.resolveColorBuffer,this.resolveDepthBuffer=t.resolveDepthBuffer,this.resolveStencilBuffer=t.resolveStencilBuffer,this.storeMultisampledColorBuffer=t.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=t.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=t.storeMultisampledStencilBuffer,t.depthTexture!==null)if(t.depthTexture.renderTarget===t){let e=t.depthTexture.clone();e.renderTarget=null,this.depthTexture=e}else this.depthTexture=t.depthTexture;else this.depthTexture=null;return this.samples=t.samples,this.multiview=t.multiview,this.useArrayDepthTexture=t.useArrayDepthTexture,this}dispose(){this.dispatchEvent({type:"dispose"})}},An=class extends no{constructor(t=1,e=1,n={}){super(t,e,n),this.isWebGLRenderTarget=!0}},Rr=class extends dn{constructor(t=null,e=1,n=1,s=1){super(null),this.isDataArrayTexture=!0,this.image={data:t,width:e,height:n,depth:s},this.magFilter=qe,this.minFilter=qe,this.wrapR=ii,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}copy(t){return super.copy(t),this.wrapR=t.wrapR,this}addLayerUpdate(t){this.layerUpdates.add(t)}clearLayerUpdates(){this.layerUpdates.clear()}};var io=class extends dn{constructor(t=null,e=1,n=1,s=1){super(null),this.isData3DTexture=!0,this.image={data:t,width:e,height:n,depth:s},this.magFilter=qe,this.minFilter=qe,this.wrapR=ii,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}copy(t){return super.copy(t),this.wrapR=t.wrapR,this}};var Mo=class Mo{constructor(t,e,n,s,r,a,o,l,c,h,d,u,f,m,_,p){this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],t!==void 0&&this.set(t,e,n,s,r,a,o,l,c,h,d,u,f,m,_,p)}set(t,e,n,s,r,a,o,l,c,h,d,u,f,m,_,p){let g=this.elements;return g[0]=t,g[4]=e,g[8]=n,g[12]=s,g[1]=r,g[5]=a,g[9]=o,g[13]=l,g[2]=c,g[6]=h,g[10]=d,g[14]=u,g[3]=f,g[7]=m,g[11]=_,g[15]=p,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new Mo().fromArray(this.elements)}copy(t){let e=this.elements,n=t.elements;return e[0]=n[0],e[1]=n[1],e[2]=n[2],e[3]=n[3],e[4]=n[4],e[5]=n[5],e[6]=n[6],e[7]=n[7],e[8]=n[8],e[9]=n[9],e[10]=n[10],e[11]=n[11],e[12]=n[12],e[13]=n[13],e[14]=n[14],e[15]=n[15],this}copyPosition(t){let e=this.elements,n=t.elements;return e[12]=n[12],e[13]=n[13],e[14]=n[14],this}setFromMatrix3(t){let e=t.elements;return this.set(e[0],e[3],e[6],0,e[1],e[4],e[7],0,e[2],e[5],e[8],0,0,0,0,1),this}extractBasis(t,e,n){return this.determinantAffine()===0?(t.set(1,0,0),e.set(0,1,0),n.set(0,0,1),this):(t.setFromMatrixColumn(this,0),e.setFromMatrixColumn(this,1),n.setFromMatrixColumn(this,2),this)}makeBasis(t,e,n){return this.set(t.x,e.x,n.x,0,t.y,e.y,n.y,0,t.z,e.z,n.z,0,0,0,0,1),this}extractRotation(t){if(t.determinantAffine()===0)return this.identity();let e=this.elements,n=t.elements,s=1/bs.setFromMatrixColumn(t,0).length(),r=1/bs.setFromMatrixColumn(t,1).length(),a=1/bs.setFromMatrixColumn(t,2).length();return e[0]=n[0]*s,e[1]=n[1]*s,e[2]=n[2]*s,e[3]=0,e[4]=n[4]*r,e[5]=n[5]*r,e[6]=n[6]*r,e[7]=0,e[8]=n[8]*a,e[9]=n[9]*a,e[10]=n[10]*a,e[11]=0,e[12]=0,e[13]=0,e[14]=0,e[15]=1,this}makeRotationFromEuler(t){let e=this.elements,n=t.x,s=t.y,r=t.z,a=Math.cos(n),o=Math.sin(n),l=Math.cos(s),c=Math.sin(s),h=Math.cos(r),d=Math.sin(r);if(t.order==="XYZ"){let u=a*h,f=a*d,m=o*h,_=o*d;e[0]=l*h,e[4]=-l*d,e[8]=c,e[1]=f+m*c,e[5]=u-_*c,e[9]=-o*l,e[2]=_-u*c,e[6]=m+f*c,e[10]=a*l}else if(t.order==="YXZ"){let u=l*h,f=l*d,m=c*h,_=c*d;e[0]=u+_*o,e[4]=m*o-f,e[8]=a*c,e[1]=a*d,e[5]=a*h,e[9]=-o,e[2]=f*o-m,e[6]=_+u*o,e[10]=a*l}else if(t.order==="ZXY"){let u=l*h,f=l*d,m=c*h,_=c*d;e[0]=u-_*o,e[4]=-a*d,e[8]=m+f*o,e[1]=f+m*o,e[5]=a*h,e[9]=_-u*o,e[2]=-a*c,e[6]=o,e[10]=a*l}else if(t.order==="ZYX"){let u=a*h,f=a*d,m=o*h,_=o*d;e[0]=l*h,e[4]=m*c-f,e[8]=u*c+_,e[1]=l*d,e[5]=_*c+u,e[9]=f*c-m,e[2]=-c,e[6]=o*l,e[10]=a*l}else if(t.order==="YZX"){let u=a*l,f=a*c,m=o*l,_=o*c;e[0]=l*h,e[4]=_-u*d,e[8]=m*d+f,e[1]=d,e[5]=a*h,e[9]=-o*h,e[2]=-c*h,e[6]=f*d+m,e[10]=u-_*d}else if(t.order==="XZY"){let u=a*l,f=a*c,m=o*l,_=o*c;e[0]=l*h,e[4]=-d,e[8]=c*h,e[1]=u*d+_,e[5]=a*h,e[9]=f*d-m,e[2]=m*d-f,e[6]=o*h,e[10]=_*d+u}return e[3]=0,e[7]=0,e[11]=0,e[12]=0,e[13]=0,e[14]=0,e[15]=1,this}makeRotationFromQuaternion(t){return this.compose(bp,t,wp)}lookAt(t,e,n){let s=this.elements;return wn.subVectors(t,e),wn.lengthSq()===0&&(wn.z=1),wn.normalize(),Ni.crossVectors(n,wn),Ni.lengthSq()===0&&(Math.abs(n.z)===1?wn.x+=1e-4:wn.z+=1e-4,wn.normalize(),Ni.crossVectors(n,wn)),Ni.normalize(),Ma.crossVectors(wn,Ni),s[0]=Ni.x,s[4]=Ma.x,s[8]=wn.x,s[1]=Ni.y,s[5]=Ma.y,s[9]=wn.y,s[2]=Ni.z,s[6]=Ma.z,s[10]=wn.z,this}multiply(t){return this.multiplyMatrices(this,t)}premultiply(t){return this.multiplyMatrices(t,this)}multiplyMatrices(t,e){let n=t.elements,s=e.elements,r=this.elements,a=n[0],o=n[4],l=n[8],c=n[12],h=n[1],d=n[5],u=n[9],f=n[13],m=n[2],_=n[6],p=n[10],g=n[14],y=n[3],T=n[7],M=n[11],w=n[15],E=s[0],x=s[4],b=s[8],P=s[12],C=s[1],D=s[5],N=s[9],V=s[13],L=s[2],X=s[6],Z=s[10],W=s[14],at=s[3],$=s[7],et=s[11],rt=s[15];return r[0]=a*E+o*C+l*L+c*at,r[4]=a*x+o*D+l*X+c*$,r[8]=a*b+o*N+l*Z+c*et,r[12]=a*P+o*V+l*W+c*rt,r[1]=h*E+d*C+u*L+f*at,r[5]=h*x+d*D+u*X+f*$,r[9]=h*b+d*N+u*Z+f*et,r[13]=h*P+d*V+u*W+f*rt,r[2]=m*E+_*C+p*L+g*at,r[6]=m*x+_*D+p*X+g*$,r[10]=m*b+_*N+p*Z+g*et,r[14]=m*P+_*V+p*W+g*rt,r[3]=y*E+T*C+M*L+w*at,r[7]=y*x+T*D+M*X+w*$,r[11]=y*b+T*N+M*Z+w*et,r[15]=y*P+T*V+M*W+w*rt,this}multiplyScalar(t){let e=this.elements;return e[0]*=t,e[4]*=t,e[8]*=t,e[12]*=t,e[1]*=t,e[5]*=t,e[9]*=t,e[13]*=t,e[2]*=t,e[6]*=t,e[10]*=t,e[14]*=t,e[3]*=t,e[7]*=t,e[11]*=t,e[15]*=t,this}determinant(){let t=this.elements,e=t[0],n=t[4],s=t[8],r=t[12],a=t[1],o=t[5],l=t[9],c=t[13],h=t[2],d=t[6],u=t[10],f=t[14],m=t[3],_=t[7],p=t[11],g=t[15],y=l*f-c*u,T=o*f-c*d,M=o*u-l*d,w=a*f-c*h,E=a*u-l*h,x=a*d-o*h;return e*(_*y-p*T+g*M)-n*(m*y-p*w+g*E)+s*(m*T-_*w+g*x)-r*(m*M-_*E+p*x)}determinantAffine(){let t=this.elements,e=t[0],n=t[4],s=t[8],r=t[1],a=t[5],o=t[9],l=t[2],c=t[6],h=t[10];return e*(a*h-o*c)-n*(r*h-o*l)+s*(r*c-a*l)}transpose(){let t=this.elements,e;return e=t[1],t[1]=t[4],t[4]=e,e=t[2],t[2]=t[8],t[8]=e,e=t[6],t[6]=t[9],t[9]=e,e=t[3],t[3]=t[12],t[12]=e,e=t[7],t[7]=t[13],t[13]=e,e=t[11],t[11]=t[14],t[14]=e,this}setPosition(t,e,n){let s=this.elements;return t.isVector3?(s[12]=t.x,s[13]=t.y,s[14]=t.z):(s[12]=t,s[13]=e,s[14]=n),this}invert(){let t=this.elements,e=t[0],n=t[1],s=t[2],r=t[3],a=t[4],o=t[5],l=t[6],c=t[7],h=t[8],d=t[9],u=t[10],f=t[11],m=t[12],_=t[13],p=t[14],g=t[15],y=e*o-n*a,T=e*l-s*a,M=e*c-r*a,w=n*l-s*o,E=n*c-r*o,x=s*c-r*l,b=h*_-d*m,P=h*p-u*m,C=h*g-f*m,D=d*p-u*_,N=d*g-f*_,V=u*g-f*p,L=y*V-T*N+M*D+w*C-E*P+x*b;if(L===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);let X=1/L;return t[0]=(o*V-l*N+c*D)*X,t[1]=(s*N-n*V-r*D)*X,t[2]=(_*x-p*E+g*w)*X,t[3]=(u*E-d*x-f*w)*X,t[4]=(l*C-a*V-c*P)*X,t[5]=(e*V-s*C+r*P)*X,t[6]=(p*M-m*x-g*T)*X,t[7]=(h*x-u*M+f*T)*X,t[8]=(a*N-o*C+c*b)*X,t[9]=(n*C-e*N-r*b)*X,t[10]=(m*E-_*M+g*y)*X,t[11]=(d*M-h*E-f*y)*X,t[12]=(o*P-a*D-l*b)*X,t[13]=(e*D-n*P+s*b)*X,t[14]=(_*T-m*w-p*y)*X,t[15]=(h*w-d*T+u*y)*X,this}scale(t){let e=this.elements,n=t.x,s=t.y,r=t.z;return e[0]*=n,e[4]*=s,e[8]*=r,e[1]*=n,e[5]*=s,e[9]*=r,e[2]*=n,e[6]*=s,e[10]*=r,e[3]*=n,e[7]*=s,e[11]*=r,this}getMaxScaleOnAxis(){let t=this.elements,e=t[0]*t[0]+t[1]*t[1]+t[2]*t[2],n=t[4]*t[4]+t[5]*t[5]+t[6]*t[6],s=t[8]*t[8]+t[9]*t[9]+t[10]*t[10];return Math.sqrt(Math.max(e,n,s))}makeTranslation(t,e,n){return t.isVector3?this.set(1,0,0,t.x,0,1,0,t.y,0,0,1,t.z,0,0,0,1):this.set(1,0,0,t,0,1,0,e,0,0,1,n,0,0,0,1),this}makeRotationX(t){let e=Math.cos(t),n=Math.sin(t);return this.set(1,0,0,0,0,e,-n,0,0,n,e,0,0,0,0,1),this}makeRotationY(t){let e=Math.cos(t),n=Math.sin(t);return this.set(e,0,n,0,0,1,0,0,-n,0,e,0,0,0,0,1),this}makeRotationZ(t){let e=Math.cos(t),n=Math.sin(t);return this.set(e,-n,0,0,n,e,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(t,e){let n=Math.cos(e),s=Math.sin(e),r=1-n,a=t.x,o=t.y,l=t.z,c=r*a,h=r*o;return this.set(c*a+n,c*o-s*l,c*l+s*o,0,c*o+s*l,h*o+n,h*l-s*a,0,c*l-s*o,h*l+s*a,r*l*l+n,0,0,0,0,1),this}makeScale(t,e,n){return this.set(t,0,0,0,0,e,0,0,0,0,n,0,0,0,0,1),this}makeShear(t,e,n,s,r,a){return this.set(1,n,r,0,t,1,a,0,e,s,1,0,0,0,0,1),this}compose(t,e,n){let s=this.elements,r=e._x,a=e._y,o=e._z,l=e._w,c=r+r,h=a+a,d=o+o,u=r*c,f=r*h,m=r*d,_=a*h,p=a*d,g=o*d,y=l*c,T=l*h,M=l*d,w=n.x,E=n.y,x=n.z;return s[0]=(1-(_+g))*w,s[1]=(f+M)*w,s[2]=(m-T)*w,s[3]=0,s[4]=(f-M)*E,s[5]=(1-(u+g))*E,s[6]=(p+y)*E,s[7]=0,s[8]=(m+T)*x,s[9]=(p-y)*x,s[10]=(1-(u+_))*x,s[11]=0,s[12]=t.x,s[13]=t.y,s[14]=t.z,s[15]=1,this}decompose(t,e,n){let s=this.elements;t.x=s[12],t.y=s[13],t.z=s[14];let r=this.determinantAffine();if(r===0)return n.set(1,1,1),e.identity(),this;let a=bs.set(s[0],s[1],s[2]).length(),o=bs.set(s[4],s[5],s[6]).length(),l=bs.set(s[8],s[9],s[10]).length();r<0&&(a=-a),Yn.copy(this);let c=1/a,h=1/o,d=1/l;return Yn.elements[0]*=c,Yn.elements[1]*=c,Yn.elements[2]*=c,Yn.elements[4]*=h,Yn.elements[5]*=h,Yn.elements[6]*=h,Yn.elements[8]*=d,Yn.elements[9]*=d,Yn.elements[10]*=d,e.setFromRotationMatrix(Yn),n.x=a,n.y=o,n.z=l,this}makePerspective(t,e,n,s,r,a,o=Fn,l=!1){let c=this.elements,h=2*r/(e-t),d=2*r/(n-s),u=(e+t)/(e-t),f=(n+s)/(n-s),m,_;if(l)m=r/(a-r),_=a*r/(a-r);else if(o===Fn)m=-(a+r)/(a-r),_=-2*a*r/(a-r);else if(o===ks)m=-a/(a-r),_=-a*r/(a-r);else throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);return c[0]=h,c[4]=0,c[8]=u,c[12]=0,c[1]=0,c[5]=d,c[9]=f,c[13]=0,c[2]=0,c[6]=0,c[10]=m,c[14]=_,c[3]=0,c[7]=0,c[11]=-1,c[15]=0,this}makeOrthographic(t,e,n,s,r,a,o=Fn,l=!1){let c=this.elements,h=2/(e-t),d=2/(n-s),u=-(e+t)/(e-t),f=-(n+s)/(n-s),m,_;if(l)m=1/(a-r),_=a/(a-r);else if(o===Fn)m=-2/(a-r),_=-(a+r)/(a-r);else if(o===ks)m=-1/(a-r),_=-r/(a-r);else throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);return c[0]=h,c[4]=0,c[8]=0,c[12]=u,c[1]=0,c[5]=d,c[9]=0,c[13]=f,c[2]=0,c[6]=0,c[10]=m,c[14]=_,c[3]=0,c[7]=0,c[11]=0,c[15]=1,this}equals(t){let e=this.elements,n=t.elements;for(let s=0;s<16;s++)if(e[s]!==n[s])return!1;return!0}fromArray(t,e=0){for(let n=0;n<16;n++)this.elements[n]=t[n+e];return this}toArray(t=[],e=0){let n=this.elements;return t[e]=n[0],t[e+1]=n[1],t[e+2]=n[2],t[e+3]=n[3],t[e+4]=n[4],t[e+5]=n[5],t[e+6]=n[6],t[e+7]=n[7],t[e+8]=n[8],t[e+9]=n[9],t[e+10]=n[10],t[e+11]=n[11],t[e+12]=n[12],t[e+13]=n[13],t[e+14]=n[14],t[e+15]=n[15],t}};Mo.prototype.isMatrix4=!0;var ae=Mo,bs=new O,Yn=new ae,bp=new O(0,0,0),wp=new O(1,1,1),Ni=new O,Ma=new O,wn=new O,Yh=new ae,$h=new gn,Jn=class i{constructor(t=0,e=0,n=0,s=i.DEFAULT_ORDER){this.isEuler=!0,this._x=t,this._y=e,this._z=n,this._order=s}get x(){return this._x}set x(t){this._x=t,this._onChangeCallback()}get y(){return this._y}set y(t){this._y=t,this._onChangeCallback()}get z(){return this._z}set z(t){this._z=t,this._onChangeCallback()}get order(){return this._order}set order(t){this._order=t,this._onChangeCallback()}set(t,e,n,s=this._order){return this._x=t,this._y=e,this._z=n,this._order=s,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(t){return this._x=t._x,this._y=t._y,this._z=t._z,this._order=t._order,this._onChangeCallback(),this}setFromRotationMatrix(t,e=this._order,n=!0){let s=t.elements,r=s[0],a=s[4],o=s[8],l=s[1],c=s[5],h=s[9],d=s[2],u=s[6],f=s[10];switch(e){case"XYZ":this._y=Math.asin(se(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-h,f),this._z=Math.atan2(-a,r)):(this._x=Math.atan2(u,c),this._z=0);break;case"YXZ":this._x=Math.asin(-se(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(o,f),this._z=Math.atan2(l,c)):(this._y=Math.atan2(-d,r),this._z=0);break;case"ZXY":this._x=Math.asin(se(u,-1,1)),Math.abs(u)<.9999999?(this._y=Math.atan2(-d,f),this._z=Math.atan2(-a,c)):(this._y=0,this._z=Math.atan2(l,r));break;case"ZYX":this._y=Math.asin(-se(d,-1,1)),Math.abs(d)<.9999999?(this._x=Math.atan2(u,f),this._z=Math.atan2(l,r)):(this._x=0,this._z=Math.atan2(-a,c));break;case"YZX":this._z=Math.asin(se(l,-1,1)),Math.abs(l)<.9999999?(this._x=Math.atan2(-h,c),this._y=Math.atan2(-d,r)):(this._x=0,this._y=Math.atan2(o,f));break;case"XZY":this._z=Math.asin(-se(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(u,c),this._y=Math.atan2(o,r)):(this._x=Math.atan2(-h,f),this._y=0);break;default:Ht("Euler: .setFromRotationMatrix() encountered an unknown order: "+e)}return this._order=e,n===!0&&this._onChangeCallback(),this}setFromQuaternion(t,e,n){return Yh.makeRotationFromQuaternion(t),this.setFromRotationMatrix(Yh,e,n)}setFromVector3(t,e=this._order){return this.set(t.x,t.y,t.z,e)}reorder(t){return $h.setFromEuler(this),this.setFromQuaternion($h,t)}equals(t){return t._x===this._x&&t._y===this._y&&t._z===this._z&&t._order===this._order}fromArray(t){return this._x=t[0],this._y=t[1],this._z=t[2],t[3]!==void 0&&(this._order=t[3]),this._onChangeCallback(),this}toArray(t=[],e=0){return t[e]=this._x,t[e+1]=this._y,t[e+2]=this._z,t[e+3]=this._order,t}_onChange(t){return this._onChangeCallback=t,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}};Jn.DEFAULT_ORDER="XYZ";var Vs=class{constructor(){this.mask=1}set(t){this.mask=(1<<t|0)>>>0}enable(t){this.mask|=1<<t|0}enableAll(){this.mask=-1}toggle(t){this.mask^=1<<t|0}disable(t){this.mask&=~(1<<t|0)}disableAll(){this.mask=0}test(t){return(this.mask&t.mask)!==0}isEnabled(t){return(this.mask&(1<<t|0))!==0}},Ep=0,Zh=new O,ws=new gn,pi=new ae,Sa=new O,mr=new O,Tp=new O,Ap=new gn,Jh=new O(1,0,0),Kh=new O(0,1,0),jh=new O(0,0,1),Qh={type:"added"},Rp={type:"removed"},Es={type:"childadded",child:null},Gl={type:"childremoved",child:null},Ke=class i extends si{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:Ep++}),this.uuid=tr(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=i.DEFAULT_UP.clone();let t=new O,e=new Jn,n=new gn,s=new O(1,1,1);function r(){n.setFromEuler(e,!1)}function a(){e.setFromQuaternion(n,void 0,!1)}e._onChange(r),n._onChange(a),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:t},rotation:{configurable:!0,enumerable:!0,value:e},quaternion:{configurable:!0,enumerable:!0,value:n},scale:{configurable:!0,enumerable:!0,value:s},modelViewMatrix:{value:new ae},normalMatrix:{value:new Yt}}),this.matrix=new ae,this.matrixWorld=new ae,this.matrixAutoUpdate=i.DEFAULT_MATRIX_AUTO_UPDATE,this.matrixWorldAutoUpdate=i.DEFAULT_MATRIX_WORLD_AUTO_UPDATE,this.matrixWorldNeedsUpdate=!1,this.layers=new Vs,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.static=!1,this.userData={},this.pivot=null}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(t){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(t),this.matrix.decompose(this.position,this.quaternion,this.scale),this.pivot!==null&&this.position.copy(this.pivot).applyMatrix4(this.matrix).sub(this.pivot)}applyQuaternion(t){return this.quaternion.premultiply(t),this}setRotationFromAxisAngle(t,e){this.quaternion.setFromAxisAngle(t,e)}setRotationFromEuler(t){this.quaternion.setFromEuler(t,!0)}setRotationFromMatrix(t){this.quaternion.setFromRotationMatrix(t)}setRotationFromQuaternion(t){this.quaternion.copy(t)}rotateOnAxis(t,e){return ws.setFromAxisAngle(t,e),this.quaternion.multiply(ws),this}rotateOnWorldAxis(t,e){return ws.setFromAxisAngle(t,e),this.quaternion.premultiply(ws),this}rotateX(t){return this.rotateOnAxis(Jh,t)}rotateY(t){return this.rotateOnAxis(Kh,t)}rotateZ(t){return this.rotateOnAxis(jh,t)}translateOnAxis(t,e){return Zh.copy(t).applyQuaternion(this.quaternion),this.position.add(Zh.multiplyScalar(e)),this}translateX(t){return this.translateOnAxis(Jh,t)}translateY(t){return this.translateOnAxis(Kh,t)}translateZ(t){return this.translateOnAxis(jh,t)}localToWorld(t){return this.updateWorldMatrix(!0,!1),t.applyMatrix4(this.matrixWorld)}worldToLocal(t){return this.updateWorldMatrix(!0,!1),t.applyMatrix4(pi.copy(this.matrixWorld).invert())}lookAt(t,e,n){t.isVector3?Sa.copy(t):Sa.set(t,e,n);let s=this.parent;this.updateWorldMatrix(!0,!1),mr.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?pi.lookAt(mr,Sa,this.up):pi.lookAt(Sa,mr,this.up),this.quaternion.setFromRotationMatrix(pi),s&&(pi.extractRotation(s.matrixWorld),ws.setFromRotationMatrix(pi),this.quaternion.premultiply(ws.invert()))}add(t){if(arguments.length>1){for(let e=0;e<arguments.length;e++)this.add(arguments[e]);return this}return t===this?(Wt("Object3D.add: object can't be added as a child of itself.",t),this):(t&&t.isObject3D?(t.removeFromParent(),t.parent=this,this.children.push(t),t.dispatchEvent(Qh),Es.child=t,this.dispatchEvent(Es),Es.child=null):Wt("Object3D.add: object not an instance of THREE.Object3D.",t),this)}remove(t){if(arguments.length>1){for(let n=0;n<arguments.length;n++)this.remove(arguments[n]);return this}let e=this.children.indexOf(t);return e!==-1&&(t.parent=null,this.children.splice(e,1),t.dispatchEvent(Rp),Gl.child=t,this.dispatchEvent(Gl),Gl.child=null),this}removeFromParent(){let t=this.parent;return t!==null&&t.remove(this),this}clear(){return this.remove(...this.children)}attach(t){return this.updateWorldMatrix(!0,!1),pi.copy(this.matrixWorld).invert(),t.parent!==null&&(t.parent.updateWorldMatrix(!0,!1),pi.multiply(t.parent.matrixWorld)),t.applyMatrix4(pi),t.removeFromParent(),t.parent=this,this.children.push(t),t.updateWorldMatrix(!1,!0),t.dispatchEvent(Qh),Es.child=t,this.dispatchEvent(Es),Es.child=null,this}getObjectById(t){return this.getObjectByProperty("id",t)}getObjectByName(t){return this.getObjectByProperty("name",t)}getObjectByProperty(t,e){if(this[t]===e)return this;for(let n=0,s=this.children.length;n<s;n++){let a=this.children[n].getObjectByProperty(t,e);if(a!==void 0)return a}}getObjectsByProperty(t,e,n=[]){this[t]===e&&n.push(this);let s=this.children;for(let r=0,a=s.length;r<a;r++)s[r].getObjectsByProperty(t,e,n);return n}getWorldPosition(t){return this.updateWorldMatrix(!0,!1),t.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(t){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(mr,t,Tp),t}getWorldScale(t){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(mr,Ap,t),t}getWorldDirection(t){this.updateWorldMatrix(!0,!1);let e=this.matrixWorld.elements;return t.set(e[8],e[9],e[10]).normalize()}raycast(){}intersectsFrustum(){return!0}traverse(t){t(this);let e=this.children;for(let n=0,s=e.length;n<s;n++)e[n].traverse(t)}traverseVisible(t){if(this.visible===!1)return;t(this);let e=this.children;for(let n=0,s=e.length;n<s;n++)e[n].traverseVisible(t)}traverseAncestors(t){let e=this.parent;e!==null&&(t(e),e.traverseAncestors(t))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale);let t=this.pivot;if(t!==null){let e=t.x,n=t.y,s=t.z,r=this.matrix.elements;r[12]+=e-r[0]*e-r[4]*n-r[8]*s,r[13]+=n-r[1]*e-r[5]*n-r[9]*s,r[14]+=s-r[2]*e-r[6]*n-r[10]*s}this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(t){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||t)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,t=!0);let e=this.children;for(let n=0,s=e.length;n<s;n++)e[n].updateMatrixWorld(t)}updateWorldMatrix(t,e,n=!1){let s=this.parent;if(t===!0&&s!==null&&s.updateWorldMatrix(!0,!1),this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||n)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,n=!0),e===!0){let r=this.children;for(let a=0,o=r.length;a<o;a++)r[a].updateWorldMatrix(!1,!0,n)}}toJSON(t){let e=t===void 0||typeof t=="string",n={};e&&(t={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},n.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});let s={};s.uuid=this.uuid,s.type=this.type,s.name=this.name,s.castShadow=this.castShadow,s.receiveShadow=this.receiveShadow,s.visible=this.visible,s.frustumCulled=this.frustumCulled,s.renderOrder=this.renderOrder,s.static=this.static,s.matrixAutoUpdate=this.matrixAutoUpdate,Object.keys(this.userData).length>0&&(s.userData=this.userData),s.layers=this.layers.mask,s.matrix=this.matrix.toArray(),s.up=this.up.toArray(),this.pivot!==null&&(s.pivot=this.pivot.toArray()),this.morphTargetDictionary!==void 0&&(s.morphTargetDictionary=Object.assign({},this.morphTargetDictionary)),this.morphTargetInfluences!==void 0&&(s.morphTargetInfluences=this.morphTargetInfluences.slice()),this.isInstancedMesh&&(s.type="InstancedMesh",s.count=this.count,s.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(s.instanceColor=this.instanceColor.toJSON())),this.isBatchedMesh&&(s.type="BatchedMesh",s.perObjectFrustumCulled=this.perObjectFrustumCulled,s.sortObjects=this.sortObjects,s.drawRanges=this._drawRanges,s.reservedRanges=this._reservedRanges,s.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),s.instanceInfo=this._instanceInfo.map(o=>({...o})),s.availableInstanceIds=this._availableInstanceIds.slice(),s.availableGeometryIds=this._availableGeometryIds.slice(),s.nextIndexStart=this._nextIndexStart,s.nextVertexStart=this._nextVertexStart,s.geometryCount=this._geometryCount,s.maxInstanceCount=this._maxInstanceCount,s.maxVertexCount=this._maxVertexCount,s.maxIndexCount=this._maxIndexCount,s.geometryInitialized=this._geometryInitialized,s.matricesTexture=this._matricesTexture.toJSON(t),s.indirectTexture=this._indirectTexture.toJSON(t),this._colorsTexture!==null&&(s.colorsTexture=this._colorsTexture.toJSON(t)),this.boundingSphere!==null&&(s.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(s.boundingBox=this.boundingBox.toJSON()));function r(o,l){return o[l.uuid]===void 0&&(o[l.uuid]=l.toJSON(t)),l.uuid}if(this.isScene)this.background&&(this.background.isColor?s.background=this.background.toJSON():this.background.isTexture&&(s.background=this.background.toJSON(t).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(s.environment=this.environment.toJSON(t).uuid);else if(this.isMesh||this.isLine||this.isPoints){s.geometry=r(t.geometries,this.geometry);let o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){let l=o.shapes;if(Array.isArray(l))for(let c=0,h=l.length;c<h;c++){let d=l[c];r(t.shapes,d)}else r(t.shapes,l)}}if(this.isSkinnedMesh&&(s.bindMode=this.bindMode,s.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(r(t.skeletons,this.skeleton),s.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){let o=[];for(let l=0,c=this.material.length;l<c;l++)o.push(r(t.materials,this.material[l]));s.material=o}else s.material=r(t.materials,this.material);if(this.children.length>0){s.children=[];for(let o=0;o<this.children.length;o++)s.children.push(this.children[o].toJSON(t).object)}if(this.animations.length>0){s.animations=[];for(let o=0;o<this.animations.length;o++){let l=this.animations[o];s.animations.push(r(t.animations,l))}}if(e){let o=a(t.geometries),l=a(t.materials),c=a(t.textures),h=a(t.images),d=a(t.shapes),u=a(t.skeletons),f=a(t.animations),m=a(t.nodes);o.length>0&&(n.geometries=o),l.length>0&&(n.materials=l),c.length>0&&(n.textures=c),h.length>0&&(n.images=h),d.length>0&&(n.shapes=d),u.length>0&&(n.skeletons=u),f.length>0&&(n.animations=f),m.length>0&&(n.nodes=m)}return n.object=s,n;function a(o){let l=[];for(let c in o){let h=o[c];delete h.metadata,l.push(h)}return l}}clone(t){return new this.constructor().copy(this,t)}copy(t,e=!0){if(this.name=t.name,this.up.copy(t.up),this.position.copy(t.position),this.rotation.order=t.rotation.order,this.quaternion.copy(t.quaternion),this.scale.copy(t.scale),this.pivot=t.pivot!==null?t.pivot.clone():null,this.matrix.copy(t.matrix),this.matrixWorld.copy(t.matrixWorld),this.matrixAutoUpdate=t.matrixAutoUpdate,this.matrixWorldAutoUpdate=t.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=t.matrixWorldNeedsUpdate,this.layers.mask=t.layers.mask,this.visible=t.visible,this.castShadow=t.castShadow,this.receiveShadow=t.receiveShadow,this.frustumCulled=t.frustumCulled,this.renderOrder=t.renderOrder,this.static=t.static,this.animations=t.animations.slice(),this.userData=JSON.parse(JSON.stringify(t.userData)),e===!0)for(let n=0;n<t.children.length;n++){let s=t.children[n];this.add(s.clone())}return this}dispose(){this.dispatchEvent({type:"dispose"})}};Ke.DEFAULT_UP=new O(0,1,0);Ke.DEFAULT_MATRIX_AUTO_UPDATE=!0;Ke.DEFAULT_MATRIX_WORLD_AUTO_UPDATE=!0;var Xt=class extends Ke{constructor(){super(),this.isGroup=!0,this.type="Group"}},Cp={type:"move"},Ws=class{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new Xt,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new Xt,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new O,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new O),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new Xt,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new O,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new O,this._grip.eventsEnabled=!1),this._grip}dispatchEvent(t){return this._targetRay!==null&&this._targetRay.dispatchEvent(t),this._grip!==null&&this._grip.dispatchEvent(t),this._hand!==null&&this._hand.dispatchEvent(t),this}connect(t){if(t&&t.hand){let e=this._hand;if(e)for(let n of t.hand.values())this._getHandJoint(e,n)}return this.dispatchEvent({type:"connected",data:t}),this}disconnect(t){return this.dispatchEvent({type:"disconnected",data:t}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(t,e,n){let s=null,r=null,a=null,o=this._targetRay,l=this._grip,c=this._hand;if(t&&e.session.visibilityState!=="visible-blurred"){if(c&&t.hand){a=!0;for(let _ of t.hand.values()){let p=e.getJointPose(_,n),g=this._getHandJoint(c,_);p!==null&&(g.matrix.fromArray(p.transform.matrix),g.matrix.decompose(g.position,g.quaternion,g.scale),g.matrixWorldNeedsUpdate=!0,g.jointRadius=p.radius),g.visible=p!==null}let h=c.joints["index-finger-tip"],d=c.joints["thumb-tip"],u=h.position.distanceTo(d.position),f=.02,m=.005;c.inputState.pinching&&u>f+m?(c.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:t.handedness,target:this})):!c.inputState.pinching&&u<=f-m&&(c.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:t.handedness,target:this}))}else l!==null&&t.gripSpace&&(r=e.getPose(t.gripSpace,n),r!==null&&(l.matrix.fromArray(r.transform.matrix),l.matrix.decompose(l.position,l.quaternion,l.scale),l.matrixWorldNeedsUpdate=!0,r.linearVelocity?(l.hasLinearVelocity=!0,l.linearVelocity.copy(r.linearVelocity)):l.hasLinearVelocity=!1,r.angularVelocity?(l.hasAngularVelocity=!0,l.angularVelocity.copy(r.angularVelocity)):l.hasAngularVelocity=!1,l.eventsEnabled&&l.dispatchEvent({type:"gripUpdated",data:t,target:this})));o!==null&&(s=e.getPose(t.targetRaySpace,n),s===null&&r!==null&&(s=r),s!==null&&(o.matrix.fromArray(s.transform.matrix),o.matrix.decompose(o.position,o.quaternion,o.scale),o.matrixWorldNeedsUpdate=!0,s.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(s.linearVelocity)):o.hasLinearVelocity=!1,s.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(s.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(Cp)))}return o!==null&&(o.visible=s!==null),l!==null&&(l.visible=r!==null),c!==null&&(c.visible=a!==null),this}_getHandJoint(t,e){if(t.joints[e.jointName]===void 0){let n=new Xt;n.matrixAutoUpdate=!1,n.visible=!1,t.joints[e.jointName]=n,t.add(n)}return t.joints[e.jointName]}},id={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Ui={h:0,s:0,l:0},ba={h:0,s:0,l:0};function Vl(i,t,e){return e<0&&(e+=1),e>1&&(e-=1),e<1/6?i+(t-i)*6*e:e<1/2?t:e<2/3?i+(t-i)*6*(2/3-e):i}var Gt=class{constructor(t,e,n){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(t,e,n)}set(t,e,n){if(e===void 0&&n===void 0){let s=t;s&&s.isColor?this.copy(s):typeof s=="number"?this.setHex(s):typeof s=="string"&&this.setStyle(s)}else this.setRGB(t,e,n);return this}setScalar(t){return this.r=t,this.g=t,this.b=t,this}setHex(t,e=Xe){return t=Math.floor(t),this.r=(t>>16&255)/255,this.g=(t>>8&255)/255,this.b=(t&255)/255,ie.colorSpaceToWorking(this,e),this}setRGB(t,e,n,s=ie.workingColorSpace){return this.r=t,this.g=e,this.b=n,ie.colorSpaceToWorking(this,s),this}setHSL(t,e,n,s=ie.workingColorSpace){if(t=Oc(t,1),e=se(e,0,1),n=se(n,0,1),e===0)this.r=this.g=this.b=n;else{let r=n<=.5?n*(1+e):n+e-n*e,a=2*n-r;this.r=Vl(a,r,t+1/3),this.g=Vl(a,r,t),this.b=Vl(a,r,t-1/3)}return ie.colorSpaceToWorking(this,s),this}setStyle(t,e=Xe){function n(r){r!==void 0&&parseFloat(r)<1&&Ht("Color: Alpha component of "+t+" will be ignored.")}let s;if(s=/^(\w+)\(([^\)]*)\)/.exec(t)){let r,a=s[1],o=s[2];switch(a){case"rgb":case"rgba":if(r=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return n(r[4]),this.setRGB(Math.min(255,parseInt(r[1],10))/255,Math.min(255,parseInt(r[2],10))/255,Math.min(255,parseInt(r[3],10))/255,e);if(r=/^\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return n(r[4]),this.setRGB(Math.min(100,parseFloat(r[1]))/100,Math.min(100,parseFloat(r[2]))/100,Math.min(100,parseFloat(r[3]))/100,e);break;case"hsl":case"hsla":if(r=/^\s*([+-]?(?:\d+(?:\.\d+)?|\.\d+))\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return n(r[4]),this.setHSL(parseFloat(r[1])/360,parseFloat(r[2])/100,parseFloat(r[3])/100,e);break;default:Ht("Color: Unknown color model "+t)}}else if(s=/^\#([A-Fa-f\d]+)$/.exec(t)){let r=s[1],a=r.length;if(a===3)return this.setRGB(parseInt(r.charAt(0),16)/15,parseInt(r.charAt(1),16)/15,parseInt(r.charAt(2),16)/15,e);if(a===6)return this.setHex(parseInt(r,16),e);Ht("Color: Invalid hex color "+t)}else if(t&&t.length>0)return this.setColorName(t,e);return this}setColorName(t,e=Xe){let n=id[t.toLowerCase()];return n!==void 0?this.setHex(n,e):Ht("Color: Unknown color "+t),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(t){return this.r=t.r,this.g=t.g,this.b=t.b,this}copySRGBToLinear(t){return this.r=yi(t.r),this.g=yi(t.g),this.b=yi(t.b),this}copyLinearToSRGB(t){return this.r=Fs(t.r),this.g=Fs(t.g),this.b=Fs(t.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(t=Xe){return ie.workingToColorSpace(rn.copy(this),t),Math.round(se(rn.r*255,0,255))*65536+Math.round(se(rn.g*255,0,255))*256+Math.round(se(rn.b*255,0,255))}getHexString(t=Xe){return("000000"+this.getHex(t).toString(16)).slice(-6)}getHSL(t,e=ie.workingColorSpace){ie.workingToColorSpace(rn.copy(this),e);let n=rn.r,s=rn.g,r=rn.b,a=Math.max(n,s,r),o=Math.min(n,s,r),l,c,h=(o+a)/2;if(o===a)l=0,c=0;else{let d=a-o;switch(c=h<=.5?d/(a+o):d/(2-a-o),a){case n:l=(s-r)/d+(s<r?6:0);break;case s:l=(r-n)/d+2;break;case r:l=(n-s)/d+4;break}l/=6}return t.h=l,t.s=c,t.l=h,t}getRGB(t,e=ie.workingColorSpace){return ie.workingToColorSpace(rn.copy(this),e),t.r=rn.r,t.g=rn.g,t.b=rn.b,t}getStyle(t=Xe){ie.workingToColorSpace(rn.copy(this),t);let e=rn.r,n=rn.g,s=rn.b;return t!==Xe?`color(${t} ${e.toFixed(3)} ${n.toFixed(3)} ${s.toFixed(3)})`:`rgb(${Math.round(e*255)},${Math.round(n*255)},${Math.round(s*255)})`}offsetHSL(t,e,n){return this.getHSL(Ui),this.setHSL(Ui.h+t,Ui.s+e,Ui.l+n)}add(t){return this.r+=t.r,this.g+=t.g,this.b+=t.b,this}addColors(t,e){return this.r=t.r+e.r,this.g=t.g+e.g,this.b=t.b+e.b,this}addScalar(t){return this.r+=t,this.g+=t,this.b+=t,this}sub(t){return this.r=Math.max(0,this.r-t.r),this.g=Math.max(0,this.g-t.g),this.b=Math.max(0,this.b-t.b),this}multiply(t){return this.r*=t.r,this.g*=t.g,this.b*=t.b,this}multiplyScalar(t){return this.r*=t,this.g*=t,this.b*=t,this}lerp(t,e){return this.r+=(t.r-this.r)*e,this.g+=(t.g-this.g)*e,this.b+=(t.b-this.b)*e,this}lerpColors(t,e,n){return this.r=t.r+(e.r-t.r)*n,this.g=t.g+(e.g-t.g)*n,this.b=t.b+(e.b-t.b)*n,this}lerpHSL(t,e){this.getHSL(Ui),t.getHSL(ba);let n=br(Ui.h,ba.h,e),s=br(Ui.s,ba.s,e),r=br(Ui.l,ba.l,e);return this.setHSL(n,s,r),this}setFromVector3(t){return this.r=t.x,this.g=t.y,this.b=t.z,this}applyMatrix3(t){let e=this.r,n=this.g,s=this.b,r=t.elements;return this.r=r[0]*e+r[3]*n+r[6]*s,this.g=r[1]*e+r[4]*n+r[7]*s,this.b=r[2]*e+r[5]*n+r[8]*s,this}equals(t){return t.r===this.r&&t.g===this.g&&t.b===this.b}fromArray(t,e=0){return this.r=t[e],this.g=t[e+1],this.b=t[e+2],this}toArray(t=[],e=0){return t[e]=this.r,t[e+1]=this.g,t[e+2]=this.b,t}fromBufferAttribute(t,e){return this.r=t.getX(e),this.g=t.getY(e),this.b=t.getZ(e),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}},rn=new Gt;Gt.NAMES=id;var Cr=class i{constructor(t,e=1,n=1e3){this.isFog=!0,this.name="",this.color=new Gt(t),this.near=e,this.far=n}clone(){return new i(this.color,this.near,this.far)}toJSON(){return{type:"Fog",name:this.name,color:this.color.getHex(),near:this.near,far:this.far}}},as=class extends Ke{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new Jn,this.environmentIntensity=1,this.environmentRotation=new Jn,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(t,e){return super.copy(t,e),this.background=t.background!==null?t.background.clone():null,this.environment=t.environment!==null?t.environment.clone():null,this.fog=t.fog!==null?t.fog.clone():null,this.backgroundBlurriness=t.backgroundBlurriness,this.backgroundIntensity=t.backgroundIntensity,this.backgroundRotation.copy(t.backgroundRotation),this.environmentIntensity=t.environmentIntensity,this.environmentRotation.copy(t.environmentRotation),this.overrideMaterial=t.overrideMaterial!==null?t.overrideMaterial.clone():null,this.matrixAutoUpdate=t.matrixAutoUpdate,this}toJSON(t){let e=super.toJSON(t);return this.fog!==null&&(e.object.fog=this.fog.toJSON()),e.object.backgroundBlurriness=this.backgroundBlurriness,e.object.backgroundIntensity=this.backgroundIntensity,e.object.backgroundRotation=this.backgroundRotation.toArray(),e.object.environmentIntensity=this.environmentIntensity,e.object.environmentRotation=this.environmentRotation.toArray(),e}},$n=new O,mi=new O,Wl=new O,gi=new O,Ts=new O,As=new O,tu=new O,Xl=new O,ql=new O,Yl=new O,$l=new Ee,Zl=new Ee,Jl=new Ee,ki=class i{constructor(t=new O,e=new O,n=new O){this.a=t,this.b=e,this.c=n}static getNormal(t,e,n,s){s.subVectors(n,e),$n.subVectors(t,e),s.cross($n);let r=s.lengthSq();return r>0?s.multiplyScalar(1/Math.sqrt(r)):s.set(0,0,0)}static getBarycoord(t,e,n,s,r){$n.subVectors(s,e),mi.subVectors(n,e),Wl.subVectors(t,e);let a=$n.dot($n),o=$n.dot(mi),l=$n.dot(Wl),c=mi.dot(mi),h=mi.dot(Wl),d=a*c-o*o;if(d===0)return r.set(0,0,0),null;let u=1/d,f=(c*l-o*h)*u,m=(a*h-o*l)*u;return r.set(1-f-m,m,f)}static containsPoint(t,e,n,s){return this.getBarycoord(t,e,n,s,gi)===null?!1:gi.x>=0&&gi.y>=0&&gi.x+gi.y<=1}static getInterpolation(t,e,n,s,r,a,o,l){return this.getBarycoord(t,e,n,s,gi)===null?(l.x=0,l.y=0,"z"in l&&(l.z=0),"w"in l&&(l.w=0),null):(l.setScalar(0),l.addScaledVector(r,gi.x),l.addScaledVector(a,gi.y),l.addScaledVector(o,gi.z),l)}static getInterpolatedAttribute(t,e,n,s,r,a){return $l.setScalar(0),Zl.setScalar(0),Jl.setScalar(0),$l.fromBufferAttribute(t,e),Zl.fromBufferAttribute(t,n),Jl.fromBufferAttribute(t,s),a.setScalar(0),a.addScaledVector($l,r.x),a.addScaledVector(Zl,r.y),a.addScaledVector(Jl,r.z),a}static isFrontFacing(t,e,n,s){return $n.subVectors(n,e),mi.subVectors(t,e),$n.cross(mi).dot(s)<0}set(t,e,n){return this.a.copy(t),this.b.copy(e),this.c.copy(n),this}setFromPointsAndIndices(t,e,n,s){return this.a.copy(t[e]),this.b.copy(t[n]),this.c.copy(t[s]),this}setFromAttributeAndIndices(t,e,n,s){return this.a.fromBufferAttribute(t,e),this.b.fromBufferAttribute(t,n),this.c.fromBufferAttribute(t,s),this}clone(){return new this.constructor().copy(this)}copy(t){return this.a.copy(t.a),this.b.copy(t.b),this.c.copy(t.c),this}getArea(){return $n.subVectors(this.c,this.b),mi.subVectors(this.a,this.b),$n.cross(mi).length()*.5}getMidpoint(t){return t.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(t){return i.getNormal(this.a,this.b,this.c,t)}getPlane(t){return t.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(t,e){return i.getBarycoord(t,this.a,this.b,this.c,e)}getInterpolation(t,e,n,s,r){return i.getInterpolation(t,this.a,this.b,this.c,e,n,s,r)}containsPoint(t){return i.containsPoint(t,this.a,this.b,this.c)}isFrontFacing(t){return i.isFrontFacing(this.a,this.b,this.c,t)}intersectsBox(t){return t.intersectsTriangle(this)}closestPointToPoint(t,e){let n=this.a,s=this.b,r=this.c,a,o;Ts.subVectors(s,n),As.subVectors(r,n),Xl.subVectors(t,n);let l=Ts.dot(Xl),c=As.dot(Xl);if(l<=0&&c<=0)return e.copy(n);ql.subVectors(t,s);let h=Ts.dot(ql),d=As.dot(ql);if(h>=0&&d<=h)return e.copy(s);let u=l*d-h*c;if(u<=0&&l>=0&&h<=0&&l-h>0)return a=l/(l-h),e.copy(n).addScaledVector(Ts,a);Yl.subVectors(t,r);let f=Ts.dot(Yl),m=As.dot(Yl);if(m>=0&&f<=m)return e.copy(r);let _=f*c-l*m;if(_<=0&&c>=0&&m<=0)return o=c/(c-m),e.copy(n).addScaledVector(As,o);let p=h*m-f*d;if(p<=0&&d-h>=0&&f-m>=0)return tu.subVectors(r,s),o=(d-h)/(d-h+(f-m)),e.copy(s).addScaledVector(tu,o);let g=1/(p+_+u);return a=_*g,o=u*g,e.copy(n).addScaledVector(Ts,a).addScaledVector(As,o)}equals(t){return t.a.equals(this.a)&&t.b.equals(this.b)&&t.c.equals(this.c)}},On=class{constructor(t=new O(1/0,1/0,1/0),e=new O(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=t,this.max=e}set(t,e){return this.min.copy(t),this.max.copy(e),this}setFromArray(t){this.makeEmpty();for(let e=0,n=t.length;e<n;e+=3)this.expandByPoint(Zn.fromArray(t,e));return this}setFromBufferAttribute(t){this.makeEmpty();for(let e=0,n=t.count;e<n;e++)this.expandByPoint(Zn.fromBufferAttribute(t,e));return this}setFromPoints(t){this.makeEmpty();for(let e=0,n=t.length;e<n;e++)this.expandByPoint(t[e]);return this}setFromCenterAndSize(t,e){let n=Zn.copy(e).multiplyScalar(.5);return this.min.copy(t).sub(n),this.max.copy(t).add(n),this}setFromObject(t,e=!1){return this.makeEmpty(),this.expandByObject(t,e)}clone(){return new this.constructor().copy(this)}copy(t){return this.min.copy(t.min),this.max.copy(t.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(t){return this.isEmpty()?t.set(0,0,0):t.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(t){return this.isEmpty()?t.set(0,0,0):t.subVectors(this.max,this.min)}expandByPoint(t){return this.min.min(t),this.max.max(t),this}expandByVector(t){return this.min.sub(t),this.max.add(t),this}expandByScalar(t){return this.min.addScalar(-t),this.max.addScalar(t),this}expandByObject(t,e=!1){t.updateWorldMatrix(!1,!1);let n=t.geometry;if(n!==void 0){let r=n.getAttribute("position");if(e===!0&&r!==void 0&&t.isInstancedMesh!==!0&&t.isBatchedMesh!==!0)for(let a=0,o=r.count;a<o;a++)t.isMesh===!0?t.getVertexPosition(a,Zn):Zn.fromBufferAttribute(r,a),Zn.applyMatrix4(t.matrixWorld),this.expandByPoint(Zn);else t.boundingBox!==void 0?(t.boundingBox===null&&t.computeBoundingBox(),wa.copy(t.boundingBox)):(n.boundingBox===null&&n.computeBoundingBox(),wa.copy(n.boundingBox)),wa.applyMatrix4(t.matrixWorld),this.union(wa)}let s=t.children;for(let r=0,a=s.length;r<a;r++)this.expandByObject(s[r],e);return this}containsPoint(t){return t.x>=this.min.x&&t.x<=this.max.x&&t.y>=this.min.y&&t.y<=this.max.y&&t.z>=this.min.z&&t.z<=this.max.z}containsBox(t){return this.min.x<=t.min.x&&t.max.x<=this.max.x&&this.min.y<=t.min.y&&t.max.y<=this.max.y&&this.min.z<=t.min.z&&t.max.z<=this.max.z}getParameter(t,e){return e.set((t.x-this.min.x)/(this.max.x-this.min.x),(t.y-this.min.y)/(this.max.y-this.min.y),(t.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(t){return t.max.x>=this.min.x&&t.min.x<=this.max.x&&t.max.y>=this.min.y&&t.min.y<=this.max.y&&t.max.z>=this.min.z&&t.min.z<=this.max.z}intersectsSphere(t){return this.clampPoint(t.center,Zn),Zn.distanceToSquared(t.center)<=t.radius*t.radius}intersectsPlane(t){let e,n;return t.normal.x>0?(e=t.normal.x*this.min.x,n=t.normal.x*this.max.x):(e=t.normal.x*this.max.x,n=t.normal.x*this.min.x),t.normal.y>0?(e+=t.normal.y*this.min.y,n+=t.normal.y*this.max.y):(e+=t.normal.y*this.max.y,n+=t.normal.y*this.min.y),t.normal.z>0?(e+=t.normal.z*this.min.z,n+=t.normal.z*this.max.z):(e+=t.normal.z*this.max.z,n+=t.normal.z*this.min.z),e<=-t.constant&&n>=-t.constant}intersectsTriangle(t){if(this.isEmpty())return!1;this.getCenter(gr),Ea.subVectors(this.max,gr),Rs.subVectors(t.a,gr),Cs.subVectors(t.b,gr),Is.subVectors(t.c,gr),Fi.subVectors(Cs,Rs),Oi.subVectors(Is,Cs),ns.subVectors(Rs,Is);let e=[0,-Fi.z,Fi.y,0,-Oi.z,Oi.y,0,-ns.z,ns.y,Fi.z,0,-Fi.x,Oi.z,0,-Oi.x,ns.z,0,-ns.x,-Fi.y,Fi.x,0,-Oi.y,Oi.x,0,-ns.y,ns.x,0];return!Kl(e,Rs,Cs,Is,Ea)||(e=[1,0,0,0,1,0,0,0,1],!Kl(e,Rs,Cs,Is,Ea))?!1:(Ta.crossVectors(Fi,Oi),e=[Ta.x,Ta.y,Ta.z],Kl(e,Rs,Cs,Is,Ea))}clampPoint(t,e){return e.copy(t).clamp(this.min,this.max)}distanceToPoint(t){return this.clampPoint(t,Zn).distanceTo(t)}getBoundingSphere(t){return this.isEmpty()?t.makeEmpty():(this.getCenter(t.center),t.radius=this.getSize(Zn).length()*.5),t}intersect(t){return this.min.max(t.min),this.max.min(t.max),this.isEmpty()&&this.makeEmpty(),this}union(t){return this.min.min(t.min),this.max.max(t.max),this}applyMatrix4(t){return this.isEmpty()?this:(xi[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(t),xi[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(t),xi[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(t),xi[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(t),xi[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(t),xi[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(t),xi[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(t),xi[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(t),this.setFromPoints(xi),this)}translate(t){return this.min.add(t),this.max.add(t),this}equals(t){return t.min.equals(this.min)&&t.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(t){return this.min.fromArray(t.min),this.max.fromArray(t.max),this}},xi=[new O,new O,new O,new O,new O,new O,new O,new O],Zn=new O,wa=new On,Rs=new O,Cs=new O,Is=new O,Fi=new O,Oi=new O,ns=new O,gr=new O,Ea=new O,Ta=new O,is=new O;function Kl(i,t,e,n,s){for(let r=0,a=i.length-3;r<=a;r+=3){is.fromArray(i,r);let o=s.x*Math.abs(is.x)+s.y*Math.abs(is.y)+s.z*Math.abs(is.z),l=t.dot(is),c=e.dot(is),h=n.dot(is);if(Math.max(-Math.max(l,c,h),Math.min(l,c,h))>o)return!1}return!0}var De=new O,Aa=new Zt,Ip=0,an=class extends si{constructor(t,e,n=!1){if(super(),Array.isArray(t))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:Ip++}),this.name="",this.array=t,this.itemSize=e,this.count=t!==void 0?t.length/e:0,this.normalized=n,this.usage=Ju,this.updateRanges=[],this.gpuType=Vn,this.version=0,this._normalizationScale=t!==void 0?kc(t):void 0}onUploadCallback(){}set needsUpdate(t){t===!0&&this.version++}setUsage(t){return this.usage=t,this}addUpdateRange(t,e){this.updateRanges.push({start:t,count:e})}clearUpdateRanges(){this.updateRanges.length=0}copy(t){return this.name=t.name,this.array=new t.array.constructor(t.array),this.itemSize=t.itemSize,this.count=t.count,this.normalized=t.normalized,this.usage=t.usage,this.gpuType=t.gpuType,this._normalizationScale=t._normalizationScale,this}copyAt(t,e,n){t*=this.itemSize,n*=e.itemSize;for(let s=0,r=this.itemSize;s<r;s++)this.array[t+s]=e.array[n+s];return this}copyArray(t){return this.array.set(t),this}applyMatrix3(t){if(this.itemSize===2)for(let e=0,n=this.count;e<n;e++)Aa.fromBufferAttribute(this,e),Aa.applyMatrix3(t),this.setXY(e,Aa.x,Aa.y);else if(this.itemSize===3)for(let e=0,n=this.count;e<n;e++)De.fromBufferAttribute(this,e),De.applyMatrix3(t),this.setXYZ(e,De.x,De.y,De.z);return this}applyMatrix4(t){for(let e=0,n=this.count;e<n;e++)De.fromBufferAttribute(this,e),De.applyMatrix4(t),this.setXYZ(e,De.x,De.y,De.z);return this}applyNormalMatrix(t){for(let e=0,n=this.count;e<n;e++)De.fromBufferAttribute(this,e),De.applyNormalMatrix(t),this.setXYZ(e,De.x,De.y,De.z);return this}transformDirection(t){for(let e=0,n=this.count;e<n;e++)De.fromBufferAttribute(this,e),De.transformDirection(t),this.setXYZ(e,De.x,De.y,De.z);return this}set(t,e=0){return this.array.set(t,e),this}getComponent(t,e){let n=this.array[t*this.itemSize+e];return this.normalized&&(n=this._denormalize(n)),n}setComponent(t,e,n){return this.normalized&&(n=this._normalize(n)),this.array[t*this.itemSize+e]=n,this}getX(t){let e=this.array[t*this.itemSize];return this.normalized&&(e=this._denormalize(e)),e}setX(t,e){return this.normalized&&(e=this._normalize(e)),this.array[t*this.itemSize]=e,this}getY(t){let e=this.array[t*this.itemSize+1];return this.normalized&&(e=this._denormalize(e)),e}setY(t,e){return this.normalized&&(e=this._normalize(e)),this.array[t*this.itemSize+1]=e,this}getZ(t){let e=this.array[t*this.itemSize+2];return this.normalized&&(e=this._denormalize(e)),e}setZ(t,e){return this.normalized&&(e=this._normalize(e)),this.array[t*this.itemSize+2]=e,this}getW(t){let e=this.array[t*this.itemSize+3];return this.normalized&&(e=this._denormalize(e)),e}setW(t,e){return this.normalized&&(e=this._normalize(e)),this.array[t*this.itemSize+3]=e,this}setXY(t,e,n){return t*=this.itemSize,this.normalized&&(e=this._normalize(e),n=this._normalize(n)),this.array[t+0]=e,this.array[t+1]=n,this}setXYZ(t,e,n,s){return t*=this.itemSize,this.normalized&&(e=this._normalize(e),n=this._normalize(n),s=this._normalize(s)),this.array[t+0]=e,this.array[t+1]=n,this.array[t+2]=s,this}setXYZW(t,e,n,s,r){return t*=this.itemSize,this.normalized&&(e=this._normalize(e),n=this._normalize(n),s=this._normalize(s),r=this._normalize(r)),this.array[t+0]=e,this.array[t+1]=n,this.array[t+2]=s,this.array[t+3]=r,this}onUpload(t){return this.onUploadCallback=t,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){let t={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return t.name=this.name,t.usage=this.usage,t.gpuType=this.gpuType,t}dispose(){this.dispatchEvent({type:"dispose"})}_denormalize(t){let e=this._normalizationScale;return e!==void 0?Math.max(t/e,-1):ed(t,this.array)}_normalize(t){let e=this._normalizationScale;return e!==void 0?Math.round(t*e):nd(t,this.array)}};var Ir=class extends an{constructor(t,e,n){super(new Uint16Array(t),e,n)}};var Pr=class extends an{constructor(t,e,n){super(new Uint32Array(t),e,n)}};var oe=class extends an{constructor(t,e,n){super(new Float32Array(t),e,n)}},Pp=new On,xr=new O,jl=new O,Mi=class{constructor(t=new O,e=-1){this.isSphere=!0,this.center=t,this.radius=e}set(t,e){return this.center.copy(t),this.radius=e,this}setFromPoints(t,e){let n=this.center;e!==void 0?n.copy(e):Pp.setFromPoints(t).getCenter(n);let s=0;for(let r=0,a=t.length;r<a;r++)s=Math.max(s,n.distanceToSquared(t[r]));return this.radius=Math.sqrt(s),this}copy(t){return this.center.copy(t.center),this.radius=t.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(t){return t.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(t){return t.distanceTo(this.center)-this.radius}intersectsSphere(t){let e=this.radius+t.radius;return t.center.distanceToSquared(this.center)<=e*e}intersectsBox(t){return t.intersectsSphere(this)}intersectsPlane(t){return Math.abs(t.distanceToPoint(this.center))<=this.radius}clampPoint(t,e){let n=this.center.distanceToSquared(t);return e.copy(t),n>this.radius*this.radius&&(e.sub(this.center).normalize(),e.multiplyScalar(this.radius).add(this.center)),e}getBoundingBox(t){return this.isEmpty()?(t.makeEmpty(),t):(t.set(this.center,this.center),t.expandByScalar(this.radius),t)}applyMatrix4(t){return this.center.applyMatrix4(t),this.radius=this.radius*t.getMaxScaleOnAxis(),this}translate(t){return this.center.add(t),this}expandByPoint(t){if(this.isEmpty())return this.center.copy(t),this.radius=0,this;xr.subVectors(t,this.center);let e=xr.lengthSq();if(e>this.radius*this.radius){let n=Math.sqrt(e),s=(n-this.radius)*.5;this.center.addScaledVector(xr,s/n),this.radius+=s}return this}union(t){return t.isEmpty()?this:this.isEmpty()?(this.copy(t),this):(this.center.equals(t.center)===!0?this.radius=Math.max(this.radius,t.radius):(jl.subVectors(t.center,this.center).setLength(t.radius),this.expandByPoint(xr.copy(t.center).add(jl)),this.expandByPoint(xr.copy(t.center).sub(jl))),this)}equals(t){return t.center.equals(this.center)&&t.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(t){return this.radius=t.radius,this.center.fromArray(t.center),this}},Lp=0,Un=new ae,Ql=new Ke,Ps=new O,En=new On,_r=new On,We=new O,Ne=class i extends si{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:Lp++}),this.uuid=tr(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.indirectOffset=0,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={},this._transformed=!1}getIndex(){return this.index}setIndex(t){return Array.isArray(t)?this.index=new(ip(t)?Pr:Ir)(t,1):this.index=t,this}setIndirect(t,e=0){return this.indirect=t,this.indirectOffset=e,this}getIndirect(){return this.indirect}getAttribute(t){return this.attributes[t]}setAttribute(t,e){return this.attributes[t]=e,this}deleteAttribute(t){return delete this.attributes[t],this}hasAttribute(t){return this.attributes[t]!==void 0}addGroup(t,e,n=0){this.groups.push({start:t,count:e,materialIndex:n})}clearGroups(){this.groups=[]}setDrawRange(t,e){this.drawRange.start=t,this.drawRange.count=e}applyMatrix4(t){let e=this.attributes.position;e!==void 0&&(e.applyMatrix4(t),e.needsUpdate=!0);let n=this.attributes.normal;if(n!==void 0){let r=new Yt().getNormalMatrix(t);n.applyNormalMatrix(r),n.needsUpdate=!0}let s=this.attributes.tangent;return s!==void 0&&(s.transformDirection(t),s.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this._transformed=!0,this}applyQuaternion(t){return Un.makeRotationFromQuaternion(t),this.applyMatrix4(Un),this}rotateX(t){return Un.makeRotationX(t),this.applyMatrix4(Un),this}rotateY(t){return Un.makeRotationY(t),this.applyMatrix4(Un),this}rotateZ(t){return Un.makeRotationZ(t),this.applyMatrix4(Un),this}translate(t,e,n){return Un.makeTranslation(t,e,n),this.applyMatrix4(Un),this}scale(t,e,n){return Un.makeScale(t,e,n),this.applyMatrix4(Un),this}lookAt(t){return Ql.lookAt(t),Ql.updateMatrix(),this.applyMatrix4(Ql.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(Ps).negate(),this.translate(Ps.x,Ps.y,Ps.z),this}setFromPoints(t){let e=this.getAttribute("position");if(e===void 0){let n=[];for(let s=0,r=t.length;s<r;s++){let a=t[s];n.push(a.x,a.y,a.z||0)}this.setAttribute("position",new oe(n,3))}else{let n=Math.min(t.length,e.count);for(let s=0;s<n;s++){let r=t[s];e.setXYZ(s,r.x,r.y,r.z||0)}t.length>e.count&&Ht("BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),e.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new On);let t=this.attributes.position,e=this.morphAttributes.position;if(t&&t.isGLBufferAttribute){Wt("BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),this.boundingBox.set(new O(-1/0,-1/0,-1/0),new O(1/0,1/0,1/0));return}if(t!==void 0){if(this.boundingBox.setFromBufferAttribute(t),e)for(let n=0,s=e.length;n<s;n++){let r=e[n];En.setFromBufferAttribute(r),this.morphTargetsRelative?(We.addVectors(this.boundingBox.min,En.min),this.boundingBox.expandByPoint(We),We.addVectors(this.boundingBox.max,En.max),this.boundingBox.expandByPoint(We)):(this.boundingBox.expandByPoint(En.min),this.boundingBox.expandByPoint(En.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&Wt('BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new Mi);let t=this.attributes.position,e=this.morphAttributes.position;if(t&&t.isGLBufferAttribute){Wt("BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),this.boundingSphere.set(new O,1/0);return}if(t){let n=this.boundingSphere.center;if(En.setFromBufferAttribute(t),e)for(let r=0,a=e.length;r<a;r++){let o=e[r];_r.setFromBufferAttribute(o),this.morphTargetsRelative?(We.addVectors(En.min,_r.min),En.expandByPoint(We),We.addVectors(En.max,_r.max),En.expandByPoint(We)):(En.expandByPoint(_r.min),En.expandByPoint(_r.max))}En.getCenter(n);let s=0;for(let r=0,a=t.count;r<a;r++)We.fromBufferAttribute(t,r),s=Math.max(s,n.distanceToSquared(We));if(e)for(let r=0,a=e.length;r<a;r++){let o=e[r],l=this.morphTargetsRelative;for(let c=0,h=o.count;c<h;c++)We.fromBufferAttribute(o,c),l&&(Ps.fromBufferAttribute(t,c),We.add(Ps)),s=Math.max(s,n.distanceToSquared(We))}this.boundingSphere.radius=Math.sqrt(s),isNaN(this.boundingSphere.radius)&&Wt('BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){let t=this.index,e=this.attributes;if(t===null||e.position===void 0||e.normal===void 0||e.uv===void 0){Wt("BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");return}let n=e.position,s=e.normal,r=e.uv,a=this.getAttribute("tangent");(a===void 0||a.count!==n.count)&&(a=new an(new Float32Array(4*n.count),4),this.setAttribute("tangent",a));let o=[],l=[],c=new Uint8Array(n.count);for(let P=0;P<n.count;P++)o[P]=new O,l[P]=new O;let h=new O,d=new O,u=new O,f=new Zt,m=new Zt,_=new Zt,p=new O,g=new O;function y(P,C,D){c[P]=c[C]=c[D]=1,h.fromBufferAttribute(n,P),d.fromBufferAttribute(n,C),u.fromBufferAttribute(n,D),f.fromBufferAttribute(r,P),m.fromBufferAttribute(r,C),_.fromBufferAttribute(r,D),d.sub(h),u.sub(h),m.sub(f),_.sub(f);let N=1/(m.x*_.y-_.x*m.y);isFinite(N)&&(p.copy(d).multiplyScalar(_.y).addScaledVector(u,-m.y).multiplyScalar(N),g.copy(u).multiplyScalar(m.x).addScaledVector(d,-_.x).multiplyScalar(N),o[P].add(p),o[C].add(p),o[D].add(p),l[P].add(g),l[C].add(g),l[D].add(g))}let T=this.groups;T.length===0&&(T=[{start:0,count:t.count}]);for(let P=0,C=T.length;P<C;++P){let D=T[P],N=D.start,V=D.count;for(let L=N,X=N+V;L<X;L+=3)y(t.getX(L+0),t.getX(L+1),t.getX(L+2))}let M=new O,w=new O,E=new O,x=new O;function b(P){E.fromBufferAttribute(s,P),x.copy(E);let C=o[P];M.copy(C),M.sub(E.multiplyScalar(E.dot(C))).normalize(),w.crossVectors(x,C);let N=w.dot(l[P])<0?-1:1;a.setXYZW(P,M.x,M.y,M.z,N)}for(let P=0,C=n.count;P<C;++P)c[P]&&b(P);this._transformed=!0}computeVertexNormals(){let t=this.index,e=this.getAttribute("position");if(e!==void 0){let n=this.getAttribute("normal");if(n===void 0||n.count!==e.count)n=new an(new Float32Array(e.count*3),3),this.setAttribute("normal",n);else for(let u=0,f=n.count;u<f;u++)n.setXYZ(u,0,0,0);let s=new O,r=new O,a=new O,o=new O,l=new O,c=new O,h=new O,d=new O;if(t)for(let u=0,f=t.count;u<f;u+=3){let m=t.getX(u+0),_=t.getX(u+1),p=t.getX(u+2);s.fromBufferAttribute(e,m),r.fromBufferAttribute(e,_),a.fromBufferAttribute(e,p),h.subVectors(a,r),d.subVectors(s,r),h.cross(d),o.fromBufferAttribute(n,m),l.fromBufferAttribute(n,_),c.fromBufferAttribute(n,p),o.add(h),l.add(h),c.add(h),n.setXYZ(m,o.x,o.y,o.z),n.setXYZ(_,l.x,l.y,l.z),n.setXYZ(p,c.x,c.y,c.z)}else for(let u=0,f=e.count;u<f;u+=3)s.fromBufferAttribute(e,u+0),r.fromBufferAttribute(e,u+1),a.fromBufferAttribute(e,u+2),h.subVectors(a,r),d.subVectors(s,r),h.cross(d),n.setXYZ(u+0,h.x,h.y,h.z),n.setXYZ(u+1,h.x,h.y,h.z),n.setXYZ(u+2,h.x,h.y,h.z);this.normalizeNormals(),n.needsUpdate=!0}}normalizeNormals(){let t=this.attributes.normal;for(let e=0,n=t.count;e<n;e++)We.fromBufferAttribute(t,e),We.normalize(),t.setXYZ(e,We.x,We.y,We.z)}toNonIndexed(){function t(o,l){let c=o.array,h=o.itemSize,d=o.normalized,u=new c.constructor(l.length*h),f=0,m=0;for(let _=0,p=l.length;_<p;_++){o.isInterleavedBufferAttribute?f=l[_]*o.data.stride+o.offset:f=l[_]*h;for(let g=0;g<h;g++)u[m++]=c[f++]}return new an(u,h,d)}if(this.index===null)return Ht("BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;let e=new i,n=this.index.array,s=this.attributes;for(let o in s){let l=s[o],c=t(l,n);e.setAttribute(o,c)}let r=this.morphAttributes;for(let o in r){let l=[],c=r[o];for(let h=0,d=c.length;h<d;h++){let u=c[h],f=t(u,n);l.push(f)}e.morphAttributes[o]=l}e.morphTargetsRelative=this.morphTargetsRelative;let a=this.groups;for(let o=0,l=a.length;o<l;o++){let c=a[o];e.addGroup(c.start,c.count,c.materialIndex)}return e}toJSON(){let t={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(t.uuid=this.uuid,t.type=this.parameters!==void 0&&this._transformed===!0?"BufferGeometry":this.type,t.name=this.name,Object.keys(this.userData).length>0&&(t.userData=this.userData),this.parameters!==void 0&&this._transformed!==!0){let l=this.parameters;for(let c in l)l[c]!==void 0&&(t[c]=l[c]);return t}t.data={attributes:{}};let e=this.index;e!==null&&(t.data.index={type:e.array.constructor.name,array:Array.prototype.slice.call(e.array)});let n=this.attributes;for(let l in n){let c=n[l];t.data.attributes[l]=c.toJSON(t.data)}let s={},r=!1;for(let l in this.morphAttributes){let c=this.morphAttributes[l],h=[];for(let d=0,u=c.length;d<u;d++){let f=c[d];h.push(f.toJSON(t.data))}h.length>0&&(s[l]=h,r=!0)}r&&(t.data.morphAttributes=s,t.data.morphTargetsRelative=this.morphTargetsRelative);let a=this.groups;a.length>0&&(t.data.groups=JSON.parse(JSON.stringify(a)));let o=this.boundingSphere;return o!==null&&(t.data.boundingSphere=o.toJSON()),t}clone(){return new this.constructor().copy(this)}copy(t){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;let e={};this.name=t.name;let n=t.index;n!==null&&this.setIndex(n.clone());let s=t.attributes;for(let c in s){let h=s[c];this.setAttribute(c,h.clone(e))}let r=t.morphAttributes;for(let c in r){let h=[],d=r[c];for(let u=0,f=d.length;u<f;u++)h.push(d[u].clone(e));this.morphAttributes[c]=h}this.morphTargetsRelative=t.morphTargetsRelative;let a=t.groups;for(let c=0,h=a.length;c<h;c++){let d=a[c];this.addGroup(d.start,d.count,d.materialIndex)}let o=t.boundingBox;o!==null&&(this.boundingBox=o.clone());let l=t.boundingSphere;return l!==null&&(this.boundingSphere=l.clone()),this.drawRange.start=t.drawRange.start,this.drawRange.count=t.drawRange.count,this.userData=t.userData,this._transformed=t._transformed,this}dispose(){this.dispatchEvent({type:"dispose"})}};var tc=new O,Dp=new O,Np=new Yt,Tn=class{constructor(t=new O(1,0,0),e=0){this.isPlane=!0,this.normal=t,this.constant=e}set(t,e){return this.normal.copy(t),this.constant=e,this}setComponents(t,e,n,s){return this.normal.set(t,e,n),this.constant=s,this}setFromNormalAndCoplanarPoint(t,e){return this.normal.copy(t),this.constant=-e.dot(this.normal),this}setFromCoplanarPoints(t,e,n){let s=tc.subVectors(n,e).cross(Dp.subVectors(t,e)).normalize();return this.setFromNormalAndCoplanarPoint(s,t),this}copy(t){return this.normal.copy(t.normal),this.constant=t.constant,this}normalize(){let t=1/this.normal.length();return this.normal.multiplyScalar(t),this.constant*=t,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(t){return this.normal.dot(t)+this.constant}distanceToSphere(t){return this.distanceToPoint(t.center)-t.radius}projectPoint(t,e){return e.copy(t).addScaledVector(this.normal,-this.distanceToPoint(t))}intersectLine(t,e,n=!0){let s=t.delta(tc),r=this.normal.dot(s);if(r===0)return this.distanceToPoint(t.start)===0?e.copy(t.start):null;let a=-(t.start.dot(this.normal)+this.constant)/r;return n===!0&&(a<0||a>1)?null:e.copy(t.start).addScaledVector(s,a)}intersectsLine(t){let e=this.distanceToPoint(t.start),n=this.distanceToPoint(t.end);return e<0&&n>0||n<0&&e>0}intersectsBox(t){return t.intersectsPlane(this)}intersectsSphere(t){return t.intersectsPlane(this)}coplanarPoint(t){return t.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(t,e){let n=e||Np.getNormalMatrix(t),s=this.coplanarPoint(tc).applyMatrix4(t),r=this.normal.applyMatrix3(n).normalize();return this.constant=-s.dot(r),this}translate(t){return this.constant-=t.dot(this.normal),this}equals(t){return t.normal.equals(this.normal)&&t.constant===this.constant}clone(){return new this.constructor().copy(this)}toJSON(){return{normal:this.normal.toArray(),constant:this.constant}}fromJSON(t){return this.normal.fromArray(t.normal),this.constant=t.constant,this}},Up=0,Si=class extends si{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:Up++}),this.uuid=tr(),this.name="",this.type="Material",this.blending=Ks,this.side=qi,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=gc,this.blendDst=xc,this.blendEquation=ds,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new Gt(0,0,0),this.blendAlpha=0,this.depthFunc=Os,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=Wu,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=Xa,this.stencilZFail=Xa,this.stencilZPass=Xa,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(t){this._alphaTest>0!=t>0&&this.version++,this._alphaTest=t}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(t){if(t!==void 0)for(let e in t){let n=t[e];if(n===void 0){Ht(`Material: parameter '${e}' has value of undefined.`);continue}let s=this[e];if(s===void 0){Ht(`Material: '${e}' is not a property of THREE.${this.type}.`);continue}s&&s.isColor?s.set(n):s&&s.isVector2&&n&&n.isVector2||s&&s.isEuler&&n&&n.isEuler||s&&s.isVector3&&n&&n.isVector3?s.copy(n):this[e]=n}}toJSON(t){let e=t===void 0||typeof t=="string";e&&(t={textures:{},images:{}});let n={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};n.uuid=this.uuid,n.type=this.type,n.blending=this.blending,n.side=this.side,n.shadowSide=this.shadowSide,n.vertexColors=this.vertexColors,n.opacity=this.opacity,n.transparent=this.transparent,n.blendSrc=this.blendSrc,n.blendDst=this.blendDst,n.blendEquation=this.blendEquation,n.blendSrcAlpha=this.blendSrcAlpha,n.blendDstAlpha=this.blendDstAlpha,n.blendEquationAlpha=this.blendEquationAlpha,n.blendColor=this.blendColor.getHex(),n.blendAlpha=this.blendAlpha,n.depthFunc=this.depthFunc,n.depthTest=this.depthTest,n.depthWrite=this.depthWrite,n.colorWrite=this.colorWrite,n.clipIntersection=this.clipIntersection,n.clipShadows=this.clipShadows,n.stencilWriteMask=this.stencilWriteMask,n.stencilFunc=this.stencilFunc,n.stencilRef=this.stencilRef,n.stencilFuncMask=this.stencilFuncMask,n.stencilFail=this.stencilFail,n.stencilZFail=this.stencilZFail,n.stencilZPass=this.stencilZPass,n.stencilWrite=this.stencilWrite,n.polygonOffset=this.polygonOffset,n.polygonOffsetFactor=this.polygonOffsetFactor,n.polygonOffsetUnits=this.polygonOffsetUnits,n.dithering=this.dithering,n.alphaTest=this.alphaTest,n.alphaHash=this.alphaHash,n.alphaToCoverage=this.alphaToCoverage,n.premultipliedAlpha=this.premultipliedAlpha,n.forceSinglePass=this.forceSinglePass,n.allowOverride=this.allowOverride,n.visible=this.visible,n.toneMapped=this.toneMapped,n.name=this.name,this.color&&this.color.isColor&&(n.color=this.color.getHex()),this.roughness!==void 0&&(n.roughness=this.roughness),this.metalness!==void 0&&(n.metalness=this.metalness),this.sheen!==void 0&&(n.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(n.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(n.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(n.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&(n.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(n.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(n.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(n.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(n.shininess=this.shininess),this.clearcoat!==void 0&&(n.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(n.clearcoatRoughness=this.clearcoatRoughness),this.diffuseRoughness!==void 0&&(n.diffuseRoughness=this.diffuseRoughness),this.diffuseRoughnessMap&&this.diffuseRoughnessMap.isTexture&&(n.diffuseRoughnessMap=this.diffuseRoughnessMap.toJSON(t).uuid),this.clearcoatMap&&this.clearcoatMap.isTexture&&(n.clearcoatMap=this.clearcoatMap.toJSON(t).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(n.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(t).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(n.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(t).uuid,n.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(n.sheenColorMap=this.sheenColorMap.toJSON(t).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(n.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(t).uuid),this.dispersion!==void 0&&(n.dispersion=this.dispersion),this.retroreflectivity!==void 0&&(n.retroreflectivity=this.retroreflectivity),this.iridescence!==void 0&&(n.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(n.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessMinimum!==void 0&&(n.iridescenceThicknessMinimum=this.iridescenceThicknessMinimum),this.iridescenceThicknessMaximum!==void 0&&(n.iridescenceThicknessMaximum=this.iridescenceThicknessMaximum),this.iridescenceMap&&this.iridescenceMap.isTexture&&(n.iridescenceMap=this.iridescenceMap.toJSON(t).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(n.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(t).uuid),this.anisotropy!==void 0&&(n.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(n.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(n.anisotropyMap=this.anisotropyMap.toJSON(t).uuid),this.map&&this.map.isTexture&&(n.map=this.map.toJSON(t).uuid),this.matcap&&this.matcap.isTexture&&(n.matcap=this.matcap.toJSON(t).uuid),this.alphaMap&&this.alphaMap.isTexture&&(n.alphaMap=this.alphaMap.toJSON(t).uuid),this.lightMap&&this.lightMap.isTexture&&(n.lightMap=this.lightMap.toJSON(t).uuid,n.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(n.aoMap=this.aoMap.toJSON(t).uuid,n.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(n.bumpMap=this.bumpMap.toJSON(t).uuid,n.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(n.normalMap=this.normalMap.toJSON(t).uuid,n.normalMapType=this.normalMapType,n.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(n.displacementMap=this.displacementMap.toJSON(t).uuid,n.displacementScale=this.displacementScale,n.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(n.roughnessMap=this.roughnessMap.toJSON(t).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(n.metalnessMap=this.metalnessMap.toJSON(t).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(n.emissiveMap=this.emissiveMap.toJSON(t).uuid),this.specularMap&&this.specularMap.isTexture&&(n.specularMap=this.specularMap.toJSON(t).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(n.specularIntensityMap=this.specularIntensityMap.toJSON(t).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(n.specularColorMap=this.specularColorMap.toJSON(t).uuid),this.envMap&&this.envMap.isTexture&&(n.envMap=this.envMap.toJSON(t).uuid,this.combine!==void 0&&(n.combine=this.combine)),this.envMapRotation!==void 0&&(n.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(n.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(n.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(n.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(n.gradientMap=this.gradientMap.toJSON(t).uuid),this.transmission!==void 0&&(n.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(n.transmissionMap=this.transmissionMap.toJSON(t).uuid),this.thickness!==void 0&&(n.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(n.thicknessMap=this.thicknessMap.toJSON(t).uuid),this.attenuationDistance!==void 0&&(n.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(n.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(n.size=this.size),this.sizeAttenuation!==void 0&&(n.sizeAttenuation=this.sizeAttenuation),Array.isArray(this.clippingPlanes)&&this.clippingPlanes.length>0&&(n.clippingPlanes=this.clippingPlanes.map(r=>r.toJSON())),this.rotation!==void 0&&(n.rotation=this.rotation),this.depthPacking!==void 0&&(n.depthPacking=this.depthPacking),this.linewidth!==void 0&&(n.linewidth=this.linewidth),this.linecap!==void 0&&(n.linecap=this.linecap),this.linejoin!==void 0&&(n.linejoin=this.linejoin),this.dashSize!==void 0&&(n.dashSize=this.dashSize),this.gapSize!==void 0&&(n.gapSize=this.gapSize),this.scale!==void 0&&(n.scale=this.scale),this.wireframe!==void 0&&(n.wireframe=this.wireframe),this.wireframeLinewidth!==void 0&&(n.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!==void 0&&(n.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!==void 0&&(n.wireframeLinejoin=this.wireframeLinejoin),this.flatShading!==void 0&&(n.flatShading=this.flatShading),this.fog!==void 0&&(n.fog=this.fog),Object.keys(this.userData).length>0&&(n.userData=this.userData);function s(r){let a=[];for(let o in r){let l=r[o];delete l.metadata,a.push(l)}return a}if(e){let r=s(t.textures),a=s(t.images);r.length>0&&(n.textures=r),a.length>0&&(n.images=a)}return n}fromJSON(t,e){if(t.uuid!==void 0&&(this.uuid=t.uuid),t.name!==void 0&&(this.name=t.name),t.color!==void 0&&this.color!==void 0&&this.color.setHex(t.color),t.roughness!==void 0&&(this.roughness=t.roughness),t.metalness!==void 0&&(this.metalness=t.metalness),t.sheen!==void 0&&(this.sheen=t.sheen),t.sheenColor!==void 0&&(this.sheenColor=new Gt().setHex(t.sheenColor)),t.sheenRoughness!==void 0&&(this.sheenRoughness=t.sheenRoughness),t.emissive!==void 0&&this.emissive!==void 0&&this.emissive.setHex(t.emissive),t.specular!==void 0&&this.specular!==void 0&&this.specular.setHex(t.specular),t.specularIntensity!==void 0&&(this.specularIntensity=t.specularIntensity),t.specularColor!==void 0&&this.specularColor!==void 0&&this.specularColor.setHex(t.specularColor),t.shininess!==void 0&&(this.shininess=t.shininess),t.clearcoat!==void 0&&(this.clearcoat=t.clearcoat),t.clearcoatRoughness!==void 0&&(this.clearcoatRoughness=t.clearcoatRoughness),t.diffuseRoughness!==void 0&&(this.diffuseRoughness=t.diffuseRoughness),t.dispersion!==void 0&&(this.dispersion=t.dispersion),t.retroreflectivity!==void 0&&(this.retroreflectivity=t.retroreflectivity),t.iridescence!==void 0&&(this.iridescence=t.iridescence),t.iridescenceIOR!==void 0&&(this.iridescenceIOR=t.iridescenceIOR),t.iridescenceThicknessMinimum!==void 0&&(this.iridescenceThicknessMinimum=t.iridescenceThicknessMinimum),t.iridescenceThicknessMaximum!==void 0&&(this.iridescenceThicknessMaximum=t.iridescenceThicknessMaximum),t.iridescenceThicknessRange!==void 0&&(this.iridescenceThicknessMinimum=t.iridescenceThicknessRange[0],this.iridescenceThicknessMaximum=t.iridescenceThicknessRange[1]),t.transmission!==void 0&&(this.transmission=t.transmission),t.thickness!==void 0&&(this.thickness=t.thickness),t.attenuationDistance!==void 0&&(this.attenuationDistance=t.attenuationDistance),t.attenuationColor!==void 0&&this.attenuationColor!==void 0&&this.attenuationColor.setHex(t.attenuationColor),t.anisotropy!==void 0&&(this.anisotropy=t.anisotropy),t.anisotropyRotation!==void 0&&(this.anisotropyRotation=t.anisotropyRotation),t.fog!==void 0&&(this.fog=t.fog),t.flatShading!==void 0&&(this.flatShading=t.flatShading),t.blending!==void 0&&(this.blending=t.blending),t.combine!==void 0&&(this.combine=t.combine),t.side!==void 0&&(this.side=t.side),t.shadowSide!==void 0&&(this.shadowSide=t.shadowSide),t.opacity!==void 0&&(this.opacity=t.opacity),t.transparent!==void 0&&(this.transparent=t.transparent),t.alphaTest!==void 0&&(this.alphaTest=t.alphaTest),t.alphaHash!==void 0&&(this.alphaHash=t.alphaHash),t.depthFunc!==void 0&&(this.depthFunc=t.depthFunc),t.depthTest!==void 0&&(this.depthTest=t.depthTest),t.depthWrite!==void 0&&(this.depthWrite=t.depthWrite),t.colorWrite!==void 0&&(this.colorWrite=t.colorWrite),t.clippingPlanes!==void 0&&(this.clippingPlanes=t.clippingPlanes.map(n=>new Tn().fromJSON(n))),t.clipIntersection!==void 0&&(this.clipIntersection=t.clipIntersection),t.clipShadows!==void 0&&(this.clipShadows=t.clipShadows),t.depthPacking!==void 0&&(this.depthPacking=t.depthPacking),t.blendSrc!==void 0&&(this.blendSrc=t.blendSrc),t.blendDst!==void 0&&(this.blendDst=t.blendDst),t.blendEquation!==void 0&&(this.blendEquation=t.blendEquation),t.blendSrcAlpha!==void 0&&(this.blendSrcAlpha=t.blendSrcAlpha),t.blendDstAlpha!==void 0&&(this.blendDstAlpha=t.blendDstAlpha),t.blendEquationAlpha!==void 0&&(this.blendEquationAlpha=t.blendEquationAlpha),t.blendColor!==void 0&&this.blendColor!==void 0&&this.blendColor.setHex(t.blendColor),t.blendAlpha!==void 0&&(this.blendAlpha=t.blendAlpha),t.stencilWriteMask!==void 0&&(this.stencilWriteMask=t.stencilWriteMask),t.stencilFunc!==void 0&&(this.stencilFunc=t.stencilFunc),t.stencilRef!==void 0&&(this.stencilRef=t.stencilRef),t.stencilFuncMask!==void 0&&(this.stencilFuncMask=t.stencilFuncMask),t.stencilFail!==void 0&&(this.stencilFail=t.stencilFail),t.stencilZFail!==void 0&&(this.stencilZFail=t.stencilZFail),t.stencilZPass!==void 0&&(this.stencilZPass=t.stencilZPass),t.stencilWrite!==void 0&&(this.stencilWrite=t.stencilWrite),t.wireframe!==void 0&&(this.wireframe=t.wireframe),t.wireframeLinewidth!==void 0&&(this.wireframeLinewidth=t.wireframeLinewidth),t.wireframeLinecap!==void 0&&(this.wireframeLinecap=t.wireframeLinecap),t.wireframeLinejoin!==void 0&&(this.wireframeLinejoin=t.wireframeLinejoin),t.rotation!==void 0&&(this.rotation=t.rotation),t.linewidth!==void 0&&(this.linewidth=t.linewidth),t.linecap!==void 0&&(this.linecap=t.linecap),t.linejoin!==void 0&&(this.linejoin=t.linejoin),t.dashSize!==void 0&&(this.dashSize=t.dashSize),t.gapSize!==void 0&&(this.gapSize=t.gapSize),t.scale!==void 0&&(this.scale=t.scale),t.polygonOffset!==void 0&&(this.polygonOffset=t.polygonOffset),t.polygonOffsetFactor!==void 0&&(this.polygonOffsetFactor=t.polygonOffsetFactor),t.polygonOffsetUnits!==void 0&&(this.polygonOffsetUnits=t.polygonOffsetUnits),t.dithering!==void 0&&(this.dithering=t.dithering),t.alphaToCoverage!==void 0&&(this.alphaToCoverage=t.alphaToCoverage),t.premultipliedAlpha!==void 0&&(this.premultipliedAlpha=t.premultipliedAlpha),t.forceSinglePass!==void 0&&(this.forceSinglePass=t.forceSinglePass),t.allowOverride!==void 0&&(this.allowOverride=t.allowOverride),t.visible!==void 0&&(this.visible=t.visible),t.toneMapped!==void 0&&(this.toneMapped=t.toneMapped),t.userData!==void 0&&(this.userData=t.userData),t.vertexColors!==void 0&&(typeof t.vertexColors=="number"?this.vertexColors=t.vertexColors>0:this.vertexColors=t.vertexColors),t.size!==void 0&&(this.size=t.size),t.sizeAttenuation!==void 0&&(this.sizeAttenuation=t.sizeAttenuation),t.map!==void 0&&(this.map=e[t.map]||null),t.matcap!==void 0&&(this.matcap=e[t.matcap]||null),t.alphaMap!==void 0&&(this.alphaMap=e[t.alphaMap]||null),t.bumpMap!==void 0&&(this.bumpMap=e[t.bumpMap]||null),t.bumpScale!==void 0&&(this.bumpScale=t.bumpScale),t.normalMap!==void 0&&(this.normalMap=e[t.normalMap]||null),t.normalMapType!==void 0&&(this.normalMapType=t.normalMapType),t.normalScale!==void 0){let n=t.normalScale;Array.isArray(n)===!1&&(n=[n,n]),this.normalScale=new Zt().fromArray(n)}return t.displacementMap!==void 0&&(this.displacementMap=e[t.displacementMap]||null),t.displacementScale!==void 0&&(this.displacementScale=t.displacementScale),t.displacementBias!==void 0&&(this.displacementBias=t.displacementBias),t.roughnessMap!==void 0&&(this.roughnessMap=e[t.roughnessMap]||null),t.metalnessMap!==void 0&&(this.metalnessMap=e[t.metalnessMap]||null),t.emissiveMap!==void 0&&(this.emissiveMap=e[t.emissiveMap]||null),t.emissiveIntensity!==void 0&&(this.emissiveIntensity=t.emissiveIntensity),t.specularMap!==void 0&&(this.specularMap=e[t.specularMap]||null),t.specularIntensityMap!==void 0&&(this.specularIntensityMap=e[t.specularIntensityMap]||null),t.specularColorMap!==void 0&&(this.specularColorMap=e[t.specularColorMap]||null),t.envMap!==void 0&&(this.envMap=e[t.envMap]||null),t.envMapRotation!==void 0&&this.envMapRotation.fromArray(t.envMapRotation),t.envMapIntensity!==void 0&&(this.envMapIntensity=t.envMapIntensity),t.reflectivity!==void 0&&(this.reflectivity=t.reflectivity),t.refractionRatio!==void 0&&(this.refractionRatio=t.refractionRatio),t.lightMap!==void 0&&(this.lightMap=e[t.lightMap]||null),t.lightMapIntensity!==void 0&&(this.lightMapIntensity=t.lightMapIntensity),t.aoMap!==void 0&&(this.aoMap=e[t.aoMap]||null),t.aoMapIntensity!==void 0&&(this.aoMapIntensity=t.aoMapIntensity),t.gradientMap!==void 0&&(this.gradientMap=e[t.gradientMap]||null),t.clearcoatMap!==void 0&&(this.clearcoatMap=e[t.clearcoatMap]||null),t.clearcoatRoughnessMap!==void 0&&(this.clearcoatRoughnessMap=e[t.clearcoatRoughnessMap]||null),t.clearcoatNormalMap!==void 0&&(this.clearcoatNormalMap=e[t.clearcoatNormalMap]||null),t.clearcoatNormalScale!==void 0&&(this.clearcoatNormalScale=new Zt().fromArray(t.clearcoatNormalScale)),t.diffuseRoughnessMap!==void 0&&(this.diffuseRoughnessMap=e[t.diffuseRoughnessMap]||null),t.iridescenceMap!==void 0&&(this.iridescenceMap=e[t.iridescenceMap]||null),t.iridescenceThicknessMap!==void 0&&(this.iridescenceThicknessMap=e[t.iridescenceThicknessMap]||null),t.transmissionMap!==void 0&&(this.transmissionMap=e[t.transmissionMap]||null),t.thicknessMap!==void 0&&(this.thicknessMap=e[t.thicknessMap]||null),t.anisotropyMap!==void 0&&(this.anisotropyMap=e[t.anisotropyMap]||null),t.sheenColorMap!==void 0&&(this.sheenColorMap=e[t.sheenColorMap]||null),t.sheenRoughnessMap!==void 0&&(this.sheenRoughnessMap=e[t.sheenRoughnessMap]||null),this}clone(){return new this.constructor().copy(this)}copy(t){this.name=t.name,this.blending=t.blending,this.side=t.side,this.vertexColors=t.vertexColors,this.opacity=t.opacity,this.transparent=t.transparent,this.blendSrc=t.blendSrc,this.blendDst=t.blendDst,this.blendEquation=t.blendEquation,this.blendSrcAlpha=t.blendSrcAlpha,this.blendDstAlpha=t.blendDstAlpha,this.blendEquationAlpha=t.blendEquationAlpha,this.blendColor.copy(t.blendColor),this.blendAlpha=t.blendAlpha,this.depthFunc=t.depthFunc,this.depthTest=t.depthTest,this.depthWrite=t.depthWrite,this.stencilWriteMask=t.stencilWriteMask,this.stencilFunc=t.stencilFunc,this.stencilRef=t.stencilRef,this.stencilFuncMask=t.stencilFuncMask,this.stencilFail=t.stencilFail,this.stencilZFail=t.stencilZFail,this.stencilZPass=t.stencilZPass,this.stencilWrite=t.stencilWrite;let e=t.clippingPlanes,n=null;if(e!==null){let s=e.length;n=new Array(s);for(let r=0;r!==s;++r)n[r]=e[r].clone()}return this.clippingPlanes=n,this.clipIntersection=t.clipIntersection,this.clipShadows=t.clipShadows,this.shadowSide=t.shadowSide,this.colorWrite=t.colorWrite,this.precision=t.precision,this.polygonOffset=t.polygonOffset,this.polygonOffsetFactor=t.polygonOffsetFactor,this.polygonOffsetUnits=t.polygonOffsetUnits,this.dithering=t.dithering,this.alphaTest=t.alphaTest,this.alphaHash=t.alphaHash,this.alphaToCoverage=t.alphaToCoverage,this.premultipliedAlpha=t.premultipliedAlpha,this.forceSinglePass=t.forceSinglePass,this.allowOverride=t.allowOverride,this.visible=t.visible,this.toneMapped=t.toneMapped,this.userData=JSON.parse(JSON.stringify(t.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(t){t===!0&&this.version++}};var _i=new O,ec=new O,Ra=new O,Ca=new O,Xs=class{constructor(t=new O,e=new O(0,0,-1)){this.origin=t,this.direction=e}set(t,e){return this.origin.copy(t),this.direction.copy(e),this}copy(t){return this.origin.copy(t.origin),this.direction.copy(t.direction),this}at(t,e){return e.copy(this.origin).addScaledVector(this.direction,t)}lookAt(t){return this.direction.copy(t).sub(this.origin).normalize(),this}recast(t){return this.origin.copy(this.at(t,_i)),this}closestPointToPoint(t,e){e.subVectors(t,this.origin);let n=e.dot(this.direction);return n<0?e.copy(this.origin):e.copy(this.origin).addScaledVector(this.direction,n)}distanceToPoint(t){return Math.sqrt(this.distanceSqToPoint(t))}distanceSqToPoint(t){let e=_i.subVectors(t,this.origin).dot(this.direction);return e<0?this.origin.distanceToSquared(t):(_i.copy(this.origin).addScaledVector(this.direction,e),_i.distanceToSquared(t))}distanceSqToSegment(t,e,n,s){ec.copy(t).add(e).multiplyScalar(.5),Ra.copy(e).sub(t).normalize(),Ca.copy(this.origin).sub(ec);let r=t.distanceTo(e)*.5,a=-this.direction.dot(Ra),o=Ca.dot(this.direction),l=-Ca.dot(Ra),c=Ca.lengthSq(),h=Math.abs(1-a*a),d,u,f,m;if(h>0)if(d=a*l-o,u=a*o-l,m=r*h,d>=0)if(u>=-m)if(u<=m){let _=1/h;d*=_,u*=_,f=d*(d+a*u+2*o)+u*(a*d+u+2*l)+c}else u=r,d=Math.max(0,-(a*u+o)),f=-d*d+u*(u+2*l)+c;else u=-r,d=Math.max(0,-(a*u+o)),f=-d*d+u*(u+2*l)+c;else u<=-m?(d=Math.max(0,-(-a*r+o)),u=d>0?-r:Math.min(Math.max(-r,-l),r),f=-d*d+u*(u+2*l)+c):u<=m?(d=0,u=Math.min(Math.max(-r,-l),r),f=u*(u+2*l)+c):(d=Math.max(0,-(a*r+o)),u=d>0?r:Math.min(Math.max(-r,-l),r),f=-d*d+u*(u+2*l)+c);else u=a>0?-r:r,d=Math.max(0,-(a*u+o)),f=-d*d+u*(u+2*l)+c;return n&&n.copy(this.origin).addScaledVector(this.direction,d),s&&s.copy(ec).addScaledVector(Ra,u),f}intersectSphere(t,e){if(t.radius<0)return null;_i.subVectors(t.center,this.origin);let n=_i.dot(this.direction),s=_i.dot(_i)-n*n,r=t.radius*t.radius;if(s>r)return null;let a=Math.sqrt(r-s),o=n-a,l=n+a;return l<0?null:o<0?this.at(l,e):this.at(o,e)}intersectsSphere(t){return t.radius<0?!1:this.distanceSqToPoint(t.center)<=t.radius*t.radius}distanceToPlane(t){let e=t.normal.dot(this.direction);if(e===0)return t.distanceToPoint(this.origin)===0?0:null;let n=-(this.origin.dot(t.normal)+t.constant)/e;return n>=0?n:null}intersectPlane(t,e){let n=this.distanceToPlane(t);return n===null?null:this.at(n,e)}intersectsPlane(t){let e=t.distanceToPoint(this.origin);return e===0||t.normal.dot(this.direction)*e<0}intersectBox(t,e){let n,s,r,a,o,l,c=1/this.direction.x,h=1/this.direction.y,d=1/this.direction.z,u=this.origin;return c>=0?(n=(t.min.x-u.x)*c,s=(t.max.x-u.x)*c):(n=(t.max.x-u.x)*c,s=(t.min.x-u.x)*c),h>=0?(r=(t.min.y-u.y)*h,a=(t.max.y-u.y)*h):(r=(t.max.y-u.y)*h,a=(t.min.y-u.y)*h),n>a||r>s||((r>n||isNaN(n))&&(n=r),(a<s||isNaN(s))&&(s=a),d>=0?(o=(t.min.z-u.z)*d,l=(t.max.z-u.z)*d):(o=(t.max.z-u.z)*d,l=(t.min.z-u.z)*d),n>l||o>s)||((o>n||n!==n)&&(n=o),(l<s||s!==s)&&(s=l),s<0)?null:this.at(n>=0?n:s,e)}intersectsBox(t){return this.intersectBox(t,_i)!==null}intersectTriangle(t,e,n,s,r){let a=this.origin,o=this.direction,l=o.x,c=o.y,h=o.z,d=t.x-a.x,u=t.y-a.y,f=t.z-a.z,m=e.x-a.x,_=e.y-a.y,p=e.z-a.z,g=n.x-a.x,y=n.y-a.y,T=n.z-a.z,M=Math.abs(l),w=Math.abs(c),E=Math.abs(h),x,b,P,C,D,N,V,L,X,Z,W,at;if(M>=w&&M>=E?(P=l,N=d,X=m,at=g,l>=0?(x=c,b=h,C=u,D=f,V=_,L=p,Z=y,W=T):(x=h,b=c,C=f,D=u,V=p,L=_,Z=T,W=y)):w>=E?(P=c,N=u,X=_,at=y,c>=0?(x=h,b=l,C=f,D=d,V=p,L=m,Z=T,W=g):(x=l,b=h,C=d,D=f,V=m,L=p,Z=g,W=T)):(P=h,N=f,X=p,at=T,h>=0?(x=l,b=c,C=d,D=u,V=m,L=_,Z=g,W=y):(x=c,b=l,C=u,D=d,V=_,L=m,Z=y,W=g)),P===0)return null;let $=x/P,et=b/P,rt=1/P,Ct=C-$*N,Vt=D-et*N,R=V-$*X,F=L-et*X,Y=Z-$*at,nt=W-et*at,K=Y*F-nt*R,ut=Ct*nt-Vt*Y,Bt=R*Vt-F*Ct;if(s){if(K<0||ut<0||Bt<0)return null}else if((K<0||ut<0||Bt<0)&&(K>0||ut>0||Bt>0))return null;let yt=K+ut+Bt;if(yt===0)return null;let Ft=rt*(K*N+ut*X+Bt*at);return(yt>0?Ft<0:Ft>0)?null:this.at(Ft/yt,r)}applyMatrix4(t){return this.origin.applyMatrix4(t),this.direction.transformDirection(t),this}equals(t){return t.origin.equals(this.origin)&&t.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}},ve=class extends Si{constructor(t){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new Gt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Jn,this.combine=_c,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(t)}copy(t){return super.copy(t),this.color.copy(t.color),this.map=t.map,this.lightMap=t.lightMap,this.lightMapIntensity=t.lightMapIntensity,this.aoMap=t.aoMap,this.aoMapIntensity=t.aoMapIntensity,this.specularMap=t.specularMap,this.alphaMap=t.alphaMap,this.envMap=t.envMap,this.envMapRotation.copy(t.envMapRotation),this.combine=t.combine,this.reflectivity=t.reflectivity,this.refractionRatio=t.refractionRatio,this.wireframe=t.wireframe,this.wireframeLinewidth=t.wireframeLinewidth,this.wireframeLinecap=t.wireframeLinecap,this.wireframeLinejoin=t.wireframeLinejoin,this.fog=t.fog,this}},eu=new ae,ss=new Xs,Ia=new Mi,nu=new O,Pa=new O,La=new O,Da=new O,nc=new O,Na=new O,iu=new O,Ua=new O,Jt=class extends Ke{constructor(t=new Ne,e=new ve){super(),this.isMesh=!0,this.type="Mesh",this.geometry=t,this.material=e,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(t,e){return super.copy(t,e),t.morphTargetInfluences!==void 0?this.morphTargetInfluences=t.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,t.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},t.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(t.material)?t.material.slice():t.material,this.geometry=t.geometry,this}updateMorphTargets(){let e=this.geometry.morphAttributes,n=Object.keys(e);if(n.length>0){let s=e[n[0]];if(s!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,a=s.length;r<a;r++){let o=s[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=r}}}}getVertexPosition(t,e){let n=this.geometry,s=n.attributes.position,r=n.morphAttributes.position,a=n.morphTargetsRelative;e.fromBufferAttribute(s,t);let o=this.morphTargetInfluences;if(r&&o){Na.set(0,0,0);for(let l=0,c=r.length;l<c;l++){let h=o[l],d=r[l];h!==0&&(nc.fromBufferAttribute(d,t),a?Na.addScaledVector(nc,h):Na.addScaledVector(nc.sub(e),h))}e.add(Na)}return e}intersectsFrustum(t){return t.intersectsObject(this)}raycast(t,e){let n=this.geometry,s=this.material,r=this.matrixWorld;s!==void 0&&(n.boundingSphere===null&&n.computeBoundingSphere(),Ia.copy(n.boundingSphere),Ia.applyMatrix4(r),ss.copy(t.ray).recast(t.near),!(Ia.containsPoint(ss.origin)===!1&&(ss.intersectSphere(Ia,nu)===null||ss.origin.distanceToSquared(nu)>(t.far-t.near)**2))&&(eu.copy(r).invert(),ss.copy(t.ray).applyMatrix4(eu),!(n.boundingBox!==null&&ss.intersectsBox(n.boundingBox)===!1)&&this._computeIntersections(t,e,ss)))}_computeIntersections(t,e,n){let s,r=this.geometry,a=this.material,o=r.index,l=r.attributes.position,c=r.attributes.uv,h=r.attributes.uv1,d=r.attributes.normal,u=r.groups,f=r.drawRange;if(o!==null)if(Array.isArray(a))for(let m=0,_=u.length;m<_;m++){let p=u[m],g=a[p.materialIndex],y=Math.max(p.start,f.start),T=Math.min(o.count,Math.min(p.start+p.count,f.start+f.count));for(let M=y,w=T;M<w;M+=3){let E=o.getX(M),x=o.getX(M+1),b=o.getX(M+2);s=Fa(this,g,t,n,c,h,d,E,x,b),s&&(s.faceIndex=Math.floor(M/3),s.face.materialIndex=p.materialIndex,e.push(s))}}else{let m=Math.max(0,f.start),_=Math.min(o.count,f.start+f.count);for(let p=m,g=_;p<g;p+=3){let y=o.getX(p),T=o.getX(p+1),M=o.getX(p+2);s=Fa(this,a,t,n,c,h,d,y,T,M),s&&(s.faceIndex=Math.floor(p/3),e.push(s))}}else if(l!==void 0)if(Array.isArray(a))for(let m=0,_=u.length;m<_;m++){let p=u[m],g=a[p.materialIndex],y=Math.max(p.start,f.start),T=Math.min(l.count,Math.min(p.start+p.count,f.start+f.count));for(let M=y,w=T;M<w;M+=3){let E=M,x=M+1,b=M+2;s=Fa(this,g,t,n,c,h,d,E,x,b),s&&(s.faceIndex=Math.floor(M/3),s.face.materialIndex=p.materialIndex,e.push(s))}}else{let m=Math.max(0,f.start),_=Math.min(l.count,f.start+f.count);for(let p=m,g=_;p<g;p+=3){let y=p,T=p+1,M=p+2;s=Fa(this,a,t,n,c,h,d,y,T,M),s&&(s.faceIndex=Math.floor(p/3),e.push(s))}}}};function Fp(i,t,e,n,s,r,a,o){let l;if(t.side===fn?l=n.intersectTriangle(a,r,s,!0,o):l=n.intersectTriangle(s,r,a,t.side===qi,o),l===null)return null;Ua.copy(o),Ua.applyMatrix4(i.matrixWorld);let c=e.ray.origin.distanceTo(Ua);return c<e.near||c>e.far?null:{distance:c,point:Ua.clone(),object:i}}function Fa(i,t,e,n,s,r,a,o,l,c){i.getVertexPosition(o,Pa),i.getVertexPosition(l,La),i.getVertexPosition(c,Da);let h=Fp(i,t,e,n,Pa,La,Da,iu);if(h){let d=new O;ki.getBarycoord(iu,Pa,La,Da,d),s&&(h.uv=ki.getInterpolatedAttribute(s,o,l,c,d,new Zt)),r&&(h.uv1=ki.getInterpolatedAttribute(r,o,l,c,d,new Zt)),a&&(h.normal=ki.getInterpolatedAttribute(a,o,l,c,d,new O),h.normal.dot(n.direction)>0&&h.normal.multiplyScalar(-1));let u={a:o,b:l,c,normal:new O,materialIndex:0};ki.getNormal(Pa,La,Da,u.normal),h.face=u,h.barycoord=d}return h}var Lr=class extends dn{constructor(t=null,e=1,n=1,s,r,a,o,l,c=qe,h=qe,d,u){super(null,a,o,l,c,h,s,r,d,u),this.isDataTexture=!0,this.image={data:t,width:e,height:n},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}};var qs=class extends an{constructor(t,e,n,s=1){super(t,e,n),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=s}copy(t){return super.copy(t),this.meshPerAttribute=t.meshPerAttribute,this}toJSON(){let t=super.toJSON();return t.meshPerAttribute=this.meshPerAttribute,t.isInstancedBufferAttribute=!0,t}},Ls=new ae,su=new ae,Oa=[],ru=new On,Op=new ae,yr=new Jt,vr=new Mi,bi=class extends Jt{constructor(t,e,n){super(t,e),this.isInstancedMesh=!0,this.instanceMatrix=new qs(new Float32Array(n*16),16),this.instanceColor=null,this.morphTexture=null,this.count=n,this.boundingBox=null,this.boundingSphere=null;for(let s=0;s<n;s++)this.setMatrixAt(s,Op)}computeBoundingBox(){let t=this.geometry,e=this.count;this.boundingBox===null&&(this.boundingBox=new On),t.boundingBox===null&&t.computeBoundingBox(),this.boundingBox.makeEmpty();for(let n=0;n<e;n++)this.getMatrixAt(n,Ls),ru.copy(t.boundingBox).applyMatrix4(Ls),this.boundingBox.union(ru)}computeBoundingSphere(){let t=this.geometry,e=this.count;this.boundingSphere===null&&(this.boundingSphere=new Mi),t.boundingSphere===null&&t.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let n=0;n<e;n++)this.getMatrixAt(n,Ls),vr.copy(t.boundingSphere).applyMatrix4(Ls),this.boundingSphere.union(vr)}copy(t,e){return super.copy(t,e),this.instanceMatrix.copy(t.instanceMatrix),this.morphTexture=t.morphTexture!==null?t.morphTexture.clone():null,this.instanceColor=t.instanceColor!==null?t.instanceColor.clone():null,this.count=t.count,this.boundingBox=t.boundingBox!==null?t.boundingBox.clone():null,this.boundingSphere=t.boundingSphere!==null?t.boundingSphere.clone():null,this}getColorAt(t,e){return this.instanceColor===null?e.setRGB(1,1,1):e.fromArray(this.instanceColor.array,t*3)}getMatrixAt(t,e){return e.fromArray(this.instanceMatrix.array,t*16)}getMorphAt(t,e){let n=e.morphTargetInfluences,s=this.morphTexture.source.data.data,r=n.length+1,a=t*r+1;for(let o=0;o<n.length;o++)n[o]=s[a+o]}raycast(t,e){let n=this.matrixWorld,s=this.count;if(yr.geometry=this.geometry,yr.material=this.material,yr.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),vr.copy(this.boundingSphere),vr.applyMatrix4(n),t.ray.intersectsSphere(vr)!==!1))for(let r=0;r<s;r++){this.getMatrixAt(r,Ls),su.multiplyMatrices(n,Ls),yr.matrixWorld=su,yr.raycast(t,Oa);for(let a=0,o=Oa.length;a<o;a++){let l=Oa[a];l.instanceId=r,l.object=this,e.push(l)}Oa.length=0}}setColorAt(t,e){return this.instanceColor===null&&(this.instanceColor=new qs(new Float32Array(this.instanceMatrix.count*3).fill(1),3)),e.toArray(this.instanceColor.array,t*3),this}setMatrixAt(t,e){return e.toArray(this.instanceMatrix.array,t*16),this}setMorphAt(t,e){let n=e.morphTargetInfluences,s=n.length+1;this.morphTexture===null&&(this.morphTexture=new Lr(new Float32Array(s*this.count),s,this.count,Co,Vn));let r=this.morphTexture.source.data.data,a=0;for(let c=0;c<n.length;c++)a+=n[c];let o=this.geometry.morphTargetsRelative?1:1-a,l=s*t;return r[l]=o,r.set(n,l+1),this}updateMorphTargets(){}dispose(){super.dispose(),this.instanceMatrix.dispose(),this.instanceColor!==null&&this.instanceColor.dispose(),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null)}},rs=new Mi,Bp=new Zt(.5,.5),Ba=new O,zi=class{constructor(t=new Tn,e=new Tn,n=new Tn,s=new Tn,r=new Tn,a=new Tn){this.planes=[t,e,n,s,r,a]}set(t,e,n,s,r,a){let o=this.planes;return o[0].copy(t),o[1].copy(e),o[2].copy(n),o[3].copy(s),o[4].copy(r),o[5].copy(a),this}copy(t){let e=this.planes;for(let n=0;n<6;n++)e[n].copy(t.planes[n]);return this}setFromProjectionMatrix(t,e=Fn,n=!1){let s=this.planes,r=t.elements,a=r[0],o=r[1],l=r[2],c=r[3],h=r[4],d=r[5],u=r[6],f=r[7],m=r[8],_=r[9],p=r[10],g=r[11],y=r[12],T=r[13],M=r[14],w=r[15];if(s[0].setComponents(c-a,f-h,g-m,w-y).normalize(),s[1].setComponents(c+a,f+h,g+m,w+y).normalize(),s[2].setComponents(c+o,f+d,g+_,w+T).normalize(),s[3].setComponents(c-o,f-d,g-_,w-T).normalize(),n)s[4].setComponents(l,u,p,M).normalize(),s[5].setComponents(c-l,f-u,g-p,w-M).normalize();else if(s[4].setComponents(c-l,f-u,g-p,w-M).normalize(),e===Fn)s[5].setComponents(c+l,f+u,g+p,w+M).normalize();else if(e===ks)s[5].setComponents(l,u,p,M).normalize();else throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+e);return this}intersectsObject(t){if(t.boundingSphere!==void 0)t.boundingSphere===null&&t.computeBoundingSphere(),rs.copy(t.boundingSphere).applyMatrix4(t.matrixWorld);else{let e=t.geometry;e.boundingSphere===null&&e.computeBoundingSphere(),rs.copy(e.boundingSphere).applyMatrix4(t.matrixWorld)}return this.intersectsSphere(rs)}intersectsSprite(t){rs.center.set(0,0,0);let e=Bp.distanceTo(t.center);return rs.radius=.7071067811865476+e,rs.applyMatrix4(t.matrixWorld),this.intersectsSphere(rs)}intersectsSphere(t){let e=this.planes,n=t.center,s=-t.radius;for(let r=0;r<6;r++)if(e[r].distanceToPoint(n)<s)return!1;return!0}intersectsBox(t){let e=this.planes;for(let n=0;n<6;n++){let s=e[n];if(Ba.x=s.normal.x>0?t.max.x:t.min.x,Ba.y=s.normal.y>0?t.max.y:t.min.y,Ba.z=s.normal.z>0?t.max.z:t.min.z,s.distanceToPoint(Ba)<0)return!1}return!0}containsPoint(t){let e=this.planes;for(let n=0;n<6;n++)if(e[n].distanceToPoint(t)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}},au=new ae,so=class i{constructor(){this.coordinateSystem=Fn,this._frustums=[],this._count=0}setFromArrayCamera(t){let e=t.cameras,n=this._frustums;for(let s=0;s<e.length;s++){let r=e[s];au.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),n[s]===void 0&&(n[s]=new zi),n[s].setFromProjectionMatrix(au,r.coordinateSystem,r.reversedDepth)}return this._count=e.length,this}getFrustum(t){return this._frustums[t]}intersectsObject(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].intersectsObject(t))return!0;return!1}intersectsSprite(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].intersectsSprite(t))return!0;return!1}intersectsSphere(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].intersectsSphere(t))return!0;return!1}intersectsBox(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].intersectsBox(t))return!0;return!1}containsPoint(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].containsPoint(t))return!0;return!1}copy(t){this.coordinateSystem=t.coordinateSystem;let e=this._frustums,n=t._frustums;for(let s=0;s<t._count;s++)e[s]===void 0&&(e[s]=new zi),e[s].copy(n[s]);return this._count=t._count,this}clone(){return new i().copy(this)}};var Ys=class extends Si{constructor(t){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new Gt(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(t)}copy(t){return super.copy(t),this.color.copy(t.color),this.map=t.map,this.alphaMap=t.alphaMap,this.size=t.size,this.sizeAttenuation=t.sizeAttenuation,this.fog=t.fog,this}},ou=new ae,lc=new Xs,ka=new Mi,za=new O,Dr=class extends Ke{constructor(t=new Ne,e=new Ys){super(),this.isPoints=!0,this.type="Points",this.geometry=t,this.material=e,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(t,e){return super.copy(t,e),t.morphTargetInfluences!==void 0?this.morphTargetInfluences=t.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,t.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},t.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(t.material)?t.material.slice():t.material,this.geometry=t.geometry,this}intersectsFrustum(t){return t.intersectsObject(this)}raycast(t,e){let n=this.geometry,s=this.matrixWorld,r=t.params.Points.threshold,a=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),ka.copy(n.boundingSphere),ka.applyMatrix4(s),ka.radius+=r,t.ray.intersectsSphere(ka)===!1)return;ou.copy(s).invert(),lc.copy(t.ray).applyMatrix4(ou);let o=r/((this.scale.x+this.scale.y+this.scale.z)/3),l=o*o,c=n.index,d=n.attributes.position;if(c!==null){let u=Math.max(0,a.start),f=Math.min(c.count,a.start+a.count);for(let m=u,_=f;m<_;m++){let p=c.getX(m);za.fromBufferAttribute(d,p),lu(za,p,l,s,t,e,this)}}else{let u=Math.max(0,a.start),f=Math.min(d.count,a.start+a.count);for(let m=u,_=f;m<_;m++)za.fromBufferAttribute(d,m),lu(za,m,l,s,t,e,this)}}updateMorphTargets(){let e=this.geometry.morphAttributes,n=Object.keys(e);if(n.length>0){let s=e[n[0]];if(s!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,a=s.length;r<a;r++){let o=s[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=r}}}}};function lu(i,t,e,n,s,r,a){let o=lc.distanceSqToPoint(i);if(o<e){let l=new O;lc.closestPointToPoint(i,l),l.applyMatrix4(n);let c=s.ray.origin.distanceTo(l);if(c<s.near||c>s.far)return;r.push({distance:c,distanceToRay:Math.sqrt(o),point:l,index:t,face:null,faceIndex:null,barycoord:null,object:a})}}var Nr=class extends dn{constructor(t=[],e=ps,n,s,r,a,o,l,c,h){super(t,e,n,s,r,a,o,l,c,h),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(t){this.image=t}},os=class extends dn{constructor(t,e,n,s,r,a,o,l,c){super(t,e,n,s,r,a,o,l,c),this.isCanvasTexture=!0,this.needsUpdate=!0}};var wi=class extends dn{constructor(t,e,n=Kn,s,r,a,o=qe,l=qe,c,h=vi,d=1){if(h!==vi&&h!==Ti)throw new Error("THREE.DepthTexture: format must be either THREE.DepthFormat or THREE.DepthStencilFormat");let u={width:t,height:e,depth:d};super(u,s,r,a,o,l,h,n,c),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(t){return super.copy(t),this.source=new Gs(Object.assign({},t.image)),this.compareFunction=t.compareFunction,this}toJSON(t){let e=super.toJSON(t);return e.compareFunction=this.compareFunction,e}},Ur=class extends wi{constructor(t,e=Kn,n=ps,s,r,a=qe,o=qe,l,c=vi){let h={width:t,height:t,depth:1},d=[h,h,h,h,h,h];super(t,t,e,n,s,r,a,o,l,c),this.image=d,this.isCubeDepthTexture=!0,this.isCubeTexture=!0}get images(){return this.image}set images(t){this.image=t}},Fr=class extends dn{constructor(t=null){super(),this.sourceTexture=t,this.isExternalTexture=!0}copy(t){return super.copy(t),this.sourceTexture=t.sourceTexture,this}},je=class i extends Ne{constructor(t=1,e=1,n=1,s=1,r=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:t,height:e,depth:n,widthSegments:s,heightSegments:r,depthSegments:a};let o=this;s=Math.floor(s),r=Math.floor(r),a=Math.floor(a);let l=[],c=[],h=[],d=[],u=0,f=0;m("z","y","x",-1,-1,n,e,t,a,r,0),m("z","y","x",1,-1,n,e,-t,a,r,1),m("x","z","y",1,1,t,n,e,s,a,2),m("x","z","y",1,-1,t,n,-e,s,a,3),m("x","y","z",1,-1,t,e,n,s,r,4),m("x","y","z",-1,-1,t,e,-n,s,r,5),this.setIndex(l),this.setAttribute("position",new oe(c,3)),this.setAttribute("normal",new oe(h,3)),this.setAttribute("uv",new oe(d,2));function m(_,p,g,y,T,M,w,E,x,b,P){let C=M/x,D=w/b,N=M/2,V=w/2,L=E/2,X=x+1,Z=b+1,W=0,at=0,$=new O;for(let et=0;et<Z;et++){let rt=et*D-V;for(let Ct=0;Ct<X;Ct++){let Vt=Ct*C-N;$[_]=Vt*y,$[p]=rt*T,$[g]=L,c.push($.x,$.y,$.z),$[_]=0,$[p]=0,$[g]=E>0?1:-1,h.push($.x,$.y,$.z),d.push(Ct/x),d.push(1-et/b),W+=1}}for(let et=0;et<b;et++)for(let rt=0;rt<x;rt++){let Ct=u+rt+X*et,Vt=u+rt+X*(et+1),R=u+(rt+1)+X*(et+1),F=u+(rt+1)+X*et;l.push(Ct,Vt,F),l.push(Vt,R,F),at+=6}o.addGroup(f,at,P),f+=at,u+=W}}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.width,t.height,t.depth,t.widthSegments,t.heightSegments,t.depthSegments)}};var Or=class i extends Ne{constructor(t=1,e=32,n=0,s=Math.PI*2){super(),this.type="CircleGeometry",this.parameters={radius:t,segments:e,thetaStart:n,thetaLength:s},e=Math.max(3,e);let r=[],a=[],o=[],l=[],c=new O,h=new Zt;a.push(0,0,0),o.push(0,0,1),l.push(.5,.5);for(let d=0,u=3;d<=e;d++,u+=3){let f=n+d/e*s;c.x=t*Math.cos(f),c.y=t*Math.sin(f),a.push(c.x,c.y,c.z),o.push(0,0,1),h.x=(a[u]/t+1)/2,h.y=(a[u+1]/t+1)/2,l.push(h.x,h.y)}for(let d=1;d<=e;d++)r.push(d,d+1,0);this.setIndex(r),this.setAttribute("position",new oe(a,3)),this.setAttribute("normal",new oe(o,3)),this.setAttribute("uv",new oe(l,2))}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.radius,t.segments,t.thetaStart,t.thetaLength)}},me=class i extends Ne{constructor(t=1,e=1,n=1,s=32,r=1,a=!1,o=0,l=Math.PI*2){super(),this.type="CylinderGeometry",this.parameters={radiusTop:t,radiusBottom:e,height:n,radialSegments:s,heightSegments:r,openEnded:a,thetaStart:o,thetaLength:l};let c=this;s=Math.floor(s),r=Math.floor(r);let h=[],d=[],u=[],f=[],m=0,_=[],p=n/2,g=0;y(),a===!1&&(t>0&&T(!0),e>0&&T(!1)),this.setIndex(h),this.setAttribute("position",new oe(d,3)),this.setAttribute("normal",new oe(u,3)),this.setAttribute("uv",new oe(f,2));function y(){let M=new O,w=new O,E=0,x=(e-t)/n;for(let b=0;b<=r;b++){let P=[],C=b/r,D=C*(e-t)+t;for(let N=0;N<=s;N++){let V=N/s,L=V*l+o,X=Math.sin(L),Z=Math.cos(L);w.x=D*X,w.y=-C*n+p,w.z=D*Z,d.push(w.x,w.y,w.z),M.set(X,x,Z).normalize(),u.push(M.x,M.y,M.z),f.push(V,1-C),P.push(m++)}_.push(P)}for(let b=0;b<s;b++)for(let P=0;P<r;P++){let C=_[P][b],D=_[P+1][b],N=_[P+1][b+1],V=_[P][b+1];(t>0||P!==0)&&(h.push(C,D,V),E+=3),(e>0||P!==r-1)&&(h.push(D,N,V),E+=3)}c.addGroup(g,E,0),g+=E}function T(M){let w=m,E=new Zt,x=new O,b=0,P=M===!0?t:e,C=M===!0?1:-1;for(let N=1;N<=s;N++)d.push(0,p*C,0),u.push(0,C,0),f.push(.5,.5),m++;let D=m;for(let N=0;N<=s;N++){let L=N/s*l+o,X=Math.cos(L),Z=Math.sin(L);x.x=P*Z,x.y=p*C,x.z=P*X,d.push(x.x,x.y,x.z),u.push(0,C,0),E.x=X*.5+.5,E.y=Z*.5*C+.5,f.push(E.x,E.y),m++}for(let N=0;N<s;N++){let V=w+N,L=D+N;M===!0?h.push(L,L+1,V):h.push(L+1,L,V),b+=3}c.addGroup(g,b,M===!0?1:2),g+=b}}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.radiusTop,t.radiusBottom,t.height,t.radialSegments,t.heightSegments,t.openEnded,t.thetaStart,t.thetaLength)}},Ue=class i extends me{constructor(t=1,e=1,n=32,s=1,r=!1,a=0,o=Math.PI*2){super(0,t,e,n,s,r,a,o),this.type="ConeGeometry",this.parameters={radius:t,height:e,radialSegments:n,heightSegments:s,openEnded:r,thetaStart:a,thetaLength:o}}static fromJSON(t){return new i(t.radius,t.height,t.radialSegments,t.heightSegments,t.openEnded,t.thetaStart,t.thetaLength)}},$s=class i extends Ne{constructor(t=[],e=[],n=1,s=0){super(),this.type="PolyhedronGeometry",this.parameters={vertices:t,indices:e,radius:n,detail:s};let r=[],a=[];o(s),c(n),h(),this.setAttribute("position",new oe(r,3)),this.setAttribute("normal",new oe(r.slice(),3)),this.setAttribute("uv",new oe(a,2)),s===0?this.computeVertexNormals():this.normalizeNormals();function o(y){let T=new O,M=new O,w=new O;for(let E=0;E<e.length;E+=3)f(e[E+0],T),f(e[E+1],M),f(e[E+2],w),l(T,M,w,y)}function l(y,T,M,w){let E=w+1,x=[];for(let b=0;b<=E;b++){x[b]=[];let P=y.clone().lerp(M,b/E),C=T.clone().lerp(M,b/E),D=E-b;for(let N=0;N<=D;N++)N===0&&b===E?x[b][N]=P:x[b][N]=P.clone().lerp(C,N/D)}for(let b=0;b<E;b++)for(let P=0;P<2*(E-b)-1;P++){let C=Math.floor(P/2);P%2===0?(u(x[b][C+1]),u(x[b+1][C]),u(x[b][C])):(u(x[b][C+1]),u(x[b+1][C+1]),u(x[b+1][C]))}}function c(y){let T=new O;for(let M=0;M<r.length;M+=3)T.x=r[M+0],T.y=r[M+1],T.z=r[M+2],T.normalize().multiplyScalar(y),r[M+0]=T.x,r[M+1]=T.y,r[M+2]=T.z}function h(){let y=new O;for(let T=0;T<r.length;T+=3){y.x=r[T+0],y.y=r[T+1],y.z=r[T+2];let M=p(y)/2/Math.PI+.5,w=g(y)/Math.PI+.5;a.push(M,1-w)}m(),d()}function d(){for(let y=0;y<a.length;y+=6){let T=a[y+0],M=a[y+2],w=a[y+4],E=Math.max(T,M,w),x=Math.min(T,M,w);E>.9&&x<.1&&(T<.2&&(a[y+0]+=1),M<.2&&(a[y+2]+=1),w<.2&&(a[y+4]+=1))}}function u(y){r.push(y.x,y.y,y.z)}function f(y,T){let M=y*3;T.x=t[M+0],T.y=t[M+1],T.z=t[M+2]}function m(){let y=new O,T=new O,M=new O,w=new O,E=new Zt,x=new Zt,b=new Zt;for(let P=0,C=0;P<r.length;P+=9,C+=6){y.set(r[P+0],r[P+1],r[P+2]),T.set(r[P+3],r[P+4],r[P+5]),M.set(r[P+6],r[P+7],r[P+8]),E.set(a[C+0],a[C+1]),x.set(a[C+2],a[C+3]),b.set(a[C+4],a[C+5]),w.copy(y).add(T).add(M).divideScalar(3);let D=p(w);_(E,C+0,y,D),_(x,C+2,T,D),_(b,C+4,M,D)}}function _(y,T,M,w){w<0&&y.x===1&&(a[T]=y.x-1),M.x===0&&M.z===0&&(a[T]=w/2/Math.PI+.5)}function p(y){return Math.atan2(y.z,-y.x)}function g(y){return Math.atan2(-y.y,Math.sqrt(y.x*y.x+y.z*y.z))}}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.vertices,t.indices,t.radius,t.detail)}},Hi=class i extends $s{constructor(t=1,e=0){let n=(1+Math.sqrt(5))/2,s=1/n,r=[-1,-1,-1,-1,-1,1,-1,1,-1,-1,1,1,1,-1,-1,1,-1,1,1,1,-1,1,1,1,0,-s,-n,0,-s,n,0,s,-n,0,s,n,-s,-n,0,-s,n,0,s,-n,0,s,n,0,-n,0,-s,n,0,-s,-n,0,s,n,0,s],a=[3,11,7,3,7,15,3,15,13,7,19,17,7,17,6,7,6,15,17,4,8,17,8,10,17,10,6,8,0,16,8,16,2,8,2,10,0,12,1,0,1,18,0,18,16,6,10,2,6,2,13,6,13,15,2,16,18,2,18,3,2,3,13,18,1,9,18,9,11,18,11,3,4,14,12,4,12,0,4,0,8,11,9,5,11,5,19,11,19,7,19,5,14,19,14,4,19,4,17,1,12,14,1,14,5,1,5,9];super(r,a,t,e),this.type="DodecahedronGeometry",this.parameters={radius:t,detail:e}}static fromJSON(t){return new i(t.radius,t.detail)}};var Bn=class i extends $s{constructor(t=1,e=0){let n=(1+Math.sqrt(5))/2,s=[-1,n,0,1,n,0,-1,-n,0,1,-n,0,0,-1,n,0,1,n,0,-1,-n,0,1,-n,n,0,-1,n,0,1,-n,0,-1,-n,0,1],r=[0,11,5,0,5,1,0,1,7,0,7,10,0,10,11,1,5,9,5,11,4,11,10,2,10,7,6,7,1,8,3,9,4,3,4,2,3,2,6,3,6,8,3,8,9,4,9,5,2,4,11,6,2,10,8,6,7,9,8,1];super(s,r,t,e),this.type="IcosahedronGeometry",this.parameters={radius:t,detail:e}}static fromJSON(t){return new i(t.radius,t.detail)}};var Gi=class i extends $s{constructor(t=1,e=0){let n=[1,0,0,-1,0,0,0,1,0,0,-1,0,0,0,1,0,0,-1],s=[0,2,4,0,4,3,0,3,5,0,5,2,1,2,5,1,5,3,1,3,4,1,4,2];super(n,s,t,e),this.type="OctahedronGeometry",this.parameters={radius:t,detail:e}}static fromJSON(t){return new i(t.radius,t.detail)}},Rn=class i extends Ne{constructor(t=1,e=1,n=1,s=1){super(),this.type="PlaneGeometry",this.parameters={width:t,height:e,widthSegments:n,heightSegments:s};let r=t/2,a=e/2,o=Math.floor(n),l=Math.floor(s),c=o+1,h=l+1,d=t/o,u=e/l,f=[],m=[],_=[],p=[];for(let g=0;g<h;g++){let y=g*u-a;for(let T=0;T<c;T++){let M=T*d-r;m.push(M,-y,0),_.push(0,0,1),p.push(T/o),p.push(1-g/l)}}for(let g=0;g<l;g++)for(let y=0;y<o;y++){let T=y+c*g,M=y+c*(g+1),w=y+1+c*(g+1),E=y+1+c*g;f.push(T,M,E),f.push(M,w,E)}this.setIndex(f),this.setAttribute("position",new oe(m,3)),this.setAttribute("normal",new oe(_,3)),this.setAttribute("uv",new oe(p,2))}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.width,t.height,t.widthSegments,t.heightSegments)}},kn=class i extends Ne{constructor(t=.5,e=1,n=32,s=1,r=0,a=Math.PI*2){super(),this.type="RingGeometry",this.parameters={innerRadius:t,outerRadius:e,thetaSegments:n,phiSegments:s,thetaStart:r,thetaLength:a},n=Math.max(3,n),s=Math.max(1,s);let o=[],l=[],c=[],h=[],d=t,u=(e-t)/s,f=new O,m=new Zt;for(let _=0;_<=s;_++){for(let p=0;p<=n;p++){let g=r+p/n*a;f.x=d*Math.cos(g),f.y=d*Math.sin(g),l.push(f.x,f.y,f.z),c.push(0,0,1),m.x=(f.x/e+1)/2,m.y=(f.y/e+1)/2,h.push(m.x,m.y)}d+=u}for(let _=0;_<s;_++){let p=_*(n+1);for(let g=0;g<n;g++){let y=g+p,T=y,M=y+n+1,w=y+n+2,E=y+1;o.push(T,M,E),o.push(M,w,E)}}this.setIndex(o),this.setAttribute("position",new oe(l,3)),this.setAttribute("normal",new oe(c,3)),this.setAttribute("uv",new oe(h,2))}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.innerRadius,t.outerRadius,t.thetaSegments,t.phiSegments,t.thetaStart,t.thetaLength)}};var zn=class i extends Ne{constructor(t=1,e=32,n=16,s=0,r=Math.PI*2,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:t,widthSegments:e,heightSegments:n,phiStart:s,phiLength:r,thetaStart:a,thetaLength:o},e=Math.max(3,Math.floor(e)),n=Math.max(2,Math.floor(n));let l=Math.min(a+o,Math.PI),c=0,h=[],d=new O,u=new O,f=[],m=[],_=[],p=[];for(let g=0;g<=n;g++){let y=[],T=g/n,M=a+T*o,w=t*Math.cos(M),E=Math.sqrt(t*t-w*w),x=0;g===0&&a===0?x=.5/e:g===n&&l===Math.PI&&(x=-.5/e);for(let b=0;b<=e;b++){let P=b/e,C=s+P*r;d.x=-E*Math.cos(C),d.y=w,d.z=E*Math.sin(C),m.push(d.x,d.y,d.z),u.copy(d).normalize(),_.push(u.x,u.y,u.z),p.push(P+x,1-T),y.push(c++)}h.push(y)}for(let g=0;g<n;g++)for(let y=0;y<e;y++){let T=h[g][y+1],M=h[g][y],w=h[g+1][y],E=h[g+1][y+1];(g!==0||a>0)&&f.push(T,M,E),(g!==n-1||l<Math.PI)&&f.push(M,w,E)}this.setIndex(f),this.setAttribute("position",new oe(m,3)),this.setAttribute("normal",new oe(_,3)),this.setAttribute("uv",new oe(p,2))}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.radius,t.widthSegments,t.heightSegments,t.phiStart,t.phiLength,t.thetaStart,t.thetaLength)}};var Br=class i extends Ne{constructor(t=1,e=.4,n=12,s=48,r=Math.PI*2,a=0,o=Math.PI*2){super(),this.type="TorusGeometry",this.parameters={radius:t,tube:e,radialSegments:n,tubularSegments:s,arc:r,thetaStart:a,thetaLength:o},n=Math.floor(n),s=Math.floor(s);let l=[],c=[],h=[],d=[],u=new O,f=new O,m=new O;for(let _=0;_<=n;_++){let p=a+_/n*o;for(let g=0;g<=s;g++){let y=g/s*r;f.x=(t+e*Math.cos(p))*Math.cos(y),f.y=(t+e*Math.cos(p))*Math.sin(y),f.z=e*Math.sin(p),c.push(f.x,f.y,f.z),u.x=t*Math.cos(y),u.y=t*Math.sin(y),m.subVectors(f,u).normalize(),h.push(m.x,m.y,m.z),d.push(g/s),d.push(_/n)}}for(let _=1;_<=n;_++)for(let p=1;p<=s;p++){let g=(s+1)*_+p-1,y=(s+1)*(_-1)+p-1,T=(s+1)*(_-1)+p,M=(s+1)*_+p;l.push(g,y,M),l.push(y,T,M)}this.setIndex(l),this.setAttribute("position",new oe(c,3)),this.setAttribute("normal",new oe(h,3)),this.setAttribute("uv",new oe(d,2))}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.radius,t.tube,t.radialSegments,t.tubularSegments,t.arc,t.thetaStart,t.thetaLength)}};function gs(i){let t={};for(let e in i){t[e]={};for(let n in i[e]){let s=i[e][n];if(cu(s))s.isRenderTargetTexture?(Ht("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),t[e][n]=null):t[e][n]=s.clone();else if(Array.isArray(s))if(cu(s[0])){let r=[];for(let a=0,o=s.length;a<o;a++)r[a]=s[a].clone();t[e][n]=r}else t[e][n]=s.slice();else t[e][n]=s}}return t}function ln(i){let t={};for(let e=0;e<i.length;e++){let n=gs(i[e]);for(let s in n)t[s]=n[s]}return t}function cu(i){return i&&(i.isColor||i.isMatrix3||i.isMatrix4||i.isVector2||i.isVector3||i.isVector4||i.isTexture||i.isQuaternion)}function kp(i){let t=[];for(let e=0;e<i.length;e++)t.push(i[e].clone());return t}function zc(i){let t=i.getRenderTarget();return t===null?i.outputColorSpace:t.isXRRenderTarget===!0?t.texture.colorSpace:ie.workingColorSpace}var sd={clone:gs,merge:ln},zp=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,Hp=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`,ri=class extends Si{constructor(t){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=zp,this.fragmentShader=Hp,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,t!==void 0&&this.setValues(t)}copy(t){return super.copy(t),this.fragmentShader=t.fragmentShader,this.vertexShader=t.vertexShader,this.uniforms=gs(t.uniforms),this.uniformsGroups=kp(t.uniformsGroups),this.defines=Object.assign({},t.defines),this.wireframe=t.wireframe,this.wireframeLinewidth=t.wireframeLinewidth,this.fog=t.fog,this.lights=t.lights,this.clipping=t.clipping,this.extensions=Object.assign({},t.extensions),this.glslVersion=t.glslVersion,this.defaultAttributeValues=Object.assign({},t.defaultAttributeValues),this.index0AttributeName=t.index0AttributeName,this.uniformsNeedUpdate=t.uniformsNeedUpdate,this}toJSON(t){let e=super.toJSON(t);e.glslVersion=this.glslVersion,e.uniforms={};for(let s in this.uniforms){let a=this.uniforms[s].value;a&&a.isTexture?e.uniforms[s]={type:"t",value:a.toJSON(t).uuid}:a&&a.isColor?e.uniforms[s]={type:"c",value:a.getHex()}:a&&a.isVector2?e.uniforms[s]={type:"v2",value:a.toArray()}:a&&a.isVector3?e.uniforms[s]={type:"v3",value:a.toArray()}:a&&a.isVector4?e.uniforms[s]={type:"v4",value:a.toArray()}:a&&a.isMatrix3?e.uniforms[s]={type:"m3",value:a.toArray()}:a&&a.isMatrix4?e.uniforms[s]={type:"m4",value:a.toArray()}:e.uniforms[s]={value:a}}Object.keys(this.defines).length>0&&(e.defines=this.defines),e.vertexShader=this.vertexShader,e.fragmentShader=this.fragmentShader,e.lights=this.lights,e.clipping=this.clipping;let n={};for(let s in this.extensions)this.extensions[s]===!0&&(n[s]=!0);return Object.keys(n).length>0&&(e.extensions=n),e}fromJSON(t,e){if(super.fromJSON(t,e),t.uniforms!==void 0)for(let n in t.uniforms){let s=t.uniforms[n];switch(this.uniforms[n]={},s.type){case"t":this.uniforms[n].value=e[s.value]||null;break;case"c":this.uniforms[n].value=new Gt().setHex(s.value);break;case"v2":this.uniforms[n].value=new Zt().fromArray(s.value);break;case"v3":this.uniforms[n].value=new O().fromArray(s.value);break;case"v4":this.uniforms[n].value=new Ee().fromArray(s.value);break;case"m3":this.uniforms[n].value=new Yt().fromArray(s.value);break;case"m4":this.uniforms[n].value=new ae().fromArray(s.value);break;default:this.uniforms[n].value=s.value}}if(t.defines!==void 0&&(this.defines=t.defines),t.vertexShader!==void 0&&(this.vertexShader=t.vertexShader),t.fragmentShader!==void 0&&(this.fragmentShader=t.fragmentShader),t.glslVersion!==void 0&&(this.glslVersion=t.glslVersion),t.extensions!==void 0)for(let n in t.extensions)this.extensions[n]=t.extensions[n];return t.lights!==void 0&&(this.lights=t.lights),t.clipping!==void 0&&(this.clipping=t.clipping),this}},ro=class extends ri{constructor(t){super(t),this.isRawShaderMaterial=!0,this.type="RawShaderMaterial"}},Hn=class extends Si{constructor(t){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new Gt(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new Gt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=cl,this.normalScale=new Zt(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Jn,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(t)}copy(t){return super.copy(t),this.defines={STANDARD:""},this.color.copy(t.color),this.roughness=t.roughness,this.metalness=t.metalness,this.map=t.map,this.lightMap=t.lightMap,this.lightMapIntensity=t.lightMapIntensity,this.aoMap=t.aoMap,this.aoMapIntensity=t.aoMapIntensity,this.emissive.copy(t.emissive),this.emissiveMap=t.emissiveMap,this.emissiveIntensity=t.emissiveIntensity,this.bumpMap=t.bumpMap,this.bumpScale=t.bumpScale,this.normalMap=t.normalMap,this.normalMapType=t.normalMapType,this.normalScale.copy(t.normalScale),this.displacementMap=t.displacementMap,this.displacementScale=t.displacementScale,this.displacementBias=t.displacementBias,this.roughnessMap=t.roughnessMap,this.metalnessMap=t.metalnessMap,this.alphaMap=t.alphaMap,this.envMap=t.envMap,this.envMapRotation.copy(t.envMapRotation),this.envMapIntensity=t.envMapIntensity,this.wireframe=t.wireframe,this.wireframeLinewidth=t.wireframeLinewidth,this.wireframeLinecap=t.wireframeLinecap,this.wireframeLinejoin=t.wireframeLinejoin,this.flatShading=t.flatShading,this.fog=t.fog,this}};var ao=class extends Si{constructor(t){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=Gu,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(t)}copy(t){return super.copy(t),this.depthPacking=t.depthPacking,this.map=t.map,this.alphaMap=t.alphaMap,this.displacementMap=t.displacementMap,this.displacementScale=t.displacementScale,this.displacementBias=t.displacementBias,this.wireframe=t.wireframe,this.wireframeLinewidth=t.wireframeLinewidth,this}},oo=class extends Si{constructor(t){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(t)}copy(t){return super.copy(t),this.map=t.map,this.alphaMap=t.alphaMap,this.displacementMap=t.displacementMap,this.displacementScale=t.displacementScale,this.displacementBias=t.displacementBias,this}};function Ds(i,t){return!i||i.constructor===t?i:typeof t.BYTES_PER_ELEMENT=="number"?new t(i):Array.prototype.slice.call(i)}function Ha(i){return i!==void 0&&i.inTangents!==void 0&&i.outTangents!==void 0}var Vi=class{constructor(t,e,n,s){this.parameterPositions=t,this._cachedIndex=0,this.resultBuffer=s!==void 0?s:new e.constructor(n),this.sampleValues=e,this.valueSize=n,this.settings=null,this.DefaultSettings_={}}evaluate(t){let e=this.parameterPositions,n=this._cachedIndex,s=e[n],r=e[n-1];n:{t:{let a;e:{i:if(!(t<s)){for(let o=n+2;;){if(s===void 0){if(t<r)break i;return n=e.length,this._cachedIndex=n,this.copySampleValue_(n-1)}if(n===o)break;if(r=s,s=e[++n],t<s)break t}a=e.length;break e}if(!(t>=r)){let o=e[1];t<o&&(n=2,r=o);for(let l=n-2;;){if(r===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(n===l)break;if(s=r,r=e[--n-1],t>=r)break t}a=n,n=0;break e}break n}for(;n<a;){let o=n+a>>>1;t<e[o]?a=o:n=o+1}if(s=e[n],r=e[n-1],r===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(s===void 0)return n=e.length,this._cachedIndex=n,this.copySampleValue_(n-1)}this._cachedIndex=n,this.intervalChanged_(n,r,s)}return this.interpolate_(n,r,t,s)}getSettings_(){return this.settings||this.DefaultSettings_}copySampleValue_(t){let e=this.resultBuffer,n=this.sampleValues,s=this.valueSize,r=t*s;for(let a=0;a!==s;++a)e[a]=n[r+a];return e}interpolate_(){throw new Error("THREE.Interpolant: Call to abstract method.")}intervalChanged_(){}},lo=class extends Vi{constructor(t,e,n,s){super(t,e,n,s),this._weightPrev=-0,this._offsetPrev=-0,this._weightNext=-0,this._offsetNext=-0,this.DefaultSettings_={endingStart:rc,endingEnd:rc}}intervalChanged_(t,e,n){let s=this.parameterPositions,r=t-2,a=t+1,o=s[r],l=s[a];if(o===void 0)switch(this.getSettings_().endingStart){case ac:r=t,o=2*e-n;break;case oc:r=s.length-2,o=e+s[r]-s[r+1];break;default:r=t,o=n}if(l===void 0)switch(this.getSettings_().endingEnd){case ac:a=t,l=2*n-e;break;case oc:a=1,l=n+s[1]-s[0];break;default:a=t-1,l=e}let c=(n-e)*.5,h=this.valueSize;this._weightPrev=c/(e-o),this._weightNext=c/(l-n),this._offsetPrev=r*h,this._offsetNext=a*h}interpolate_(t,e,n,s){let r=this.resultBuffer,a=this.sampleValues,o=this.valueSize,l=t*o,c=l-o,h=this._offsetPrev,d=this._offsetNext,u=this._weightPrev,f=this._weightNext,m=(n-e)/(s-e),_=m*m,p=_*m,g=-u*p+2*u*_-u*m,y=(1+u)*p+(-1.5-2*u)*_+(-.5+u)*m+1,T=(-1-f)*p+(1.5+f)*_+.5*m,M=f*p-f*_;for(let w=0;w!==o;++w)r[w]=g*a[h+w]+y*a[c+w]+T*a[l+w]+M*a[d+w];return r}},co=class extends Vi{constructor(t,e,n,s){super(t,e,n,s)}interpolate_(t,e,n,s){let r=this.resultBuffer,a=this.sampleValues,o=this.valueSize,l=t*o,c=l-o,h=(n-e)/(s-e),d=1-h;for(let u=0;u!==o;++u)r[u]=a[c+u]*d+a[l+u]*h;return r}},ho=class extends Vi{constructor(t,e,n,s){super(t,e,n,s)}interpolate_(t){return this.copySampleValue_(t-1)}},uo=class extends Vi{interpolate_(t,e,n,s){let r=this.resultBuffer,a=this.sampleValues,o=this.valueSize,l=t*o,c=l-o,h=this.inTangents,d=this.outTangents;if(!h||!d){let m=(n-e)/(s-e),_=1-m;for(let p=0;p!==o;++p)r[p]=a[c+p]*_+a[l+p]*m;return r}let u=o*2,f=t-1;for(let m=0;m!==o;++m){let _=a[c+m],p=a[l+m],g=f*u+m*2,y=d[g],T=d[g+1],M=t*u+m*2,w=h[M],E=h[M+1],x=Vp(n,e,y,w,s);r[m]=rd(x,_,T,E,p)}return r}};function rd(i,t,e,n,s){let r=1-i;return r*r*r*t+3*r*r*i*e+3*r*i*i*n+i*i*i*s}function Gp(i,t,e,n,s){let r=1-i;return 3*r*r*(e-t)+6*r*i*(n-e)+3*i*i*(s-n)}function Vp(i,t,e,n,s){let r=(i-t)/(s-t);for(let a=0;a<8;a++){let o=rd(r,t,e,n,s)-i;if(Math.abs(o)<1e-10)break;let l=Gp(r,t,e,n,s);if(Math.abs(l)<1e-10)break;r=Math.max(0,Math.min(1,r-o/l))}return r}var Cn=class{constructor(t,e,n,s){if(t===void 0)throw new Error("THREE.KeyframeTrack: track name is undefined");if(e===void 0||e.length===0)throw new Error("THREE.KeyframeTrack: no keyframes in track named "+t);this.name=t,this.times=Ds(e,this.TimeBufferType),this.values=Ds(n,this.ValueBufferType),this.setInterpolation(s||this.DefaultInterpolation)}static toJSON(t){let e=t.constructor,n;if(e.toJSON!==this.toJSON)n=e.toJSON(t);else{n={name:t.name,times:Ds(t.times,Array),values:Ds(t.values,Array)};let s=t.getInterpolation();s!==t.DefaultInterpolation&&(n.interpolation=s),Ha(t.settings)&&(n.settings={inTangents:Ds(t.settings.inTangents,Array),outTangents:Ds(t.settings.outTangents,Array)})}return n.type=t.ValueTypeName,n}InterpolantFactoryMethodDiscrete(t){return new ho(this.times,this.values,this.getValueSize(),t)}InterpolantFactoryMethodLinear(t){return new co(this.times,this.values,this.getValueSize(),t)}InterpolantFactoryMethodSmooth(t){return new lo(this.times,this.values,this.getValueSize(),t)}InterpolantFactoryMethodBezier(t){let e=new uo(this.times,this.values,this.getValueSize(),t);return this.settings&&(e.inTangents=this.settings.inTangents,e.outTangents=this.settings.outTangents),e}setInterpolation(t){let e;switch(t){case wr:e=this.InterpolantFactoryMethodDiscrete;break;case to:e=this.InterpolantFactoryMethodLinear;break;case Wa:e=this.InterpolantFactoryMethodSmooth;break;case sc:e=this.InterpolantFactoryMethodBezier;break}if(e===void 0){let n="unsupported interpolation for "+this.ValueTypeName+" keyframe track named "+this.name;if(this.createInterpolant===void 0)if(t!==this.DefaultInterpolation)this.setInterpolation(this.DefaultInterpolation);else throw new Error(n);return Ht("KeyframeTrack:",n),this}return this.createInterpolant=e,this}getInterpolation(){switch(this.createInterpolant){case this.InterpolantFactoryMethodDiscrete:return wr;case this.InterpolantFactoryMethodLinear:return to;case this.InterpolantFactoryMethodSmooth:return Wa;case this.InterpolantFactoryMethodBezier:return sc}}getValueSize(){return this.values.length/this.times.length}shift(t){if(t!==0){let e=this.times;for(let n=0,s=e.length;n!==s;++n)e[n]+=t;Ha(this.settings)&&(hu(this.settings.inTangents,t),hu(this.settings.outTangents,t))}return this}scale(t){if(t!==1){let e=this.times;for(let n=0,s=e.length;n!==s;++n)e[n]*=t;Ha(this.settings)&&(uu(this.settings.inTangents,t),uu(this.settings.outTangents,t))}return this}trim(t,e){let n=this.times,s=n.length,r=0,a=s-1;for(;r!==s&&n[r]<t;)++r;for(;a!==-1&&n[a]>e;)--a;if(++a,r!==0||a!==s){r>=a&&(a=Math.max(a,1),r=a-1);let o=this.getValueSize();this.times=n.slice(r,a),this.values=this.values.slice(r*o,a*o)}return this}validate(){let t=!0,e=this.getValueSize();e-Math.floor(e)!==0&&(Wt("KeyframeTrack: Invalid value size in track.",this),t=!1);let n=this.times,s=this.values,r=n.length;r===0&&(Wt("KeyframeTrack: Track is empty.",this),t=!1);let a=null;for(let o=0;o!==r;o++){let l=n[o];if(typeof l=="number"&&isNaN(l)){Wt("KeyframeTrack: Time is not a valid number.",this,o,l),t=!1;break}if(a!==null&&a>l){Wt("KeyframeTrack: Out of order keys.",this,o,l,a),t=!1;break}a=l}if(s!==void 0&&sp(s))for(let o=0,l=s.length;o!==l;++o){let c=s[o];if(isNaN(c)){Wt("KeyframeTrack: Value is not a valid number.",this,o,c),t=!1;break}}return t}optimize(){let t=this.times.slice(),e=this.values.slice(),n=this.getValueSize(),s=this.getInterpolation()===Wa,r=t.length-1,a=1;for(let o=1;o<r;++o){let l=!1,c=t[o],h=t[o+1];if(c!==h&&(o!==1||c!==t[0]))if(s)l=!0;else{let d=o*n,u=d-n,f=d+n;for(let m=0;m!==n;++m){let _=e[d+m];if(_!==e[u+m]||_!==e[f+m]){l=!0;break}}}if(l){if(o!==a){t[a]=t[o];let d=o*n,u=a*n;for(let f=0;f!==n;++f)e[u+f]=e[d+f]}++a}}if(r>0){t[a]=t[r];for(let o=r*n,l=a*n,c=0;c!==n;++c)e[l+c]=e[o+c];++a}return a!==t.length?(this.times=t.slice(0,a),this.values=e.slice(0,a*n)):(this.times=t,this.values=e),this}clone(){let t=this.times.slice(),e=this.values.slice(),n=this.constructor,s=new n(this.name,t,e);return s.createInterpolant=this.createInterpolant,Ha(this.settings)&&(s.settings={inTangents:this.settings.inTangents.slice(),outTangents:this.settings.outTangents.slice()}),s}};function hu(i,t){for(let e=0,n=i.length;e!==n;e+=2)i[e]+=t}function uu(i,t){for(let e=0,n=i.length;e!==n;e+=2)i[e]*=t}Cn.prototype.ValueTypeName="";Cn.prototype.TimeBufferType=Float32Array;Cn.prototype.ValueBufferType=Float32Array;Cn.prototype.DefaultInterpolation=to;var Wi=class extends Cn{constructor(t,e,n){super(t,e,n)}};Wi.prototype.ValueTypeName="bool";Wi.prototype.ValueBufferType=Array;Wi.prototype.DefaultInterpolation=wr;Wi.prototype.InterpolantFactoryMethodLinear=void 0;Wi.prototype.InterpolantFactoryMethodSmooth=void 0;var fo=class extends Cn{constructor(t,e,n,s){super(t,e,n,s)}};fo.prototype.ValueTypeName="color";var po=class extends Cn{constructor(t,e,n,s){super(t,e,n,s)}};po.prototype.ValueTypeName="number";var mo=class extends Vi{constructor(t,e,n,s){super(t,e,n,s)}interpolate_(t,e,n,s){let r=this.resultBuffer,a=this.sampleValues,o=this.valueSize,l=(n-e)/(s-e),c=t*o;for(let h=c+o;c!==h;c+=4)gn.slerpFlat(r,0,a,c-o,a,c,l);return r}},kr=class extends Cn{constructor(t,e,n,s){super(t,e,n,s)}InterpolantFactoryMethodLinear(t){return new mo(this.times,this.values,this.getValueSize(),t)}};kr.prototype.ValueTypeName="quaternion";kr.prototype.InterpolantFactoryMethodSmooth=void 0;var Xi=class extends Cn{constructor(t,e,n){super(t,e,n)}};Xi.prototype.ValueTypeName="string";Xi.prototype.ValueBufferType=Array;Xi.prototype.DefaultInterpolation=wr;Xi.prototype.InterpolantFactoryMethodLinear=void 0;Xi.prototype.InterpolantFactoryMethodSmooth=void 0;var go=class extends Cn{constructor(t,e,n,s){super(t,e,n,s)}};go.prototype.ValueTypeName="vector";var xo=class{constructor(t,e,n){let s=this,r=!1,a=0,o=0,l,c=[];this.onStart=void 0,this.onLoad=t,this.onProgress=e,this.onError=n,this._abortController=null,this.itemStart=function(h){o++,r===!1&&s.onStart!==void 0&&s.onStart(h,a,o),r=!0},this.itemEnd=function(h){a++,s.onProgress!==void 0&&s.onProgress(h,a,o),a===o&&(r=!1,s.onLoad!==void 0&&s.onLoad())},this.itemError=function(h){s.onError!==void 0&&s.onError(h)},this.resolveURL=function(h){return h=h.normalize("NFC"),l?l(h):h},this.setURLModifier=function(h){return l=h,this},this.addHandler=function(h,d){return c.push(h,d),this},this.removeHandler=function(h){let d=c.indexOf(h);return d!==-1&&c.splice(d,2),this},this.getHandler=function(h){for(let d=0,u=c.length;d<u;d+=2){let f=c[d],m=c[d+1];if(f.global&&(f.lastIndex=0),f.test(h))return m}return null},this.abort=function(){return this.abortController.abort(),this._abortController=null,this}}get abortController(){return this._abortController||(this._abortController=new AbortController),this._abortController}},ad=new xo,_o=class{constructor(t){this.manager=t!==void 0?t:ad,this.crossOrigin="anonymous",this.withCredentials=!1,this.path="",this.resourcePath="",this.requestHeader={},this.priority="auto",this.cache="default",typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}load(){}loadAsync(t,e){let n=this;return new Promise(function(s,r){n.load(t,s,e,r)})}parse(){}setCrossOrigin(t){return this.crossOrigin=t,this}setWithCredentials(t){return this.withCredentials=t,this}setPath(t){return this.path=t,this}setResourcePath(t){return this.resourcePath=t,this}setRequestHeader(t){return this.requestHeader=t,this}setPriority(t){return this.priority=t,this}setCache(t){return this.cache=t,this}abort(){return this}};_o.DEFAULT_MATERIAL_NAME="__DEFAULT";var zr=class extends Ke{static registerNode(t){this.prototype._lightNode=t}constructor(t,e=1){super(),this.isLight=!0,this.type="Light",this.color=new Gt(t),this.intensity=e}copy(t,e){return super.copy(t,e),this.color.copy(t.color),this.intensity=t.intensity,this}toJSON(t){let e=super.toJSON(t);return e.object.color=this.color.getHex(),e.object.intensity=this.intensity,e}},ls=class extends zr{constructor(t,e,n){super(t,n),this.isHemisphereLight=!0,this.type="HemisphereLight",this.position.copy(Ke.DEFAULT_UP),this.updateMatrix(),this.groundColor=new Gt(e)}copy(t,e){return super.copy(t,e),this.groundColor.copy(t.groundColor),this}toJSON(t){let e=super.toJSON(t);return e.object.groundColor=this.groundColor.getHex(),e}},ic=new ae,du=new O,fu=new O,yo=class{constructor(t){this.camera=t,this.intensity=1,this.bias=0,this.biasNode=null,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new Zt(512,512),this.mapType=_n,this.map=null,this.mapPass=null,this.matrix=new ae,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new zi,this._frameExtents=new Zt(1,1),this._viewportCount=1,this._viewports=[new Ee(0,0,1,1)]}getViewportCount(){return this._viewportCount}getCamera(){return this.camera}getFrustum(){return this._frustum}updateMatrices(t){let e=this.camera;du.setFromMatrixPosition(t.matrixWorld),e.position.copy(du),fu.setFromMatrixPosition(t.target.matrixWorld),e.lookAt(fu),e.updateMatrixWorld(),this._updateMatrix(e,this.matrix,this._frustum)}_updateMatrix(t,e,n,s){ic.multiplyMatrices(t.projectionMatrix,t.matrixWorldInverse),n.setFromProjectionMatrix(ic,t.coordinateSystem,t.reversedDepth);let r=this._frameExtents,a=s?s.z/r.x:1,o=s?s.w/r.y:1,l=s?s.x/r.x:0,c=s?s.y/r.y:0;t.coordinateSystem===ks||t.reversedDepth?e.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+c,0,0,1,0,0,0,0,1):e.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+c,0,0,.5,.5,0,0,0,1),e.multiply(ic)}getViewport(t){return this._viewports[t]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(t){return this.camera=t.camera.clone(),this.intensity=t.intensity,this.bias=t.bias,this.radius=t.radius,this.autoUpdate=t.autoUpdate,this.needsUpdate=t.needsUpdate,this.normalBias=t.normalBias,this.blurSamples=t.blurSamples,this.mapSize.copy(t.mapSize),this.mapType=t.mapType,this.biasNode=t.biasNode,this}clone(){return new this.constructor().copy(this)}toJSON(){let t={};return t.intensity=this.intensity,t.bias=this.bias,t.normalBias=this.normalBias,t.radius=this.radius,t.blurSamples=this.blurSamples,t.mapSize=this.mapSize.toArray(),t.mapType=this.mapType,t.camera=this.camera.toJSON(!1).object,delete t.camera.matrix,t}},Ga=new O,Va=new gn,ni=new O,Hr=class extends Ke{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new ae,this.projectionMatrix=new ae,this.projectionMatrixInverse=new ae,this.coordinateSystem=Fn,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(t,e){return super.copy(t,e),this.matrixWorldInverse.copy(t.matrixWorldInverse),this.projectionMatrix.copy(t.projectionMatrix),this.projectionMatrixInverse.copy(t.projectionMatrixInverse),this.coordinateSystem=t.coordinateSystem,this}getWorldDirection(t){return super.getWorldDirection(t).negate()}updateMatrixWorld(t){super.updateMatrixWorld(t),this.matrixWorld.decompose(Ga,Va,ni),ni.x===1&&ni.y===1&&ni.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Ga,Va,ni.set(1,1,1)).invert()}updateWorldMatrix(t,e,n=!1){super.updateWorldMatrix(t,e,n),this.matrixWorld.decompose(Ga,Va,ni),ni.x===1&&ni.y===1&&ni.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Ga,Va,ni.set(1,1,1)).invert()}clone(){return new this.constructor().copy(this)}},Bi=new O,pu=new Zt,mu=new Zt,Je=class extends Hr{constructor(t=50,e=1,n=.1,s=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=t,this.zoom=1,this.near=n,this.far=s,this.focus=10,this.aspect=e,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(t,e){return super.copy(t,e),this.fov=t.fov,this.zoom=t.zoom,this.near=t.near,this.far=t.far,this.focus=t.focus,this.aspect=t.aspect,this.view=t.view===null?null:Object.assign({},t.view),this.filmGauge=t.filmGauge,this.filmOffset=t.filmOffset,this}setFocalLength(t){let e=.5*this.getFilmHeight()/t;this.fov=Hs*2*Math.atan(e),this.updateProjectionMatrix()}getFocalLength(){let t=Math.tan(Sr*.5*this.fov);return .5*this.getFilmHeight()/t}getEffectiveFOV(){return Hs*2*Math.atan(Math.tan(Sr*.5*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(t,e,n){Bi.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),e.set(Bi.x,Bi.y).multiplyScalar(-t/Bi.z),Bi.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),n.set(Bi.x,Bi.y).multiplyScalar(-t/Bi.z)}getViewSize(t,e){return this.getViewBounds(t,pu,mu),e.subVectors(mu,pu)}setViewOffset(t,e,n,s,r,a){this.aspect=t/e,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=t,this.view.fullHeight=e,this.view.offsetX=n,this.view.offsetY=s,this.view.width=r,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let t=this.near,e=t*Math.tan(Sr*.5*this.fov)/this.zoom,n=2*e,s=this.aspect*n,r=-.5*s,a=this.view;if(this.view!==null&&this.view.enabled){let l=a.fullWidth,c=a.fullHeight;r+=a.offsetX*s/l,e-=a.offsetY*n/c,s*=a.width/l,n*=a.height/c}let o=this.filmOffset;o!==0&&(r+=t*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(r,r+s,e,e-n,t,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(t){let e=super.toJSON(t);return e.object.fov=this.fov,e.object.zoom=this.zoom,e.object.near=this.near,e.object.far=this.far,e.object.focus=this.focus,e.object.aspect=this.aspect,this.view!==null&&(e.object.view=Object.assign({},this.view)),e.object.filmGauge=this.filmGauge,e.object.filmOffset=this.filmOffset,e}};var Gr=class extends Hr{constructor(t=-1,e=1,n=1,s=-1,r=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=t,this.right=e,this.top=n,this.bottom=s,this.near=r,this.far=a,this.updateProjectionMatrix()}copy(t,e){return super.copy(t,e),this.left=t.left,this.right=t.right,this.top=t.top,this.bottom=t.bottom,this.near=t.near,this.far=t.far,this.zoom=t.zoom,this.view=t.view===null?null:Object.assign({},t.view),this}setViewOffset(t,e,n,s,r,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=t,this.view.fullHeight=e,this.view.offsetX=n,this.view.offsetY=s,this.view.width=r,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let t=(this.right-this.left)/(2*this.zoom),e=(this.top-this.bottom)/(2*this.zoom),n=(this.right+this.left)/2,s=(this.top+this.bottom)/2,r=n-t,a=n+t,o=s+e,l=s-e;if(this.view!==null&&this.view.enabled){let c=(this.right-this.left)/this.view.fullWidth/this.zoom,h=(this.top-this.bottom)/this.view.fullHeight/this.zoom;r+=c*this.view.offsetX,a=r+c*this.view.width,o-=h*this.view.offsetY,l=o-h*this.view.height}this.projectionMatrix.makeOrthographic(r,a,o,l,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(t){let e=super.toJSON(t);return e.object.zoom=this.zoom,e.object.left=this.left,e.object.right=this.right,e.object.top=this.top,e.object.bottom=this.bottom,e.object.near=this.near,e.object.far=this.far,this.view!==null&&(e.object.view=Object.assign({},this.view)),e}},cc=class extends yo{constructor(){super(new Gr(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}},cs=class extends zr{constructor(t,e){super(t,e),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(Ke.DEFAULT_UP),this.updateMatrix(),this.target=new Ke,this.shadow=new cc}dispose(){super.dispose(),this.shadow.dispose()}copy(t){return super.copy(t),this.target=t.target.clone(),this.shadow=t.shadow.clone(),this}toJSON(t){let e=super.toJSON(t);return e.object.shadow=this.shadow.toJSON(),e.object.target=this.target.uuid,e}};var Ns=-90,Us=1,Zs=class extends Ke{constructor(t,e,n){super(),this.type="CubeCamera",this.renderTarget=n,this.coordinateSystem=null,this.activeMipmapLevel=0;let s=new Je(Ns,Us,t,e);s.layers=this.layers,this.add(s);let r=new Je(Ns,Us,t,e);r.layers=this.layers,this.add(r);let a=new Je(Ns,Us,t,e);a.layers=this.layers,this.add(a);let o=new Je(Ns,Us,t,e);o.layers=this.layers,this.add(o);let l=new Je(Ns,Us,t,e);l.layers=this.layers,this.add(l);let c=new Je(Ns,Us,t,e);c.layers=this.layers,this.add(c)}updateCoordinateSystem(){let t=this.coordinateSystem,e=this.children.concat(),[n,s,r,a,o,l]=e;for(let c of e)this.remove(c);if(t===Fn)n.up.set(0,1,0),n.lookAt(1,0,0),s.up.set(0,1,0),s.lookAt(-1,0,0),r.up.set(0,0,-1),r.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),l.up.set(0,1,0),l.lookAt(0,0,-1);else if(t===ks)n.up.set(0,-1,0),n.lookAt(-1,0,0),s.up.set(0,-1,0),s.lookAt(1,0,0),r.up.set(0,0,1),r.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),l.up.set(0,-1,0),l.lookAt(0,0,-1);else throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+t);for(let c of e)this.add(c),c.updateMatrixWorld()}update(t,e){this.parent===null&&this.updateMatrixWorld();let{renderTarget:n,activeMipmapLevel:s}=this;this.coordinateSystem!==t.coordinateSystem&&(this.coordinateSystem=t.coordinateSystem,this.updateCoordinateSystem());let[r,a,o,l,c,h]=this.children,d=t.getRenderTarget(),u=t.getActiveCubeFace(),f=t.getActiveMipmapLevel(),m=t.xr.enabled;t.xr.enabled=!1;let _=n.texture.mipmapsAutoUpdate;n.texture.mipmapsAutoUpdate=!1;let p=!1;t.isWebGLRenderer===!0?p=t.state.buffers.depth.getReversed():p=t.reversedDepthBuffer,t.setRenderTarget(n,0,s),p&&t.autoClear===!1&&t.clearDepth(),t.render(e,r),t.setRenderTarget(n,1,s),p&&t.autoClear===!1&&t.clearDepth(),t.render(e,a),t.setRenderTarget(n,2,s),p&&t.autoClear===!1&&t.clearDepth(),t.render(e,o),t.setRenderTarget(n,3,s),p&&t.autoClear===!1&&t.clearDepth(),t.render(e,l),t.setRenderTarget(n,4,s),p&&t.autoClear===!1&&t.clearDepth(),t.render(e,c),n.texture.mipmapsAutoUpdate=_,t.setRenderTarget(n,5,s),p&&t.autoClear===!1&&t.clearDepth(),t.render(e,h),t.setRenderTarget(d,u,f),t.xr.enabled=m,n.texture.needsPMREMUpdate=!0}},vo=class extends Je{constructor(t=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=t,this.perCameraFrustumCulled=!1}},Vr=class{constructor(){this._previousTime=0,this._currentTime=0,this._startTime=performance.now(),this._delta=0,this._elapsed=0,this._timescale=1,this._document=null,this._pageVisibilityHandler=null}connect(t){this._document=t,t.hidden!==void 0&&(this._pageVisibilityHandler=Wp.bind(this),t.addEventListener("visibilitychange",this._pageVisibilityHandler,!1))}disconnect(){this._pageVisibilityHandler!==null&&(this._document.removeEventListener("visibilitychange",this._pageVisibilityHandler),this._pageVisibilityHandler=null),this._document=null}getDelta(){return this._delta/1e3}getElapsed(){return this._elapsed/1e3}getTimescale(){return this._timescale}setTimescale(t){return this._timescale=t,this}reset(){return this._currentTime=performance.now()-this._startTime,this}dispose(){this.disconnect()}update(t){return this._pageVisibilityHandler!==null&&this._document.hidden===!0?this._delta=0:(this._previousTime=this._currentTime,this._currentTime=(t!==void 0?t:performance.now())-this._startTime,this._delta=(this._currentTime-this._previousTime)*this._timescale,this._elapsed+=this._delta),this}};function Wp(){this._document.hidden===!1&&this.reset()}var Hc="\\[\\]\\.:\\/",Xp=new RegExp("["+Hc+"]","g"),Gc="[^"+Hc+"]",qp="[^"+Hc.replace("\\.","")+"]",Yp=/((?:WC+[\/:])*)/.source.replace("WC",Gc),$p=/(WCOD+)?/.source.replace("WCOD",qp),Zp=/(?:\.(WC+)(?:\[(.+)\])?)?/.source.replace("WC",Gc),Jp=/\.(WC+)(?:\[(.+)\])?/.source.replace("WC",Gc),Kp=new RegExp("^"+Yp+$p+Zp+Jp+"$"),jp=["material","materials","bones","map"],hc=class{constructor(t,e,n){let s=n||Me.parseTrackName(e);this._targetGroup=t,this._bindings=t.subscribe_(e,s)}getValue(t,e){this.bind();let n=this._targetGroup.nCachedObjects_,s=this._bindings[n];s!==void 0&&s.getValue(t,e)}setValue(t,e){let n=this._bindings;for(let s=this._targetGroup.nCachedObjects_,r=n.length;s!==r;++s)n[s].setValue(t,e)}bind(){let t=this._bindings;for(let e=this._targetGroup.nCachedObjects_,n=t.length;e!==n;++e)t[e].bind()}unbind(){let t=this._bindings;for(let e=this._targetGroup.nCachedObjects_,n=t.length;e!==n;++e)t[e].unbind()}},Me=class i{constructor(t,e,n){this.path=e,this.parsedPath=n||i.parseTrackName(e),this.node=i.findNode(t,this.parsedPath.nodeName),this.rootNode=t,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}static create(t,e,n){return t&&t.isAnimationObjectGroup?new i.Composite(t,e,n):new i(t,e,n)}static sanitizeNodeName(t){return t.replace(/\s/g,"_").replace(Xp,"")}static parseTrackName(t){let e=Kp.exec(t);if(e===null)throw new Error("THREE.PropertyBinding: Cannot parse trackName: "+t);let n={nodeName:e[2],objectName:e[3],objectIndex:e[4],propertyName:e[5],propertyIndex:e[6]},s=n.nodeName&&n.nodeName.lastIndexOf(".");if(s!==void 0&&s!==-1){let r=n.nodeName.substring(s+1);jp.indexOf(r)!==-1&&(n.nodeName=n.nodeName.substring(0,s),n.objectName=r)}if(n.propertyName===null||n.propertyName.length===0)throw new Error("THREE.PropertyBinding: can not parse propertyName from trackName: "+t);return n}static findNode(t,e){if(e===void 0||e===""||e==="."||e===-1||e===t.name||e===t.uuid)return t;if(t.skeleton){let n=t.skeleton.getBoneByName(e);if(n!==void 0)return n}if(t.children){let n=function(r){for(let a=0;a<r.length;a++){let o=r[a];if(o.name===e||o.uuid===e)return o;let l=n(o.children);if(l)return l}return null},s=n(t.children);if(s)return s}return null}_getValue_unavailable(){}_setValue_unavailable(){}_getValue_direct(t,e){t[e]=this.targetObject[this.propertyName]}_getValue_array(t,e){let n=this.resolvedProperty;for(let s=0,r=n.length;s!==r;++s)t[e++]=n[s]}_getValue_arrayElement(t,e){t[e]=this.resolvedProperty[this.propertyIndex]}_getValue_toArray(t,e){this.resolvedProperty.toArray(t,e)}_setValue_direct(t,e){this.targetObject[this.propertyName]=t[e]}_setValue_direct_setNeedsUpdate(t,e){this.targetObject[this.propertyName]=t[e],this.targetObject.needsUpdate=!0}_setValue_direct_setMatrixWorldNeedsUpdate(t,e){this.targetObject[this.propertyName]=t[e],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_array(t,e){let n=this.resolvedProperty;for(let s=0,r=n.length;s!==r;++s)n[s]=t[e++]}_setValue_array_setNeedsUpdate(t,e){let n=this.resolvedProperty;for(let s=0,r=n.length;s!==r;++s)n[s]=t[e++];this.targetObject.needsUpdate=!0}_setValue_array_setMatrixWorldNeedsUpdate(t,e){let n=this.resolvedProperty;for(let s=0,r=n.length;s!==r;++s)n[s]=t[e++];this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_arrayElement(t,e){this.resolvedProperty[this.propertyIndex]=t[e]}_setValue_arrayElement_setNeedsUpdate(t,e){this.resolvedProperty[this.propertyIndex]=t[e],this.targetObject.needsUpdate=!0}_setValue_arrayElement_setMatrixWorldNeedsUpdate(t,e){this.resolvedProperty[this.propertyIndex]=t[e],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_fromArray(t,e){this.resolvedProperty.fromArray(t,e)}_setValue_fromArray_setNeedsUpdate(t,e){this.resolvedProperty.fromArray(t,e),this.targetObject.needsUpdate=!0}_setValue_fromArray_setMatrixWorldNeedsUpdate(t,e){this.resolvedProperty.fromArray(t,e),this.targetObject.matrixWorldNeedsUpdate=!0}_getValue_unbound(t,e){this.bind(),this.getValue(t,e)}_setValue_unbound(t,e){this.bind(),this.setValue(t,e)}bind(){let t=this.node,e=this.parsedPath,n=e.objectName,s=e.propertyName,r=e.propertyIndex;if(t||(t=i.findNode(this.rootNode,e.nodeName),this.node=t),this.getValue=this._getValue_unavailable,this.setValue=this._setValue_unavailable,!t){Ht("PropertyBinding: No target node found for track: "+this.path+".");return}if(n){let c=e.objectIndex;switch(n){case"materials":if(!t.material){Wt("PropertyBinding: Can not bind to material as node does not have a material.",this);return}if(!t.material.materials){Wt("PropertyBinding: Can not bind to material.materials as node.material does not have a materials array.",this);return}t=t.material.materials;break;case"bones":if(!t.skeleton){Wt("PropertyBinding: Can not bind to bones as node does not have a skeleton.",this);return}t=t.skeleton.bones;for(let h=0;h<t.length;h++)if(t[h].name===c){c=h;break}break;case"map":if("map"in t){t=t.map;break}if(!t.material){Wt("PropertyBinding: Can not bind to material as node does not have a material.",this);return}if(!t.material.map){Wt("PropertyBinding: Can not bind to material.map as node.material does not have a map.",this);return}t=t.material.map;break;default:if(t[n]===void 0){Wt("PropertyBinding: Can not bind to objectName of node undefined.",this);return}t=t[n]}if(c!==void 0){if(t[c]===void 0){Wt("PropertyBinding: Trying to bind to objectIndex of objectName, but is undefined.",this,t);return}t=t[c]}}let a=t[s];if(a===void 0){let c=e.nodeName;Wt("PropertyBinding: Trying to update property for track: "+c+"."+s+" but it wasn't found.",t);return}let o=this.Versioning.None;this.targetObject=t,t.isMaterial===!0?o=this.Versioning.NeedsUpdate:t.isObject3D===!0&&(o=this.Versioning.MatrixWorldNeedsUpdate);let l=this.BindingType.Direct;if(r!==void 0){if(s==="morphTargetInfluences"){if(!t.geometry){Wt("PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.",this);return}if(!t.geometry.morphAttributes){Wt("PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.morphAttributes.",this);return}t.morphTargetDictionary[r]!==void 0&&(r=t.morphTargetDictionary[r])}l=this.BindingType.ArrayElement,this.resolvedProperty=a,this.propertyIndex=r}else a.fromArray!==void 0&&a.toArray!==void 0?(l=this.BindingType.HasFromToArray,this.resolvedProperty=a):Array.isArray(a)?(l=this.BindingType.EntireArray,this.resolvedProperty=a):this.propertyName=s;this.getValue=this.GetterByBindingType[l],this.setValue=this.SetterByBindingTypeAndVersioning[l][o]}unbind(){this.node=null,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}};Me.Composite=hc;Me.prototype.BindingType={Direct:0,EntireArray:1,ArrayElement:2,HasFromToArray:3};Me.prototype.Versioning={None:0,NeedsUpdate:1,MatrixWorldNeedsUpdate:2};Me.prototype.GetterByBindingType=[Me.prototype._getValue_direct,Me.prototype._getValue_array,Me.prototype._getValue_arrayElement,Me.prototype._getValue_toArray];Me.prototype.SetterByBindingTypeAndVersioning=[[Me.prototype._setValue_direct,Me.prototype._setValue_direct_setNeedsUpdate,Me.prototype._setValue_direct_setMatrixWorldNeedsUpdate],[Me.prototype._setValue_array,Me.prototype._setValue_array_setNeedsUpdate,Me.prototype._setValue_array_setMatrixWorldNeedsUpdate],[Me.prototype._setValue_arrayElement,Me.prototype._setValue_arrayElement_setNeedsUpdate,Me.prototype._setValue_arrayElement_setMatrixWorldNeedsUpdate],[Me.prototype._setValue_fromArray,Me.prototype._setValue_fromArray_setNeedsUpdate,Me.prototype._setValue_fromArray_setMatrixWorldNeedsUpdate]];var Yy=new Float32Array(1);var gu=new ae,Wr=class{constructor(t,e,n=0,s=1/0){this.ray=new Xs(t,e),this.near=n,this.far=s,this.camera=null,this.layers=new Vs,this.params={Mesh:{},Line:{threshold:1},LOD:{},Points:{threshold:1},Sprite:{}}}set(t,e){this.ray.set(t,e)}setFromCamera(t,e){e.isPerspectiveCamera?(this.ray.origin.setFromMatrixPosition(e.matrixWorld),this.ray.direction.set(t.x,t.y,.5).unproject(e).sub(this.ray.origin).normalize(),this.camera=e):e.isOrthographicCamera?(this.ray.origin.set(t.x,t.y,e.projectionMatrix.elements[14]).unproject(e),this.ray.direction.set(0,0,-1).transformDirection(e.matrixWorld),this.camera=e):Wt("Raycaster: Unsupported camera type: "+e.type)}setFromXRController(t){return gu.identity().extractRotation(t.matrixWorld),this.ray.origin.setFromMatrixPosition(t.matrixWorld),this.ray.direction.set(0,0,-1).applyMatrix4(gu),this}intersectObject(t,e=!0,n=[]){return uc(t,this,n,e),n.sort(xu),n}intersectObjects(t,e=!0,n=[]){for(let s=0,r=t.length;s<r;s++)uc(t[s],this,n,e);return n.sort(xu),n}};function xu(i,t){return i.distance-t.distance}function uc(i,t,e,n){let s=!0;if(i.layers.test(t.layers)&&i.raycast(t,e)===!1&&(s=!1),s===!0&&n===!0){let r=i.children;for(let a=0,o=r.length;a<o;a++)uc(r[a],t,e,!0)}}var $c=class $c{constructor(t,e,n,s){this.elements=[1,0,0,1],t!==void 0&&this.set(t,e,n,s)}identity(){return this.set(1,0,0,1),this}fromArray(t,e=0){for(let n=0;n<4;n++)this.elements[n]=t[n+e];return this}set(t,e,n,s){let r=this.elements;return r[0]=t,r[2]=e,r[1]=n,r[3]=s,this}};$c.prototype.isMatrix2=!0;var dc=$c;function Vc(i,t,e,n){let s=Qp(n);switch(e){case Ic:return i*t;case Co:return i*t/s.components*s.byteLength;case Io:return i*t/s.components*s.byteLength;case Yi:return i*t*2/s.components*s.byteLength;case Po:return i*t*2/s.components*s.byteLength;case Pc:return i*t*3/s.components*s.byteLength;case Qn:return i*t*4/s.components*s.byteLength;case Lo:return i*t*4/s.components*s.byteLength;case qr:case Yr:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*8;case $r:case Zr:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*16;case No:case Fo:return Math.max(i,16)*Math.max(t,8)/4;case Do:case Uo:return Math.max(i,8)*Math.max(t,8)/2;case Oo:case Bo:case zo:case Ho:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*8;case ko:case Jr:case Go:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*16;case Vo:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*16;case Wo:return Math.floor((i+4)/5)*Math.floor((t+3)/4)*16;case Xo:return Math.floor((i+4)/5)*Math.floor((t+4)/5)*16;case qo:return Math.floor((i+5)/6)*Math.floor((t+4)/5)*16;case Yo:return Math.floor((i+5)/6)*Math.floor((t+5)/6)*16;case $o:return Math.floor((i+7)/8)*Math.floor((t+4)/5)*16;case Zo:return Math.floor((i+7)/8)*Math.floor((t+5)/6)*16;case Jo:return Math.floor((i+7)/8)*Math.floor((t+7)/8)*16;case Ko:return Math.floor((i+9)/10)*Math.floor((t+4)/5)*16;case jo:return Math.floor((i+9)/10)*Math.floor((t+5)/6)*16;case Qo:return Math.floor((i+9)/10)*Math.floor((t+7)/8)*16;case tl:return Math.floor((i+9)/10)*Math.floor((t+9)/10)*16;case el:return Math.floor((i+11)/12)*Math.floor((t+9)/10)*16;case nl:return Math.floor((i+11)/12)*Math.floor((t+11)/12)*16;case il:case sl:case rl:return Math.ceil(i/4)*Math.ceil(t/4)*16;case al:case ol:return Math.ceil(i/4)*Math.ceil(t/4)*8;case Kr:case ll:return Math.ceil(i/4)*Math.ceil(t/4)*16}throw new Error(`Unable to determine texture byte length for ${e} format.`)}function Qp(i){switch(i){case _n:case Tc:return{byteLength:1,components:1};case Qs:case Ac:case jn:return{byteLength:2,components:1};case Ao:case Ro:return{byteLength:2,components:4};case Kn:case To:case Vn:return{byteLength:4,components:1};case Rc:case Cc:return{byteLength:4,components:3}}throw new Error(`THREE.TextureUtils: Unknown texture type ${i}.`)}typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:So}}));typeof window<"u"&&(window.__THREE__?Ht("WARNING: Multiple instances of Three.js being imported."):window.__THREE__=So);function Rd(){let i=null,t=!1,e=null,n=null;function s(r,a){n=i.requestAnimationFrame(s),e(r,a)}return{start:function(){t!==!0&&e!==null&&i!==null&&(n=i.requestAnimationFrame(s),t=!0)},stop:function(){i!==null&&i.cancelAnimationFrame(n),t=!1},setAnimationLoop:function(r){e=r},setContext:function(r){i=r}}}function rm(i){let t=new WeakMap;function e(o,l){let c=o.array,h=o.usage,d=c.byteLength,u=i.createBuffer();i.bindBuffer(l,u),i.bufferData(l,c,h),o.onUploadCallback();let f;if(c instanceof Float32Array)f=i.FLOAT;else if(typeof Float16Array<"u"&&c instanceof Float16Array)f=i.HALF_FLOAT;else if(c instanceof Uint16Array)o.isFloat16BufferAttribute?f=i.HALF_FLOAT:f=i.UNSIGNED_SHORT;else if(c instanceof Int16Array)f=i.SHORT;else if(c instanceof Uint32Array)f=i.UNSIGNED_INT;else if(c instanceof Int32Array)f=i.INT;else if(c instanceof Int8Array)f=i.BYTE;else if(c instanceof Uint8Array)f=i.UNSIGNED_BYTE;else if(c instanceof Uint8ClampedArray)f=i.UNSIGNED_BYTE;else throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+c);return{buffer:u,type:f,bytesPerElement:c.BYTES_PER_ELEMENT,version:o.version,size:d}}function n(o,l,c){let h=l.array,d=l.updateRanges;if(i.bindBuffer(c,o),d.length===0)i.bufferSubData(c,0,h);else{d.sort((f,m)=>f.start-m.start);let u=0;for(let f=1;f<d.length;f++){let m=d[u],_=d[f];_.start<=m.start+m.count+1?m.count=Math.max(m.count,_.start+_.count-m.start):(++u,d[u]=_)}d.length=u+1;for(let f=0,m=d.length;f<m;f++){let _=d[f];i.bufferSubData(c,_.start*h.BYTES_PER_ELEMENT,h,_.start,_.count)}l.clearUpdateRanges()}l.onUploadCallback()}function s(o){return o.isInterleavedBufferAttribute&&(o=o.data),t.get(o)}function r(o){o.isInterleavedBufferAttribute&&(o=o.data);let l=t.get(o);l&&(i.deleteBuffer(l.buffer),t.delete(o))}function a(o,l){if(o.isInterleavedBufferAttribute&&(o=o.data),o.isGLBufferAttribute){let h=t.get(o);(!h||h.version<o.version)&&t.set(o,{buffer:o.buffer,type:o.type,bytesPerElement:o.elementSize,version:o.version});return}let c=t.get(o);if(c===void 0)t.set(o,e(o,l));else if(c.version<o.version){if(c.size!==o.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");n(c.buffer,o,l),c.version=o.version}}return{get:s,remove:r,update:a}}var am=`#ifdef USE_ALPHAHASH
	if ( diffuseColor.a < getAlphaHashThreshold( vPosition ) ) discard;
#endif`,om=`#ifdef USE_ALPHAHASH
	const float ALPHA_HASH_SCALE = 0.05;
	float hash2D( vec2 value ) {
		return fract( 1.0e4 * sin( 17.0 * value.x + 0.1 * value.y ) * ( 0.1 + abs( sin( 13.0 * value.y + value.x ) ) ) );
	}
	float hash3D( vec3 value ) {
		return hash2D( vec2( hash2D( value.xy ), value.z ) );
	}
	float getAlphaHashThreshold( vec3 position ) {
		float maxDeriv = max(
			length( dFdx( position.xyz ) ),
			length( dFdy( position.xyz ) )
		);
		float pixScale = 1.0 / ( ALPHA_HASH_SCALE * maxDeriv );
		vec2 pixScales = vec2(
			exp2( floor( log2( pixScale ) ) ),
			exp2( ceil( log2( pixScale ) ) )
		);
		vec2 alpha = vec2(
			hash3D( floor( pixScales.x * position.xyz ) ),
			hash3D( floor( pixScales.y * position.xyz ) )
		);
		float lerpFactor = fract( log2( pixScale ) );
		float x = ( 1.0 - lerpFactor ) * alpha.x + lerpFactor * alpha.y;
		float a = min( lerpFactor, 1.0 - lerpFactor );
		vec3 cases = vec3(
			x * x / ( 2.0 * a * ( 1.0 - a ) ),
			( x - 0.5 * a ) / ( 1.0 - a ),
			1.0 - ( ( 1.0 - x ) * ( 1.0 - x ) / ( 2.0 * a * ( 1.0 - a ) ) )
		);
		float threshold = ( x < ( 1.0 - a ) )
			? ( ( x < a ) ? cases.x : cases.y )
			: cases.z;
		return clamp( threshold , 1.0e-6, 1.0 );
	}
#endif`,lm=`#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, vAlphaMapUv ).g;
#endif`,cm=`#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,hm=`#ifdef USE_ALPHATEST
	#ifdef ALPHA_TO_COVERAGE
	diffuseColor.a = smoothstep( alphaTest, alphaTest + fwidth( diffuseColor.a ), diffuseColor.a );
	if ( diffuseColor.a == 0.0 ) discard;
	#else
	if ( diffuseColor.a < alphaTest ) discard;
	#endif
#endif`,um=`#ifdef USE_ALPHATEST
	uniform float alphaTest;
#endif`,dm=`#ifdef USE_AOMAP
	float ambientOcclusion = ( texture2D( aoMap, vAoMapUv ).r - 1.0 ) * aoMapIntensity + 1.0;
	reflectedLight.indirectDiffuse *= ambientOcclusion;
	#if defined( USE_CLEARCOAT ) 
		clearcoatSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( USE_SHEEN ) 
		sheenSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( USE_ENVMAP ) && defined( STANDARD )
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		reflectedLight.indirectSpecular *= computeSpecularOcclusion( dotNV, ambientOcclusion, material.roughness );
	#endif
#endif`,fm=`#ifdef USE_AOMAP
	uniform sampler2D aoMap;
	uniform float aoMapIntensity;
#endif`,pm=`#ifdef USE_BATCHING
	#if ! defined( GL_ANGLE_multi_draw )
	#define gl_DrawID _gl_DrawID
	uniform int _gl_DrawID;
	#endif
	uniform highp sampler2D batchingTexture;
	uniform highp usampler2D batchingIdTexture;
	mat4 getBatchingMatrix( const in float i ) {
		int size = textureSize( batchingTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( batchingTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( batchingTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( batchingTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( batchingTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
	float getIndirectIndex( const in int i ) {
		int size = textureSize( batchingIdTexture, 0 ).x;
		int x = i % size;
		int y = i / size;
		return float( texelFetch( batchingIdTexture, ivec2( x, y ), 0 ).r );
	}
#endif
#ifdef USE_BATCHING_COLOR
	uniform sampler2D batchingColorTexture;
	vec4 getBatchingColor( const in float i ) {
		int size = textureSize( batchingColorTexture, 0 ).x;
		int j = int( i );
		int x = j % size;
		int y = j / size;
		return texelFetch( batchingColorTexture, ivec2( x, y ), 0 );
	}
#endif`,mm=`#ifdef USE_BATCHING
	mat4 batchingMatrix = getBatchingMatrix( getIndirectIndex( gl_DrawID ) );
#endif`,gm=`vec3 transformed = vec3( position );
#ifdef USE_ALPHAHASH
	vPosition = vec3( position );
#endif`,xm=`vec3 objectNormal = vec3( normal );
#ifdef USE_TANGENT
	vec3 objectTangent = vec3( tangent.xyz );
#endif`,_m=`float G_BlinnPhong_Implicit( ) {
	return 0.25;
}
float D_BlinnPhong( const in float shininess, const in float dotNH ) {
	return RECIPROCAL_PI * ( shininess * 0.5 + 1.0 ) * pow( dotNH, shininess );
}
vec3 BRDF_BlinnPhong( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in vec3 specularColor, const in float shininess ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( specularColor, 1.0, dotVH );
	float G = G_BlinnPhong_Implicit( );
	float D = D_BlinnPhong( shininess, dotNH );
	return F * ( G * D );
} // validated`,ym=`#ifdef USE_IRIDESCENCE
	const mat3 XYZ_TO_REC709 = mat3(
		 3.2404542, -0.9692660,  0.0556434,
		-1.5371385,  1.8760108, -0.2040259,
		-0.4985314,  0.0415560,  1.0572252
	);
	vec3 Fresnel0ToIor( vec3 fresnel0 ) {
		vec3 sqrtF0 = sqrt( fresnel0 );
		return ( vec3( 1.0 ) + sqrtF0 ) / ( vec3( 1.0 ) - sqrtF0 );
	}
	vec3 IorToFresnel0( vec3 transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - vec3( incidentIor ) ) / ( transmittedIor + vec3( incidentIor ) ) );
	}
	float IorToFresnel0( float transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - incidentIor ) / ( transmittedIor + incidentIor ));
	}
	vec3 evalSensitivity( float OPD, vec3 shift ) {
		float phase = 2.0 * PI * OPD * 1.0e-9;
		vec3 val = vec3( 5.4856e-13, 4.4201e-13, 5.2481e-13 );
		vec3 pos = vec3( 1.6810e+06, 1.7953e+06, 2.2084e+06 );
		vec3 var = vec3( 4.3278e+09, 9.3046e+09, 6.6121e+09 );
		vec3 xyz = val * sqrt( 2.0 * PI * var ) * cos( pos * phase + shift ) * exp( - pow2( phase ) * var );
		xyz.x += 9.7470e-14 * sqrt( 2.0 * PI * 4.5282e+09 ) * cos( 2.2399e+06 * phase + shift[ 0 ] ) * exp( - 4.5282e+09 * pow2( phase ) );
		xyz /= 1.0685e-7;
		vec3 rgb = XYZ_TO_REC709 * xyz;
		return rgb;
	}
	vec3 evalIridescence( float outsideIOR, float eta2, float cosTheta1, float thinFilmThickness, vec3 baseF0 ) {
		vec3 I;
		float iridescenceIOR = mix( outsideIOR, eta2, smoothstep( 0.0, 0.03, thinFilmThickness ) );
		float sinTheta2Sq = pow2( outsideIOR / iridescenceIOR ) * ( 1.0 - pow2( cosTheta1 ) );
		float cosTheta2Sq = 1.0 - sinTheta2Sq;
		if ( cosTheta2Sq < 0.0 ) {
			return vec3( 1.0 );
		}
		float cosTheta2 = sqrt( cosTheta2Sq );
		float R0 = IorToFresnel0( iridescenceIOR, outsideIOR );
		float R12 = F_Schlick( R0, 1.0, cosTheta1 );
		float T121 = 1.0 - R12;
		float phi12 = 0.0;
		if ( iridescenceIOR < outsideIOR ) phi12 = PI;
		float phi21 = PI - phi12;
		vec3 baseIOR = Fresnel0ToIor( clamp( baseF0, 0.0, 0.9999 ) );		vec3 R1 = IorToFresnel0( baseIOR, iridescenceIOR );
		vec3 R23 = F_Schlick( R1, 1.0, cosTheta2 );
		vec3 phi23 = vec3( 0.0 );
		if ( baseIOR[ 0 ] < iridescenceIOR ) phi23[ 0 ] = PI;
		if ( baseIOR[ 1 ] < iridescenceIOR ) phi23[ 1 ] = PI;
		if ( baseIOR[ 2 ] < iridescenceIOR ) phi23[ 2 ] = PI;
		float OPD = 2.0 * iridescenceIOR * thinFilmThickness * cosTheta2;
		vec3 phi = vec3( phi21 ) + phi23;
		vec3 R123 = clamp( R12 * R23, 1e-5, 0.9999 );
		vec3 r123 = sqrt( R123 );
		vec3 Rs = pow2( T121 ) * R23 / ( vec3( 1.0 ) - R123 );
		vec3 C0 = R12 + Rs;
		I = C0;
		vec3 Cm = Rs - T121;
		for ( int m = 1; m <= 2; ++ m ) {
			Cm *= r123;
			vec3 Sm = 2.0 * evalSensitivity( float( m ) * OPD, float( m ) * phi );
			I += Cm * Sm;
		}
		return max( I, vec3( 0.0 ) );
	}
#endif`,vm=`#ifdef USE_BUMPMAP
	uniform sampler2D bumpMap;
	uniform float bumpScale;
	vec2 dHdxy_fwd() {
		vec2 dSTdx = dFdx( vBumpMapUv );
		vec2 dSTdy = dFdy( vBumpMapUv );
		float Hll = bumpScale * texture2D( bumpMap, vBumpMapUv ).x;
		float dBx = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdx ).x - Hll;
		float dBy = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdy ).x - Hll;
		return vec2( dBx, dBy );
	}
	vec3 perturbNormalArb( vec3 surf_pos, vec3 surf_norm, vec2 dHdxy, float faceDirection ) {
		vec3 vSigmaX = normalize( dFdx( surf_pos.xyz ) );
		vec3 vSigmaY = normalize( dFdy( surf_pos.xyz ) );
		vec3 vN = surf_norm;
		vec3 R1 = cross( vSigmaY, vN );
		vec3 R2 = cross( vN, vSigmaX );
		float fDet = dot( vSigmaX, R1 ) * faceDirection;
		vec3 vGrad = sign( fDet ) * ( dHdxy.x * R1 + dHdxy.y * R2 );
		return normalize( abs( fDet ) * surf_norm - vGrad );
	}
#endif`,Mm=`#if NUM_CLIPPING_PLANES > 0
	vec4 plane;
	#ifdef ALPHA_TO_COVERAGE
		float distanceToPlane, distanceGradient;
		float clipOpacity = 1.0;
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
			distanceGradient = fwidth( distanceToPlane ) / 2.0;
			clipOpacity *= smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			if ( clipOpacity == 0.0 ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			float unionClipOpacity = 1.0;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
				distanceGradient = fwidth( distanceToPlane ) / 2.0;
				unionClipOpacity *= 1.0 - smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			}
			#pragma unroll_loop_end
			clipOpacity *= 1.0 - unionClipOpacity;
		#endif
		diffuseColor.a *= clipOpacity;
		if ( diffuseColor.a == 0.0 ) discard;
	#else
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			if ( dot( vClipPosition, plane.xyz ) > plane.w ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			bool clipped = true;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				clipped = ( dot( vClipPosition, plane.xyz ) > plane.w ) && clipped;
			}
			#pragma unroll_loop_end
			if ( clipped ) discard;
		#endif
	#endif
#endif`,Sm=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
	uniform vec4 clippingPlanes[ NUM_CLIPPING_PLANES ];
#endif`,bm=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
#endif`,wm=`#if NUM_CLIPPING_PLANES > 0
	vClipPosition = - mvPosition.xyz;
#endif`,Em=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	diffuseColor *= vColor;
#endif`,Tm=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#endif`,Am=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	varying vec4 vColor;
#endif`,Rm=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	vColor = vec4( 1.0 );
#endif
#ifdef USE_COLOR_ALPHA
	vColor *= color;
#elif defined( USE_COLOR )
	vColor.rgb *= color;
#endif
#ifdef USE_INSTANCING_COLOR
	vColor.rgb *= instanceColor.rgb;
#endif
#ifdef USE_BATCHING_COLOR
	vColor *= getBatchingColor( getIndirectIndex( gl_DrawID ) );
#endif`,Cm=`#define PI 3.141592653589793
#define PI2 6.283185307179586
#define PI_HALF 1.5707963267948966
#define RECIPROCAL_PI 0.3183098861837907
#define RECIPROCAL_PI2 0.15915494309189535
#define EPSILON 1e-6
#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
#define whiteComplement( a ) ( 1.0 - saturate( a ) )
float pow2( const in float x ) { return x*x; }
vec3 pow2( const in vec3 x ) { return x*x; }
float pow3( const in float x ) { return x*x*x; }
float pow4( const in float x ) { float x2 = x*x; return x2*x2; }
float max3( const in vec3 v ) { return max( max( v.x, v.y ), v.z ); }
float average( const in vec3 v ) { return dot( v, vec3( 0.3333333 ) ); }
highp float rand( const in vec2 uv ) {
	const highp float a = 12.9898, b = 78.233, c = 43758.5453;
	highp float dt = dot( uv.xy, vec2( a,b ) ), sn = mod( dt, PI );
	return fract( sin( sn ) * c );
}
#ifdef HIGH_PRECISION
	float precisionSafeLength( vec3 v ) { return length( v ); }
#else
	float precisionSafeLength( vec3 v ) {
		float maxComponent = max3( abs( v ) );
		return length( v / maxComponent ) * maxComponent;
	}
#endif
struct IncidentLight {
	vec3 color;
	vec3 direction;
	bool visible;
};
struct ReflectedLight {
	vec3 directDiffuse;
	vec3 directSpecular;
	vec3 indirectDiffuse;
	vec3 indirectSpecular;
};
#ifdef USE_ALPHAHASH
	varying vec3 vPosition;
#endif
vec3 transformDirection( in vec3 dir, in mat4 matrix ) {
	return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );
}
#define inverseTransformDirection transformDirectionByInverseViewMatrix
vec3 transformNormalByInverseViewMatrix( in vec3 normal, in mat4 viewMatrix ) {
	return normalize( ( vec4( normal, 0.0 ) * viewMatrix ).xyz );
}
vec3 transformDirectionByInverseViewMatrix( in vec3 dir, in mat4 viewMatrix ) {
	return normalize( ( vec4( dir, 0.0 ) * viewMatrix ).xyz );
}
bool isPerspectiveMatrix( mat4 m ) {
	return m[ 2 ][ 3 ] == - 1.0;
}
vec2 equirectUv( in vec3 dir ) {
	float u = atan( dir.z, dir.x ) * RECIPROCAL_PI2 + 0.5;
	float v = asin( clamp( dir.y, - 1.0, 1.0 ) ) * RECIPROCAL_PI + 0.5;
	return vec2( u, v );
}
vec3 BRDF_Lambert( const in vec3 diffuseColor ) {
	return RECIPROCAL_PI * diffuseColor;
}
vec3 F_Schlick( const in vec3 f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
}
float F_Schlick( const in float f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
} // validated`,Im=`vec3 transformedNormal = objectNormal;
#ifdef USE_TANGENT
	vec3 transformedTangent = objectTangent;
#endif
#ifdef USE_BATCHING
	mat3 bm = mat3( batchingMatrix );
	transformedNormal /= vec3( dot( bm[ 0 ], bm[ 0 ] ), dot( bm[ 1 ], bm[ 1 ] ), dot( bm[ 2 ], bm[ 2 ] ) );
	transformedNormal = bm * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = bm * transformedTangent;
	#endif
#endif
#ifdef USE_INSTANCING
	mat3 im = mat3( instanceMatrix );
	transformedNormal /= vec3( dot( im[ 0 ], im[ 0 ] ), dot( im[ 1 ], im[ 1 ] ), dot( im[ 2 ], im[ 2 ] ) );
	transformedNormal = im * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = im * transformedTangent;
	#endif
#endif
transformedNormal = normalMatrix * transformedNormal;
#ifdef FLIP_SIDED
	transformedNormal = - transformedNormal;
#endif
#ifdef USE_TANGENT
	transformedTangent = ( modelViewMatrix * vec4( transformedTangent, 0.0 ) ).xyz;
#endif`,Pm=`#ifdef USE_DISPLACEMENTMAP
	uniform sampler2D displacementMap;
	uniform float displacementScale;
	uniform float displacementBias;
#endif`,Lm=`#ifdef USE_DISPLACEMENTMAP
	transformed += normalize( objectNormal ) * ( texture2D( displacementMap, vDisplacementMapUv ).x * displacementScale + displacementBias );
#endif`,Dm=`#ifdef USE_EMISSIVEMAP
	vec4 emissiveColor = texture2D( emissiveMap, vEmissiveMapUv );
	#ifdef DECODE_VIDEO_TEXTURE_EMISSIVE
		emissiveColor = sRGBTransferEOTF( emissiveColor );
	#endif
	totalEmissiveRadiance *= emissiveColor.rgb;
#endif`,Nm=`#ifdef USE_EMISSIVEMAP
	uniform sampler2D emissiveMap;
#endif`,Um="gl_FragColor = linearToOutputTexel( gl_FragColor );",Fm=`vec4 LinearTransferOETF( in vec4 value ) {
	return value;
}
vec4 sRGBTransferEOTF( in vec4 value ) {
	return vec4( mix( pow( value.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), value.rgb * 0.0773993808, vec3( lessThanEqual( value.rgb, vec3( 0.04045 ) ) ) ), value.a );
}
vec4 sRGBTransferOETF( in vec4 value ) {
	return vec4( mix( pow( value.rgb, vec3( 0.41666 ) ) * 1.055 - vec3( 0.055 ), value.rgb * 12.92, vec3( lessThanEqual( value.rgb, vec3( 0.0031308 ) ) ) ), value.a );
}`,Om=`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vec3 cameraToFrag;
		if ( isOrthographic ) {
			cameraToFrag = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToFrag = normalize( vWorldPosition - cameraPosition );
		}
		vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vec3 reflectVec = reflect( cameraToFrag, worldNormal );
		#else
			vec3 reflectVec = refract( cameraToFrag, worldNormal, refractionRatio );
		#endif
	#else
		vec3 reflectVec = vReflect;
	#endif
	#ifdef ENVMAP_TYPE_CUBE
		vec4 envColor = textureCube( envMap, envMapRotation * reflectVec );
		#ifdef ENVMAP_BLENDING_MULTIPLY
			outgoingLight = mix( outgoingLight, outgoingLight * envColor.xyz, specularStrength * reflectivity );
		#elif defined( ENVMAP_BLENDING_MIX )
			outgoingLight = mix( outgoingLight, envColor.xyz, specularStrength * reflectivity );
		#elif defined( ENVMAP_BLENDING_ADD )
			outgoingLight += envColor.xyz * specularStrength * reflectivity;
		#endif
	#endif
#endif`,Bm=`#ifdef USE_ENVMAP
	uniform float envMapIntensity;
	uniform mat3 envMapRotation;
	uniform samplerCube envMap;
	#ifdef ENVMAP_TYPE_PMREM
		float roughnessToMip( const in float roughness ) {
			float r = clamp( roughness, 0.0, 1.0 );
			return ENVMAP_MAX_LOD * r * ( 2.0 - r );
		}
	#endif
#endif`,km=`#ifdef USE_ENVMAP
	uniform float reflectivity;
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		varying vec3 vWorldPosition;
		uniform float refractionRatio;
	#else
		varying vec3 vReflect;
	#endif
#endif`,zm=`#ifdef USE_ENVMAP
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		
		varying vec3 vWorldPosition;
	#else
		varying vec3 vReflect;
		uniform float refractionRatio;
	#endif
#endif`,Hm=`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vWorldPosition = worldPosition.xyz;
	#else
		vec3 cameraToVertex;
		if ( isOrthographic ) {
			cameraToVertex = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToVertex = normalize( worldPosition.xyz - cameraPosition );
		}
		vec3 worldNormal = transformNormalByInverseViewMatrix( transformedNormal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vReflect = reflect( cameraToVertex, worldNormal );
		#else
			vReflect = refract( cameraToVertex, worldNormal, refractionRatio );
		#endif
	#endif
#endif`,Gm=`#ifdef USE_FOG
	vFogDepth = - mvPosition.z;
#endif`,Vm=`#ifdef USE_FOG
	varying float vFogDepth;
#endif`,Wm=`#ifdef USE_FOG
	#ifdef FOG_EXP2
		float fogFactor = 1.0 - exp( - fogDensity * fogDensity * vFogDepth * vFogDepth );
	#else
		float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );
	#endif
	gl_FragColor.rgb = mix( gl_FragColor.rgb, fogColor, fogFactor );
#endif`,Xm=`#ifdef USE_FOG
	uniform vec3 fogColor;
	varying float vFogDepth;
	#ifdef FOG_EXP2
		uniform float fogDensity;
	#else
		uniform float fogNear;
		uniform float fogFar;
	#endif
#endif`,qm=`#ifdef USE_GRADIENTMAP
	uniform sampler2D gradientMap;
#endif
vec3 getGradientIrradiance( vec3 normal, vec3 lightDirection ) {
	float dotNL = dot( normal, lightDirection );
	vec2 coord = vec2( dotNL * 0.5 + 0.5, 0.0 );
	#ifdef USE_GRADIENTMAP
		return vec3( texture2D( gradientMap, coord ).r );
	#else
		vec2 fw = fwidth( coord ) * 0.5;
		return mix( vec3( 0.7 ), vec3( 1.0 ), smoothstep( 0.7 - fw.x, 0.7 + fw.x, coord.x ) );
	#endif
}`,Ym=`#ifdef USE_LIGHTMAP
	uniform sampler2D lightMap;
	uniform float lightMapIntensity;
#endif`,$m=`LambertMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularStrength = specularStrength;`,Zm=`varying vec3 vViewPosition;
struct LambertMaterial {
	vec3 diffuseColor;
	float specularStrength;
};
void RE_Direct_Lambert( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Lambert( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Lambert
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Lambert`,Jm=`uniform bool receiveShadow;
uniform vec3 ambientLightColor;
#if defined( USE_LIGHT_PROBES )
	uniform vec3 lightProbe[ 9 ];
#endif
vec3 shGetIrradianceAt( in vec3 normal, in vec3 shCoefficients[ 9 ] ) {
	float x = normal.x, y = normal.y, z = normal.z;
	vec3 result = shCoefficients[ 0 ] * 0.886227;
	result += shCoefficients[ 1 ] * 2.0 * 0.511664 * y;
	result += shCoefficients[ 2 ] * 2.0 * 0.511664 * z;
	result += shCoefficients[ 3 ] * 2.0 * 0.511664 * x;
	result += shCoefficients[ 4 ] * 2.0 * 0.429043 * x * y;
	result += shCoefficients[ 5 ] * 2.0 * 0.429043 * y * z;
	result += shCoefficients[ 6 ] * ( 0.743125 * z * z - 0.247708 );
	result += shCoefficients[ 7 ] * 2.0 * 0.429043 * x * z;
	result += shCoefficients[ 8 ] * 0.429043 * ( x * x - y * y );
	return result;
}
vec3 getLightProbeIrradiance( const in vec3 lightProbe[ 9 ], const in vec3 normal ) {
	vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
	vec3 irradiance = shGetIrradianceAt( worldNormal, lightProbe );
	return irradiance;
}
vec3 getAmbientLightIrradiance( const in vec3 ambientLightColor ) {
	vec3 irradiance = ambientLightColor;
	return irradiance;
}
float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {
	float distanceFalloff = 1.0 / max( pow( lightDistance, decayExponent ), 0.01 );
	if ( cutoffDistance > 0.0 ) {
		distanceFalloff *= pow2( saturate( 1.0 - pow4( lightDistance / cutoffDistance ) ) );
	}
	return distanceFalloff;
}
float getSpotAttenuation( const in float coneCosine, const in float penumbraCosine, const in float angleCosine ) {
	return smoothstep( coneCosine, penumbraCosine, angleCosine );
}
#if NUM_SUN_LIGHTS > 0
	struct SunLight {
		vec3 direction;
		vec3 color;
	};
	uniform SunLight sunLights[ NUM_SUN_LIGHTS ];
	void getSunLightInfo( const in SunLight sunLight, out IncidentLight light ) {
		light.color = sunLight.color;
		light.direction = sunLight.direction;
		light.visible = true;
	}
#endif
#if NUM_DIR_LIGHTS > 0
	struct DirectionalLight {
		vec3 direction;
		vec3 color;
	};
	uniform DirectionalLight directionalLights[ NUM_DIR_LIGHTS ];
	void getDirectionalLightInfo( const in DirectionalLight directionalLight, out IncidentLight light ) {
		light.color = directionalLight.color;
		light.direction = directionalLight.direction;
		light.visible = true;
	}
#endif
#if NUM_POINT_LIGHTS > 0
	struct PointLight {
		vec3 position;
		vec3 color;
		float distance;
		float decay;
	};
	uniform PointLight pointLights[ NUM_POINT_LIGHTS ];
	void getPointLightInfo( const in PointLight pointLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = pointLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float lightDistance = length( lVector );
		light.color = pointLight.color;
		light.color *= getDistanceAttenuation( lightDistance, pointLight.distance, pointLight.decay );
		light.visible = ( light.color != vec3( 0.0 ) );
	}
#endif
#if NUM_SPOT_LIGHTS > 0
	struct SpotLight {
		vec3 position;
		vec3 direction;
		vec3 color;
		float distance;
		float decay;
		float coneCos;
		float penumbraCos;
	};
	uniform SpotLight spotLights[ NUM_SPOT_LIGHTS ];
	void getSpotLightInfo( const in SpotLight spotLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = spotLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float angleCos = dot( light.direction, spotLight.direction );
		float spotAttenuation = getSpotAttenuation( spotLight.coneCos, spotLight.penumbraCos, angleCos );
		if ( spotAttenuation > 0.0 ) {
			float lightDistance = length( lVector );
			light.color = spotLight.color * spotAttenuation;
			light.color *= getDistanceAttenuation( lightDistance, spotLight.distance, spotLight.decay );
			light.visible = ( light.color != vec3( 0.0 ) );
		} else {
			light.color = vec3( 0.0 );
			light.visible = false;
		}
	}
#endif
#if NUM_RECT_AREA_LIGHTS > 0
	struct RectAreaLight {
		vec3 color;
		vec3 position;
		vec3 halfWidth;
		vec3 halfHeight;
	};
	uniform sampler2D ltc_1;	uniform sampler2D ltc_2;
	uniform RectAreaLight rectAreaLights[ NUM_RECT_AREA_LIGHTS ];
#endif
#if NUM_HEMI_LIGHTS > 0
	struct HemisphereLight {
		vec3 direction;
		vec3 skyColor;
		vec3 groundColor;
	};
	uniform HemisphereLight hemisphereLights[ NUM_HEMI_LIGHTS ];
	vec3 getHemisphereLightIrradiance( const in HemisphereLight hemiLight, const in vec3 normal ) {
		float dotNL = dot( normal, hemiLight.direction );
		float hemiDiffuseWeight = 0.5 * dotNL + 0.5;
		vec3 irradiance = mix( hemiLight.groundColor, hemiLight.skyColor, hemiDiffuseWeight );
		return irradiance;
	}
#endif
#include <lightprobes_pars_fragment>`,Km=`#ifdef USE_ENVMAP
	vec3 getIBLIrradiance( const in vec3 normal ) {
		#ifdef ENVMAP_TYPE_PMREM
			vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
			vec4 envMapColor = textureLod( envMap, envMapRotation * worldNormal, ENVMAP_MAX_LOD );
			return PI * envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	vec3 getIBLRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness ) {
		#ifdef ENVMAP_TYPE_PMREM
			vec3 reflectVec = reflect( - viewDir, normal );
			reflectVec = normalize( mix( reflectVec, normal, pow4( roughness ) ) );
			reflectVec = transformDirectionByInverseViewMatrix( reflectVec, viewMatrix );
			vec4 envMapColor = textureLod( envMap, envMapRotation * reflectVec, roughnessToMip( roughness ) );
			return envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	#ifdef USE_RETROREFLECTION
		vec3 getIBLRetroRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness ) {
			#ifdef ENVMAP_TYPE_PMREM
				vec3 retroVec = normalize( mix( viewDir, normal, pow4( roughness ) ) );
				retroVec = transformDirectionByInverseViewMatrix( retroVec, viewMatrix );
				vec4 envMapColor = textureLod( envMap, envMapRotation * retroVec, roughnessToMip( roughness ) );
				return envMapColor.rgb * envMapIntensity;
			#else
				return vec3( 0.0 );
			#endif
		}
	#endif
	#ifdef USE_ANISOTROPY
		vec3 getIBLAnisotropyRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
			#ifdef ENVMAP_TYPE_PMREM
				vec3 bentNormal = cross( bitangent, viewDir );
				bentNormal = normalize( cross( bentNormal, bitangent ) );
				bentNormal = normalize( mix( bentNormal, normal, pow2( pow2( 1.0 - anisotropy * ( 1.0 - roughness ) ) ) ) );
				return getIBLRadiance( viewDir, bentNormal, roughness );
			#else
				return vec3( 0.0 );
			#endif
		}
		#ifdef USE_RETROREFLECTION
			vec3 getIBLAnisotropyRetroRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
				#ifdef ENVMAP_TYPE_PMREM
					vec3 bentNormal = cross( bitangent, viewDir );
					bentNormal = normalize( cross( bentNormal, bitangent ) );
					bentNormal = normalize( mix( bentNormal, normal, pow2( pow2( 1.0 - anisotropy * ( 1.0 - roughness ) ) ) ) );
					return getIBLRetroRadiance( viewDir, bentNormal, roughness );
				#else
					return vec3( 0.0 );
				#endif
			}
		#endif
	#endif
#endif`,jm=`ToonMaterial material;
material.diffuseColor = diffuseColor.rgb;`,Qm=`varying vec3 vViewPosition;
struct ToonMaterial {
	vec3 diffuseColor;
};
void RE_Direct_Toon( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 irradiance = getGradientIrradiance( geometryNormal, directLight.direction ) * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Toon( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Toon
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Toon`,t0=`BlinnPhongMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularColor = specular;
material.specularShininess = shininess;
material.specularStrength = specularStrength;`,e0=`varying vec3 vViewPosition;
struct BlinnPhongMaterial {
	vec3 diffuseColor;
	vec3 specularColor;
	float specularShininess;
	float specularStrength;
};
void RE_Direct_BlinnPhong( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
	reflectedLight.directSpecular += irradiance * BRDF_BlinnPhong( directLight.direction, geometryViewDir, geometryNormal, material.specularColor, material.specularShininess ) * material.specularStrength;
}
void RE_IndirectDiffuse_BlinnPhong( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_BlinnPhong
#define RE_IndirectDiffuse		RE_IndirectDiffuse_BlinnPhong`,n0=`PhysicalMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.diffuseContribution = diffuseColor.rgb * ( 1.0 - metalnessFactor );
material.metalness = metalnessFactor;
vec3 dxy = max( abs( dFdx( nonPerturbedNormal ) ), abs( dFdy( nonPerturbedNormal ) ) );
float geometryRoughness = max( max( dxy.x, dxy.y ), dxy.z );
material.roughness = max( roughnessFactor, 0.045 );
material.roughness += geometryRoughness;
material.roughness = min( material.roughness, 1.0 );
#ifdef USE_DIFFUSE_ROUGHNESS
	float diffuseRoughnessFactor = diffuseRoughness;
	#ifdef USE_DIFFUSE_ROUGHNESSMAP
		diffuseRoughnessFactor *= texture2D( diffuseRoughnessMap, vDiffuseRoughnessMapUv ).r;
	#endif
	material.diffuseRoughness = saturate( diffuseRoughnessFactor );
#endif
#ifdef IOR
	material.ior = ior;
	#ifdef USE_SPECULAR
		float specularIntensityFactor = specularIntensity;
		vec3 specularColorFactor = specularColor;
		#ifdef USE_SPECULAR_COLORMAP
			specularColorFactor *= texture2D( specularColorMap, vSpecularColorMapUv ).rgb;
		#endif
		#ifdef USE_SPECULAR_INTENSITYMAP
			specularIntensityFactor *= texture2D( specularIntensityMap, vSpecularIntensityMapUv ).a;
		#endif
		material.specularF90 = mix( specularIntensityFactor, 1.0, metalnessFactor );
	#else
		float specularIntensityFactor = 1.0;
		vec3 specularColorFactor = vec3( 1.0 );
		material.specularF90 = 1.0;
	#endif
	material.specularColor = min( pow2( ( material.ior - 1.0 ) / ( material.ior + 1.0 ) ) * specularColorFactor, vec3( 1.0 ) ) * specularIntensityFactor;
	material.specularColorBlended = mix( material.specularColor, diffuseColor.rgb, metalnessFactor );
#else
	material.specularColor = vec3( 0.04 );
	material.specularColorBlended = mix( material.specularColor, diffuseColor.rgb, metalnessFactor );
	material.specularF90 = 1.0;
#endif
#ifdef USE_CLEARCOAT
	material.clearcoat = clearcoat;
	material.clearcoatRoughness = clearcoatRoughness;
	material.clearcoatF0 = vec3( 0.04 );
	material.clearcoatF90 = 1.0;
	#ifdef USE_CLEARCOATMAP
		material.clearcoat *= texture2D( clearcoatMap, vClearcoatMapUv ).x;
	#endif
	#ifdef USE_CLEARCOAT_ROUGHNESSMAP
		material.clearcoatRoughness *= texture2D( clearcoatRoughnessMap, vClearcoatRoughnessMapUv ).y;
	#endif
	material.clearcoat = saturate( material.clearcoat );	material.clearcoatRoughness = max( material.clearcoatRoughness, 0.045 );
	material.clearcoatRoughness += geometryRoughness;
	material.clearcoatRoughness = min( material.clearcoatRoughness, 1.0 );
#endif
#ifdef USE_DISPERSION
	material.dispersion = dispersion;
#endif
#ifdef USE_RETROREFLECTION
	material.retroreflectivity = retroreflectivity;
#endif
#ifdef USE_IRIDESCENCE
	material.iridescence = iridescence;
	material.iridescenceIOR = iridescenceIOR;
	#ifdef USE_IRIDESCENCEMAP
		material.iridescence *= texture2D( iridescenceMap, vIridescenceMapUv ).r;
	#endif
	#ifdef USE_IRIDESCENCE_THICKNESSMAP
		material.iridescenceThickness = (iridescenceThicknessMaximum - iridescenceThicknessMinimum) * texture2D( iridescenceThicknessMap, vIridescenceThicknessMapUv ).g + iridescenceThicknessMinimum;
	#else
		material.iridescenceThickness = iridescenceThicknessMaximum;
	#endif
#endif
#ifdef USE_SHEEN
	material.sheenColor = sheenColor;
	#ifdef USE_SHEEN_COLORMAP
		material.sheenColor *= texture2D( sheenColorMap, vSheenColorMapUv ).rgb;
	#endif
	material.sheenRoughness = clamp( sheenRoughness, 0.0001, 1.0 );
	#ifdef USE_SHEEN_ROUGHNESSMAP
		material.sheenRoughness *= texture2D( sheenRoughnessMap, vSheenRoughnessMapUv ).a;
	#endif
#endif
#ifdef USE_ANISOTROPY
	#ifdef USE_ANISOTROPYMAP
		mat2 anisotropyMat = mat2( anisotropyVector.x, anisotropyVector.y, - anisotropyVector.y, anisotropyVector.x );
		vec3 anisotropyPolar = texture2D( anisotropyMap, vAnisotropyMapUv ).rgb;
		vec2 anisotropyV = anisotropyMat * normalize( 2.0 * anisotropyPolar.rg - vec2( 1.0 ) ) * anisotropyPolar.b;
	#else
		vec2 anisotropyV = anisotropyVector;
	#endif
	material.anisotropy = length( anisotropyV );
	if( material.anisotropy == 0.0 ) {
		anisotropyV = vec2( 1.0, 0.0 );
	} else {
		anisotropyV /= material.anisotropy;
		material.anisotropy = saturate( material.anisotropy );
	}
	material.alphaT = mix( pow2( material.roughness ), 1.0, pow2( material.anisotropy ) );
	material.anisotropyT = tbn[ 0 ] * anisotropyV.x + tbn[ 1 ] * anisotropyV.y;
	material.anisotropyB = tbn[ 1 ] * anisotropyV.x - tbn[ 0 ] * anisotropyV.y;
#endif`,i0=`uniform sampler2D dfgLUT;
struct PhysicalMaterial {
	vec3 diffuseColor;
	vec3 diffuseContribution;
	vec3 specularColor;
	vec3 specularColorBlended;
	float roughness;
	float metalness;
	float specularF90;
	float dispersion;
	vec2 dfg;
	vec3 multiScatteringCompensation;
	#ifdef USE_DIFFUSE_ROUGHNESS
		float diffuseRoughness;
	#endif
	#ifdef USE_RETROREFLECTION
		float retroreflectivity;
	#endif
	#ifdef USE_CLEARCOAT
		float clearcoat;
		float clearcoatRoughness;
		vec3 clearcoatF0;
		float clearcoatF90;
	#endif
	#ifdef USE_IRIDESCENCE
		float iridescence;
		float iridescenceIOR;
		float iridescenceThickness;
		vec3 iridescenceFresnel;
		vec3 iridescenceF0Dielectric;
		vec3 iridescenceF0Metallic;
	#endif
	#ifdef USE_SHEEN
		vec3 sheenColor;
		float sheenRoughness;
	#endif
	#ifdef IOR
		float ior;
	#endif
	#ifdef USE_TRANSMISSION
		float transmission;
		float transmissionAlpha;
		float thickness;
		float attenuationDistance;
		vec3 attenuationColor;
	#endif
	#ifdef USE_ANISOTROPY
		float anisotropy;
		float alphaT;
		vec3 anisotropyT;
		vec3 anisotropyB;
	#endif
};
vec3 clearcoatSpecularDirect = vec3( 0.0 );
vec3 clearcoatSpecularIndirect = vec3( 0.0 );
vec3 sheenSpecularDirect = vec3( 0.0 );
vec3 sheenSpecularIndirect = vec3(0.0 );
vec3 Schlick_to_F0( const in vec3 f, const in float f90, const in float dotVH ) {
    float x = clamp( 1.0 - dotVH, 0.0, 1.0 );
    float x2 = x * x;
    float x5 = clamp( x * x2 * x2, 0.0, 0.9999 );
    return ( f - vec3( f90 ) * x5 ) / ( 1.0 - x5 );
}
#ifdef USE_DIFFUSE_ROUGHNESS
	const float EON_EPSILON = 1e-7;
	float FON_DirectionalAlbedo( const in float mu, const in float roughness, const in float A ) {
		float muComp = 1.0 - mu;
		float gOverPi = muComp * ( 0.0571085289 + muComp * ( 0.491881867 + muComp * ( - 0.332181442 + muComp * 0.0714429953 ) ) );
		return A * ( 1.0 + roughness * gOverPi );
	}
	vec3 BRDF_EON( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in vec3 diffuseColor, const in float roughness ) {
		vec3 rho = saturate( diffuseColor );
		if ( roughness <= EON_EPSILON ) return BRDF_Lambert( rho );
		float dotNL = saturate( dot( normal, lightDir ) );
		float dotNV = saturate( dot( normal, viewDir ) );
		float s = dot( lightDir, viewDir ) - dotNL * dotNV;
		float sOverT = ( s > 0.0 ) ? s / max( max( dotNL, dotNV ), EON_EPSILON ) : s;
		float A = 1.0 / ( 1.0 + ( 0.5 - 2.0 / ( 3.0 * PI ) ) * roughness );
		vec3 singleScatter = rho * RECIPROCAL_PI * A * ( 1.0 + roughness * sOverT );
		float averageAlbedo = A * ( 1.0 + ( 2.0 / 3.0 - 28.0 / ( 15.0 * PI ) ) * roughness );
		float albedoV = FON_DirectionalAlbedo( dotNV, roughness, A );
		float albedoL = FON_DirectionalAlbedo( dotNL, roughness, A );
		vec3 rhoMultiScatter = rho * rho * averageAlbedo / max( vec3( EON_EPSILON ), vec3( 1.0 ) - rho * ( 1.0 - averageAlbedo ) );
		vec3 multiScatter = rhoMultiScatter * RECIPROCAL_PI
			* max( EON_EPSILON, 1.0 - albedoV )
			* max( EON_EPSILON, 1.0 - albedoL )
			/ max( EON_EPSILON, 1.0 - averageAlbedo );
		return singleScatter + multiScatter;
	}
	vec3 EON_DirectionalAlbedo( const in vec3 diffuseColor, const in float roughness, const in float dotNV ) {
		vec3 rho = saturate( diffuseColor );
		if ( roughness <= EON_EPSILON ) return rho;
		float A = 1.0 / ( 1.0 + ( 0.5 - 2.0 / ( 3.0 * PI ) ) * roughness );
		float directionalAlbedo = FON_DirectionalAlbedo( dotNV, roughness, A );
		float averageAlbedo = A * ( 1.0 + ( 2.0 / 3.0 - 28.0 / ( 15.0 * PI ) ) * roughness );
		vec3 rhoMultiScatter = rho * rho * averageAlbedo / max( vec3( EON_EPSILON ), vec3( 1.0 ) - rho * ( 1.0 - averageAlbedo ) );
		return rho * directionalAlbedo + rhoMultiScatter * ( 1.0 - directionalAlbedo );
	}
#endif
float V_GGX_SmithCorrelated( const in float alpha, const in float dotNL, const in float dotNV ) {
	float a2 = pow2( alpha );
	float gv = dotNL * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNV ) );
	float gl = dotNV * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNL ) );
	return 0.5 / max( gv + gl, EPSILON );
}
float D_GGX( const in float alpha, const in float dotNH ) {
	float a2 = pow2( alpha );
	float denom = pow2( dotNH ) * ( a2 - 1.0 ) + 1.0;
	return RECIPROCAL_PI * a2 / pow2( denom );
}
#ifdef USE_ANISOTROPY
	float V_GGX_SmithCorrelated_Anisotropic( const in float alphaT, const in float alphaB, const in float dotTV, const in float dotBV, const in float dotTL, const in float dotBL, const in float dotNV, const in float dotNL ) {
		float gv = dotNL * length( vec3( alphaT * dotTV, alphaB * dotBV, dotNV ) );
		float gl = dotNV * length( vec3( alphaT * dotTL, alphaB * dotBL, dotNL ) );
		return 0.5 / max( gv + gl, EPSILON );
	}
	float D_GGX_Anisotropic( const in float alphaT, const in float alphaB, const in float dotNH, const in float dotTH, const in float dotBH ) {
		float a2 = alphaT * alphaB;
		highp vec3 v = vec3( alphaB * dotTH, alphaT * dotBH, a2 * dotNH );
		highp float v2 = dot( v, v );
		float w2 = a2 / v2;
		return RECIPROCAL_PI * a2 * pow2 ( w2 );
	}
#endif
#ifdef USE_CLEARCOAT
	vec3 BRDF_GGX_Clearcoat( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material) {
		vec3 f0 = material.clearcoatF0;
		float f90 = material.clearcoatF90;
		float roughness = max( material.clearcoatRoughness, 0.045 );
		float alpha = pow2( roughness );
		vec3 halfDir = normalize( lightDir + viewDir );
		float dotNL = saturate( dot( normal, lightDir ) );
		float dotNV = saturate( dot( normal, viewDir ) );
		float dotNH = saturate( dot( normal, halfDir ) );
		float dotVH = saturate( dot( viewDir, halfDir ) );
		vec3 F = F_Schlick( f0, f90, dotVH );
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
		return F * ( V * D );
	}
#endif
vec3 BRDF_GGX( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material ) {
	vec3 f0 = material.specularColorBlended;
	float f90 = material.specularF90;
	float roughness = max( material.roughness, 0.045 );
	float alpha = pow2( roughness );
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( f0, f90, dotVH );
	#ifdef USE_IRIDESCENCE
		F = mix( F, material.iridescenceFresnel, material.iridescence );
	#endif
	#ifdef USE_ANISOTROPY
		float dotTL = dot( material.anisotropyT, lightDir );
		float dotTV = dot( material.anisotropyT, viewDir );
		float dotTH = dot( material.anisotropyT, halfDir );
		float dotBL = dot( material.anisotropyB, lightDir );
		float dotBV = dot( material.anisotropyB, viewDir );
		float dotBH = dot( material.anisotropyB, halfDir );
		float alphaT = max( material.alphaT, alpha );
		float V = V_GGX_SmithCorrelated_Anisotropic( alphaT, alpha, dotTV, dotBV, dotTL, dotBL, dotNV, dotNL );
		float D = D_GGX_Anisotropic( alphaT, alpha, dotNH, dotTH, dotBH );
	#else
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
	#endif
	return F * ( V * D );
}
vec2 LTC_Uv( const in vec3 N, const in vec3 V, const in float roughness ) {
	const float LUT_SIZE = 64.0;
	const float LUT_SCALE = ( LUT_SIZE - 1.0 ) / LUT_SIZE;
	const float LUT_BIAS = 0.5 / LUT_SIZE;
	float dotNV = saturate( dot( N, V ) );
	vec2 uv = vec2( roughness, sqrt( 1.0 - dotNV ) );
	uv = uv * LUT_SCALE + LUT_BIAS;
	return uv;
}
float LTC_ClippedSphereFormFactor( const in vec3 f ) {
	float l = length( f );
	return max( ( l * l + f.z ) / ( l + 1.0 ), 0.0 );
}
vec3 LTC_EdgeVectorFormFactor( const in vec3 v1, const in vec3 v2 ) {
	float x = dot( v1, v2 );
	float y = abs( x );
	float a = 0.8543985 + ( 0.4965155 + 0.0145206 * y ) * y;
	float b = 3.4175940 + ( 4.1616724 + y ) * y;
	float v = a / b;
	float theta_sintheta = ( x > 0.0 ) ? v : 0.5 * inversesqrt( max( 1.0 - x * x, 1e-7 ) ) - v;
	return cross( v1, v2 ) * theta_sintheta;
}
vec3 LTC_Evaluate( const in vec3 N, const in vec3 V, const in vec3 P, const in mat3 mInv, const in vec3 rectCoords[ 4 ] ) {
	vec3 v1 = rectCoords[ 1 ] - rectCoords[ 0 ];
	vec3 v2 = rectCoords[ 3 ] - rectCoords[ 0 ];
	vec3 lightNormal = cross( v1, v2 );
	if( dot( lightNormal, P - rectCoords[ 0 ] ) < 0.0 ) return vec3( 0.0 );
	vec3 T1, T2;
	T1 = normalize( V - N * dot( V, N ) );
	T2 = - cross( N, T1 );
	mat3 mat = mInv * transpose( mat3( T1, T2, N ) );
	vec3 coords[ 4 ];
	coords[ 0 ] = mat * ( rectCoords[ 0 ] - P );
	coords[ 1 ] = mat * ( rectCoords[ 1 ] - P );
	coords[ 2 ] = mat * ( rectCoords[ 2 ] - P );
	coords[ 3 ] = mat * ( rectCoords[ 3 ] - P );
	coords[ 0 ] = normalize( coords[ 0 ] );
	coords[ 1 ] = normalize( coords[ 1 ] );
	coords[ 2 ] = normalize( coords[ 2 ] );
	coords[ 3 ] = normalize( coords[ 3 ] );
	vec3 vectorFormFactor = vec3( 0.0 );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 0 ], coords[ 1 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 1 ], coords[ 2 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 2 ], coords[ 3 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 3 ], coords[ 0 ] );
	float result = LTC_ClippedSphereFormFactor( vectorFormFactor );
	return vec3( result );
}
#if defined( USE_SHEEN )
float D_Charlie( float roughness, float dotNH ) {
	float alpha = pow2( roughness );
	float invAlpha = 1.0 / alpha;
	float cos2h = dotNH * dotNH;
	float sin2h = max( 1.0 - cos2h, 0.0078125 );
	return ( 2.0 + invAlpha ) * pow( sin2h, invAlpha * 0.5 ) / ( 2.0 * PI );
}
float V_Neubelt( float dotNV, float dotNL ) {
	return saturate( 1.0 / ( 4.0 * ( dotNL + dotNV - dotNL * dotNV ) ) );
}
vec3 BRDF_Sheen( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, vec3 sheenColor, const in float sheenRoughness ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float D = D_Charlie( sheenRoughness, dotNH );
	float V = V_Neubelt( dotNV, dotNL );
	return sheenColor * ( D * V );
}
#endif
float IBLSheenBRDF( const in vec3 normal, const in vec3 viewDir, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	float r2 = roughness * roughness;
	float rInv = 1.0 / ( roughness + 0.1 );
	float a = -1.9362 + 1.0678 * roughness + 0.4573 * r2 - 0.8469 * rInv;
	float b = -0.6014 + 0.5538 * roughness - 0.4670 * r2 - 0.1255 * rInv;
	float DG = exp( a * dotNV + b );
	return saturate( DG );
}
vec3 EnvironmentBRDF( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	vec2 fab = texture2D( dfgLUT, vec2( roughness, dotNV ) ).rg;
	return specularColor * fab.x + specularF90 * fab.y;
}
#ifdef USE_IRIDESCENCE
void computeMultiscatteringIridescence( const in vec2 fab, const in vec3 specularColor, const in float specularF90, const in float iridescence, const in vec3 iridescenceF0, inout vec3 singleScatter, inout vec3 multiScatter ) {
#else
void computeMultiscattering( const in vec2 fab, const in vec3 specularColor, const in float specularF90, inout vec3 singleScatter, inout vec3 multiScatter ) {
#endif
	#ifdef USE_IRIDESCENCE
		vec3 Fr = mix( specularColor, iridescenceF0, iridescence );
	#else
		vec3 Fr = specularColor;
	#endif
	vec3 FssEss = Fr * fab.x + specularF90 * fab.y;
	float Ess = fab.x + fab.y;
	float Ems = 1.0 - Ess;
	vec3 Favg = Fr + ( 1.0 - Fr ) * 0.047619;	vec3 Fms = FssEss * Favg / ( 1.0 - Ems * Favg );
	singleScatter += FssEss;
	multiScatter += Fms * Ems;
}
#if NUM_RECT_AREA_LIGHTS > 0
	void RE_Direct_RectArea_Physical( const in RectAreaLight rectAreaLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
		vec3 normal = geometryNormal;
		vec3 viewDir = geometryViewDir;
		vec3 position = geometryPosition;
		vec3 lightPos = rectAreaLight.position;
		vec3 halfWidth = rectAreaLight.halfWidth;
		vec3 halfHeight = rectAreaLight.halfHeight;
		vec3 lightColor = rectAreaLight.color;
		float roughness = material.roughness;
		vec3 rectCoords[ 4 ];
		rectCoords[ 0 ] = lightPos + halfWidth - halfHeight;		rectCoords[ 1 ] = lightPos - halfWidth - halfHeight;
		rectCoords[ 2 ] = lightPos - halfWidth + halfHeight;
		rectCoords[ 3 ] = lightPos + halfWidth + halfHeight;
		vec2 uv = LTC_Uv( normal, viewDir, roughness );
		vec4 t1 = texture2D( ltc_1, uv );
		vec4 t2 = texture2D( ltc_2, uv );
		mat3 mInv = mat3(
			vec3( t1.x, 0, t1.y ),
			vec3(    0, 1,    0 ),
			vec3( t1.z, 0, t1.w )
		);
		vec3 fresnel = ( material.specularColorBlended * t2.x + ( material.specularF90 - material.specularColorBlended ) * t2.y );
		reflectedLight.directSpecular += lightColor * fresnel * LTC_Evaluate( normal, viewDir, position, mInv, rectCoords );
		reflectedLight.directDiffuse += lightColor * material.diffuseContribution * LTC_Evaluate( normal, viewDir, position, mat3( 1.0 ), rectCoords );
		#ifdef USE_CLEARCOAT
			vec3 Ncc = geometryClearcoatNormal;
			vec2 uvClearcoat = LTC_Uv( Ncc, viewDir, material.clearcoatRoughness );
			vec4 t1Clearcoat = texture2D( ltc_1, uvClearcoat );
			vec4 t2Clearcoat = texture2D( ltc_2, uvClearcoat );
			mat3 mInvClearcoat = mat3(
				vec3( t1Clearcoat.x, 0, t1Clearcoat.y ),
				vec3(             0, 1,             0 ),
				vec3( t1Clearcoat.z, 0, t1Clearcoat.w )
			);
			vec3 fresnelClearcoat = material.clearcoatF0 * t2Clearcoat.x + ( material.clearcoatF90 - material.clearcoatF0 ) * t2Clearcoat.y;
			clearcoatSpecularDirect += lightColor * fresnelClearcoat * LTC_Evaluate( Ncc, viewDir, position, mInvClearcoat, rectCoords );
		#endif
	}
#endif
void RE_Direct_Physical( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	#ifdef USE_CLEARCOAT
		float dotNLcc = saturate( dot( geometryClearcoatNormal, directLight.direction ) );
		vec3 ccIrradiance = dotNLcc * directLight.color;
		clearcoatSpecularDirect += ccIrradiance * BRDF_GGX_Clearcoat( directLight.direction, geometryViewDir, geometryClearcoatNormal, material );
	#endif
	#ifdef USE_SHEEN
 
 		sheenSpecularDirect += irradiance * BRDF_Sheen( directLight.direction, geometryViewDir, geometryNormal, material.sheenColor, material.sheenRoughness );
 
 		float sheenAlbedoV = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
 		float sheenAlbedoL = IBLSheenBRDF( geometryNormal, directLight.direction, material.sheenRoughness );
 
 		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * max( sheenAlbedoV, sheenAlbedoL );
 
 		irradiance *= sheenEnergyComp;
 
 	#endif
	vec3 specularBRDF = BRDF_GGX( directLight.direction, geometryViewDir, geometryNormal, material );
	#ifdef USE_RETROREFLECTION
		vec3 retroViewDir = reflect( - geometryViewDir, geometryNormal );
		vec3 retroSpecularBRDF = BRDF_GGX( directLight.direction, retroViewDir, geometryNormal, material );
		specularBRDF = mix( specularBRDF, retroSpecularBRDF, saturate( material.retroreflectivity ) );
	#endif
	reflectedLight.directSpecular += irradiance * specularBRDF * material.multiScatteringCompensation;
	vec3 halfDir = normalize( directLight.direction + geometryViewDir );
	float dotVH = saturate( dot( geometryViewDir, halfDir ) );
	vec3 F = F_Schlick( material.specularColor, material.specularF90, dotVH );
	#ifdef USE_RETROREFLECTION
		vec3 retroHalfDir = normalize( directLight.direction + retroViewDir );
		float dotRetroVH = saturate( dot( retroViewDir, retroHalfDir ) );
		vec3 retroF = F_Schlick( material.specularColor, material.specularF90, dotRetroVH );
		F = mix( F, retroF, saturate( material.retroreflectivity ) );
	#endif
	#ifdef USE_DIFFUSE_ROUGHNESS
		vec3 diffuseBRDF = BRDF_EON( directLight.direction, geometryViewDir, geometryNormal, material.diffuseColor, material.diffuseRoughness ) * ( 1.0 - material.metalness );
	#else
		vec3 diffuseBRDF = BRDF_Lambert( material.diffuseContribution );
	#endif
	reflectedLight.directDiffuse += irradiance * diffuseBRDF * ( 1.0 - F );
}
void RE_IndirectDiffuse_Physical( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 singleScattering = vec3( 0.0 );
	vec3 multiScattering = vec3( 0.0 );
	#ifdef USE_IRIDESCENCE
		computeMultiscatteringIridescence( material.dfg, material.specularColor, material.specularF90, material.iridescence, material.iridescenceF0Dielectric, singleScattering, multiScattering );
	#else
		computeMultiscattering( material.dfg, material.specularColor, material.specularF90, singleScattering, multiScattering );
	#endif
	#ifdef USE_DIFFUSE_ROUGHNESS
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		vec3 diffuseAlbedo = EON_DirectionalAlbedo( material.diffuseColor, material.diffuseRoughness, dotNV ) * ( 1.0 - material.metalness );
		vec3 diffuse = irradiance * RECIPROCAL_PI * diffuseAlbedo * ( 1.0 - singleScattering - multiScattering );
	#else
		vec3 diffuse = irradiance * BRDF_Lambert( material.diffuseContribution ) * ( 1.0 - singleScattering - multiScattering );
	#endif
	#ifdef USE_SHEEN
		float sheenAlbedo = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
		sheenSpecularIndirect += irradiance * material.sheenColor * sheenAlbedo * RECIPROCAL_PI;
		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * sheenAlbedo;
		diffuse *= sheenEnergyComp;
	#endif
	reflectedLight.indirectDiffuse += diffuse;
}
void RE_IndirectSpecular_Physical( const in vec3 radiance, const in vec3 irradiance, const in vec3 clearcoatRadiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight) {
	#ifdef USE_CLEARCOAT
		clearcoatSpecularIndirect += clearcoatRadiance * EnvironmentBRDF( geometryClearcoatNormal, geometryViewDir, material.clearcoatF0, material.clearcoatF90, material.clearcoatRoughness );
	#endif
	#ifdef USE_SHEEN
		sheenSpecularIndirect += irradiance * material.sheenColor * IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness ) * RECIPROCAL_PI;
 	#endif
	vec3 singleScatteringDielectric = vec3( 0.0 );
	vec3 multiScatteringDielectric = vec3( 0.0 );
	vec3 singleScatteringMetallic = vec3( 0.0 );
	vec3 multiScatteringMetallic = vec3( 0.0 );
	#ifdef USE_IRIDESCENCE
		computeMultiscatteringIridescence( material.dfg, material.specularColor, material.specularF90, material.iridescence, material.iridescenceF0Dielectric, singleScatteringDielectric, multiScatteringDielectric );
		computeMultiscatteringIridescence( material.dfg, material.diffuseColor, material.specularF90, material.iridescence, material.iridescenceF0Metallic, singleScatteringMetallic, multiScatteringMetallic );
	#else
		computeMultiscattering( material.dfg, material.specularColor, material.specularF90, singleScatteringDielectric, multiScatteringDielectric );
		computeMultiscattering( material.dfg, material.diffuseColor, material.specularF90, singleScatteringMetallic, multiScatteringMetallic );
	#endif
	vec3 singleScattering = mix( singleScatteringDielectric, singleScatteringMetallic, material.metalness );
	vec3 multiScattering = mix( multiScatteringDielectric, multiScatteringMetallic, material.metalness );
	vec3 totalScatteringDielectric = singleScatteringDielectric + multiScatteringDielectric;
	#ifdef USE_DIFFUSE_ROUGHNESS
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		vec3 diffuse = EON_DirectionalAlbedo( material.diffuseColor, material.diffuseRoughness, dotNV ) * ( 1.0 - material.metalness ) * ( 1.0 - totalScatteringDielectric );
	#else
		vec3 diffuse = material.diffuseContribution * ( 1.0 - totalScatteringDielectric );
	#endif
	vec3 cosineWeightedIrradiance = irradiance * RECIPROCAL_PI;
	vec3 indirectSpecular = radiance * singleScattering;
	indirectSpecular += multiScattering * cosineWeightedIrradiance;
	vec3 indirectDiffuse = diffuse * cosineWeightedIrradiance;
	#ifdef USE_SHEEN
		float sheenAlbedo = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * sheenAlbedo;
		indirectSpecular *= sheenEnergyComp;
		indirectDiffuse *= sheenEnergyComp;
	#endif
	reflectedLight.indirectSpecular += indirectSpecular;
	reflectedLight.indirectDiffuse += indirectDiffuse;
}
#define RE_Direct				RE_Direct_Physical
#define RE_Direct_RectArea		RE_Direct_RectArea_Physical
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Physical
#define RE_IndirectSpecular		RE_IndirectSpecular_Physical
float computeSpecularOcclusion( const in float dotNV, const in float ambientOcclusion, const in float roughness ) {
	return saturate( pow( dotNV + ambientOcclusion, exp2( - 16.0 * roughness - 1.0 ) ) - 1.0 + ambientOcclusion );
}`,s0=`
vec3 geometryPosition = - vViewPosition;
vec3 geometryNormal = normal;
vec3 geometryViewDir = ( isOrthographic ) ? vec3( 0, 0, 1 ) : normalize( vViewPosition );
vec3 geometryClearcoatNormal = vec3( 0.0 );
#ifdef USE_CLEARCOAT
	geometryClearcoatNormal = clearcoatNormal;
#endif
#ifdef USE_IRIDESCENCE
	float dotNVi = saturate( dot( normal, geometryViewDir ) );
	if ( material.iridescenceThickness == 0.0 ) {
		material.iridescence = 0.0;
	} else {
		material.iridescence = saturate( material.iridescence );
	}
	if ( material.iridescence > 0.0 ) {
		vec3 iridescenceFresnelDielectric = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.specularColor );
		vec3 iridescenceFresnelMetallic = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.diffuseColor );
		material.iridescenceFresnel = mix( iridescenceFresnelDielectric, iridescenceFresnelMetallic, material.metalness );
		material.iridescenceF0Dielectric = Schlick_to_F0( iridescenceFresnelDielectric, 1.0, dotNVi );
		material.iridescenceF0Metallic = Schlick_to_F0( iridescenceFresnelMetallic, 1.0, dotNVi );
	}
#endif
#ifdef STANDARD
	float dotNVms = saturate( dot( geometryNormal, geometryViewDir ) );
	material.dfg = texture2D( dfgLUT, vec2( material.roughness, dotNVms ) ).rg;
	#if ( NUM_SUN_LIGHTS > 0 || NUM_DIR_LIGHTS > 0 || NUM_POINT_LIGHTS > 0 || NUM_SPOT_LIGHTS > 0 )
		float EssMs = material.dfg.x + material.dfg.y;
		material.multiScatteringCompensation = 1.0 + material.specularColorBlended * ( 1.0 / EssMs - 1.0 );
	#endif
#endif
IncidentLight directLight;
#if ( NUM_POINT_LIGHTS > 0 ) && defined( RE_Direct )
	PointLight pointLight;
	#if defined( USE_SHADOWMAP ) && NUM_POINT_LIGHT_SHADOWS > 0
	PointLightShadow pointLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHTS; i ++ ) {
		pointLight = pointLights[ i ];
		getPointLightInfo( pointLight, geometryPosition, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_POINT_LIGHT_SHADOWS ) && ( defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_BASIC ) )
		pointLightShadow = pointLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getPointShadow( pointShadowMap[ i ], pointLightShadow.shadowMapSize, pointLightShadow.shadowIntensity, pointLightShadow.shadowBias, pointLightShadow.shadowRadius, vPointShadowCoord[ i ], pointLightShadow.shadowCameraNear, pointLightShadow.shadowCameraFar ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_SPOT_LIGHTS > 0 ) && defined( RE_Direct )
	SpotLight spotLight;
	vec4 spotColor;
	vec3 spotLightCoord;
	bool inSpotLightMap;
	#if defined( USE_SHADOWMAP ) && NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHTS; i ++ ) {
		spotLight = spotLights[ i ];
		getSpotLightInfo( spotLight, geometryPosition, directLight );
		#if ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#define SPOT_LIGHT_MAP_INDEX UNROLLED_LOOP_INDEX
		#elif ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		#define SPOT_LIGHT_MAP_INDEX NUM_SPOT_LIGHT_MAPS
		#else
		#define SPOT_LIGHT_MAP_INDEX ( UNROLLED_LOOP_INDEX - NUM_SPOT_LIGHT_SHADOWS + NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#endif
		#if ( SPOT_LIGHT_MAP_INDEX < NUM_SPOT_LIGHT_MAPS )
			spotLightCoord = vSpotLightCoord[ i ].xyz / vSpotLightCoord[ i ].w;
			inSpotLightMap = all( lessThan( abs( spotLightCoord * 2. - 1. ), vec3( 1.0 ) ) );
			spotColor = texture2D( spotLightMap[ SPOT_LIGHT_MAP_INDEX ], spotLightCoord.xy );
			directLight.color = inSpotLightMap ? directLight.color * spotColor.rgb : directLight.color;
		#endif
		#undef SPOT_LIGHT_MAP_INDEX
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		spotLightShadow = spotLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( spotShadowMap[ i ], spotLightShadow.shadowMapSize, spotLightShadow.shadowIntensity, spotLightShadow.shadowBias, spotLightShadow.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_SUN_LIGHTS > 0 ) && defined( RE_Direct )
	SunLight sunLight;
	#if defined( USE_SHADOWMAP ) && NUM_SUN_LIGHT_SHADOWS > 0
	SunLightShadow sunLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SUN_LIGHTS; i ++ ) {
		sunLight = sunLights[ i ];
		getSunLightInfo( sunLight, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_SUN_LIGHT_SHADOWS )
		sunLightShadow = sunLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getSunShadow( sunShadowMap[ i ], sunLightShadow, UNROLLED_LOOP_INDEX ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_DIR_LIGHTS > 0 ) && defined( RE_Direct )
	DirectionalLight directionalLight;
	#if defined( USE_SHADOWMAP ) && NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHTS; i ++ ) {
		directionalLight = directionalLights[ i ];
		getDirectionalLightInfo( directionalLight, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_DIR_LIGHT_SHADOWS )
		directionalLightShadow = directionalLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( directionalShadowMap[ i ], directionalLightShadow.shadowMapSize, directionalLightShadow.shadowIntensity, directionalLightShadow.shadowBias, directionalLightShadow.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_RECT_AREA_LIGHTS > 0 ) && defined( RE_Direct_RectArea )
	RectAreaLight rectAreaLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_RECT_AREA_LIGHTS; i ++ ) {
		rectAreaLight = rectAreaLights[ i ];
		RE_Direct_RectArea( rectAreaLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if defined( RE_IndirectDiffuse )
	vec3 iblIrradiance = vec3( 0.0 );
	vec3 irradiance = getAmbientLightIrradiance( ambientLightColor );
	#if defined( USE_LIGHT_PROBES )
		irradiance += getLightProbeIrradiance( lightProbe, geometryNormal );
	#endif
	#if ( NUM_HEMI_LIGHTS > 0 )
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_HEMI_LIGHTS; i ++ ) {
			irradiance += getHemisphereLightIrradiance( hemisphereLights[ i ], geometryNormal );
		}
		#pragma unroll_loop_end
	#endif
	#if NUM_LIGHT_PROBE_GRIDS > 0
		vec3 probeWorldPos = ( ( vec4( geometryPosition, 1.0 ) - viewMatrix[ 3 ] ) * viewMatrix ).xyz;
		vec3 probeWorldNormal = transformNormalByInverseViewMatrix( geometryNormal, viewMatrix );
		int probeGrid = - 1;
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_LIGHT_PROBE_GRIDS; i ++ ) {
			if ( isInsideLightProbeGrid( probeWorldPos, probeWorldNormal, probesMin[ i ], probesMax[ i ], probesResolution[ i ] ) ) probeGrid = UNROLLED_LOOP_INDEX;
		}
		#pragma unroll_loop_end
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_LIGHT_PROBE_GRIDS; i ++ ) {
			if ( probeGrid == UNROLLED_LOOP_INDEX ) irradiance += getLightProbeGridIrradiance( probesSH[ i ], probesMin[ i ], probesMax[ i ], probesResolution[ i ], probeWorldPos, probeWorldNormal );
		}
		#pragma unroll_loop_end
	#endif
#endif
#if defined( RE_IndirectSpecular )
	vec3 radiance = vec3( 0.0 );
	vec3 clearcoatRadiance = vec3( 0.0 );
#endif`,r0=`#if defined( RE_IndirectDiffuse )
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		vec3 lightMapIrradiance = lightMapTexel.rgb * lightMapIntensity;
		irradiance += lightMapIrradiance;
	#endif
	#if defined( USE_ENVMAP ) && defined( ENVMAP_TYPE_PMREM )
		#if defined( STANDARD ) || defined( LAMBERT ) || defined( PHONG )
			iblIrradiance += getIBLIrradiance( geometryNormal );
		#endif
	#endif
#endif
#if defined( USE_ENVMAP ) && defined( RE_IndirectSpecular )
	#ifdef USE_ANISOTROPY
		vec3 iblRadiance = getIBLAnisotropyRadiance( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
	#else
		vec3 iblRadiance = getIBLRadiance( geometryViewDir, geometryNormal, material.roughness );
	#endif
	#ifdef USE_RETROREFLECTION
		#ifdef USE_ANISOTROPY
			vec3 retroIBLRadiance = getIBLAnisotropyRetroRadiance( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
		#else
			vec3 retroIBLRadiance = getIBLRetroRadiance( geometryViewDir, geometryNormal, material.roughness );
		#endif
		iblRadiance = mix( iblRadiance, retroIBLRadiance, saturate( material.retroreflectivity ) );
	#endif
	radiance += iblRadiance;
	#ifdef USE_CLEARCOAT
		clearcoatRadiance += getIBLRadiance( geometryViewDir, geometryClearcoatNormal, material.clearcoatRoughness );
	#endif
#endif`,a0=`#if defined( RE_IndirectDiffuse )
	#if defined( LAMBERT ) || defined( PHONG )
		irradiance += iblIrradiance;
	#endif
	RE_IndirectDiffuse( irradiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif
#if defined( RE_IndirectSpecular )
	RE_IndirectSpecular( radiance, iblIrradiance, clearcoatRadiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif`,o0=`#if NUM_LIGHT_PROBE_GRIDS > 0
uniform highp sampler3D probesSH[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesMin[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesMax[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesResolution[ NUM_LIGHT_PROBE_GRIDS ];
bool isInsideLightProbeGrid( vec3 worldPos, vec3 worldNormal, vec3 probesMin, vec3 probesMax, vec3 probesResolution ) {
	vec3 spacing = ( probesMax - probesMin ) / probesResolution;
	vec3 samplePos = worldPos + worldNormal * spacing * 0.5;
	vec3 margin = spacing * 0.01;
	return all( greaterThanEqual( samplePos, probesMin - margin ) ) && all( lessThanEqual( samplePos, probesMax + margin ) );
}
vec3 getLightProbeGridIrradiance( highp sampler3D probesSH, vec3 probesMin, vec3 probesMax, vec3 probesResolution, vec3 worldPos, vec3 worldNormal ) {
	vec3 res = probesResolution;
	vec3 gridRange = probesMax - probesMin;
	vec3 probeSpacing = gridRange / res;
	vec3 samplePos = worldPos + worldNormal * probeSpacing * 0.5;
	vec3 uvw = clamp( ( samplePos - probesMin ) / gridRange, 0.5 / res, 1.0 - 0.5 / res );
	float nz          = res.z;
	float paddedSlices = nz + 2.0;
	float atlasDepth  = 7.0 * paddedSlices;
	float uvZBase     = uvw.z * nz + 1.0;
	vec4 s0 = texture( probesSH, vec3( uvw.xy, ( uvZBase                       ) / atlasDepth ) );
	vec4 s1 = texture( probesSH, vec3( uvw.xy, ( uvZBase +       paddedSlices   ) / atlasDepth ) );
	vec4 s2 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 2.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s3 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 3.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s4 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 4.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s5 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 5.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s6 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 6.0 * paddedSlices   ) / atlasDepth ) );
	vec3 c0 = s0.xyz;
	vec3 c1 = vec3( s0.w, s1.xy );
	vec3 c2 = vec3( s1.zw, s2.x );
	vec3 c3 = s2.yzw;
	vec3 c4 = s3.xyz;
	vec3 c5 = vec3( s3.w, s4.xy );
	vec3 c6 = vec3( s4.zw, s5.x );
	vec3 c7 = s5.yzw;
	vec3 c8 = s6.xyz;
	float x = worldNormal.x, y = worldNormal.y, z = worldNormal.z;
	vec3 result = c0 * 0.886227;
	result += c1 * 2.0 * 0.511664 * y;
	result += c2 * 2.0 * 0.511664 * z;
	result += c3 * 2.0 * 0.511664 * x;
	result += c4 * 2.0 * 0.429043 * x * y;
	result += c5 * 2.0 * 0.429043 * y * z;
	result += c6 * ( 0.743125 * z * z - 0.247708 );
	result += c7 * 2.0 * 0.429043 * x * z;
	result += c8 * 0.429043 * ( x * x - y * y );
	return max( result, vec3( 0.0 ) );
}
#endif`,l0=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	gl_FragDepth = vIsPerspective == 0.0 ? gl_FragCoord.z : log2( vFragDepth ) * logDepthBufFC * 0.5;
#endif`,c0=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	uniform float logDepthBufFC;
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,h0=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,u0=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	vFragDepth = 1.0 + gl_Position.w;
	vIsPerspective = float( isPerspectiveMatrix( projectionMatrix ) );
#endif`,d0=`#ifdef USE_MAP
	vec4 sampledDiffuseColor = texture2D( map, vMapUv );
	#ifdef DECODE_VIDEO_TEXTURE
		sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
	#endif
	diffuseColor *= sampledDiffuseColor;
#endif`,f0=`#ifdef USE_MAP
	uniform sampler2D map;
#endif`,p0=`#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
	#if defined( USE_POINTS_UV )
		vec2 uv = vUv;
	#else
		vec2 uv = ( uvTransform * vec3( gl_PointCoord.x, 1.0 - gl_PointCoord.y, 1 ) ).xy;
	#endif
#endif
#ifdef USE_MAP
	diffuseColor *= texture2D( map, uv );
#endif
#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, uv ).g;
#endif`,m0=`#if defined( USE_POINTS_UV )
	varying vec2 vUv;
#else
	#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
		uniform mat3 uvTransform;
	#endif
#endif
#ifdef USE_MAP
	uniform sampler2D map;
#endif
#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,g0=`float metalnessFactor = metalness;
#ifdef USE_METALNESSMAP
	vec4 texelMetalness = texture2D( metalnessMap, vMetalnessMapUv );
	metalnessFactor *= texelMetalness.b;
#endif`,x0=`#ifdef USE_METALNESSMAP
	uniform sampler2D metalnessMap;
#endif`,_0=`#ifdef USE_INSTANCING_MORPH
	float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	float morphTargetBaseInfluence = texelFetch( morphTexture, ivec2( 0, gl_InstanceID ), 0 ).r;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		morphTargetInfluences[i] =  texelFetch( morphTexture, ivec2( i + 1, gl_InstanceID ), 0 ).r;
	}
#endif`,y0=`#if defined( USE_MORPHCOLORS )
	#if defined( USE_COLOR_ALPHA )
		vColor *= morphTargetBaseInfluence;
	#elif defined( USE_COLOR )
		vColor.rgb *= morphTargetBaseInfluence;
	#endif
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		#if defined( USE_COLOR_ALPHA )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor += getMorph( gl_VertexID, i, 2 ) * morphTargetInfluences[ i ];
		#elif defined( USE_COLOR )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor.rgb += getMorph( gl_VertexID, i, 2 ).rgb * morphTargetInfluences[ i ];
		#endif
	}
#endif`,v0=`#ifdef USE_MORPHNORMALS
	objectNormal *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) objectNormal += getMorph( gl_VertexID, i, 1 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,M0=`#ifdef USE_MORPHTARGETS
	#ifndef USE_INSTANCING_MORPH
		uniform float morphTargetBaseInfluence;
		uniform float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	#endif
	uniform sampler2DArray morphTargetsTexture;
	uniform ivec2 morphTargetsTextureSize;
	vec4 getMorph( const in int vertexIndex, const in int morphTargetIndex, const in int offset ) {
		int texelIndex = vertexIndex * MORPHTARGETS_TEXTURE_STRIDE + offset;
		int y = texelIndex / morphTargetsTextureSize.x;
		int x = texelIndex - y * morphTargetsTextureSize.x;
		ivec3 morphUV = ivec3( x, y, morphTargetIndex );
		return texelFetch( morphTargetsTexture, morphUV, 0 );
	}
#endif`,S0=`#ifdef USE_MORPHTARGETS
	transformed *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) transformed += getMorph( gl_VertexID, i, 0 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,b0=`float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;
#ifdef FLAT_SHADED
	vec3 fdx = dFdx( vViewPosition );
	vec3 fdy = dFdy( vViewPosition );
	vec3 normal = normalize( cross( fdx, fdy ) );
#else
	vec3 normal = normalize( vNormal );
	#ifdef DOUBLE_SIDED
		normal *= faceDirection;
	#endif
#endif
#if defined( USE_NORMALMAP_TANGENTSPACE ) || defined( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY )
	#ifdef USE_TANGENT
		mat3 tbn = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn = getTangentFrame( - vViewPosition, normal,
		#if defined( USE_NORMALMAP )
			vNormalMapUv
		#elif defined( USE_CLEARCOAT_NORMALMAP )
			vClearcoatNormalMapUv
		#else
			vUv
		#endif
		);
	#endif
	#ifdef DOUBLE_SIDED
		tbn[0] *= faceDirection;
		tbn[1] *= faceDirection;
	#endif
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	#ifdef USE_TANGENT
		mat3 tbn2 = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn2 = getTangentFrame( - vViewPosition, normal, vClearcoatNormalMapUv );
	#endif
	#ifdef DOUBLE_SIDED
		tbn2[0] *= faceDirection;
		tbn2[1] *= faceDirection;
	#endif
#endif
vec3 nonPerturbedNormal = normal;`,w0=`#ifdef USE_NORMALMAP_OBJECTSPACE
	normal = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#ifdef FLIP_SIDED
		normal = - normal;
	#endif
	#ifdef DOUBLE_SIDED
		normal = normal * faceDirection;
	#endif
	normal = normalize( normalMatrix * normal );
#elif defined( USE_NORMALMAP_TANGENTSPACE )
	vec3 mapN = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#if defined( USE_PACKED_NORMALMAP )
		mapN = vec3( mapN.xy, sqrt( saturate( 1.0 - dot( mapN.xy, mapN.xy ) ) ) );
	#endif
	mapN.xy *= normalScale;
	normal = normalize( tbn * mapN );
#elif defined( USE_BUMPMAP )
	normal = perturbNormalArb( - vViewPosition, normal, dHdxy_fwd(), faceDirection );
#endif`,E0=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,T0=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,A0=`#ifndef FLAT_SHADED
	vNormal = normalize( transformedNormal );
	#ifdef USE_TANGENT
		vTangent = normalize( transformedTangent );
		vBitangent = normalize( cross( vNormal, vTangent ) * tangent.w );
		#ifdef FLIP_SIDED
			vBitangent = - vBitangent;
		#endif
	#endif
#endif`,R0=`#ifdef USE_NORMALMAP
	uniform sampler2D normalMap;
	uniform vec2 normalScale;
#endif
#ifdef USE_NORMALMAP_OBJECTSPACE
	uniform mat3 normalMatrix;
#endif
#if ! defined ( USE_TANGENT ) && ( defined ( USE_NORMALMAP_TANGENTSPACE ) || defined ( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY ) )
	mat3 getTangentFrame( vec3 eye_pos, vec3 surf_norm, vec2 uv ) {
		vec3 q0 = dFdx( eye_pos.xyz );
		vec3 q1 = dFdy( eye_pos.xyz );
		vec2 st0 = dFdx( uv.st );
		vec2 st1 = dFdy( uv.st );
		vec3 N = surf_norm;
		vec3 q1perp = cross( q1, N );
		vec3 q0perp = cross( N, q0 );
		vec3 T = q1perp * st0.x + q0perp * st1.x;
		vec3 B = q1perp * st0.y + q0perp * st1.y;
		float det = max( dot( T, T ), dot( B, B ) );
		float scale = ( det == 0.0 ) ? 0.0 : inversesqrt( det );
		return mat3( T * scale, B * scale, N );
	}
#endif`,C0=`#ifdef USE_CLEARCOAT
	vec3 clearcoatNormal = nonPerturbedNormal;
#endif`,I0=`#ifdef USE_CLEARCOAT_NORMALMAP
	vec3 clearcoatMapN = texture2D( clearcoatNormalMap, vClearcoatNormalMapUv ).xyz * 2.0 - 1.0;
	clearcoatMapN.xy *= clearcoatNormalScale;
	clearcoatNormal = normalize( tbn2 * clearcoatMapN );
#endif`,P0=`#ifdef USE_CLEARCOATMAP
	uniform sampler2D clearcoatMap;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform sampler2D clearcoatNormalMap;
	uniform vec2 clearcoatNormalScale;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform sampler2D clearcoatRoughnessMap;
#endif`,L0=`#ifdef USE_IRIDESCENCEMAP
	uniform sampler2D iridescenceMap;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform sampler2D iridescenceThicknessMap;
#endif`,D0=`#ifdef OPAQUE
diffuseColor.a = 1.0;
#endif
#ifdef USE_TRANSMISSION
diffuseColor.a *= material.transmissionAlpha;
#endif
gl_FragColor = vec4( outgoingLight, diffuseColor.a );`,N0=`vec3 packNormalToRGB( const in vec3 normal ) {
	return normalize( normal ) * 0.5 + 0.5;
}
vec3 unpackRGBToNormal( const in vec3 rgb ) {
	return 2.0 * rgb.xyz - 1.0;
}
const float PackUpscale = 256. / 255.;const float UnpackDownscale = 255. / 256.;const float ShiftRight8 = 1. / 256.;
const float Inv255 = 1. / 255.;
const vec4 PackFactors = vec4( 1.0, 256.0, 256.0 * 256.0, 256.0 * 256.0 * 256.0 );
const vec2 UnpackFactors2 = vec2( UnpackDownscale, 1.0 / PackFactors.g );
const vec3 UnpackFactors3 = vec3( UnpackDownscale / PackFactors.rg, 1.0 / PackFactors.b );
const vec4 UnpackFactors4 = vec4( UnpackDownscale / PackFactors.rgb, 1.0 / PackFactors.a );
vec4 packDepthToRGBA( const in float v ) {
	if( v <= 0.0 )
		return vec4( 0., 0., 0., 0. );
	if( v >= 1.0 )
		return vec4( 1., 1., 1., 1. );
	float vuf;
	float af = modf( v * PackFactors.a, vuf );
	float bf = modf( vuf * ShiftRight8, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec4( vuf * Inv255, gf * PackUpscale, bf * PackUpscale, af );
}
vec3 packDepthToRGB( const in float v ) {
	if( v <= 0.0 )
		return vec3( 0., 0., 0. );
	if( v >= 1.0 )
		return vec3( 1., 1., 1. );
	float vuf;
	float bf = modf( v * PackFactors.b, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec3( vuf * Inv255, gf * PackUpscale, bf );
}
vec2 packDepthToRG( const in float v ) {
	if( v <= 0.0 )
		return vec2( 0., 0. );
	if( v >= 1.0 )
		return vec2( 1., 1. );
	float vuf;
	float gf = modf( v * 256., vuf );
	return vec2( vuf * Inv255, gf );
}
float unpackRGBAToDepth( const in vec4 v ) {
	return dot( v, UnpackFactors4 );
}
float unpackRGBToDepth( const in vec3 v ) {
	return dot( v, UnpackFactors3 );
}
float unpackRGToDepth( const in vec2 v ) {
	return v.r * UnpackFactors2.r + v.g * UnpackFactors2.g;
}
vec4 pack2HalfToRGBA( const in vec2 v ) {
	vec4 r = vec4( v.x, fract( v.x * 255.0 ), v.y, fract( v.y * 255.0 ) );
	return vec4( r.x - r.y / 255.0, r.y, r.z - r.w / 255.0, r.w );
}
vec2 unpackRGBATo2Half( const in vec4 v ) {
	return vec2( v.x + ( v.y / 255.0 ), v.z + ( v.w / 255.0 ) );
}
float viewZToOrthographicDepth( const in float viewZ, const in float near, const in float far ) {
	return ( viewZ + near ) / ( near - far );
}
float orthographicDepthToViewZ( const in float depth, const in float near, const in float far ) {
	#ifdef USE_REVERSED_DEPTH_BUFFER
	
		return depth * ( far - near ) - far;
	#else
		return depth * ( near - far ) - near;
	#endif
}
float viewZToPerspectiveDepth( const in float viewZ, const in float near, const in float far ) {
	return ( ( near + viewZ ) * far ) / ( ( far - near ) * viewZ );
}
float perspectiveDepthToViewZ( const in float depth, const in float near, const in float far ) {
	
	#ifdef USE_REVERSED_DEPTH_BUFFER
		return ( near * far ) / ( ( near - far ) * depth - near );
	#else
		return ( near * far ) / ( ( far - near ) * depth - far );
	#endif
}`,U0=`#ifdef PREMULTIPLIED_ALPHA
	gl_FragColor.rgb *= gl_FragColor.a;
#endif`,F0=`vec4 mvPosition = vec4( transformed, 1.0 );
#ifdef USE_BATCHING
	mvPosition = batchingMatrix * mvPosition;
#endif
#ifdef USE_INSTANCING
	mvPosition = instanceMatrix * mvPosition;
#endif
mvPosition = modelViewMatrix * mvPosition;
gl_Position = projectionMatrix * mvPosition;`,O0=`#ifdef DITHERING
	gl_FragColor.rgb = dithering( gl_FragColor.rgb );
#endif`,B0=`#ifdef DITHERING
	vec3 dithering( vec3 color ) {
		float grid_position = rand( gl_FragCoord.xy );
		vec3 dither_shift_RGB = vec3( 0.25 / 255.0, -0.25 / 255.0, 0.25 / 255.0 );
		dither_shift_RGB = mix( 2.0 * dither_shift_RGB, -2.0 * dither_shift_RGB, grid_position );
		return color + dither_shift_RGB;
	}
#endif`,k0=`float roughnessFactor = roughness;
#ifdef USE_ROUGHNESSMAP
	vec4 texelRoughness = texture2D( roughnessMap, vRoughnessMapUv );
	roughnessFactor *= texelRoughness.g;
#endif`,z0=`#ifdef USE_ROUGHNESSMAP
	uniform sampler2D roughnessMap;
#endif`,H0=`#if NUM_SPOT_LIGHT_COORDS > 0
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#if NUM_SPOT_LIGHT_MAPS > 0
	uniform sampler2D spotLightMap[ NUM_SPOT_LIGHT_MAPS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
		#define SUN_LIGHT_CASCADES 2
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow sunShadowMap[ NUM_SUN_LIGHT_SHADOWS ];
		#else
			uniform sampler2D sunShadowMap[ NUM_SUN_LIGHT_SHADOWS ];
		#endif
		uniform mat4 sunShadowMatrix[ NUM_SUN_LIGHT_SHADOWS * SUN_LIGHT_CASCADES ];
		uniform vec4 sunShadowCascade[ NUM_SUN_LIGHT_SHADOWS * SUN_LIGHT_CASCADES ];
		varying vec4 vSunShadowWorldPosition;
		varying vec3 vSunShadowWorldNormal;
		struct SunLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SunLightShadow sunLightShadows[ NUM_SUN_LIGHT_SHADOWS ];
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		#else
			uniform sampler2D directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		#endif
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		#else
			uniform sampler2D spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		#endif
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform samplerCubeShadow pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		#elif defined( SHADOWMAP_TYPE_BASIC )
			uniform samplerCube pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		#endif
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
	#if defined( SHADOWMAP_TYPE_PCF )
		float interleavedGradientNoise( vec2 position ) {
			return fract( 52.9829189 * fract( dot( position, vec2( 0.06711056, 0.00583715 ) ) ) );
		}
		vec2 vogelDiskSample( int sampleIndex, int samplesCount, float phi ) {
			const float goldenAngle = 2.399963229728653;
			float r = sqrt( ( float( sampleIndex ) + 0.5 ) / float( samplesCount ) );
			float theta = float( sampleIndex ) * goldenAngle + phi;
			return vec2( cos( theta ), sin( theta ) ) * r;
		}
	#endif
	#if defined( SHADOWMAP_TYPE_PCF )
		float getShadow( sampler2DShadow shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				vec2 texelSize = vec2( 1.0 ) / shadowMapSize;
				vec2 radius = shadowRadius * texelSize;
				float phi = interleavedGradientNoise( gl_FragCoord.xy ) * PI2;
				shadow = (
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 0, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 1, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 2, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 3, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 4, 5, phi ) * radius, shadowCoord.z ) )
				) * 0.2;
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#elif defined( SHADOWMAP_TYPE_VSM )
		float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				vec2 distribution = texture2D( shadowMap, shadowCoord.xy ).rg;
				float mean = distribution.x;
				float variance = distribution.y * distribution.y;
				#ifdef USE_REVERSED_DEPTH_BUFFER
					float hard_shadow = step( mean, shadowCoord.z );
				#else
					float hard_shadow = step( shadowCoord.z, mean );
				#endif
				
				if ( hard_shadow == 1.0 ) {
					shadow = 1.0;
				} else {
					variance = max( variance, 0.0000001 );
					float d = shadowCoord.z - mean;
					float p_max = variance / ( variance + d * d );
					p_max = clamp( ( p_max - 0.3 ) / 0.65, 0.0, 1.0 );
					shadow = max( hard_shadow, p_max );
				}
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#else
		float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				float depth = texture2D( shadowMap, shadowCoord.xy ).r;
				#ifdef USE_REVERSED_DEPTH_BUFFER
					shadow = step( depth, shadowCoord.z );
				#else
					shadow = step( shadowCoord.z, depth );
				#endif
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#endif
	#if NUM_SUN_LIGHT_SHADOWS > 0
		float getSunShadow(
			#if defined( SHADOWMAP_TYPE_PCF )
				sampler2DShadow shadowMap,
			#else
				sampler2D shadowMap,
			#endif
			SunLightShadow sunLightShadow,
			int shadowIndex
		) {
			vec4 shadowWorldPosition = vec4( vSunShadowWorldPosition.xyz + vSunShadowWorldNormal * sunLightShadow.shadowNormalBias, 1.0 );
			float viewDepth = vSunShadowWorldPosition.w;
			int cascadeOffset = shadowIndex * SUN_LIGHT_CASCADES;
			float shadow = 1.0;
			for ( int i = SUN_LIGHT_CASCADES - 1; i >= 0; i -- ) {
				vec4 cascade = sunShadowCascade[ cascadeOffset + i ];
				if ( viewDepth >= cascade.x && viewDepth < cascade.y ) {
					float cascadeShadow = getShadow(
						shadowMap,
						sunLightShadow.shadowMapSize,
						sunLightShadow.shadowIntensity,
						sunLightShadow.shadowBias,
						sunLightShadow.shadowRadius,
						sunShadowMatrix[ cascadeOffset + i ] * shadowWorldPosition
					);
					shadow = mix( cascadeShadow, shadow, smoothstep( cascade.z, cascade.y, viewDepth ) );
				}
			}
			return shadow;
		}
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
	#if defined( SHADOWMAP_TYPE_PCF )
	float getPointShadow( samplerCubeShadow shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		vec3 bd3D = normalize( lightToPosition );
		vec3 absVec = abs( lightToPosition );
		float viewSpaceZ = max( max( absVec.x, absVec.y ), absVec.z );
		if ( viewSpaceZ - shadowCameraFar <= 0.0 && viewSpaceZ - shadowCameraNear >= 0.0 ) {
			float lightDistance = length( lightToPosition );
			float depthRange = shadowCameraFar - shadowCameraNear;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				float depthA = - shadowCameraNear / depthRange - shadowBias;
				float depthB = shadowCameraNear * shadowCameraFar / ( depthRange * lightDistance );
			#else
				float depthA = shadowCameraFar / depthRange + shadowBias;
				float depthB = - shadowCameraNear * shadowCameraFar / ( depthRange * lightDistance );
			#endif
			float texelSize = shadowRadius / shadowMapSize.x;
			vec3 absDir = abs( bd3D );
			vec3 tangent = absDir.x > absDir.z ? vec3( 0.0, 1.0, 0.0 ) : vec3( 1.0, 0.0, 0.0 );
			tangent = normalize( cross( bd3D, tangent ) );
			vec3 bitangent = cross( bd3D, tangent );
			float phi = interleavedGradientNoise( gl_FragCoord.xy ) * PI2;
			shadow = 0.0;
			for ( int i = 0; i < 5; i ++ ) {
				vec2 offset = vogelDiskSample( i, 5, phi );
				vec3 direction = bd3D + ( tangent * offset.x + bitangent * offset.y ) * texelSize;
				vec3 absDirection = abs( direction );
				float dp = depthA + depthB / max( max( absDirection.x, absDirection.y ), absDirection.z );
				shadow += texture( shadowMap, vec4( direction, dp ) );
			}
			shadow *= 0.2;
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	#elif defined( SHADOWMAP_TYPE_BASIC )
	float getPointShadow( samplerCube shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		vec3 absVec = abs( lightToPosition );
		float viewSpaceZ = max( max( absVec.x, absVec.y ), absVec.z );
		if ( viewSpaceZ - shadowCameraFar <= 0.0 && viewSpaceZ - shadowCameraNear >= 0.0 ) {
			float dp = ( shadowCameraFar * ( viewSpaceZ - shadowCameraNear ) ) / ( viewSpaceZ * ( shadowCameraFar - shadowCameraNear ) );
			dp += shadowBias;
			vec3 bd3D = normalize( lightToPosition );
			float depth = textureCube( shadowMap, bd3D ).r;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				depth = 1.0 - depth;
			#endif
			shadow = step( dp, depth );
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	#endif
	#endif
#endif`,G0=`#if NUM_SPOT_LIGHT_COORDS > 0
	uniform mat4 spotLightMatrix[ NUM_SPOT_LIGHT_COORDS ];
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
		varying vec4 vSunShadowWorldPosition;
		varying vec3 vSunShadowWorldNormal;
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		uniform mat4 directionalShadowMatrix[ NUM_DIR_LIGHT_SHADOWS ];
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		uniform mat4 pointShadowMatrix[ NUM_POINT_LIGHT_SHADOWS ];
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
#endif`,V0=`#if ( defined( USE_SHADOWMAP ) && ( NUM_DIR_LIGHT_SHADOWS > 0 || NUM_SUN_LIGHT_SHADOWS > 0 || NUM_POINT_LIGHT_SHADOWS > 0 ) ) || ( NUM_SPOT_LIGHT_COORDS > 0 )
	#ifdef HAS_NORMAL
		vec3 shadowWorldNormal = transformNormalByInverseViewMatrix( transformedNormal, viewMatrix );
	#else
		vec3 shadowWorldNormal = vec3( 0.0 );
	#endif
	vec4 shadowWorldPosition;
#endif
#if defined( USE_SHADOWMAP )
	#if NUM_SUN_LIGHT_SHADOWS > 0
		vSunShadowWorldPosition = vec4( worldPosition.xyz, - mvPosition.z );
		vSunShadowWorldNormal = shadowWorldNormal;
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * directionalLightShadows[ i ].shadowNormalBias, 0 );
			vDirectionalShadowCoord[ i ] = directionalShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * pointLightShadows[ i ].shadowNormalBias, 0 );
			vPointShadowCoord[ i ] = pointShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
#endif
#if NUM_SPOT_LIGHT_COORDS > 0
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_COORDS; i ++ ) {
		shadowWorldPosition = worldPosition;
		#if ( defined( USE_SHADOWMAP ) && UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
			shadowWorldPosition.xyz += shadowWorldNormal * spotLightShadows[ i ].shadowNormalBias;
		#endif
		vSpotLightCoord[ i ] = spotLightMatrix[ i ] * shadowWorldPosition;
	}
	#pragma unroll_loop_end
#endif`,W0=`float getShadowMask() {
	float shadow = 1.0;
	#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
	SunLightShadow sunLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SUN_LIGHT_SHADOWS; i ++ ) {
		sunLight = sunLightShadows[ i ];
		shadow *= receiveShadow ? getSunShadow( sunShadowMap[ i ], sunLight, UNROLLED_LOOP_INDEX ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
		directionalLight = directionalLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( directionalShadowMap[ i ], directionalLight.shadowMapSize, directionalLight.shadowIntensity, directionalLight.shadowBias, directionalLight.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_SHADOWS; i ++ ) {
		spotLight = spotLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( spotShadowMap[ i ], spotLight.shadowMapSize, spotLight.shadowIntensity, spotLight.shadowBias, spotLight.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0 && ( defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_BASIC ) )
	PointLightShadow pointLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
		pointLight = pointLightShadows[ i ];
		shadow *= receiveShadow ? getPointShadow( pointShadowMap[ i ], pointLight.shadowMapSize, pointLight.shadowIntensity, pointLight.shadowBias, pointLight.shadowRadius, vPointShadowCoord[ i ], pointLight.shadowCameraNear, pointLight.shadowCameraFar ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#endif
	return shadow;
}`,X0=`#ifdef USE_SKINNING
	mat4 boneMatX = getBoneMatrix( skinIndex.x );
	mat4 boneMatY = getBoneMatrix( skinIndex.y );
	mat4 boneMatZ = getBoneMatrix( skinIndex.z );
	mat4 boneMatW = getBoneMatrix( skinIndex.w );
#endif`,q0=`#ifdef USE_SKINNING
	uniform mat4 bindMatrix;
	uniform mat4 bindMatrixInverse;
	uniform highp sampler2D boneTexture;
	mat4 getBoneMatrix( const in float i ) {
		int size = textureSize( boneTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( boneTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( boneTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( boneTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( boneTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
#endif`,Y0=`#ifdef USE_SKINNING
	vec4 skinVertex = bindMatrix * vec4( transformed, 1.0 );
	vec4 skinned = vec4( 0.0 );
	skinned += boneMatX * skinVertex * skinWeight.x;
	skinned += boneMatY * skinVertex * skinWeight.y;
	skinned += boneMatZ * skinVertex * skinWeight.z;
	skinned += boneMatW * skinVertex * skinWeight.w;
	transformed = ( bindMatrixInverse * skinned ).xyz;
#endif`,$0=`#ifdef USE_SKINNING
	mat4 skinMatrix = mat4( 0.0 );
	skinMatrix += skinWeight.x * boneMatX;
	skinMatrix += skinWeight.y * boneMatY;
	skinMatrix += skinWeight.z * boneMatZ;
	skinMatrix += skinWeight.w * boneMatW;
	skinMatrix = bindMatrixInverse * skinMatrix * bindMatrix;
	objectNormal = vec4( skinMatrix * vec4( objectNormal, 0.0 ) ).xyz;
	#ifdef USE_TANGENT
		objectTangent = vec4( skinMatrix * vec4( objectTangent, 0.0 ) ).xyz;
	#endif
#endif`,Z0=`float specularStrength;
#ifdef USE_SPECULARMAP
	vec4 texelSpecular = texture2D( specularMap, vSpecularMapUv );
	specularStrength = texelSpecular.r;
#else
	specularStrength = 1.0;
#endif`,J0=`#ifdef USE_SPECULARMAP
	uniform sampler2D specularMap;
#endif`,K0=`#if defined( TONE_MAPPING )
	gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
#endif`,j0=`#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
uniform float toneMappingExposure;
vec3 LinearToneMapping( vec3 color ) {
	return saturate( toneMappingExposure * color );
}
vec3 ReinhardToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	return saturate( color / ( vec3( 1.0 ) + color ) );
}
vec3 CineonToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	color = max( vec3( 0.0 ), color - 0.004 );
	return pow( ( color * ( 6.2 * color + 0.5 ) ) / ( color * ( 6.2 * color + 1.7 ) + 0.06 ), vec3( 2.2 ) );
}
vec3 RRTAndODTFit( vec3 v ) {
	vec3 a = v * ( v + 0.0245786 ) - 0.000090537;
	vec3 b = v * ( 0.983729 * v + 0.4329510 ) + 0.238081;
	return a / b;
}
vec3 ACESFilmicToneMapping( vec3 color ) {
	const mat3 ACESInputMat = mat3(
		vec3( 0.59719, 0.07600, 0.02840 ),		vec3( 0.35458, 0.90834, 0.13383 ),
		vec3( 0.04823, 0.01566, 0.83777 )
	);
	const mat3 ACESOutputMat = mat3(
		vec3(  1.60475, -0.10208, -0.00327 ),		vec3( -0.53108,  1.10813, -0.07276 ),
		vec3( -0.07367, -0.00605,  1.07602 )
	);
	color *= toneMappingExposure / 0.6;
	color = ACESInputMat * color;
	color = RRTAndODTFit( color );
	color = ACESOutputMat * color;
	return saturate( color );
}
const mat3 LINEAR_REC2020_TO_LINEAR_SRGB = mat3(
	vec3( 1.6605, - 0.1246, - 0.0182 ),
	vec3( - 0.5876, 1.1329, - 0.1006 ),
	vec3( - 0.0728, - 0.0083, 1.1187 )
);
const mat3 LINEAR_SRGB_TO_LINEAR_REC2020 = mat3(
	vec3( 0.6274, 0.0691, 0.0164 ),
	vec3( 0.3293, 0.9195, 0.0880 ),
	vec3( 0.0433, 0.0113, 0.8956 )
);
vec3 agxDefaultContrastApprox( vec3 x ) {
	vec3 x2 = x * x;
	vec3 x4 = x2 * x2;
	return + 15.5 * x4 * x2
		- 40.14 * x4 * x
		+ 31.96 * x4
		- 6.868 * x2 * x
		+ 0.4298 * x2
		+ 0.1191 * x
		- 0.00232;
}
vec3 AgXToneMapping( vec3 color ) {
	const mat3 AgXInsetMatrix = mat3(
		vec3( 0.856627153315983, 0.137318972929847, 0.11189821299995 ),
		vec3( 0.0951212405381588, 0.761241990602591, 0.0767994186031903 ),
		vec3( 0.0482516061458583, 0.101439036467562, 0.811302368396859 )
	);
	const mat3 AgXOutsetMatrix = mat3(
		vec3( 1.1271005818144368, - 0.1413297634984383, - 0.14132976349843826 ),
		vec3( - 0.11060664309660323, 1.157823702216272, - 0.11060664309660294 ),
		vec3( - 0.016493938717834573, - 0.016493938717834257, 1.2519364065950405 )
	);
	const float AgxMinEv = - 12.47393;	const float AgxMaxEv = 4.026069;
	color *= toneMappingExposure;
	color = LINEAR_SRGB_TO_LINEAR_REC2020 * color;
	color = AgXInsetMatrix * color;
	color = max( color, 1e-10 );	color = log2( color );
	color = ( color - AgxMinEv ) / ( AgxMaxEv - AgxMinEv );
	color = clamp( color, 0.0, 1.0 );
	color = agxDefaultContrastApprox( color );
	color = AgXOutsetMatrix * color;
	color = pow( max( vec3( 0.0 ), color ), vec3( 2.2 ) );
	color = LINEAR_REC2020_TO_LINEAR_SRGB * color;
	color = clamp( color, 0.0, 1.0 );
	return color;
}
vec3 NeutralToneMapping( vec3 color ) {
	const float StartCompression = 0.8 - 0.04;
	const float Desaturation = 0.15;
	color *= toneMappingExposure;
	float x = min( color.r, min( color.g, color.b ) );
	float offset = x < 0.08 ? x - 6.25 * x * x : 0.04;
	color -= offset;
	float peak = max( color.r, max( color.g, color.b ) );
	if ( peak < StartCompression ) return color;
	float d = 1. - StartCompression;
	float newPeak = 1. - d * d / ( peak + d - StartCompression );
	color *= newPeak / peak;
	float g = 1. - 1. / ( Desaturation * ( peak - newPeak ) + 1. );
	return mix( color, vec3( newPeak ), g );
}
vec3 CustomToneMapping( vec3 color ) { return color; }`,Q0=`#ifdef USE_TRANSMISSION
	material.transmission = transmission;
	material.transmissionAlpha = 1.0;
	material.thickness = thickness;
	material.attenuationDistance = attenuationDistance;
	material.attenuationColor = attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		material.transmission *= texture2D( transmissionMap, vTransmissionMapUv ).r;
	#endif
	#ifdef USE_THICKNESSMAP
		material.thickness *= texture2D( thicknessMap, vThicknessMapUv ).g;
	#endif
	vec3 pos = vWorldPosition;
	vec3 v = normalize( cameraPosition - pos );
	vec3 n = transformNormalByInverseViewMatrix( normal, viewMatrix );
	vec4 transmitted = getIBLVolumeRefraction(
		n, v, material.roughness, material.diffuseContribution, material.specularColorBlended, material.specularF90,
		pos, modelMatrix, viewMatrix, projectionMatrix, material.dispersion, material.ior, material.thickness,
		material.attenuationColor, material.attenuationDistance );
	material.transmissionAlpha = mix( material.transmissionAlpha, transmitted.a, material.transmission );
	totalDiffuse = mix( totalDiffuse, transmitted.rgb, material.transmission );
#endif`,tg=`#ifdef USE_TRANSMISSION
	uniform float transmission;
	uniform float thickness;
	uniform float attenuationDistance;
	uniform vec3 attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		uniform sampler2D transmissionMap;
	#endif
	#ifdef USE_THICKNESSMAP
		uniform sampler2D thicknessMap;
	#endif
	uniform vec2 transmissionSamplerSize;
	uniform sampler2D transmissionSamplerMap;
	uniform mat4 modelMatrix;
	uniform mat4 projectionMatrix;
	varying vec3 vWorldPosition;
	float w0( float a ) {
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - a + 3.0 ) - 3.0 ) + 1.0 );
	}
	float w1( float a ) {
		return ( 1.0 / 6.0 ) * ( a *  a * ( 3.0 * a - 6.0 ) + 4.0 );
	}
	float w2( float a ){
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - 3.0 * a + 3.0 ) + 3.0 ) + 1.0 );
	}
	float w3( float a ) {
		return ( 1.0 / 6.0 ) * ( a * a * a );
	}
	float g0( float a ) {
		return w0( a ) + w1( a );
	}
	float g1( float a ) {
		return w2( a ) + w3( a );
	}
	float h0( float a ) {
		return - 1.0 + w1( a ) / ( w0( a ) + w1( a ) );
	}
	float h1( float a ) {
		return 1.0 + w3( a ) / ( w2( a ) + w3( a ) );
	}
	vec4 bicubic( sampler2D tex, vec2 uv, vec4 texelSize, float lod ) {
		uv = uv * texelSize.zw + 0.5;
		vec2 iuv = floor( uv );
		vec2 fuv = fract( uv );
		float g0x = g0( fuv.x );
		float g1x = g1( fuv.x );
		float h0x = h0( fuv.x );
		float h1x = h1( fuv.x );
		float h0y = h0( fuv.y );
		float h1y = h1( fuv.y );
		vec2 p0 = ( vec2( iuv.x + h0x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p1 = ( vec2( iuv.x + h1x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p2 = ( vec2( iuv.x + h0x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		vec2 p3 = ( vec2( iuv.x + h1x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		return g0( fuv.y ) * ( g0x * textureLod( tex, p0, lod ) + g1x * textureLod( tex, p1, lod ) ) +
			g1( fuv.y ) * ( g0x * textureLod( tex, p2, lod ) + g1x * textureLod( tex, p3, lod ) );
	}
	vec4 textureBicubic( sampler2D sampler, vec2 uv, float lod ) {
		vec2 fLodSize = vec2( textureSize( sampler, int( lod ) ) );
		vec2 cLodSize = vec2( textureSize( sampler, int( lod + 1.0 ) ) );
		vec2 fLodSizeInv = 1.0 / fLodSize;
		vec2 cLodSizeInv = 1.0 / cLodSize;
		vec4 fSample = bicubic( sampler, uv, vec4( fLodSizeInv, fLodSize ), floor( lod ) );
		vec4 cSample = bicubic( sampler, uv, vec4( cLodSizeInv, cLodSize ), ceil( lod ) );
		return mix( fSample, cSample, fract( lod ) );
	}
	vec3 getVolumeTransmissionRay( const in vec3 n, const in vec3 v, const in float thickness, const in float ior, const in mat4 modelMatrix ) {
		vec3 refractionVector = refract( - v, normalize( n ), 1.0 / ior );
		vec3 modelScale;
		modelScale.x = length( vec3( modelMatrix[ 0 ].xyz ) );
		modelScale.y = length( vec3( modelMatrix[ 1 ].xyz ) );
		modelScale.z = length( vec3( modelMatrix[ 2 ].xyz ) );
		return normalize( refractionVector ) * thickness * modelScale;
	}
	float applyIorToRoughness( const in float roughness, const in float ior ) {
		return roughness * clamp( ior * 2.0 - 2.0, 0.0, 1.0 );
	}
	vec4 getTransmissionSample( const in vec2 fragCoord, const in float roughness, const in float ior ) {
		float lod = log2( transmissionSamplerSize.x ) * applyIorToRoughness( roughness, ior );
		return textureBicubic( transmissionSamplerMap, fragCoord.xy, lod );
	}
	vec3 volumeAttenuation( const in float transmissionDistance, const in vec3 attenuationColor, const in float attenuationDistance ) {
		if ( isinf( attenuationDistance ) ) {
			return vec3( 1.0 );
		} else {
			vec3 attenuationCoefficient = -log( attenuationColor ) / attenuationDistance;
			vec3 transmittance = exp( - attenuationCoefficient * transmissionDistance );			return transmittance;
		}
	}
	vec4 getIBLVolumeRefraction( const in vec3 n, const in vec3 v, const in float roughness, const in vec3 diffuseColor,
		const in vec3 specularColor, const in float specularF90, const in vec3 position, const in mat4 modelMatrix,
		const in mat4 viewMatrix, const in mat4 projMatrix, const in float dispersion, const in float ior, const in float thickness,
		const in vec3 attenuationColor, const in float attenuationDistance ) {
		vec4 transmittedLight;
		vec3 transmittance;
		#ifdef USE_DISPERSION
			float halfSpread = ( ior - 1.0 ) * 0.025 * dispersion;
			vec3 iors = vec3( ior - halfSpread, ior, ior + halfSpread );
			for ( int i = 0; i < 3; i ++ ) {
				vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, iors[ i ], modelMatrix );
				vec3 refractedRayExit = position + transmissionRay;
				vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
				vec2 refractionCoords = ndcPos.xy / ndcPos.w;
				refractionCoords += 1.0;
				refractionCoords /= 2.0;
				vec4 transmissionSample = getTransmissionSample( refractionCoords, roughness, iors[ i ] );
				transmittedLight[ i ] = transmissionSample[ i ];
				transmittedLight.a += transmissionSample.a;
				transmittance[ i ] = diffuseColor[ i ] * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance )[ i ];
			}
			transmittedLight.a /= 3.0;
		#else
			vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, ior, modelMatrix );
			vec3 refractedRayExit = position + transmissionRay;
			vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
			vec2 refractionCoords = ndcPos.xy / ndcPos.w;
			refractionCoords += 1.0;
			refractionCoords /= 2.0;
			transmittedLight = getTransmissionSample( refractionCoords, roughness, ior );
			transmittance = diffuseColor * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance );
		#endif
		vec3 attenuatedColor = transmittance * transmittedLight.rgb;
		vec3 F = EnvironmentBRDF( n, v, specularColor, specularF90, roughness );
		float transmittanceFactor = ( transmittance.r + transmittance.g + transmittance.b ) / 3.0;
		return vec4( ( 1.0 - F ) * attenuatedColor, 1.0 - ( 1.0 - transmittedLight.a ) * transmittanceFactor );
	}
#endif`,eg=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	varying vec2 vDiffuseRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_SPECULARMAP
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,ng=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	uniform mat3 mapTransform;
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	uniform mat3 alphaMapTransform;
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	uniform mat3 lightMapTransform;
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	uniform mat3 aoMapTransform;
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	uniform mat3 bumpMapTransform;
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	uniform mat3 normalMapTransform;
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_DISPLACEMENTMAP
	uniform mat3 displacementMapTransform;
	varying vec2 vDisplacementMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	uniform mat3 emissiveMapTransform;
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	uniform mat3 metalnessMapTransform;
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	uniform mat3 roughnessMapTransform;
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	uniform mat3 diffuseRoughnessMapTransform;
	varying vec2 vDiffuseRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	uniform mat3 anisotropyMapTransform;
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	uniform mat3 clearcoatMapTransform;
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform mat3 clearcoatNormalMapTransform;
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform mat3 clearcoatRoughnessMapTransform;
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	uniform mat3 sheenColorMapTransform;
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	uniform mat3 sheenRoughnessMapTransform;
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	uniform mat3 iridescenceMapTransform;
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform mat3 iridescenceThicknessMapTransform;
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SPECULARMAP
	uniform mat3 specularMapTransform;
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	uniform mat3 specularColorMapTransform;
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	uniform mat3 specularIntensityMapTransform;
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,ig=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	vUv = vec3( uv, 1 ).xy;
#endif
#ifdef USE_MAP
	vMapUv = ( mapTransform * vec3( MAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ALPHAMAP
	vAlphaMapUv = ( alphaMapTransform * vec3( ALPHAMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_LIGHTMAP
	vLightMapUv = ( lightMapTransform * vec3( LIGHTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_AOMAP
	vAoMapUv = ( aoMapTransform * vec3( AOMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_BUMPMAP
	vBumpMapUv = ( bumpMapTransform * vec3( BUMPMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_NORMALMAP
	vNormalMapUv = ( normalMapTransform * vec3( NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_DISPLACEMENTMAP
	vDisplacementMapUv = ( displacementMapTransform * vec3( DISPLACEMENTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_EMISSIVEMAP
	vEmissiveMapUv = ( emissiveMapTransform * vec3( EMISSIVEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_METALNESSMAP
	vMetalnessMapUv = ( metalnessMapTransform * vec3( METALNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ROUGHNESSMAP
	vRoughnessMapUv = ( roughnessMapTransform * vec3( ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	vDiffuseRoughnessMapUv = ( diffuseRoughnessMapTransform * vec3( DIFFUSE_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ANISOTROPYMAP
	vAnisotropyMapUv = ( anisotropyMapTransform * vec3( ANISOTROPYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOATMAP
	vClearcoatMapUv = ( clearcoatMapTransform * vec3( CLEARCOATMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	vClearcoatNormalMapUv = ( clearcoatNormalMapTransform * vec3( CLEARCOAT_NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	vClearcoatRoughnessMapUv = ( clearcoatRoughnessMapTransform * vec3( CLEARCOAT_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCEMAP
	vIridescenceMapUv = ( iridescenceMapTransform * vec3( IRIDESCENCEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	vIridescenceThicknessMapUv = ( iridescenceThicknessMapTransform * vec3( IRIDESCENCE_THICKNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_COLORMAP
	vSheenColorMapUv = ( sheenColorMapTransform * vec3( SHEEN_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	vSheenRoughnessMapUv = ( sheenRoughnessMapTransform * vec3( SHEEN_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULARMAP
	vSpecularMapUv = ( specularMapTransform * vec3( SPECULARMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_COLORMAP
	vSpecularColorMapUv = ( specularColorMapTransform * vec3( SPECULAR_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	vSpecularIntensityMapUv = ( specularIntensityMapTransform * vec3( SPECULAR_INTENSITYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_TRANSMISSIONMAP
	vTransmissionMapUv = ( transmissionMapTransform * vec3( TRANSMISSIONMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_THICKNESSMAP
	vThicknessMapUv = ( thicknessMapTransform * vec3( THICKNESSMAP_UV, 1 ) ).xy;
#endif`,sg=`#if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined ( USE_SHADOWMAP ) || defined ( USE_TRANSMISSION ) || NUM_SPOT_LIGHT_COORDS > 0
	vec4 worldPosition = vec4( transformed, 1.0 );
	#ifdef USE_BATCHING
		worldPosition = batchingMatrix * worldPosition;
	#endif
	#ifdef USE_INSTANCING
		worldPosition = instanceMatrix * worldPosition;
	#endif
	worldPosition = modelMatrix * worldPosition;
#endif`,rg=`varying vec2 vUv;
uniform mat3 uvTransform;
void main() {
	vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	gl_Position = vec4( position.xy, 1.0, 1.0 );
}`,ag=`uniform sampler2D t2D;
uniform float backgroundIntensity;
varying vec2 vUv;
void main() {
	vec4 texColor = texture2D( t2D, vUv );
	#ifdef DECODE_VIDEO_TEXTURE
		texColor = vec4( mix( pow( texColor.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), texColor.rgb * 0.0773993808, vec3( lessThanEqual( texColor.rgb, vec3( 0.04045 ) ) ) ), texColor.w );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,og=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,lg=`uniform float backgroundBlurriness;
uniform float backgroundIntensity;
uniform mat3 backgroundRotation;
varying vec3 vWorldDirection;
#include <envmap_common_pars_fragment>
void main() {
	#ifdef ENVMAP_TYPE_PMREM
		vec4 texColor = textureLod( envMap, backgroundRotation * vWorldDirection, roughnessToMip( backgroundBlurriness ) );
	#else
		vec4 texColor = textureCube( envMap, backgroundRotation * vWorldDirection );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,cg=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,hg=`uniform samplerCube tCube;
uniform float tFlip;
uniform float opacity;
varying vec3 vWorldDirection;
void main() {
	vec4 texColor = textureCube( tCube, vec3( tFlip * vWorldDirection.x, vWorldDirection.yz ) );
	gl_FragColor = texColor;
	gl_FragColor.a *= opacity;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,ug=`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
varying vec2 vHighPrecisionZW;
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vHighPrecisionZW = gl_Position.zw;
}`,dg=`#if DEPTH_PACKING == 3200
	uniform float opacity;
#endif
#include <common>
#include <packing>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
varying vec2 vHighPrecisionZW;
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#if DEPTH_PACKING == 3200
		diffuseColor.a = opacity;
	#endif
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <logdepthbuf_fragment>
	#ifdef USE_REVERSED_DEPTH_BUFFER
		float fragCoordZ = vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ];
	#else
		float fragCoordZ = 0.5 * vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ] + 0.5;
	#endif
	#if DEPTH_PACKING == 3200
		gl_FragColor = vec4( vec3( 1.0 - fragCoordZ ), opacity );
	#elif DEPTH_PACKING == 3201
		gl_FragColor = packDepthToRGBA( fragCoordZ );
	#elif DEPTH_PACKING == 3202
		gl_FragColor = vec4( packDepthToRGB( fragCoordZ ), 1.0 );
	#elif DEPTH_PACKING == 3203
		gl_FragColor = vec4( packDepthToRG( fragCoordZ ), 0.0, 1.0 );
	#endif
}`,fg=`#define DISTANCE
varying vec3 vWorldPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <worldpos_vertex>
	#include <clipping_planes_vertex>
	vWorldPosition = worldPosition.xyz;
}`,pg=`#define DISTANCE
uniform vec3 referencePosition;
uniform float nearDistance;
uniform float farDistance;
varying vec3 vWorldPosition;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	float dist = length( vWorldPosition - referencePosition );
	dist = ( dist - nearDistance ) / ( farDistance - nearDistance );
	dist = saturate( dist );
	gl_FragColor = vec4( dist, 0.0, 0.0, 1.0 );
}`,mg=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
}`,gg=`uniform sampler2D tEquirect;
varying vec3 vWorldDirection;
#include <common>
void main() {
	vec3 direction = normalize( vWorldDirection );
	vec2 sampleUV = equirectUv( direction );
	gl_FragColor = texture2D( tEquirect, sampleUV );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,xg=`uniform float scale;
attribute float lineDistance;
varying float vLineDistance;
#include <common>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	vLineDistance = scale * lineDistance;
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,_g=`uniform vec3 diffuse;
uniform float opacity;
uniform float dashSize;
uniform float totalSize;
varying float vLineDistance;
#include <common>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	if ( mod( vLineDistance, totalSize ) > dashSize ) {
		discard;
	}
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,yg=`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#if defined ( USE_ENVMAP ) || defined ( USE_SKINNING )
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinbase_vertex>
		#include <skinnormal_vertex>
		#include <defaultnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <fog_vertex>
}`,vg=`uniform vec3 diffuse;
uniform float opacity;
#ifndef FLAT_SHADED
	varying vec3 vNormal;
#endif
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <fog_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		reflectedLight.indirectDiffuse += lightMapTexel.rgb * lightMapIntensity * RECIPROCAL_PI;
	#else
		reflectedLight.indirectDiffuse += vec3( 1.0 );
	#endif
	#include <aomap_fragment>
	reflectedLight.indirectDiffuse *= diffuseColor.rgb;
	vec3 outgoingLight = reflectedLight.indirectDiffuse;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Mg=`#define LAMBERT
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,Sg=`#define LAMBERT
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_lambert_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_lambert_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,bg=`#define MATCAP
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <displacementmap_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
	vViewPosition = - mvPosition.xyz;
}`,wg=`#define MATCAP
uniform vec3 diffuse;
uniform float opacity;
uniform sampler2D matcap;
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	vec3 viewDir = normalize( vViewPosition );
	vec3 x = normalize( vec3( viewDir.z, 0.0, - viewDir.x ) );
	vec3 y = cross( viewDir, x );
	vec2 uv = vec2( dot( x, normal ), dot( y, normal ) ) * 0.495 + 0.5;
	#ifdef USE_MATCAP
		vec4 matcapColor = texture2D( matcap, uv );
	#else
		vec4 matcapColor = vec4( vec3( mix( 0.2, 0.8, uv.y ) ), 1.0 );
	#endif
	vec3 outgoingLight = diffuseColor.rgb * matcapColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Eg=`#define NORMAL
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	vViewPosition = - mvPosition.xyz;
#endif
}`,Tg=`#define NORMAL
uniform float opacity;
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <uv_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 0.0, 0.0, 0.0, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	gl_FragColor = vec4( normalize( normal ) * 0.5 + 0.5, diffuseColor.a );
	#ifdef OPAQUE
		gl_FragColor.a = 1.0;
	#endif
}`,Ag=`#define PHONG
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,Rg=`#define PHONG
uniform vec3 diffuse;
uniform vec3 emissive;
uniform vec3 specular;
uniform float shininess;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_phong_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_phong_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + reflectedLight.directSpecular + reflectedLight.indirectSpecular + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Cg=`#define STANDARD
varying vec3 vViewPosition;
#ifdef USE_TRANSMISSION
	varying vec3 vWorldPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
#ifdef USE_TRANSMISSION
	vWorldPosition = worldPosition.xyz;
#endif
}`,Ig=`#define STANDARD
#ifdef PHYSICAL
	#define IOR
	#define USE_SPECULAR
#endif
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float roughness;
uniform float metalness;
uniform float opacity;
#ifdef IOR
	uniform float ior;
#endif
#ifdef USE_SPECULAR
	uniform float specularIntensity;
	uniform vec3 specularColor;
	#ifdef USE_SPECULAR_COLORMAP
		uniform sampler2D specularColorMap;
	#endif
	#ifdef USE_SPECULAR_INTENSITYMAP
		uniform sampler2D specularIntensityMap;
	#endif
#endif
#ifdef USE_CLEARCOAT
	uniform float clearcoat;
	uniform float clearcoatRoughness;
#endif
#ifdef USE_DIFFUSE_ROUGHNESS
	uniform float diffuseRoughness;
	#ifdef USE_DIFFUSE_ROUGHNESSMAP
		uniform sampler2D diffuseRoughnessMap;
	#endif
#endif
#ifdef USE_DISPERSION
	uniform float dispersion;
#endif
#ifdef USE_RETROREFLECTION
	uniform float retroreflectivity;
#endif
#ifdef USE_IRIDESCENCE
	uniform float iridescence;
	uniform float iridescenceIOR;
	uniform float iridescenceThicknessMinimum;
	uniform float iridescenceThicknessMaximum;
#endif
#ifdef USE_SHEEN
	uniform vec3 sheenColor;
	uniform float sheenRoughness;
	#ifdef USE_SHEEN_COLORMAP
		uniform sampler2D sheenColorMap;
	#endif
	#ifdef USE_SHEEN_ROUGHNESSMAP
		uniform sampler2D sheenRoughnessMap;
	#endif
#endif
#ifdef USE_ANISOTROPY
	uniform vec2 anisotropyVector;
	#ifdef USE_ANISOTROPYMAP
		uniform sampler2D anisotropyMap;
	#endif
#endif
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <iridescence_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_physical_pars_fragment>
#include <transmission_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <clearcoat_pars_fragment>
#include <iridescence_pars_fragment>
#include <roughnessmap_pars_fragment>
#include <metalnessmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <roughnessmap_fragment>
	#include <metalnessmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <clearcoat_normal_fragment_begin>
	#include <clearcoat_normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_physical_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 totalDiffuse = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse;
	vec3 totalSpecular = reflectedLight.directSpecular + reflectedLight.indirectSpecular;
	#include <transmission_fragment>
	vec3 outgoingLight = totalDiffuse + totalSpecular + totalEmissiveRadiance;
	#ifdef USE_SHEEN
 
		outgoingLight = outgoingLight + sheenSpecularDirect + sheenSpecularIndirect;
 
 	#endif
	#ifdef USE_CLEARCOAT
		float dotNVcc = saturate( dot( geometryClearcoatNormal, geometryViewDir ) );
		vec3 Fcc = F_Schlick( material.clearcoatF0, material.clearcoatF90, dotNVcc );
		outgoingLight = outgoingLight * ( 1.0 - material.clearcoat * Fcc ) + ( clearcoatSpecularDirect + clearcoatSpecularIndirect ) * material.clearcoat;
	#endif
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Pg=`#define TOON
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,Lg=`#define TOON
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <gradientmap_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_toon_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_toon_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Dg=`uniform float size;
uniform float scale;
#include <common>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
#ifdef USE_POINTS_UV
	varying vec2 vUv;
	uniform mat3 uvTransform;
#endif
void main() {
	#ifdef USE_POINTS_UV
		vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	#endif
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	gl_PointSize = size;
	#ifdef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) gl_PointSize *= ( scale / - mvPosition.z );
	#endif
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <fog_vertex>
}`,Ng=`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <color_pars_fragment>
#include <map_particle_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_particle_fragment>
	#include <color_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,Ug=`#include <common>
#include <batching_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <shadowmap_pars_vertex>
void main() {
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,Fg=`uniform vec3 color;
uniform float opacity;
#include <common>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <logdepthbuf_pars_fragment>
#include <shadowmap_pars_fragment>
#include <shadowmask_pars_fragment>
void main() {
	#include <logdepthbuf_fragment>
	gl_FragColor = vec4( color, opacity * ( 1.0 - getShadowMask() ) );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,Og=`uniform float rotation;
uniform vec2 center;
#include <common>
#include <uv_pars_vertex>
#include <fog_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	vec4 mvPosition = modelViewMatrix[ 3 ];
	vec2 scale = vec2( length( modelMatrix[ 0 ].xyz ), length( modelMatrix[ 1 ].xyz ) );
	#ifndef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) scale *= - mvPosition.z;
	#endif
	vec2 alignedPosition = ( position.xy - ( center - vec2( 0.5 ) ) ) * scale;
	vec2 rotatedPosition;
	rotatedPosition.x = cos( rotation ) * alignedPosition.x - sin( rotation ) * alignedPosition.y;
	rotatedPosition.y = sin( rotation ) * alignedPosition.x + cos( rotation ) * alignedPosition.y;
	mvPosition.xy += rotatedPosition;
	gl_Position = projectionMatrix * mvPosition;
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,Bg=`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
}`,te={alphahash_fragment:am,alphahash_pars_fragment:om,alphamap_fragment:lm,alphamap_pars_fragment:cm,alphatest_fragment:hm,alphatest_pars_fragment:um,aomap_fragment:dm,aomap_pars_fragment:fm,batching_pars_vertex:pm,batching_vertex:mm,begin_vertex:gm,beginnormal_vertex:xm,bsdfs:_m,iridescence_fragment:ym,bumpmap_pars_fragment:vm,clipping_planes_fragment:Mm,clipping_planes_pars_fragment:Sm,clipping_planes_pars_vertex:bm,clipping_planes_vertex:wm,color_fragment:Em,color_pars_fragment:Tm,color_pars_vertex:Am,color_vertex:Rm,common:Cm,defaultnormal_vertex:Im,displacementmap_pars_vertex:Pm,displacementmap_vertex:Lm,emissivemap_fragment:Dm,emissivemap_pars_fragment:Nm,colorspace_fragment:Um,colorspace_pars_fragment:Fm,envmap_fragment:Om,envmap_common_pars_fragment:Bm,envmap_pars_fragment:km,envmap_pars_vertex:zm,envmap_physical_pars_fragment:Km,envmap_vertex:Hm,fog_vertex:Gm,fog_pars_vertex:Vm,fog_fragment:Wm,fog_pars_fragment:Xm,gradientmap_pars_fragment:qm,lightmap_pars_fragment:Ym,lights_lambert_fragment:$m,lights_lambert_pars_fragment:Zm,lights_pars_begin:Jm,lights_toon_fragment:jm,lights_toon_pars_fragment:Qm,lights_phong_fragment:t0,lights_phong_pars_fragment:e0,lights_physical_fragment:n0,lights_physical_pars_fragment:i0,lights_fragment_begin:s0,lights_fragment_maps:r0,lights_fragment_end:a0,lightprobes_pars_fragment:o0,logdepthbuf_fragment:l0,logdepthbuf_pars_fragment:c0,logdepthbuf_pars_vertex:h0,logdepthbuf_vertex:u0,map_fragment:d0,map_pars_fragment:f0,map_particle_fragment:p0,map_particle_pars_fragment:m0,metalnessmap_fragment:g0,metalnessmap_pars_fragment:x0,morphinstance_vertex:_0,morphcolor_vertex:y0,morphnormal_vertex:v0,morphtarget_pars_vertex:M0,morphtarget_vertex:S0,normal_fragment_begin:b0,normal_fragment_maps:w0,normal_pars_fragment:E0,normal_pars_vertex:T0,normal_vertex:A0,normalmap_pars_fragment:R0,clearcoat_normal_fragment_begin:C0,clearcoat_normal_fragment_maps:I0,clearcoat_pars_fragment:P0,iridescence_pars_fragment:L0,opaque_fragment:D0,packing:N0,premultiplied_alpha_fragment:U0,project_vertex:F0,dithering_fragment:O0,dithering_pars_fragment:B0,roughnessmap_fragment:k0,roughnessmap_pars_fragment:z0,shadowmap_pars_fragment:H0,shadowmap_pars_vertex:G0,shadowmap_vertex:V0,shadowmask_pars_fragment:W0,skinbase_vertex:X0,skinning_pars_vertex:q0,skinning_vertex:Y0,skinnormal_vertex:$0,specularmap_fragment:Z0,specularmap_pars_fragment:J0,tonemapping_fragment:K0,tonemapping_pars_fragment:j0,transmission_fragment:Q0,transmission_pars_fragment:tg,uv_pars_fragment:eg,uv_pars_vertex:ng,uv_vertex:ig,worldpos_vertex:sg,background_vert:rg,background_frag:ag,backgroundCube_vert:og,backgroundCube_frag:lg,cube_vert:cg,cube_frag:hg,depth_vert:ug,depth_frag:dg,distance_vert:fg,distance_frag:pg,equirect_vert:mg,equirect_frag:gg,linedashed_vert:xg,linedashed_frag:_g,meshbasic_vert:yg,meshbasic_frag:vg,meshlambert_vert:Mg,meshlambert_frag:Sg,meshmatcap_vert:bg,meshmatcap_frag:wg,meshnormal_vert:Eg,meshnormal_frag:Tg,meshphong_vert:Ag,meshphong_frag:Rg,meshphysical_vert:Cg,meshphysical_frag:Ig,meshtoon_vert:Pg,meshtoon_frag:Lg,points_vert:Dg,points_frag:Ng,shadow_vert:Ug,shadow_frag:Fg,sprite_vert:Og,sprite_frag:Bg},wt={common:{diffuse:{value:new Gt(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new Yt},alphaMap:{value:null},alphaMapTransform:{value:new Yt},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new Yt}},envmap:{envMap:{value:null},envMapRotation:{value:new Yt},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98},dfgLUT:{value:null}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new Yt}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new Yt}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new Yt},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new Yt},normalScale:{value:new Zt(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new Yt},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new Yt}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new Yt}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new Yt}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new Gt(16777215)}},lights:{ambientLightColor:{value:[]},lightProbe:{value:[]},sunLights:{value:[],properties:{direction:{},color:{}}},sunLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},sunShadowMatrix:{value:[]},sunShadowCascade:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null},probesSH:{value:[]},probesMin:{value:[]},probesMax:{value:[]},probesResolution:{value:[]}},points:{diffuse:{value:new Gt(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new Yt},alphaTest:{value:0},uvTransform:{value:new Yt}},sprite:{diffuse:{value:new Gt(16777215)},opacity:{value:1},center:{value:new Zt(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new Yt},alphaMap:{value:null},alphaMapTransform:{value:new Yt},alphaTest:{value:0}}},li={basic:{uniforms:ln([wt.common,wt.specularmap,wt.envmap,wt.aomap,wt.lightmap,wt.fog]),vertexShader:te.meshbasic_vert,fragmentShader:te.meshbasic_frag},lambert:{uniforms:ln([wt.common,wt.specularmap,wt.envmap,wt.aomap,wt.lightmap,wt.emissivemap,wt.bumpmap,wt.normalmap,wt.displacementmap,wt.fog,wt.lights,{emissive:{value:new Gt(0)},envMapIntensity:{value:1}}]),vertexShader:te.meshlambert_vert,fragmentShader:te.meshlambert_frag},phong:{uniforms:ln([wt.common,wt.specularmap,wt.envmap,wt.aomap,wt.lightmap,wt.emissivemap,wt.bumpmap,wt.normalmap,wt.displacementmap,wt.fog,wt.lights,{emissive:{value:new Gt(0)},specular:{value:new Gt(1118481)},shininess:{value:30},envMapIntensity:{value:1}}]),vertexShader:te.meshphong_vert,fragmentShader:te.meshphong_frag},standard:{uniforms:ln([wt.common,wt.envmap,wt.aomap,wt.lightmap,wt.emissivemap,wt.bumpmap,wt.normalmap,wt.displacementmap,wt.roughnessmap,wt.metalnessmap,wt.fog,wt.lights,{emissive:{value:new Gt(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:te.meshphysical_vert,fragmentShader:te.meshphysical_frag},toon:{uniforms:ln([wt.common,wt.aomap,wt.lightmap,wt.emissivemap,wt.bumpmap,wt.normalmap,wt.displacementmap,wt.gradientmap,wt.fog,wt.lights,{emissive:{value:new Gt(0)}}]),vertexShader:te.meshtoon_vert,fragmentShader:te.meshtoon_frag},matcap:{uniforms:ln([wt.common,wt.bumpmap,wt.normalmap,wt.displacementmap,wt.fog,{matcap:{value:null}}]),vertexShader:te.meshmatcap_vert,fragmentShader:te.meshmatcap_frag},points:{uniforms:ln([wt.points,wt.fog]),vertexShader:te.points_vert,fragmentShader:te.points_frag},dashed:{uniforms:ln([wt.common,wt.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:te.linedashed_vert,fragmentShader:te.linedashed_frag},depth:{uniforms:ln([wt.common,wt.displacementmap]),vertexShader:te.depth_vert,fragmentShader:te.depth_frag},normal:{uniforms:ln([wt.common,wt.bumpmap,wt.normalmap,wt.displacementmap,{opacity:{value:1}}]),vertexShader:te.meshnormal_vert,fragmentShader:te.meshnormal_frag},sprite:{uniforms:ln([wt.sprite,wt.fog]),vertexShader:te.sprite_vert,fragmentShader:te.sprite_frag},background:{uniforms:{uvTransform:{value:new Yt},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:te.background_vert,fragmentShader:te.background_frag},backgroundCube:{uniforms:{envMap:{value:null},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new Yt}},vertexShader:te.backgroundCube_vert,fragmentShader:te.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:te.cube_vert,fragmentShader:te.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:te.equirect_vert,fragmentShader:te.equirect_frag},distance:{uniforms:ln([wt.common,wt.displacementmap,{referencePosition:{value:new O},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:te.distance_vert,fragmentShader:te.distance_frag},shadow:{uniforms:ln([wt.lights,wt.fog,{color:{value:new Gt(0)},opacity:{value:1}}]),vertexShader:te.shadow_vert,fragmentShader:te.shadow_frag}};li.physical={uniforms:ln([li.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new Yt},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new Yt},clearcoatNormalScale:{value:new Zt(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new Yt},diffuseRoughness:{value:0},diffuseRoughnessMap:{value:null},diffuseRoughnessMapTransform:{value:new Yt},dispersion:{value:0},retroreflectivity:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new Yt},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new Yt},sheen:{value:0},sheenColor:{value:new Gt(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new Yt},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new Yt},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new Yt},transmissionSamplerSize:{value:new Zt},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new Yt},attenuationDistance:{value:0},attenuationColor:{value:new Gt(0)},specularColor:{value:new Gt(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new Yt},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new Yt},anisotropyVector:{value:new Zt},anisotropyMap:{value:null},anisotropyMapTransform:{value:new Yt}}]),vertexShader:te.meshphysical_vert,fragmentShader:te.meshphysical_frag};var ul={r:0,b:0,g:0},kg=new ae,Cd=new Yt;Cd.set(-1,0,0,0,1,0,0,0,1);function zg(i,t,e,n,s,r){let a=new Gt(0),o=s===!0?0:1,l,c,h=null,d=0,u=null;function f(y){let T=y.isScene===!0?y.background:null;if(T&&T.isTexture){let M=y.backgroundBlurriness>0;T=t.get(T,M)}return T}function m(y){let T=!1,M=f(y);M===null?p(a,o):M&&M.isColor&&(p(M,1),T=!0);let w=i.xr.getEnvironmentBlendMode();w==="additive"?e.buffers.color.setClear(0,0,0,1,r):w==="alpha-blend"&&e.buffers.color.setClear(0,0,0,0,r),(i.autoClear||T)&&(e.buffers.depth.setTest(!0),e.buffers.depth.setMask(!0),e.buffers.color.setMask(!0),i.clear(i.autoClearColor,i.autoClearDepth,i.autoClearStencil))}function _(y,T){let M=f(T);M&&M.isCubeTexture?(c===void 0&&(c=new Jt(new je(1,1,1),new ri({name:"BackgroundCubeMaterial",uniforms:gs(li.backgroundCube.uniforms),vertexShader:li.backgroundCube.vertexShader,fragmentShader:li.backgroundCube.fragmentShader,side:fn,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),c.geometry.deleteAttribute("uv"),c.onBeforeRender=function(w,E,x){this.matrixWorld.copyPosition(x.matrixWorld)},Object.defineProperty(c.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),n.update(c)),c.material.uniforms.envMap.value=M,c.material.uniforms.backgroundBlurriness.value=T.backgroundBlurriness,c.material.uniforms.backgroundIntensity.value=T.backgroundIntensity,c.material.uniforms.backgroundRotation.value.setFromMatrix4(kg.makeRotationFromEuler(T.backgroundRotation)).transpose(),M.isRenderTargetTexture===!1&&c.material.uniforms.backgroundRotation.value.premultiply(Cd),c.material.toneMapped=ie.getTransfer(M.colorSpace)!==ue,(h!==M||d!==M.version||u!==i.toneMapping)&&(c.material.needsUpdate=!0,h=M,d=M.version,u=i.toneMapping),c.layers.enableAll(),y.unshift(c,c.geometry,c.material,0,0,null)):M&&M.isTexture&&(l===void 0&&(l=new Jt(new Rn(2,2),new ri({name:"BackgroundMaterial",uniforms:gs(li.background.uniforms),vertexShader:li.background.vertexShader,fragmentShader:li.background.fragmentShader,side:qi,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),Object.defineProperty(l.material,"map",{get:function(){return this.uniforms.t2D.value}}),n.update(l)),l.material.uniforms.t2D.value=M,l.material.uniforms.backgroundIntensity.value=T.backgroundIntensity,l.material.toneMapped=ie.getTransfer(M.colorSpace)!==ue,M.matrixAutoUpdate===!0&&M.updateMatrix(),l.material.uniforms.uvTransform.value.copy(M.matrix),(h!==M||d!==M.version||u!==i.toneMapping)&&(l.material.needsUpdate=!0,h=M,d=M.version,u=i.toneMapping),l.layers.enableAll(),y.unshift(l,l.geometry,l.material,0,0,null))}function p(y,T){y.getRGB(ul,zc(i)),e.buffers.color.setClear(ul.r,ul.g,ul.b,T,r)}function g(){c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0),l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0)}return{getClearColor:function(){return a},setClearColor:function(y,T=1){a.set(y),o=T,p(a,o)},getClearAlpha:function(){return o},setClearAlpha:function(y){o=y,p(a,o)},render:m,addToRenderList:_,dispose:g}}function Hg(i,t){let e=i.getParameter(i.MAX_VERTEX_ATTRIBS),n={},s=u(null),r=s,a=!1;function o(D,N,V,L,X){let Z=!1,W=d(D,L,V,N);r!==W&&(r=W,c(r.object)),Z=f(D,L,V,X),Z&&m(D,L,V,X),X!==null&&t.update(X,i.ELEMENT_ARRAY_BUFFER),(Z||a)&&(a=!1,M(D,N,V,L),X!==null&&i.bindBuffer(i.ELEMENT_ARRAY_BUFFER,t.get(X).buffer))}function l(){return i.createVertexArray()}function c(D){return i.bindVertexArray(D)}function h(D){return i.deleteVertexArray(D)}function d(D,N,V,L){let X=L.wireframe===!0,Z=n[N.id];Z===void 0&&(Z={},n[N.id]=Z);let W=D.isInstancedMesh===!0?D.id:0,at=Z[W];at===void 0&&(at={},Z[W]=at);let $=at[V.id];$===void 0&&($={},at[V.id]=$);let et=$[X];return et===void 0&&(et=u(l()),$[X]=et),et}function u(D){let N=[],V=[],L=[];for(let X=0;X<e;X++)N[X]=0,V[X]=0,L[X]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:N,enabledAttributes:V,attributeDivisors:L,object:D,attributes:{},index:null}}function f(D,N,V,L){let X=r.attributes,Z=N.attributes,W=0,at=V.getAttributes();for(let $ in at)if(at[$].location>=0){let rt=X[$],Ct=Z[$];if(Ct===void 0&&($==="instanceMatrix"&&D.instanceMatrix&&(Ct=D.instanceMatrix),$==="instanceColor"&&D.instanceColor&&(Ct=D.instanceColor)),rt===void 0||rt.attribute!==Ct||Ct&&rt.data!==Ct.data)return!0;W++}return r.attributesNum!==W||r.index!==L}function m(D,N,V,L){let X={},Z=N.attributes,W=0,at=V.getAttributes();for(let $ in at)if(at[$].location>=0){let rt=Z[$];rt===void 0&&($==="instanceMatrix"&&D.instanceMatrix&&(rt=D.instanceMatrix),$==="instanceColor"&&D.instanceColor&&(rt=D.instanceColor));let Ct={};Ct.attribute=rt,rt&&rt.data&&(Ct.data=rt.data),X[$]=Ct,W++}r.attributes=X,r.attributesNum=W,r.index=L}function _(){let D=r.newAttributes;for(let N=0,V=D.length;N<V;N++)D[N]=0}function p(D){g(D,0)}function g(D,N){let V=r.newAttributes,L=r.enabledAttributes,X=r.attributeDivisors;V[D]=1,L[D]===0&&(i.enableVertexAttribArray(D),L[D]=1),X[D]!==N&&(i.vertexAttribDivisor(D,N),X[D]=N)}function y(){let D=r.newAttributes,N=r.enabledAttributes;for(let V=0,L=N.length;V<L;V++)N[V]!==D[V]&&(i.disableVertexAttribArray(V),N[V]=0)}function T(D,N,V,L,X,Z,W){W===!0?i.vertexAttribIPointer(D,N,V,X,Z):i.vertexAttribPointer(D,N,V,L,X,Z)}function M(D,N,V,L){_();let X=L.attributes,Z=V.getAttributes(),W=N.defaultAttributeValues;for(let at in Z){let $=Z[at];if($.location>=0){let et=X[at];if(et===void 0&&(at==="instanceMatrix"&&D.instanceMatrix&&(et=D.instanceMatrix),at==="instanceColor"&&D.instanceColor&&(et=D.instanceColor)),et!==void 0){let rt=et.normalized,Ct=et.itemSize,Vt=t.get(et);if(Vt===void 0)continue;let R=Vt.buffer,F=Vt.type,Y=Vt.bytesPerElement,nt=F===i.INT||F===i.UNSIGNED_INT||et.gpuType===To;if(et.isInterleavedBufferAttribute){let K=et.data,ut=K.isInterleavedBuffer===!0?K.stride:K.itemSize,Bt=et.offset;if(K.isInstancedInterleavedBuffer||K.isInstancedBufferAttribute){for(let yt=0;yt<$.locationSize;yt++)g($.location+yt,K.meshPerAttribute);D.isInstancedMesh!==!0&&L._maxInstanceCount===void 0&&(L._maxInstanceCount=K.meshPerAttribute*K.count)}else for(let yt=0;yt<$.locationSize;yt++)p($.location+yt);i.bindBuffer(i.ARRAY_BUFFER,R);for(let yt=0;yt<$.locationSize;yt++)T($.location+yt,Ct/$.locationSize,F,rt,ut*Y,(Bt+Ct/$.locationSize*yt)*Y,nt)}else{if(et.isInstancedBufferAttribute){for(let K=0;K<$.locationSize;K++)g($.location+K,et.meshPerAttribute);D.isInstancedMesh!==!0&&L._maxInstanceCount===void 0&&(L._maxInstanceCount=et.meshPerAttribute*et.count)}else for(let K=0;K<$.locationSize;K++)p($.location+K);i.bindBuffer(i.ARRAY_BUFFER,R);for(let K=0;K<$.locationSize;K++)T($.location+K,Ct/$.locationSize,F,rt,Ct*Y,Ct/$.locationSize*K*Y,nt)}}else if(W!==void 0){let rt=W[at];if(rt!==void 0)switch(rt.length){case 2:i.vertexAttrib2fv($.location,rt);break;case 3:i.vertexAttrib3fv($.location,rt);break;case 4:i.vertexAttrib4fv($.location,rt);break;default:i.vertexAttrib1fv($.location,rt)}}}}y()}function w(){P();for(let D in n){let N=n[D];for(let V in N){let L=N[V];for(let X in L){let Z=L[X];for(let W in Z)h(Z[W].object),delete Z[W];delete L[X]}}delete n[D]}}function E(D){if(n[D.id]===void 0)return;let N=n[D.id];for(let V in N){let L=N[V];for(let X in L){let Z=L[X];for(let W in Z)h(Z[W].object),delete Z[W];delete L[X]}}delete n[D.id]}function x(D){for(let N in n){let V=n[N];for(let L in V){let X=V[L];if(X[D.id]===void 0)continue;let Z=X[D.id];for(let W in Z)h(Z[W].object),delete Z[W];delete X[D.id]}}}function b(D){for(let N in n){let V=n[N],L=D.isInstancedMesh===!0?D.id:0,X=V[L];if(X!==void 0){for(let Z in X){let W=X[Z];for(let at in W)h(W[at].object),delete W[at];delete X[Z]}delete V[L],Object.keys(V).length===0&&delete n[N]}}}function P(){C(),a=!0,r!==s&&(r=s,c(r.object))}function C(){s.geometry=null,s.program=null,s.wireframe=!1}return{setup:o,reset:P,resetDefaultState:C,dispose:w,releaseStatesOfGeometry:E,releaseStatesOfObject:b,releaseStatesOfProgram:x,initAttributes:_,enableAttribute:p,disableUnusedAttributes:y}}function Gg(i,t,e){let n;function s(l){n=l}function r(l,c){i.drawArrays(n,l,c),e.update(c,n,1)}function a(l,c,h){h!==0&&(i.drawArraysInstanced(n,l,c,h),e.update(c,n,h))}function o(l,c,h){if(h===0)return;t.get("WEBGL_multi_draw").multiDrawArraysWEBGL(n,l,0,c,0,h);let u=0;for(let f=0;f<h;f++)u+=c[f];e.update(u,n,1)}this.setMode=s,this.render=r,this.renderInstances=a,this.renderMultiDraw=o}function Vg(i,t,e,n){let s;function r(){if(s!==void 0)return s;if(t.has("EXT_texture_filter_anisotropic")===!0){let x=t.get("EXT_texture_filter_anisotropic");s=i.getParameter(x.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else s=0;return s}function a(x){return!(x!==Qn&&n.convert(x)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_FORMAT))}function o(x){let b=x===jn&&(t.has("EXT_color_buffer_half_float")||t.has("EXT_color_buffer_float"));return!(x!==_n&&x!==Vn&&!b&&n.convert(x)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_TYPE))}function l(x){if(x==="highp"){if(i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.HIGH_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.HIGH_FLOAT).precision>0)return"highp";x="mediump"}return x==="mediump"&&i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.MEDIUM_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let c=e.precision!==void 0?e.precision:"highp",h=l(c);h!==c&&(Ht("WebGLRenderer:",c,"not supported, using",h,"instead."),c=h);let d=e.reversedDepthBuffer===!0&&t.has("EXT_clip_control"),u=e.logarithmicDepthBuffer===!0&&d===!1;e.reversedDepthBuffer===!0&&d===!1&&Ht("WebGLRenderer: Unable to use reversed depth buffer due to missing EXT_clip_control extension. Fallback to default depth buffer."),e.logarithmicDepthBuffer===!0&&d===!0&&Ht("WebGLRenderer: Logarithmic depth buffer is ignored when reversed depth buffer is enabled.");let f=i.getParameter(i.MAX_TEXTURE_IMAGE_UNITS),m=i.getParameter(i.MAX_VERTEX_TEXTURE_IMAGE_UNITS),_=i.getParameter(i.MAX_TEXTURE_SIZE),p=i.getParameter(i.MAX_CUBE_MAP_TEXTURE_SIZE),g=i.getParameter(i.MAX_VERTEX_ATTRIBS),y=i.getParameter(i.MAX_VERTEX_UNIFORM_VECTORS),T=i.getParameter(i.MAX_VARYING_VECTORS),M=i.getParameter(i.MAX_FRAGMENT_UNIFORM_VECTORS),w=i.getParameter(i.MAX_SAMPLES),E=i.getParameter(i.SAMPLES);return{isWebGL2:!0,getMaxAnisotropy:r,getMaxPrecision:l,textureFormatReadable:a,textureTypeReadable:o,precision:c,logarithmicDepthBuffer:u,reversedDepthBuffer:d,maxTextures:f,maxVertexTextures:m,maxTextureSize:_,maxCubemapSize:p,maxAttributes:g,maxVertexUniforms:y,maxVaryings:T,maxFragmentUniforms:M,maxSamples:w,samples:E}}function Wg(i){let t=this,e=null,n=0,s=!1,r=!1,a=new Tn,o=new Yt,l={value:null,needsUpdate:!1};this.uniform=l,this.numPlanes=0,this.numIntersection=0,this.init=function(d,u){let f=d.length!==0||u||n!==0||s;return s=u,n=d.length,f},this.beginShadows=function(){r=!0,h(null)},this.endShadows=function(){r=!1},this.setGlobalState=function(d,u){e=h(d,u,0)},this.setState=function(d,u,f){let m=d.clippingPlanes,_=d.clipIntersection,p=d.clipShadows,g=i.get(d);if(!s||m===null||m.length===0||r&&!p)r?h(null):c();else{let y=r?0:n,T=y*4,M=g.clippingState||null;l.value=M,M=h(m,u,T,f);for(let w=0;w!==T;++w)M[w]=e[w];g.clippingState=M,this.numIntersection=_?this.numPlanes:0,this.numPlanes+=y}};function c(){l.value!==e&&(l.value=e,l.needsUpdate=n>0),t.numPlanes=n,t.numIntersection=0}function h(d,u,f,m){let _=d!==null?d.length:0,p=null;if(_!==0){if(p=l.value,m!==!0||p===null){let g=f+_*4,y=u.matrixWorldInverse;o.getNormalMatrix(y),(p===null||p.length<g)&&(p=new Float32Array(g));for(let T=0,M=f;T!==_;++T,M+=4)a.copy(d[T]).applyMatrix4(y,o),a.normal.toArray(p,M),p[M+3]=a.constant}l.value=p,l.needsUpdate=!0}return t.numPlanes=_,t.numIntersection=0,p}}var ta=class extends An{constructor(t=1,e={}){super(t,t,e),this.isWebGLCubeRenderTarget=!0;let n={width:t,height:t,depth:1},s=[n,n,n,n,n,n];this.texture=new Nr(s),this._setTextureOptions(e),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(t,e){this.texture.type=e.type,this.texture.colorSpace=e.colorSpace,this.texture.generateMipmaps=e.generateMipmaps,this.texture.minFilter=e.minFilter,this.texture.magFilter=e.magFilter;let n={uniforms:{tEquirect:{value:null}},vertexShader:`

				varying vec3 vWorldDirection;

				vec3 transformDirection( in vec3 dir, in mat4 matrix ) {

					return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );

				}

				void main() {

					vWorldDirection = transformDirection( position, modelMatrix );

					#include <begin_vertex>
					#include <project_vertex>

				}
			`,fragmentShader:`

				uniform sampler2D tEquirect;

				varying vec3 vWorldDirection;

				#include <common>

				void main() {

					vec3 direction = normalize( vWorldDirection );

					vec2 sampleUV = equirectUv( direction );

					gl_FragColor = texture2D( tEquirect, sampleUV );

				}
			`},s=new je(5,5,5),r=new ri({name:"CubemapFromEquirect",uniforms:gs(n.uniforms),vertexShader:n.vertexShader,fragmentShader:n.fragmentShader,side:fn,blending:us});r.uniforms.tEquirect.value=e;let a=new Jt(s,r),o=e.minFilter;return e.minFilter===Ei&&(e.minFilter=un),new Zs(1,10,this).update(t,a),e.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(t,e=!0,n=!0,s=!0){let r=t.getRenderTarget();for(let a=0;a<6;a++)t.setRenderTarget(this,a),t.clear(e,n,s);t.setRenderTarget(r)}},od=256,Xg=3,qg=20,Id=256,Pd=16,Yg=3,$g=new O,Zg=new Gt,fl=class i{constructor(t){this._renderer=t,this._cubeSize=0,this._sourceTarget=null,this._cubeCamera=new Zs(1,10,null),this._boxMesh=new Jt(new je(5,5,5),null),this._cubemapMaterial=null,this._equirectMaterial=null,this._blurMaterial=null,this._ggxMaterial=null,this._integrationMaterial=null}fromScene(t,e=0,n=.1,s=100,r={}){let{size:a=256,position:o=$g}=r,l=this._renderer;this._setSize(a);let c=this._allocateTarget(),h=this._getSourceTarget(!0);e>0&&(h.texture.mipmapsAutoUpdate=!1);let d=l.autoClear,u=l.autoClearColor,f=l.autoClearDepth,m=l.autoClearStencil,_=t.background;l.autoClear=!0,l.autoClearColor=!0,l.autoClearDepth=!0,l.autoClearStencil=!0,_===null&&(t.background=l.getClearColor(Zg));let p=new Zs(n,s,h);return p.position.copy(o),p.update(l,t),l.autoClear=d,l.autoClearColor=u,l.autoClearDepth=f,l.autoClearStencil=m,t.background=_,e>0&&(h.texture.mipmapsAutoUpdate=!0,this._blur(c,e)),this._applyPMREM(c),c}fromEquirectangular(t,e=null){return this._fromTexture(t,e)}fromCubemap(t,e=null){return this._fromTexture(t,e)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=hd(),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=cd(),this._compileMaterial(this._equirectMaterial))}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._ggxMaterial!==null&&this._ggxMaterial.dispose(),this._integrationMaterial!==null&&this._integrationMaterial.dispose(),this._boxMesh.geometry.dispose()}static lodToRoughness(t,e){return e>0?1-Math.sqrt(1-t/e):0}_setSize(t){this._cubeSize=Math.max(od,Bc(t))}_fromTexture(t,e){t.mapping===ps||t.mapping===js?this._setSize(t.image.length===0?od:t.image[0].width||t.image[0].image.width):this._setSize(t.image.width/4);let n=e||this._allocateTarget();return this._textureToCubemap(t),this._applyPMREM(n),n}_allocateTarget(){let t=this._cubeSize,e=ld(t,!1,!1),n=Math.log2(t)-Xg;for(let s=0;s<=n;s++)e.texture.mipmaps.push({width:t>>s,height:t>>s});return e.texture.name="PMREM",e.texture.isPMREMTexture=!0,e}_getSourceTarget(t=!1){let e=this._cubeSize,n=this._sourceTarget;return(n===null||n.width!==e||t&&n.depthBuffer===!1)&&(n!==null&&n.dispose(),this._sourceTarget=ld(e,!0,t)),this._sourceTarget}_compileMaterial(t){this._boxMesh.material=t,this._renderer.compile(this._boxMesh,this._cubeCamera.children[0])}_renderCube(t,e,n){let s=this._boxMesh,r=this._cubeCamera;s.material=n,r.renderTarget=t,r.activeMipmapLevel=e;let a=t.width>>e;t.viewport.set(0,0,a,a),r.update(this._renderer,s),t.viewport.set(0,0,t.width,t.height)}_textureToCubemap(t){let e;t.mapping===ps||t.mapping===js?(this._cubemapMaterial===null&&(this._cubemapMaterial=hd()),e=this._cubemapMaterial,e.uniforms.flipEnvMap.value=t.isRenderTargetTexture===!1?-1:1):(this._equirectMaterial===null&&(this._equirectMaterial=cd()),e=this._equirectMaterial),e.uniforms.envMap.value=t,this._renderCube(this._getSourceTarget(),0,e)}_applyPMREM(t){this._ggxMaterial===null&&(this._ggxMaterial=Jg(),this._integrationMaterial=Kg());let e=this._cubeSize,n=t.texture.mipmaps.length-1,s=this._ggxMaterial.uniforms;s.envMap.value=this._sourceTarget.texture;let r=this._integrationMaterial.uniforms;r.envMap.value=this._sourceTarget.texture,r.sourceLod.value=Math.log2(e/Pd);for(let a=0;a<=n;a++){let o=i.lodToRoughness(a,n);if(a>n-Yg)r.roughness.value=o,this._renderCube(t,a,this._integrationMaterial);else{let l=o>0?Math.log2(e)+.5*Math.log2(6/(Id*Math.pow(o,4)))+.5:0;s.roughness.value=o,s.lodBias.value=l,this._renderCube(t,a,this._ggxMaterial)}}}_blur(t,e){this._blurMaterial===null&&(this._blurMaterial=jg());let n=this._blurMaterial,s=n.uniforms,r=this._sourceTarget;s.sigma.value=Math.min(e,Math.PI)/Math.SQRT2,s.envMap.value=r.texture,this._renderCube(t,0,n),s.envMap.value=t.texture,this._renderCube(r,0,n)}};function ld(i,t,e){return new ta(i,{minFilter:Ei,generateMipmaps:t,type:jn,colorSpace:Er,depthBuffer:e})}function ea(i,t,e){return new ri({name:i,uniforms:t,vertexShader:te.cube_vert,fragmentShader:e,side:fn,blending:us,depthTest:!1,depthWrite:!1})}function Jg(){return ea("PMREMGGXConvolution",{envMap:{value:null},roughness:{value:0},lodBias:{value:0}},`

		#define GGX_SAMPLES ${Id}u

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float roughness;
		uniform float lodBias;

		#include <common>

		// Van der Corput radical inverse
		float radicalInverse_VdC( uint bits ) {

			bits = ( bits << 16u ) | ( bits >> 16u );
			bits = ( ( bits & 0x55555555u ) << 1u ) | ( ( bits & 0xAAAAAAAAu ) >> 1u );
			bits = ( ( bits & 0x33333333u ) << 2u ) | ( ( bits & 0xCCCCCCCCu ) >> 2u );
			bits = ( ( bits & 0x0F0F0F0Fu ) << 4u ) | ( ( bits & 0xF0F0F0F0u ) >> 4u );
			bits = ( ( bits & 0x00FF00FFu ) << 8u ) | ( ( bits & 0xFF00FF00u ) >> 8u );
			return float( bits ) * 2.3283064365386963e-10; // / 0x100000000

		}

		// Hammersley sequence
		vec2 hammersley( uint i, uint N ) {

			return vec2( float( i ) / float( N ), radicalInverse_VdC( i ) );

		}

		void main() {

			vec3 N = normalize( vWorldDirection );

			// For very low roughness, just sample the environment directly
			if ( roughness < 0.001 ) {

				gl_FragColor = vec4( textureLod( envMap, N, 0.0 ).rgb, 1.0 );
				return;

			}

			float alpha = roughness * roughness;
			float alpha2 = alpha * alpha;

			// Tangent space basis for VNDF sampling
			vec3 up = abs( N.z ) < 0.999 ? vec3( 0.0, 0.0, 1.0 ) : vec3( 1.0, 0.0, 0.0 );
			vec3 tangent = normalize( cross( up, N ) );
			vec3 bitangent = cross( N, tangent );

			vec3 prefilteredColor = vec3( 0.0 );
			float totalWeight = 0.0;

			for ( uint i = 0u; i < GGX_SAMPLES; i ++ ) {

				vec2 Xi = hammersley( i, GGX_SAMPLES );

				// With V = N, sample the reflected direction directly.
				float invQ = 1.0 / ( 1.0 - Xi.x + alpha2 * Xi.x );
				float NdotL = ( 1.0 - Xi.x - alpha2 * Xi.x ) * invQ;

				if ( NdotL > 0.0 ) {

					float phi = 2.0 * PI * Xi.y;
					float sinTheta = 2.0 * alpha * sqrt( Xi.x * ( 1.0 - Xi.x ) ) * invQ;
					vec3 L = N * NdotL + ( tangent * cos( phi ) + bitangent * sin( phi ) ) * sinTheta;

					// Match the source mip to the sample's solid angle. The terms
					// independent of the sample are precomputed in lodBias.
					float d = alpha2 * invQ;
					float lod = max( log2( d ) + lodBias, 0.0 );

					// Weight by NdotL for the split-sum approximation
					prefilteredColor += textureLod( envMap, L, lod ).rgb * NdotL;
					totalWeight += NdotL;

				}

			}

			gl_FragColor = vec4( prefilteredColor / totalWeight, 1.0 );

		}
	`)}function Kg(){return ea("PMREMGGXIntegration",{envMap:{value:null},roughness:{value:0},sourceLod:{value:0},sourceSize:{value:Pd}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float roughness;
		uniform float sourceLod;
		uniform int sourceSize;

		void main() {

			vec3 N = normalize( vWorldDirection );

			float alpha = roughness * roughness;
			float alpha2 = alpha * alpha;

			float texelSize = 2.0 / float( sourceSize );

			vec3 prefilteredColor = vec3( 0.0 );
			float totalWeight = 0.0;

			// Pair opposite texels: only the one in N's hemisphere contributes.
			for ( int face = 0; face < 3; face ++ ) {

				for ( int y = 0; y < sourceSize; y ++ ) {

					for ( int x = 0; x < sourceSize; x ++ ) {

						vec2 uv = ( vec2( x, y ) + 0.5 ) * texelSize - 1.0;
						vec3 texelDirection = face == 0 ? vec3( 1.0, uv ) : ( face == 1 ? vec3( uv.x, 1.0, uv.y ) : vec3( uv, 1.0 ) );

						float invDistance = inversesqrt( 1.0 + dot( uv, uv ) );
						float NdotL = dot( N, texelDirection );
						texelDirection *= NdotL < 0.0 ? - 1.0 : 1.0;
						NdotL = abs( NdotL ) * invDistance;

						// With V = N, NdotH squared is ( 1 + NdotL ) / 2. Common factors
						// in the GGX distribution and texel solid angle cancel when normalized.
						float d = 1.0 + alpha2 + ( alpha2 - 1.0 ) * NdotL;
						float weight = NdotL * invDistance * invDistance * invDistance / ( d * d );

						prefilteredColor += textureLod( envMap, texelDirection, sourceLod ).rgb * weight;
						totalWeight += weight;

					}

				}

			}

			gl_FragColor = vec4( prefilteredColor / totalWeight, 1.0 );

		}
	`)}function jg(){return ea("PMREMSphericalGaussianBlur",{envMap:{value:null},sigma:{value:0}},`

		#define SAMPLES ${qg}
		#define GOLDEN_ANGLE 2.39996322973

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float sigma;

		#include <common>

		void main() {

			vec3 outputDirection = normalize( vWorldDirection );

			vec3 up = abs( outputDirection.z ) < 0.999 ? vec3( 0.0, 0.0, 1.0 ) : vec3( 1.0, 0.0, 0.0 );
			vec3 tangent = normalize( cross( up, outputDirection ) );
			vec3 bitangent = cross( outputDirection, tangent );

			// Truncate the kernel at three standard deviations or at the antipode.
			float thetaMax = min( 3.0 * sigma, PI );
			float truncation = 1.0 - exp( - 0.5 * thetaMax * thetaMax / ( sigma * sigma ) );

			vec3 accumColor = vec3( 0.0 );
			float accumWeight = 0.0;

			for ( int i = 0; i < SAMPLES; i ++ ) {

				// Stratified inverse-CDF sampling of the Gaussian, placed on a golden-angle spiral.
				float stratum = ( float( i ) + 0.5 ) / float( SAMPLES );
				float theta = sigma * sqrt( - 2.0 * log( 1.0 - stratum * truncation ) );
				float phi = float( i ) * GOLDEN_ANGLE;

				vec3 offset = cos( phi ) * tangent + sin( phi ) * bitangent;
				vec3 sampleDirection = cos( theta ) * outputDirection + sin( theta ) * offset;

				// Correct the planar sample density to solid angle.
				float weight = sin( theta ) / theta;

				accumColor += weight * textureLod( envMap, sampleDirection, 0.0 ).rgb;
				accumWeight += weight;

			}

			gl_FragColor = vec4( accumColor / accumWeight, 1.0 );

		}
	`)}function cd(){return ea("PMREMEquirectangularToCubemap",{envMap:{value:null}},`

		varying vec3 vWorldDirection;

		uniform sampler2D envMap;

		#include <common>

		void main() {

			// Average four subpixel samples to preserve small, bright features.
			vec3 direction = normalize( vWorldDirection );
			vec3 dx = dFdx( direction ) * 0.25;
			vec3 dy = dFdy( direction ) * 0.25;

			vec3 color = textureLod( envMap, equirectUv( normalize( direction - dx - dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction + dx - dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction - dx + dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction + dx + dy ) ), 0.0 ).rgb;
			gl_FragColor = vec4( color * 0.25, 1.0 );

		}
	`)}function hd(){return ea("PMREMCubemapToCubemap",{envMap:{value:null},flipEnvMap:{value:-1}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float flipEnvMap;

		void main() {

			gl_FragColor = vec4( textureCube( envMap, vec3( flipEnvMap * vWorldDirection.x, vWorldDirection.yz ) ).rgb, 1.0 );

		}
	`)}function Qg(i){let t=new WeakMap,e=new WeakMap,n=null;function s(u,f=!1){return u==null?null:f?a(u):r(u)}function r(u){if(u&&u.isTexture){let f=u.mapping;if(f===bo||f===wo)if(t.has(u)){let m=t.get(u).texture;return o(m,u.mapping)}else{let m=u.image;if(m&&m.height>0){let _=new ta(m.height);return _.fromEquirectangularTexture(i,u),t.set(u,_),u.addEventListener("dispose",c),o(_.texture,u.mapping)}else return null}}return u}function a(u){if(u&&u.isTexture&&u.isPMREMTexture!==!0){let f=u.mapping,m=f===bo||f===wo,_=f===ps||f===js;if(m||_){let p=e.get(u),g=p!==void 0?p.texture.pmremVersion:0;if(u.isRenderTargetTexture&&u.pmremVersion!==g)return n===null&&(n=new fl(i)),p=m?n.fromEquirectangular(u,p):n.fromCubemap(u,p),p.texture.pmremVersion=u.pmremVersion,e.set(u,p),p.texture;if(p!==void 0)return p.texture;{let y=u.image;return m&&y&&y.height>0||_&&y&&l(y)?(n===null&&(n=new fl(i)),p=m?n.fromEquirectangular(u):n.fromCubemap(u),p.texture.pmremVersion=u.pmremVersion,e.set(u,p),u.addEventListener("dispose",h),p.texture):null}}}return u}function o(u,f){return f===bo?u.mapping=ps:f===wo&&(u.mapping=js),u}function l(u){let f=0,m=6;for(let _=0;_<m;_++)u[_]!==void 0&&f++;return f===m}function c(u){let f=u.target;f.removeEventListener("dispose",c);let m=t.get(f);m!==void 0&&(t.delete(f),m.dispose())}function h(u){let f=u.target;f.removeEventListener("dispose",h);let m=e.get(f);m!==void 0&&(e.delete(f),m.dispose())}function d(){t=new WeakMap,e=new WeakMap,n!==null&&(n.dispose(),n=null)}return{get:s,dispose:d}}function tx(i){let t={};function e(n){if(t[n]!==void 0)return t[n];let s=i.getExtension(n);return t[n]=s,s}return{has:function(n){return e(n)!==null},init:function(){e("EXT_color_buffer_float"),e("WEBGL_clip_cull_distance"),e("OES_texture_float_linear"),e("EXT_color_buffer_half_float"),e("WEBGL_multisampled_render_to_texture"),e("WEBGL_render_shared_exponent")},get:function(n){let s=e(n);return s===null&&Mr("WebGLRenderer: "+n+" extension not supported."),s}}}function ex(i,t,e,n){let s={},r=new WeakMap,a=new FinalizationRegistry(m=>delete s[m]);function o(m){l(m.target)}function l(m){m.index!==null&&t.remove(m.index);for(let p in m.attributes)t.remove(m.attributes[p]);m.removeEventListener("dispose",o),delete s[m.id],a.unregister(m);let _=r.get(m);_&&(t.remove(_),r.delete(m)),n.releaseStatesOfGeometry(m),m.isInstancedBufferGeometry===!0&&delete m._maxInstanceCount,e.memory.geometries--}function c(m,_){return s[_.id]!==void 0||(_.addEventListener("dispose",o),s[_.id]=new WeakRef(_),a.register(_,_.id,_),e.memory.geometries++),_}function h(m){let _=m.attributes;for(let p in _)t.update(_[p],i.ARRAY_BUFFER)}function d(m){let _=m.index,p=m.attributes.position,g=0;if(p===void 0)return;let y=_!==null?_.array.length:p.array.length/3-1,T=p.count>=65535?Pr:Ir,M=new T(Math.ceil(y/3)*6,1),w=M.array;if(_!==null){let x=_.array;g=_.version;for(let b=0,P=0;b<y;b+=3){let C=x[b+0],D=x[b+1],N=x[b+2];w[P++]=C,w[P++]=D,w[P++]=D,w[P++]=N,w[P++]=N,w[P++]=C}}else{g=p.version;for(let x=0,b=0;x<y;x+=3){let P=x+0,C=x+1,D=x+2;w[b++]=P,w[b++]=C,w[b++]=C,w[b++]=D,w[b++]=D,w[b++]=P}}M.version=g;let E=r.get(m);E&&t.remove(E),r.set(m,M)}function u(m){let _=r.get(m);if(_){let p=m.index;p!==null&&_.version<p.version&&d(m)}else d(m);return r.get(m)}function f(){for(let m in s){let _=s[m].deref();_!==void 0&&l(_)}}return{get:c,update:h,getWireframeAttribute:u,dispose:f}}function nx(i,t,e){let n;function s(d){n=d}let r,a;function o(d){r=d.type,a=d.bytesPerElement}function l(d,u){i.drawElements(n,u,r,d*a),e.update(u,n,1)}function c(d,u,f){f!==0&&(i.drawElementsInstanced(n,u,r,d*a,f),e.update(u,n,f))}function h(d,u,f){if(f===0)return;t.get("WEBGL_multi_draw").multiDrawElementsWEBGL(n,u,0,r,d,0,f);let _=0;for(let p=0;p<f;p++)_+=u[p];e.update(_,n,1)}this.setMode=s,this.setIndex=o,this.render=l,this.renderInstances=c,this.renderMultiDraw=h}function ix(i){let t={geometries:0,textures:0},e={frame:0,calls:0,triangles:0,points:0,lines:0};function n(r,a,o){switch(e.calls++,a){case i.TRIANGLES:e.triangles+=o*(r/3);break;case i.LINES:e.lines+=o*(r/2);break;case i.LINE_STRIP:e.lines+=o*(r-1);break;case i.LINE_LOOP:e.lines+=o*r;break;case i.POINTS:e.points+=o*r;break;default:Wt("WebGLInfo: Unknown draw mode:",a);break}}function s(){e.calls=0,e.triangles=0,e.points=0,e.lines=0}return{memory:t,render:e,programs:null,autoReset:!0,reset:s,update:n}}function sx(i,t,e){let n=new WeakMap,s=new Ee;function r(a,o,l){let c=a.morphTargetInfluences,h=o.morphAttributes.position||o.morphAttributes.normal||o.morphAttributes.color,d=h!==void 0?h.length:0,u=n.get(o);if(u===void 0||u.count!==d){let P=function(){x.dispose(),n.delete(o),o.removeEventListener("dispose",P)};u!==void 0&&u.texture.dispose();let f=o.morphAttributes.position!==void 0,m=o.morphAttributes.normal!==void 0,_=o.morphAttributes.color!==void 0,p=o.morphAttributes.position||[],g=o.morphAttributes.normal||[],y=o.morphAttributes.color||[],T=0;f===!0&&(T=1),m===!0&&(T=2),_===!0&&(T=3);let M=o.attributes.position.count*T,w=1;M>t.maxTextureSize&&(w=Math.ceil(M/t.maxTextureSize),M=t.maxTextureSize);let E=new Float32Array(M*w*4*d),x=new Rr(E,M,w,d);x.type=Vn,x.needsUpdate=!0;let b=T*4;for(let C=0;C<d;C++){let D=p[C],N=g[C],V=y[C],L=M*w*4*C;for(let X=0;X<D.count;X++){let Z=X*b;f===!0&&(s.fromBufferAttribute(D,X),E[L+Z+0]=s.x,E[L+Z+1]=s.y,E[L+Z+2]=s.z,E[L+Z+3]=0),m===!0&&(s.fromBufferAttribute(N,X),E[L+Z+4]=s.x,E[L+Z+5]=s.y,E[L+Z+6]=s.z,E[L+Z+7]=0),_===!0&&(s.fromBufferAttribute(V,X),E[L+Z+8]=s.x,E[L+Z+9]=s.y,E[L+Z+10]=s.z,E[L+Z+11]=V.itemSize===4?s.w:1)}}u={count:d,texture:x,size:new Zt(M,w)},n.set(o,u),o.addEventListener("dispose",P)}if(a.isInstancedMesh===!0&&a.morphTexture!==null)l.getUniforms().setValue(i,"morphTexture",a.morphTexture,e);else{let f=0;for(let _=0;_<c.length;_++)f+=c[_];let m=o.morphTargetsRelative?1:1-f;l.getUniforms().setValue(i,"morphTargetBaseInfluence",m),l.getUniforms().setValue(i,"morphTargetInfluences",c)}l.getUniforms().setValue(i,"morphTargetsTexture",u.texture,e),l.getUniforms().setValue(i,"morphTargetsTextureSize",u.size)}return{update:r}}function rx(i,t,e,n,s){let r=new WeakMap;function a(c){let h=s.render.frame,d=c.geometry,u=t.get(c,d);if(r.get(u)!==h&&(t.update(u),r.set(u,h)),c.isInstancedMesh&&(c.hasEventListener("dispose",l)===!1&&c.addEventListener("dispose",l),r.get(c)!==h&&(e.update(c.instanceMatrix,i.ARRAY_BUFFER),c.instanceColor!==null&&e.update(c.instanceColor,i.ARRAY_BUFFER),r.set(c,h))),c.isSkinnedMesh){let f=c.skeleton;r.get(f)!==h&&(f.update(),r.set(f,h))}return u}function o(){r=new WeakMap}function l(c){let h=c.target;h.removeEventListener("dispose",l),n.releaseStatesOfObject(h),e.remove(h.instanceMatrix),h.instanceColor!==null&&e.remove(h.instanceColor)}return{update:a,dispose:o}}var ax={[yc]:"LINEAR_TONE_MAPPING",[vc]:"REINHARD_TONE_MAPPING",[Mc]:"CINEON_TONE_MAPPING",[fs]:"ACES_FILMIC_TONE_MAPPING",[bc]:"AGX_TONE_MAPPING",[wc]:"NEUTRAL_TONE_MAPPING",[Sc]:"CUSTOM_TONE_MAPPING"};function ox(i,t,e,n,s,r){let a=new An(t,e,{type:i,depthBuffer:s,stencilBuffer:r,samples:n?4:0,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,resolveDepthBuffer:!1,resolveStencilBuffer:!1}),o=null,l=null,c=null,h=new Ne;h.setAttribute("position",new oe([-1,3,0,-1,-1,0,3,-1,0],3)),h.setAttribute("uv",new oe([0,2,0,0,2,0],2));let d=new ro({uniforms:{tDiffuse:{value:null}},vertexShader:`
			precision highp float;

			uniform mat4 modelViewMatrix;
			uniform mat4 projectionMatrix;

			attribute vec3 position;
			attribute vec2 uv;

			varying vec2 vUv;

			void main() {
				vUv = uv;
				gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
			}`,fragmentShader:`
			precision highp float;

			uniform sampler2D tDiffuse;

			varying vec2 vUv;

			#include <tonemapping_pars_fragment>
			#include <colorspace_pars_fragment>

			void main() {
				gl_FragColor = texture2D( tDiffuse, vUv );

				#ifdef LINEAR_TONE_MAPPING
					gl_FragColor.rgb = LinearToneMapping( gl_FragColor.rgb );
				#elif defined( REINHARD_TONE_MAPPING )
					gl_FragColor.rgb = ReinhardToneMapping( gl_FragColor.rgb );
				#elif defined( CINEON_TONE_MAPPING )
					gl_FragColor.rgb = CineonToneMapping( gl_FragColor.rgb );
				#elif defined( ACES_FILMIC_TONE_MAPPING )
					gl_FragColor.rgb = ACESFilmicToneMapping( gl_FragColor.rgb );
				#elif defined( AGX_TONE_MAPPING )
					gl_FragColor.rgb = AgXToneMapping( gl_FragColor.rgb );
				#elif defined( NEUTRAL_TONE_MAPPING )
					gl_FragColor.rgb = NeutralToneMapping( gl_FragColor.rgb );
				#elif defined( CUSTOM_TONE_MAPPING )
					gl_FragColor.rgb = CustomToneMapping( gl_FragColor.rgb );
				#endif

				#ifdef SRGB_TRANSFER
					gl_FragColor = sRGBTransferOETF( gl_FragColor );
				#endif
			}`,depthTest:!1,depthWrite:!1}),u=new Jt(h,d),f=new Gr(-1,1,1,-1,0,1),m=null,_=null,p=!1,g,y=null,T=[],M=!1;this.setSize=function(w,E){a.setSize(w,E),o!==null&&o.setSize(w,E),l!==null&&l.setSize(w,E);for(let x=0;x<T.length;x++){let b=T[x];b.setSize&&b.setSize(w,E)}},this.setEffects=function(w){T=w,M=T.length>0&&T[0].isRenderPass===!0;let E=a.width,x=a.height;T.length>0&&o===null&&(o=new An(E,x,{type:jn,depthBuffer:!1,stencilBuffer:!1}),l=new An(E,x,{type:jn,depthBuffer:!1,stencilBuffer:!1}));let b=s===!0&&T.some(P=>P.needsDepthTexture===!0);b!==(a.depthTexture!==null)&&(b===!0&&c===null&&(c=new wi(E,x),r===!0&&(c.format=Ti,c.type=ms)),a.dispose(),a.depthTexture=b?c:null,a.resolveDepthBuffer=b,a.storeMultisampledDepthBuffer=b);for(let P=0;P<T.length;P++){let C=T[P];C.setSize&&C.setSize(E,x),b&&C.needsDepthTexture===!0&&C.setDepthTexture&&C.setDepthTexture(c)}},this.begin=function(w,E){if(p||w.toneMapping===ai&&T.length===0)return!1;if(y=E,E!==null){let x=E.width,b=E.height;(a.width!==x||a.height!==b)&&this.setSize(x,b)}return M===!1&&w.setRenderTarget(a),g=w.toneMapping,w.toneMapping=ai,!0},this.hasRenderPass=function(){return M},this.end=function(w,E){w.toneMapping=g,p=!0;let x=a,b=o;for(let P=0;P<T.length;P++){let C=T[P];C.enabled!==!1&&(C.render(w,b,x,E),C.needsSwap!==!1&&(x=b,b=b===o?l:o))}if(m!==w.outputColorSpace||_!==w.toneMapping){m=w.outputColorSpace,_=w.toneMapping,d.defines={},ie.getTransfer(m)===ue&&(d.defines.SRGB_TRANSFER="");let P=ax[_];P&&(d.defines[P]=""),d.needsUpdate=!0}d.uniforms.tDiffuse.value=x.texture,w.setRenderTarget(y),w.render(u,f),y=null,p=!1},this.isCompositing=function(){return p},this.dispose=function(){a.dispose(),o!==null&&o.dispose(),l!==null&&l.dispose(),h.dispose(),d.dispose()}}var Ld=new dn,Dd=new wi(1,1),Nd=new Ur(1),Ud=new Rr,Fd=new io,Od=new Nr,ud=[],dd=[],fd=new Float32Array(16),pd=new Float32Array(9),md=new Float32Array(4);function ir(i,t,e){let n=i[0];if(n<=0||n>0)return i;let s=t*e,r=ud[s];if(r===void 0&&(r=new Float32Array(s),ud[s]=r),t!==0){n.toArray(r,0);for(let a=1,o=0;a!==t;++a)o+=e,i[a].toArray(r,o)}return r}function Be(i,t){if(i.length!==t.length)return!1;for(let e=0,n=i.length;e<n;e++)if(i[e]!==t[e])return!1;return!0}function ke(i,t){for(let e=0,n=t.length;e<n;e++)i[e]=t[e]}function pl(i,t){let e=dd[t];e===void 0&&(e=new Int32Array(t),dd[t]=e);for(let n=0;n!==t;++n)e[n]=i.allocateTextureUnit();return e}function lx(i,t){let e=this.cache;e[0]!==t&&(i.uniform1f(this.addr,t),e[0]=t)}function cx(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y)&&(i.uniform2f(this.addr,t.x,t.y),e[0]=t.x,e[1]=t.y);else{if(Be(e,t))return;i.uniform2fv(this.addr,t),ke(e,t)}}function hx(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z)&&(i.uniform3f(this.addr,t.x,t.y,t.z),e[0]=t.x,e[1]=t.y,e[2]=t.z);else if(t.r!==void 0)(e[0]!==t.r||e[1]!==t.g||e[2]!==t.b)&&(i.uniform3f(this.addr,t.r,t.g,t.b),e[0]=t.r,e[1]=t.g,e[2]=t.b);else{if(Be(e,t))return;i.uniform3fv(this.addr,t),ke(e,t)}}function ux(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z||e[3]!==t.w)&&(i.uniform4f(this.addr,t.x,t.y,t.z,t.w),e[0]=t.x,e[1]=t.y,e[2]=t.z,e[3]=t.w);else{if(Be(e,t))return;i.uniform4fv(this.addr,t),ke(e,t)}}function dx(i,t){let e=this.cache,n=t.elements;if(n===void 0){if(Be(e,t))return;i.uniformMatrix2fv(this.addr,!1,t),ke(e,t)}else{if(Be(e,n))return;md.set(n),i.uniformMatrix2fv(this.addr,!1,md),ke(e,n)}}function fx(i,t){let e=this.cache,n=t.elements;if(n===void 0){if(Be(e,t))return;i.uniformMatrix3fv(this.addr,!1,t),ke(e,t)}else{if(Be(e,n))return;pd.set(n),i.uniformMatrix3fv(this.addr,!1,pd),ke(e,n)}}function px(i,t){let e=this.cache,n=t.elements;if(n===void 0){if(Be(e,t))return;i.uniformMatrix4fv(this.addr,!1,t),ke(e,t)}else{if(Be(e,n))return;fd.set(n),i.uniformMatrix4fv(this.addr,!1,fd),ke(e,n)}}function mx(i,t){let e=this.cache;e[0]!==t&&(i.uniform1i(this.addr,t),e[0]=t)}function gx(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y)&&(i.uniform2i(this.addr,t.x,t.y),e[0]=t.x,e[1]=t.y);else{if(Be(e,t))return;i.uniform2iv(this.addr,t),ke(e,t)}}function xx(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z)&&(i.uniform3i(this.addr,t.x,t.y,t.z),e[0]=t.x,e[1]=t.y,e[2]=t.z);else{if(Be(e,t))return;i.uniform3iv(this.addr,t),ke(e,t)}}function _x(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z||e[3]!==t.w)&&(i.uniform4i(this.addr,t.x,t.y,t.z,t.w),e[0]=t.x,e[1]=t.y,e[2]=t.z,e[3]=t.w);else{if(Be(e,t))return;i.uniform4iv(this.addr,t),ke(e,t)}}function yx(i,t){let e=this.cache;e[0]!==t&&(i.uniform1ui(this.addr,t),e[0]=t)}function vx(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y)&&(i.uniform2ui(this.addr,t.x,t.y),e[0]=t.x,e[1]=t.y);else{if(Be(e,t))return;i.uniform2uiv(this.addr,t),ke(e,t)}}function Mx(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z)&&(i.uniform3ui(this.addr,t.x,t.y,t.z),e[0]=t.x,e[1]=t.y,e[2]=t.z);else{if(Be(e,t))return;i.uniform3uiv(this.addr,t),ke(e,t)}}function Sx(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z||e[3]!==t.w)&&(i.uniform4ui(this.addr,t.x,t.y,t.z,t.w),e[0]=t.x,e[1]=t.y,e[2]=t.z,e[3]=t.w);else{if(Be(e,t))return;i.uniform4uiv(this.addr,t),ke(e,t)}}function ml(i){return i.version===0&&(i.compareFunction=Nc,i.needsUpdate=!0),i}function bx(i,t,e){let n=this.cache,s=e.allocateTextureUnit();n[0]!==s&&(i.uniform1i(this.addr,s),n[0]=s);let r;this.type===i.SAMPLER_2D_SHADOW?r=ml(Dd):r=Ld,e.setTexture2D(t||r,s)}function wx(i,t,e){let n=this.cache,s=e.allocateTextureUnit();n[0]!==s&&(i.uniform1i(this.addr,s),n[0]=s),e.setTexture3D(t||Fd,s)}function Ex(i,t,e){let n=this.cache,s=e.allocateTextureUnit();n[0]!==s&&(i.uniform1i(this.addr,s),n[0]=s);let r;this.type===i.SAMPLER_CUBE_SHADOW?r=ml(Nd):r=Od,e.setTextureCube(t||r,s)}function Tx(i,t,e){let n=this.cache,s=e.allocateTextureUnit();n[0]!==s&&(i.uniform1i(this.addr,s),n[0]=s),e.setTexture2DArray(t||Ud,s)}function Ax(i){switch(i){case 5126:return lx;case 35664:return cx;case 35665:return hx;case 35666:return ux;case 35674:return dx;case 35675:return fx;case 35676:return px;case 5124:case 35670:return mx;case 35667:case 35671:return gx;case 35668:case 35672:return xx;case 35669:case 35673:return _x;case 5125:return yx;case 36294:return vx;case 36295:return Mx;case 36296:return Sx;case 35678:case 36198:case 36298:case 36306:case 35682:return bx;case 35679:case 36299:case 36307:return wx;case 35680:case 36300:case 36308:case 36293:return Ex;case 36289:case 36303:case 36311:case 36292:return Tx}}function Rx(i,t){i.uniform1fv(this.addr,t)}function Cx(i,t){let e=ir(t,this.size,2);i.uniform2fv(this.addr,e)}function Ix(i,t){let e=ir(t,this.size,3);i.uniform3fv(this.addr,e)}function Px(i,t){let e=ir(t,this.size,4);i.uniform4fv(this.addr,e)}function Lx(i,t){let e=ir(t,this.size,4);i.uniformMatrix2fv(this.addr,!1,e)}function Dx(i,t){let e=ir(t,this.size,9);i.uniformMatrix3fv(this.addr,!1,e)}function Nx(i,t){let e=ir(t,this.size,16);i.uniformMatrix4fv(this.addr,!1,e)}function Ux(i,t){i.uniform1iv(this.addr,t)}function Fx(i,t){i.uniform2iv(this.addr,t)}function Ox(i,t){i.uniform3iv(this.addr,t)}function Bx(i,t){i.uniform4iv(this.addr,t)}function kx(i,t){i.uniform1uiv(this.addr,t)}function zx(i,t){i.uniform2uiv(this.addr,t)}function Hx(i,t){i.uniform3uiv(this.addr,t)}function Gx(i,t){i.uniform4uiv(this.addr,t)}function Vx(i,t,e){let n=this.cache,s=t.length,r=pl(e,s);Be(n,r)||(i.uniform1iv(this.addr,r),ke(n,r));let a;this.type===i.SAMPLER_2D_SHADOW?a=ml(Dd):a=Ld;for(let o=0;o!==s;++o)e.setTexture2D(t[o]||a,r[o])}function Wx(i,t,e){let n=this.cache,s=t.length,r=pl(e,s);Be(n,r)||(i.uniform1iv(this.addr,r),ke(n,r));for(let a=0;a!==s;++a)e.setTexture3D(t[a]||Fd,r[a])}function Xx(i,t,e){let n=this.cache,s=t.length,r=pl(e,s);Be(n,r)||(i.uniform1iv(this.addr,r),ke(n,r));let a;this.type===i.SAMPLER_CUBE_SHADOW?a=ml(Nd):a=Od;for(let o=0;o!==s;++o)e.setTextureCube(t[o]||a,r[o])}function qx(i,t,e){let n=this.cache,s=t.length,r=pl(e,s);Be(n,r)||(i.uniform1iv(this.addr,r),ke(n,r));for(let a=0;a!==s;++a)e.setTexture2DArray(t[a]||Ud,r[a])}function Yx(i){switch(i){case 5126:return Rx;case 35664:return Cx;case 35665:return Ix;case 35666:return Px;case 35674:return Lx;case 35675:return Dx;case 35676:return Nx;case 5124:case 35670:return Ux;case 35667:case 35671:return Fx;case 35668:case 35672:return Ox;case 35669:case 35673:return Bx;case 5125:return kx;case 36294:return zx;case 36295:return Hx;case 36296:return Gx;case 35678:case 36198:case 36298:case 36306:case 35682:return Vx;case 35679:case 36299:case 36307:return Wx;case 35680:case 36300:case 36308:case 36293:return Xx;case 36289:case 36303:case 36311:case 36292:return qx}}var Kc=class{constructor(t,e,n){this.id=t,this.addr=n,this.cache=[],this.type=e.type,this.setValue=Ax(e.type)}},jc=class{constructor(t,e,n){this.id=t,this.addr=n,this.cache=[],this.type=e.type,this.size=e.size,this.setValue=Yx(e.type)}},Qc=class{constructor(t){this.id=t,this.seq=[],this.map={}}setValue(t,e,n){let s=this.seq;for(let r=0,a=s.length;r!==a;++r){let o=s[r];o.setValue(t,e[o.id],n)}}},Zc=/(\w+)(\])?(\[|\.)?/g;function gd(i,t){i.seq.push(t),i.map[t.id]=t}function $x(i,t,e){let n=i.name,s=n.length;for(Zc.lastIndex=0;;){let r=Zc.exec(n),a=Zc.lastIndex,o=r[1],l=r[2]==="]",c=r[3];if(l&&(o=o|0),c===void 0||c==="["&&a+2===s){gd(e,c===void 0?new Kc(o,i,t):new jc(o,i,t));break}else{let d=e.map[o];d===void 0&&(d=new Qc(o),gd(e,d)),e=d}}}var er=class{constructor(t,e){this.seq=[],this.map={};let n=t.getProgramParameter(e,t.ACTIVE_UNIFORMS);for(let a=0;a<n;++a){let o=t.getActiveUniform(e,a),l=t.getUniformLocation(e,o.name);$x(o,l,this)}let s=[],r=[];for(let a of this.seq)a.type===t.SAMPLER_2D_SHADOW||a.type===t.SAMPLER_CUBE_SHADOW||a.type===t.SAMPLER_2D_ARRAY_SHADOW?s.push(a):r.push(a);s.length>0&&(this.seq=s.concat(r))}setValue(t,e,n,s){let r=this.map[e];r!==void 0&&r.setValue(t,n,s)}setOptional(t,e,n){let s=e[n];s!==void 0&&this.setValue(t,n,s)}static upload(t,e,n,s){for(let r=0,a=e.length;r!==a;++r){let o=e[r],l=n[o.id];l.needsUpdate!==!1&&o.setValue(t,l.value,s)}}static seqWithValue(t,e){let n=[];for(let s=0,r=t.length;s!==r;++s){let a=t[s];a.id in e&&n.push(a)}return n}};function xd(i,t,e){let n=i.createShader(t);return i.shaderSource(n,e),i.compileShader(n),n}var Zx=37297,Jx=0;function Kx(i,t){let e=i.split(`
`),n=[],s=Math.max(t-6,0),r=Math.min(t+6,e.length);for(let a=s;a<r;a++){let o=a+1;n.push(`${o===t?">":" "} ${o}: ${e[a]}`)}return n.join(`
`)}var _d=new Yt;function jx(i){ie._getMatrix(_d,ie.workingColorSpace,i);let t=`mat3( ${_d.elements.map(e=>e.toFixed(4))} )`;switch(ie.getTransfer(i)){case Tr:return[t,"LinearTransferOETF"];case ue:return[t,"sRGBTransferOETF"];default:return Ht("WebGLProgram: Unsupported color space: ",i),[t,"LinearTransferOETF"]}}function yd(i,t,e){let n=i.getShaderParameter(t,i.COMPILE_STATUS),r=(i.getShaderInfoLog(t)||"").trim();if(n&&r==="")return"";let a=/ERROR: 0:(\d+)/.exec(r);if(a){let o=parseInt(a[1]);return e.toUpperCase()+`

`+r+`

`+Kx(i.getShaderSource(t),o)}else return r}function Qx(i,t){let e=jx(t);return[`vec4 ${i}( vec4 value ) {`,`	return ${e[1]}( vec4( ${e[0]} * value.rgb, value.a ) );`,"}"].join(`
`)}var t_={[yc]:"Linear",[vc]:"Reinhard",[Mc]:"Cineon",[fs]:"ACESFilmic",[bc]:"AgX",[wc]:"Neutral",[Sc]:"Custom"};function e_(i,t){let e=t_[t];return e===void 0?(Ht("WebGLProgram: Unsupported toneMapping:",t),"vec3 "+i+"( vec3 color ) { return LinearToneMapping( color ); }"):"vec3 "+i+"( vec3 color ) { return "+e+"ToneMapping( color ); }"}var dl=new O;function n_(){ie.getLuminanceCoefficients(dl);let i=dl.x.toFixed(4),t=dl.y.toFixed(4),e=dl.z.toFixed(4);return["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${i}, ${t}, ${e} );`,"	return dot( weights, rgb );","}"].join(`
`)}function i_(i){return[i.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",i.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter(Qr).join(`
`)}function s_(i){let t=[];for(let e in i){let n=i[e];n!==!1&&t.push("#define "+e+" "+n)}return t.join(`
`)}function r_(i,t){let e={},n=i.getProgramParameter(t,i.ACTIVE_ATTRIBUTES);for(let s=0;s<n;s++){let r=i.getActiveAttrib(t,s),a=r.name,o=1;r.type===i.FLOAT_MAT2&&(o=2),r.type===i.FLOAT_MAT3&&(o=3),r.type===i.FLOAT_MAT4&&(o=4),e[a]={type:r.type,location:i.getAttribLocation(t,a),locationSize:o}}return e}function Qr(i){return i!==""}function vd(i,t){let e=t.numSpotLightShadows+t.numSpotLightMaps-t.numSpotLightShadowsWithMaps;return i.replace(/NUM_SUN_LIGHTS/g,t.numSunLights).replace(/NUM_DIR_LIGHTS/g,t.numDirLights).replace(/NUM_SPOT_LIGHTS/g,t.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,t.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,e).replace(/NUM_RECT_AREA_LIGHTS/g,t.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,t.numPointLights).replace(/NUM_HEMI_LIGHTS/g,t.numHemiLights).replace(/NUM_SUN_LIGHT_SHADOWS/g,t.numSunLightShadows).replace(/NUM_DIR_LIGHT_SHADOWS/g,t.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,t.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,t.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,t.numPointLightShadows).replace(/NUM_LIGHT_PROBE_GRIDS/g,t.numLightProbeGrids)}function Md(i,t){return i.replace(/NUM_CLIPPING_PLANES/g,t.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,t.numClippingPlanes-t.numClipIntersection)}var a_=/^[ \t]*#include +<([\w\d./]+)>/gm;function th(i){return i.replace(a_,o_)}function o_(i,t){let e=te[t];if(e===void 0)throw new Error("THREE.WebGLProgram: Can not resolve #include <"+t+">");return th(e)}var l_=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function Sd(i){return i.replace(l_,c_)}function c_(i,t,e,n){let s="";for(let r=parseInt(t);r<parseInt(e);r++)s+=n.replace(/\[\s*i\s*\]/g,"[ "+r+" ]").replace(/UNROLLED_LOOP_INDEX/g,r);return s}function bd(i){let t=`precision ${i.precision} float;
	precision ${i.precision} int;
	precision ${i.precision} sampler2D;
	precision ${i.precision} samplerCube;
	precision ${i.precision} sampler3D;
	precision ${i.precision} sampler2DArray;
	precision ${i.precision} sampler2DShadow;
	precision ${i.precision} samplerCubeShadow;
	precision ${i.precision} sampler2DArrayShadow;
	precision ${i.precision} isampler2D;
	precision ${i.precision} isampler3D;
	precision ${i.precision} isamplerCube;
	precision ${i.precision} isampler2DArray;
	precision ${i.precision} usampler2D;
	precision ${i.precision} usampler3D;
	precision ${i.precision} usamplerCube;
	precision ${i.precision} usampler2DArray;
	`;return i.precision==="highp"?t+=`
#define HIGH_PRECISION`:i.precision==="mediump"?t+=`
#define MEDIUM_PRECISION`:i.precision==="lowp"&&(t+=`
#define LOW_PRECISION`),t}var h_={[hs]:"SHADOWMAP_TYPE_PCF",[Js]:"SHADOWMAP_TYPE_VSM"};function u_(i){return h_[i.shadowMapType]||"SHADOWMAP_TYPE_BASIC"}var d_={[js]:"ENVMAP_MODE_REFRACTION"};function f_(i){return i.envMap===!1?"ENVMAP_MODE_REFLECTION":d_[i.envMapMode]||"ENVMAP_MODE_REFLECTION"}var p_={[_c]:"ENVMAP_BLENDING_MULTIPLY",[ku]:"ENVMAP_BLENDING_MIX",[zu]:"ENVMAP_BLENDING_ADD"};function m_(i){return i.envMap===!1?"ENVMAP_BLENDING_NONE":p_[i.combine]||"ENVMAP_BLENDING_NONE"}function g_(i,t,e,n){let s=i.getContext(),r=e.defines,a=e.vertexShader,o=e.fragmentShader,l=u_(e),c=e.envMapPMREM===!0?"ENVMAP_TYPE_PMREM":"ENVMAP_TYPE_CUBE",h=f_(e),d=m_(e),u=i_(e),f=s_(r),m=s.createProgram(),_,p,g=e.glslVersion?"#version "+e.glslVersion+`
`:"";e.isRawShaderMaterial?(_=["#define SHADER_TYPE "+e.shaderType,"#define SHADER_NAME "+e.shaderName,f].filter(Qr).join(`
`),_.length>0&&(_+=`
`),p=["#define SHADER_TYPE "+e.shaderType,"#define SHADER_NAME "+e.shaderName,f].filter(Qr).join(`
`),p.length>0&&(p+=`
`)):(_=[bd(e),"#define SHADER_TYPE "+e.shaderType,"#define SHADER_NAME "+e.shaderName,f,e.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",e.batching?"#define USE_BATCHING":"",e.batchingColor?"#define USE_BATCHING_COLOR":"",e.instancing?"#define USE_INSTANCING":"",e.instancingColor?"#define USE_INSTANCING_COLOR":"",e.instancingMorph?"#define USE_INSTANCING_MORPH":"",e.useFog&&e.fog?"#define USE_FOG":"",e.useFog&&e.fogExp2?"#define FOG_EXP2":"",e.map?"#define USE_MAP":"",e.envMap?"#define USE_ENVMAP":"",e.envMap?"#define "+h:"",e.lightMap?"#define USE_LIGHTMAP":"",e.aoMap?"#define USE_AOMAP":"",e.bumpMap?"#define USE_BUMPMAP":"",e.normalMap?"#define USE_NORMALMAP":"",e.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",e.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",e.displacementMap?"#define USE_DISPLACEMENTMAP":"",e.emissiveMap?"#define USE_EMISSIVEMAP":"",e.anisotropy?"#define USE_ANISOTROPY":"",e.anisotropyMap?"#define USE_ANISOTROPYMAP":"",e.clearcoatMap?"#define USE_CLEARCOATMAP":"",e.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",e.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",e.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",e.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",e.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",e.specularMap?"#define USE_SPECULARMAP":"",e.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",e.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",e.roughnessMap?"#define USE_ROUGHNESSMAP":"",e.metalnessMap?"#define USE_METALNESSMAP":"",e.alphaMap?"#define USE_ALPHAMAP":"",e.alphaHash?"#define USE_ALPHAHASH":"",e.transmission?"#define USE_TRANSMISSION":"",e.transmissionMap?"#define USE_TRANSMISSIONMAP":"",e.thicknessMap?"#define USE_THICKNESSMAP":"",e.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",e.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",e.mapUv?"#define MAP_UV "+e.mapUv:"",e.alphaMapUv?"#define ALPHAMAP_UV "+e.alphaMapUv:"",e.lightMapUv?"#define LIGHTMAP_UV "+e.lightMapUv:"",e.aoMapUv?"#define AOMAP_UV "+e.aoMapUv:"",e.emissiveMapUv?"#define EMISSIVEMAP_UV "+e.emissiveMapUv:"",e.bumpMapUv?"#define BUMPMAP_UV "+e.bumpMapUv:"",e.normalMapUv?"#define NORMALMAP_UV "+e.normalMapUv:"",e.displacementMapUv?"#define DISPLACEMENTMAP_UV "+e.displacementMapUv:"",e.metalnessMapUv?"#define METALNESSMAP_UV "+e.metalnessMapUv:"",e.roughnessMapUv?"#define ROUGHNESSMAP_UV "+e.roughnessMapUv:"",e.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+e.anisotropyMapUv:"",e.clearcoatMapUv?"#define CLEARCOATMAP_UV "+e.clearcoatMapUv:"",e.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+e.clearcoatNormalMapUv:"",e.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+e.clearcoatRoughnessMapUv:"",e.diffuseRoughnessMapUv?"#define DIFFUSE_ROUGHNESSMAP_UV "+e.diffuseRoughnessMapUv:"",e.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+e.iridescenceMapUv:"",e.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+e.iridescenceThicknessMapUv:"",e.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+e.sheenColorMapUv:"",e.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+e.sheenRoughnessMapUv:"",e.specularMapUv?"#define SPECULARMAP_UV "+e.specularMapUv:"",e.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+e.specularColorMapUv:"",e.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+e.specularIntensityMapUv:"",e.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+e.transmissionMapUv:"",e.thicknessMapUv?"#define THICKNESSMAP_UV "+e.thicknessMapUv:"",e.vertexTangents&&e.flatShading===!1?"#define USE_TANGENT":"",e.vertexNormals?"#define HAS_NORMAL":"",e.vertexColors?"#define USE_COLOR":"",e.vertexAlphas?"#define USE_COLOR_ALPHA":"",e.vertexUv1s?"#define USE_UV1":"",e.vertexUv2s?"#define USE_UV2":"",e.vertexUv3s?"#define USE_UV3":"",e.pointsUvs?"#define USE_POINTS_UV":"",e.flatShading?"#define FLAT_SHADED":"",e.skinning?"#define USE_SKINNING":"",e.morphTargets?"#define USE_MORPHTARGETS":"",e.morphNormals&&e.flatShading===!1?"#define USE_MORPHNORMALS":"",e.morphColors?"#define USE_MORPHCOLORS":"",e.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+e.morphTextureStride:"",e.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+e.morphTargetsCount:"",e.doubleSided?"#define DOUBLE_SIDED":"",e.flipSided?"#define FLIP_SIDED":"",e.shadowMapEnabled?"#define USE_SHADOWMAP":"",e.shadowMapEnabled?"#define "+l:"",e.sizeAttenuation?"#define USE_SIZEATTENUATION":"",e.numLightProbes>0?"#define USE_LIGHT_PROBES":"",e.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",e.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter(Qr).join(`
`),p=[bd(e),"#define SHADER_TYPE "+e.shaderType,"#define SHADER_NAME "+e.shaderName,f,e.useFog&&e.fog?"#define USE_FOG":"",e.useFog&&e.fogExp2?"#define FOG_EXP2":"",e.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",e.map?"#define USE_MAP":"",e.matcap?"#define USE_MATCAP":"",e.envMap?"#define USE_ENVMAP":"",e.envMap?"#define "+c:"",e.envMap?"#define "+h:"",e.envMap?"#define "+d:"",e.envMapPMREM?"#define ENVMAP_MAX_LOD "+e.envMapMaxLod+".0":"",e.envMapPMREM?"#define ENVMAP_SIZE "+e.envMapSize+".0":"",e.lightMap?"#define USE_LIGHTMAP":"",e.aoMap?"#define USE_AOMAP":"",e.bumpMap?"#define USE_BUMPMAP":"",e.normalMap?"#define USE_NORMALMAP":"",e.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",e.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",e.packedNormalMap?"#define USE_PACKED_NORMALMAP":"",e.emissiveMap?"#define USE_EMISSIVEMAP":"",e.anisotropy?"#define USE_ANISOTROPY":"",e.anisotropyMap?"#define USE_ANISOTROPYMAP":"",e.clearcoat?"#define USE_CLEARCOAT":"",e.clearcoatMap?"#define USE_CLEARCOATMAP":"",e.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",e.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",e.diffuseRoughness?"#define USE_DIFFUSE_ROUGHNESS":"",e.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",e.dispersion?"#define USE_DISPERSION":"",e.retroreflection?"#define USE_RETROREFLECTION":"",e.iridescence?"#define USE_IRIDESCENCE":"",e.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",e.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",e.specularMap?"#define USE_SPECULARMAP":"",e.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",e.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",e.roughnessMap?"#define USE_ROUGHNESSMAP":"",e.metalnessMap?"#define USE_METALNESSMAP":"",e.alphaMap?"#define USE_ALPHAMAP":"",e.alphaTest?"#define USE_ALPHATEST":"",e.alphaHash?"#define USE_ALPHAHASH":"",e.sheen?"#define USE_SHEEN":"",e.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",e.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",e.transmission?"#define USE_TRANSMISSION":"",e.transmissionMap?"#define USE_TRANSMISSIONMAP":"",e.thicknessMap?"#define USE_THICKNESSMAP":"",e.vertexTangents&&e.flatShading===!1?"#define USE_TANGENT":"",e.vertexColors||e.instancingColor?"#define USE_COLOR":"",e.vertexAlphas||e.batchingColor?"#define USE_COLOR_ALPHA":"",e.vertexUv1s?"#define USE_UV1":"",e.vertexUv2s?"#define USE_UV2":"",e.vertexUv3s?"#define USE_UV3":"",e.pointsUvs?"#define USE_POINTS_UV":"",e.gradientMap?"#define USE_GRADIENTMAP":"",e.flatShading?"#define FLAT_SHADED":"",e.doubleSided?"#define DOUBLE_SIDED":"",e.flipSided?"#define FLIP_SIDED":"",e.shadowMapEnabled?"#define USE_SHADOWMAP":"",e.shadowMapEnabled?"#define "+l:"",e.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",e.numLightProbes>0?"#define USE_LIGHT_PROBES":"",e.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",e.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",e.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",e.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",e.toneMapping!==ai?"#define TONE_MAPPING":"",e.toneMapping!==ai?te.tonemapping_pars_fragment:"",e.toneMapping!==ai?e_("toneMapping",e.toneMapping):"",e.dithering?"#define DITHERING":"",e.opaque?"#define OPAQUE":"",te.colorspace_pars_fragment,Qx("linearToOutputTexel",e.outputColorSpace),n_(),e.useDepthPacking?"#define DEPTH_PACKING "+e.depthPacking:"",`
`].filter(Qr).join(`
`)),a=th(a),a=vd(a,e),a=Md(a,e),o=th(o),o=vd(o,e),o=Md(o,e),a=Sd(a),o=Sd(o),e.isRawShaderMaterial!==!0&&(g=`#version 300 es
`,_=[u,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+_,p=["#define varying in",e.glslVersion===Uc?"":"layout(location = 0) out highp vec4 pc_fragColor;",e.glslVersion===Uc?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+p);let y=g+_+a,T=g+p+o,M=xd(s,s.VERTEX_SHADER,y),w=xd(s,s.FRAGMENT_SHADER,T);s.attachShader(m,M),s.attachShader(m,w),e.index0AttributeName!==void 0?s.bindAttribLocation(m,0,e.index0AttributeName):e.hasPositionAttribute===!0&&s.bindAttribLocation(m,0,"position"),s.linkProgram(m);function E(C){if(i.debug.checkShaderErrors){let D=s.getProgramInfoLog(m)||"",N=s.getShaderInfoLog(M)||"",V=s.getShaderInfoLog(w)||"",L=D.trim(),X=N.trim(),Z=V.trim(),W=!0,at=!0;if(s.getProgramParameter(m,s.LINK_STATUS)===!1)if(W=!1,typeof i.debug.onShaderError=="function")i.debug.onShaderError(s,m,M,w);else{let $=yd(s,M,"vertex"),et=yd(s,w,"fragment");Wt("WebGLProgram: Shader Error "+s.getError()+" - VALIDATE_STATUS "+s.getProgramParameter(m,s.VALIDATE_STATUS)+`

Material Name: `+C.name+`
Material Type: `+C.type+`

Program Info Log: `+L+`
`+$+`
`+et)}else L!==""?Ht("WebGLProgram: Program Info Log:",L):(X===""||Z==="")&&(at=!1);at&&(C.diagnostics={runnable:W,programLog:L,vertexShader:{log:X,prefix:_},fragmentShader:{log:Z,prefix:p}})}s.deleteShader(M),s.deleteShader(w),x=new er(s,m),b=r_(s,m)}let x;this.getUniforms=function(){return x===void 0&&E(this),x};let b;this.getAttributes=function(){return b===void 0&&E(this),b};let P=e.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return P===!1&&(P=s.getProgramParameter(m,Zx)),P},this.destroy=function(){n.releaseStatesOfProgram(this),s.deleteProgram(m),this.program=void 0},this.type=e.shaderType,this.name=e.shaderName,this.id=Jx++,this.cacheKey=t,this.usedTimes=1,this.program=m,this.vertexShader=M,this.fragmentShader=w,this}var x_=0,eh=class{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(t,e,n){let s=this._getShaderCacheForMaterial(t);return s.has(e)===!1&&(s.add(e),e.usedTimes++),s.has(n)===!1&&(s.add(n),n.usedTimes++),this}remove(t){let e=this.materialCache.get(t);for(let n of e)n.usedTimes--,n.usedTimes===0&&this.shaderCache.delete(n.code);return this.materialCache.delete(t),this}getVertexShaderStage(t){return this._getShaderStage(t.vertexShader)}getFragmentShaderStage(t){return this._getShaderStage(t.fragmentShader)}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(t){let e=this.materialCache,n=e.get(t);return n===void 0&&(n=new Set,e.set(t,n)),n}_getShaderStage(t){let e=this.shaderCache,n=e.get(t);return n===void 0&&(n=new nh(t),e.set(t,n)),n}},nh=class{constructor(t){this.id=x_++,this.code=t,this.usedTimes=0}};function __(i){return i===Yi||i===Jr||i===Kr}function y_(i,t,e,n,s,r){let a=new Vs,o=new eh,l=new Set,c=[],h=new Map,d=n.logarithmicDepthBuffer,u={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distance",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function f(x){return l.add(x),x===0?"uv":`uv${x}`}function m(x,b,P,C,D,N){let V=C.fog,L=D.geometry,X=x.isMeshStandardMaterial||x.isMeshLambertMaterial||x.isMeshPhongMaterial?C.environment:null,Z=x.isMeshStandardMaterial||x.isMeshLambertMaterial&&!x.envMap||x.isMeshPhongMaterial&&!x.envMap,W=t.get(x.envMap||X,Z),at=u[x.type],$=n.precision;x.precision!==null&&($=n.getMaxPrecision(x.precision),$!==x.precision&&Ht("WebGLProgram.getParameters:",x.precision,"not supported, using",$,"instead."));let et=L.morphAttributes.position||L.morphAttributes.normal||L.morphAttributes.color,rt=et!==void 0?et.length:0,Ct=0;L.morphAttributes.position!==void 0&&(Ct=1),L.morphAttributes.normal!==void 0&&(Ct=2),L.morphAttributes.color!==void 0&&(Ct=3);let Vt,R,F,Y;if(at){let bt=li[at];Vt=bt.vertexShader,R=bt.fragmentShader}else{Vt=x.vertexShader,R=x.fragmentShader;let bt=o.getVertexShaderStage(x),de=o.getFragmentShaderStage(x);o.update(x,bt,de),F=bt.id,Y=de.id}let nt=i.getRenderTarget(),K=i.state.buffers.depth.getReversed(),ut=D.isInstancedMesh===!0,Bt=D.isBatchedMesh===!0,yt=!!x.map,Ft=!!x.matcap,re=!!W,zt=re&&W.isPMREMTexture===!0,Ce=!!x.aoMap,Se=!!x.lightMap,tn=!!x.bumpMap&&x.wireframe===!1,_e=!!x.normalMap,$e=!!x.displacementMap,Re=!!x.emissiveMap,Pn=!!x.metalnessMap,Ln=!!x.roughnessMap,Dn=x.anisotropy>0,B=x.clearcoat>0,Nn=x.diffuseRoughness>0,be=x.dispersion>0,we=x.retroreflectivity>0,St=x.iridescence>0,Oe=x.sheen>0,kt=x.transmission>0,$t=Dn&&!!x.anisotropyMap,A=B&&!!x.clearcoatMap,v=B&&!!x.clearcoatNormalMap,H=B&&!!x.clearcoatRoughnessMap,lt=Nn&&!!x.diffuseRoughnessMap,it=St&&!!x.iridescenceMap,pt=St&&!!x.iridescenceThicknessMap,vt=Oe&&!!x.sheenColorMap,j=Oe&&!!x.sheenRoughnessMap,Q=!!x.specularMap,gt=!!x.specularColorMap,I=!!x.specularIntensityMap,tt=kt&&!!x.transmissionMap,J=kt&&!!x.thicknessMap,xt=!!x.gradientMap,ft=!!x.alphaMap,mt=x.alphaTest>0,Nt=!!x.alphaHash,Qt=!!x.extensions,ht=ai;x.toneMapped&&(nt===null||nt.isXRRenderTarget===!0)&&(ht=i.toneMapping);let Ot=zt?W.isCompressedCubeTexture?W.image[0].mipmaps:W.mipmaps:null,jt={shaderID:at,shaderType:x.type,shaderName:x.name,vertexShader:Vt,fragmentShader:R,defines:x.defines,customVertexShaderID:F,customFragmentShaderID:Y,isRawShaderMaterial:x.isRawShaderMaterial===!0,glslVersion:x.glslVersion,precision:$,batching:Bt,batchingColor:Bt&&D._colorsTexture!==null,instancing:ut,instancingColor:ut&&D.instanceColor!==null,instancingMorph:ut&&D.morphTexture!==null,outputColorSpace:nt===null?i.outputColorSpace:nt.isXRRenderTarget===!0?nt.texture.colorSpace:ie.workingColorSpace,alphaToCoverage:!!x.alphaToCoverage,map:yt,matcap:Ft,envMap:re,envMapMode:re&&W.mapping,envMapPMREM:zt,envMapMaxLod:zt?Ot.length-1:null,envMapSize:zt?Ot[0].width:null,aoMap:Ce,lightMap:Se,bumpMap:tn,normalMap:_e,displacementMap:$e,emissiveMap:Re,normalMapObjectSpace:_e&&x.normalMapType===Vu,normalMapTangentSpace:_e&&x.normalMapType===cl,packedNormalMap:_e&&x.normalMapType===cl&&__(x.normalMap.format),metalnessMap:Pn,roughnessMap:Ln,anisotropy:Dn,anisotropyMap:$t,clearcoat:B,clearcoatMap:A,clearcoatNormalMap:v,clearcoatRoughnessMap:H,diffuseRoughness:Nn,diffuseRoughnessMap:lt,dispersion:be,retroreflection:we,iridescence:St,iridescenceMap:it,iridescenceThicknessMap:pt,sheen:Oe,sheenColorMap:vt,sheenRoughnessMap:j,specularMap:Q,specularColorMap:gt,specularIntensityMap:I,transmission:kt,transmissionMap:tt,thicknessMap:J,gradientMap:xt,opaque:x.transparent===!1&&x.blending===Ks&&x.alphaToCoverage===!1,alphaMap:ft,alphaTest:mt,alphaHash:Nt,combine:x.combine,mapUv:yt&&f(x.map.channel),aoMapUv:Ce&&f(x.aoMap.channel),lightMapUv:Se&&f(x.lightMap.channel),bumpMapUv:tn&&f(x.bumpMap.channel),normalMapUv:_e&&f(x.normalMap.channel),displacementMapUv:$e&&f(x.displacementMap.channel),emissiveMapUv:Re&&f(x.emissiveMap.channel),metalnessMapUv:Pn&&f(x.metalnessMap.channel),roughnessMapUv:Ln&&f(x.roughnessMap.channel),anisotropyMapUv:$t&&f(x.anisotropyMap.channel),clearcoatMapUv:A&&f(x.clearcoatMap.channel),clearcoatNormalMapUv:v&&f(x.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:H&&f(x.clearcoatRoughnessMap.channel),diffuseRoughnessMapUv:lt&&f(x.diffuseRoughnessMap.channel),iridescenceMapUv:it&&f(x.iridescenceMap.channel),iridescenceThicknessMapUv:pt&&f(x.iridescenceThicknessMap.channel),sheenColorMapUv:vt&&f(x.sheenColorMap.channel),sheenRoughnessMapUv:j&&f(x.sheenRoughnessMap.channel),specularMapUv:Q&&f(x.specularMap.channel),specularColorMapUv:gt&&f(x.specularColorMap.channel),specularIntensityMapUv:I&&f(x.specularIntensityMap.channel),transmissionMapUv:tt&&f(x.transmissionMap.channel),thicknessMapUv:J&&f(x.thicknessMap.channel),alphaMapUv:ft&&f(x.alphaMap.channel),vertexTangents:!!L.attributes.tangent&&(_e||Dn),vertexNormals:!!L.attributes.normal,vertexColors:x.vertexColors,vertexAlphas:x.vertexColors===!0&&!!L.attributes.color&&L.attributes.color.itemSize===4,pointsUvs:D.isPoints===!0&&!!L.attributes.uv&&(yt||ft),fog:!!V,useFog:x.fog===!0,fogExp2:!!V&&V.isFogExp2,flatShading:x.wireframe===!1&&(x.flatShading===!0||L.attributes.normal===void 0&&_e===!1&&(x.isMeshLambertMaterial||x.isMeshPhongMaterial||x.isMeshStandardMaterial||x.isMeshPhysicalMaterial)),sizeAttenuation:x.sizeAttenuation===!0,logarithmicDepthBuffer:d,reversedDepthBuffer:K,skinning:D.isSkinnedMesh===!0,hasPositionAttribute:L.attributes.position!==void 0,morphTargets:L.morphAttributes.position!==void 0,morphNormals:L.morphAttributes.normal!==void 0,morphColors:L.morphAttributes.color!==void 0,morphTargetsCount:rt,morphTextureStride:Ct,numSunLights:b.sun.length,numDirLights:b.directional.length,numPointLights:b.point.length,numSpotLights:b.spot.length,numSpotLightMaps:b.spotLightMap.length,numRectAreaLights:b.rectArea.length,numHemiLights:b.hemi.length,numSunLightShadows:b.sunShadowMap.length,numDirLightShadows:b.directionalShadowMap.length,numPointLightShadows:b.pointShadowMap.length,numSpotLightShadows:b.spotShadowMap.length,numSpotLightShadowsWithMaps:b.numSpotLightShadowsWithMaps,numLightProbes:b.numLightProbes,numLightProbeGrids:N.filter(bt=>bt.texture!==null).length,numClippingPlanes:r.numPlanes,numClipIntersection:r.numIntersection,dithering:x.dithering,shadowMapEnabled:i.shadowMap.enabled&&P.length>0,shadowMapType:i.shadowMap.type,toneMapping:ht,decodeVideoTexture:yt&&x.map.isVideoTexture===!0&&ie.getTransfer(x.map.colorSpace)===ue,decodeVideoTextureEmissive:Re&&x.emissiveMap.isVideoTexture===!0&&ie.getTransfer(x.emissiveMap.colorSpace)===ue,premultipliedAlpha:x.premultipliedAlpha,doubleSided:x.side===xn,flipSided:x.side===fn,useDepthPacking:x.depthPacking>=0,depthPacking:x.depthPacking||0,index0AttributeName:x.index0AttributeName,extensionClipCullDistance:Qt&&x.extensions.clipCullDistance===!0&&e.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(Qt&&x.extensions.multiDraw===!0||Bt)&&e.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:e.has("KHR_parallel_shader_compile"),customProgramCacheKey:x.customProgramCacheKey()};return jt.vertexUv1s=l.has(1),jt.vertexUv2s=l.has(2),jt.vertexUv3s=l.has(3),l.clear(),jt}function _(x){let b=[];if(x.shaderID?b.push(x.shaderID):(b.push(x.customVertexShaderID),b.push(x.customFragmentShaderID)),x.defines!==void 0)for(let P in x.defines)b.push(P),b.push(x.defines[P]);return x.isRawShaderMaterial===!1&&(p(b,x),g(b,x),b.push(i.outputColorSpace)),b.push(x.customProgramCacheKey),b.join()}function p(x,b){x.push(b.precision),x.push(b.outputColorSpace),x.push(b.envMapMode),x.push(b.envMapPMREM),x.push(b.envMapMaxLod),x.push(b.envMapSize),x.push(b.mapUv),x.push(b.alphaMapUv),x.push(b.lightMapUv),x.push(b.aoMapUv),x.push(b.bumpMapUv),x.push(b.normalMapUv),x.push(b.displacementMapUv),x.push(b.emissiveMapUv),x.push(b.metalnessMapUv),x.push(b.roughnessMapUv),x.push(b.anisotropyMapUv),x.push(b.clearcoatMapUv),x.push(b.clearcoatNormalMapUv),x.push(b.clearcoatRoughnessMapUv),x.push(b.diffuseRoughnessMapUv),x.push(b.iridescenceMapUv),x.push(b.iridescenceThicknessMapUv),x.push(b.sheenColorMapUv),x.push(b.sheenRoughnessMapUv),x.push(b.specularMapUv),x.push(b.specularColorMapUv),x.push(b.specularIntensityMapUv),x.push(b.transmissionMapUv),x.push(b.thicknessMapUv),x.push(b.combine),x.push(b.fogExp2),x.push(b.sizeAttenuation),x.push(b.morphTargetsCount),x.push(b.numSunLights),x.push(b.numDirLights),x.push(b.numPointLights),x.push(b.numSpotLights),x.push(b.numSpotLightMaps),x.push(b.numHemiLights),x.push(b.numRectAreaLights),x.push(b.numSunLightShadows),x.push(b.numDirLightShadows),x.push(b.numPointLightShadows),x.push(b.numSpotLightShadows),x.push(b.numSpotLightShadowsWithMaps),x.push(b.numLightProbes),x.push(b.numLightProbeGrids),x.push(b.shadowMapType),x.push(b.toneMapping),x.push(b.numClippingPlanes),x.push(b.numClipIntersection),x.push(b.depthPacking)}function g(x,b){a.disableAll(),b.instancing&&a.enable(0),b.instancingColor&&a.enable(1),b.instancingMorph&&a.enable(2),b.matcap&&a.enable(3),b.envMap&&a.enable(4),b.normalMapObjectSpace&&a.enable(5),b.normalMapTangentSpace&&a.enable(6),b.clearcoat&&a.enable(7),b.iridescence&&a.enable(8),b.alphaTest&&a.enable(9),b.vertexColors&&a.enable(10),b.vertexAlphas&&a.enable(11),b.vertexUv1s&&a.enable(12),b.vertexUv2s&&a.enable(13),b.vertexUv3s&&a.enable(14),b.vertexTangents&&a.enable(15),b.anisotropy&&a.enable(16),b.alphaHash&&a.enable(17),b.batching&&a.enable(18),b.dispersion&&a.enable(19),b.retroreflection&&a.enable(24),b.diffuseRoughness&&a.enable(25),b.batchingColor&&a.enable(20),b.gradientMap&&a.enable(21),b.packedNormalMap&&a.enable(22),b.vertexNormals&&a.enable(23),x.push(a.mask),a.disableAll(),b.fog&&a.enable(0),b.useFog&&a.enable(1),b.flatShading&&a.enable(2),b.logarithmicDepthBuffer&&a.enable(3),b.reversedDepthBuffer&&a.enable(4),b.skinning&&a.enable(5),b.morphTargets&&a.enable(6),b.morphNormals&&a.enable(7),b.morphColors&&a.enable(8),b.premultipliedAlpha&&a.enable(9),b.shadowMapEnabled&&a.enable(10),b.doubleSided&&a.enable(11),b.flipSided&&a.enable(12),b.useDepthPacking&&a.enable(13),b.dithering&&a.enable(14),b.transmission&&a.enable(15),b.sheen&&a.enable(16),b.opaque&&a.enable(17),b.pointsUvs&&a.enable(18),b.decodeVideoTexture&&a.enable(19),b.decodeVideoTextureEmissive&&a.enable(20),b.alphaToCoverage&&a.enable(21),b.numLightProbeGrids>0&&a.enable(22),b.hasPositionAttribute&&a.enable(23),x.push(a.mask)}function y(x){let b=u[x.type],P;if(b){let C=li[b];P=sd.clone(C.uniforms)}else P=x.uniforms;return P}function T(x,b){let P=h.get(b);return P!==void 0?++P.usedTimes:(P=new g_(i,b,x,s),c.push(P),h.set(b,P)),P}function M(x){if(--x.usedTimes===0){let b=c.indexOf(x);c[b]=c[c.length-1],c.pop(),h.delete(x.cacheKey),x.destroy()}}function w(x){o.remove(x)}function E(){o.dispose()}return{getParameters:m,getProgramCacheKey:_,getUniforms:y,acquireProgram:T,releaseProgram:M,releaseShaderCache:w,programs:c,dispose:E}}function v_(){let i=new WeakMap;function t(a){return i.has(a)}function e(a){let o=i.get(a);return o===void 0&&(o={},i.set(a,o)),o}function n(a){i.delete(a)}function s(a,o,l){i.get(a)[o]=l}function r(){i=new WeakMap}return{has:t,get:e,remove:n,update:s,dispose:r}}function M_(i,t){return i.groupOrder!==t.groupOrder?i.groupOrder-t.groupOrder:i.renderOrder!==t.renderOrder?i.renderOrder-t.renderOrder:i.material.id!==t.material.id?i.material.id-t.material.id:i.materialVariant!==t.materialVariant?i.materialVariant-t.materialVariant:i.z!==t.z?i.z-t.z:i.id-t.id}function wd(i,t){return i.groupOrder!==t.groupOrder?i.groupOrder-t.groupOrder:i.renderOrder!==t.renderOrder?i.renderOrder-t.renderOrder:i.z!==t.z?t.z-i.z:i.id-t.id}function Ed(){let i=[],t=0,e=[],n=[],s=[];function r(){t=0,e.length=0,n.length=0,s.length=0}function a(u){let f=0;return u.isInstancedMesh&&(f+=2),u.isSkinnedMesh&&(f+=1),f}function o(u,f,m,_,p,g){let y=i[t];return y===void 0?(y={id:u.id,object:u,geometry:f,material:m,materialVariant:a(u),groupOrder:_,renderOrder:u.renderOrder,z:p,group:g},i[t]=y):(y.id=u.id,y.object=u,y.geometry=f,y.material=m,y.materialVariant=a(u),y.groupOrder=_,y.renderOrder=u.renderOrder,y.z=p,y.group=g),t++,y}function l(u,f,m,_,p,g,y){y.reversedDepth===!0&&(p=-p);let T=o(u,f,m,_,p,g);m.transmission>0?n.push(T):m.transparent===!0?s.push(T):e.push(T)}function c(u,f,m,_,p,g){let y=o(u,f,m,_,p,g);m.transmission>0?n.unshift(y):m.transparent===!0?s.unshift(y):e.unshift(y)}function h(u,f){e.length>1&&e.sort(u||M_),n.length>1&&n.sort(f||wd),s.length>1&&s.sort(f||wd)}function d(){for(let u=t,f=i.length;u<f;u++){let m=i[u];if(m.id===null)break;m.id=null,m.object=null,m.geometry=null,m.material=null,m.group=null}}return{opaque:e,transmissive:n,transparent:s,init:r,push:l,unshift:c,finish:d,sort:h}}function S_(){let i=new WeakMap;function t(n,s){let r=i.get(n),a;return r===void 0?(a=new Ed,i.set(n,[a])):s>=r.length?(a=new Ed,r.push(a)):a=r[s],a}function e(){i=new WeakMap}return{get:t,dispose:e}}function b_(){let i={};return{get:function(t){if(i[t.id]!==void 0)return i[t.id];let e;switch(t.type){case"SunLight":case"DirectionalLight":e={direction:new O,color:new Gt};break;case"SpotLight":e={position:new O,direction:new O,color:new Gt,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":e={position:new O,color:new Gt,distance:0,decay:0};break;case"HemisphereLight":e={direction:new O,skyColor:new Gt,groundColor:new Gt};break;case"RectAreaLight":e={color:new Gt,position:new O,halfWidth:new O,halfHeight:new O};break}return i[t.id]=e,e}}}function w_(){let i={};return{get:function(t){if(i[t.id]!==void 0)return i[t.id];let e;switch(t.type){case"SunLight":case"DirectionalLight":e={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Zt};break;case"SpotLight":e={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Zt};break;case"PointLight":e={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Zt,shadowCameraNear:1,shadowCameraFar:1e3};break}return i[t.id]=e,e}}}var E_=0;function T_(i,t){return(t.castShadow?2:0)-(i.castShadow?2:0)+(t.map?1:0)-(i.map?1:0)}function A_(i){let t=new b_,e=w_(),n={version:0,hash:{sunLength:-1,directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numSunShadows:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1,numLightProbes:-1},ambient:[0,0,0],probe:[],sun:[],sunShadow:[],sunShadowMap:[],sunShadowMatrix:[],sunShadowCascade:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0,numLightProbes:0};for(let c=0;c<9;c++)n.probe.push(new O);let s=new O,r=new ae,a=new ae;function o(c){let h=0,d=0,u=0;for(let N=0;N<9;N++)n.probe[N].set(0,0,0);let f=0,m=0,_=0,p=0,g=0,y=0,T=0,M=0,w=0,E=0,x=0,b=0,P=0,C=0;c.sort(T_);for(let N=0,V=c.length;N<V;N++){let L=c[N],X=L.color,Z=L.intensity,W=L.distance,at=null;if(L.shadow&&L.shadow.map&&(L.shadow.map.texture.format===Yi?at=L.shadow.map.texture:at=L.shadow.map.depthTexture||L.shadow.map.texture),L.isAmbientLight)h+=X.r*Z,d+=X.g*Z,u+=X.b*Z;else if(L.isLightProbe){for(let $=0;$<9;$++)n.probe[$].addScaledVector(L.sh.coefficients[$],Z);C++}else if(L.isSunLight){let $=t.get(L);if($.color.copy(L.color).multiplyScalar(L.intensity),L.castShadow){let et=L.shadow,rt=e.get(L);rt.shadowIntensity=et.intensity,rt.shadowBias=et.bias,rt.shadowNormalBias=et.normalBias,rt.shadowRadius=et.radius,rt.shadowMapSize.copy(et.mapSize).multiply(et.getFrameExtents()),n.sunShadow[m]=rt,n.sunShadowMap[m]=at;let Ct=et.getViewportCount();for(let Vt=0;Vt<Ct;Vt++)n.sunShadowMatrix[_+Vt]=et.getMatrix(Vt),n.sunShadowCascade[_+Vt]=et._cascadeData[Vt];_+=Ct,m++}n.sun[f]=$,f++}else if(L.isDirectionalLight){let $=t.get(L);if($.color.copy(L.color).multiplyScalar(L.intensity),L.castShadow){let et=L.shadow,rt=e.get(L);rt.shadowIntensity=et.intensity,rt.shadowBias=et.bias,rt.shadowNormalBias=et.normalBias,rt.shadowRadius=et.radius,rt.shadowMapSize=et.mapSize,n.directionalShadow[p]=rt,n.directionalShadowMap[p]=at,n.directionalShadowMatrix[p]=L.shadow.matrix,w++}n.directional[p]=$,p++}else if(L.isSpotLight){let $=t.get(L);$.position.setFromMatrixPosition(L.matrixWorld),$.color.copy(X).multiplyScalar(Z),$.distance=W,$.coneCos=Math.cos(L.angle),$.penumbraCos=Math.cos(L.angle*(1-L.penumbra)),$.decay=L.decay,n.spot[y]=$;let et=L.shadow;if(L.map&&(n.spotLightMap[b]=L.map,b++,et.updateMatrices(L),L.castShadow&&P++),n.spotLightMatrix[y]=et.matrix,L.castShadow){let rt=e.get(L);rt.shadowIntensity=et.intensity,rt.shadowBias=et.bias,rt.shadowNormalBias=et.normalBias,rt.shadowRadius=et.radius,rt.shadowMapSize=et.mapSize,n.spotShadow[y]=rt,n.spotShadowMap[y]=at,x++}y++}else if(L.isRectAreaLight){let $=t.get(L);$.color.copy(X).multiplyScalar(Z),$.halfWidth.set(L.width*.5,0,0),$.halfHeight.set(0,L.height*.5,0),n.rectArea[T]=$,T++}else if(L.isPointLight){let $=t.get(L);if($.color.copy(L.color).multiplyScalar(L.intensity),$.distance=L.distance,$.decay=L.decay,L.castShadow){let et=L.shadow,rt=e.get(L);rt.shadowIntensity=et.intensity,rt.shadowBias=et.bias,rt.shadowNormalBias=et.normalBias,rt.shadowRadius=et.radius,rt.shadowMapSize=et.mapSize,rt.shadowCameraNear=et.camera.near,rt.shadowCameraFar=et.camera.far,n.pointShadow[g]=rt,n.pointShadowMap[g]=at,n.pointShadowMatrix[g]=L.shadow.matrix,E++}n.point[g]=$,g++}else if(L.isHemisphereLight){let $=t.get(L);$.skyColor.copy(L.color).multiplyScalar(Z),$.groundColor.copy(L.groundColor).multiplyScalar(Z),n.hemi[M]=$,M++}}T>0&&(i.has("OES_texture_float_linear")===!0?(n.rectAreaLTC1=wt.LTC_FLOAT_1,n.rectAreaLTC2=wt.LTC_FLOAT_2):(n.rectAreaLTC1=wt.LTC_HALF_1,n.rectAreaLTC2=wt.LTC_HALF_2)),n.ambient[0]=h,n.ambient[1]=d,n.ambient[2]=u;let D=n.hash;(D.sunLength!==f||D.directionalLength!==p||D.pointLength!==g||D.spotLength!==y||D.rectAreaLength!==T||D.hemiLength!==M||D.numSunShadows!==m||D.numDirectionalShadows!==w||D.numPointShadows!==E||D.numSpotShadows!==x||D.numSpotMaps!==b||D.numLightProbes!==C)&&(n.sun.length=f,n.directional.length=p,n.spot.length=y,n.rectArea.length=T,n.point.length=g,n.hemi.length=M,n.sunShadow.length=m,n.sunShadowMap.length=m,n.sunShadowMatrix.length=_,n.sunShadowCascade.length=_,n.directionalShadow.length=w,n.directionalShadowMap.length=w,n.directionalShadowMatrix.length=w,n.pointShadow.length=E,n.pointShadowMap.length=E,n.pointShadowMatrix.length=E,n.spotShadow.length=x,n.spotShadowMap.length=x,n.spotLightMatrix.length=x+b-P,n.spotLightMap.length=b,n.numSpotLightShadowsWithMaps=P,n.numLightProbes=C,D.sunLength=f,D.directionalLength=p,D.pointLength=g,D.spotLength=y,D.rectAreaLength=T,D.hemiLength=M,D.numSunShadows=m,D.numDirectionalShadows=w,D.numPointShadows=E,D.numSpotShadows=x,D.numSpotMaps=b,D.numLightProbes=C,n.version=E_++)}function l(c,h){let d=0,u=0,f=0,m=0,_=0,p=0,g=h.matrixWorldInverse;for(let y=0,T=c.length;y<T;y++){let M=c[y];if(M.isSunLight){let w=n.sun[d];w.direction.setFromMatrixPosition(M.matrixWorld),w.direction.transformDirection(g),d++}else if(M.isDirectionalLight){let w=n.directional[u];w.direction.setFromMatrixPosition(M.matrixWorld),s.setFromMatrixPosition(M.target.matrixWorld),w.direction.sub(s),w.direction.transformDirection(g),u++}else if(M.isSpotLight){let w=n.spot[m];w.position.setFromMatrixPosition(M.matrixWorld),w.position.applyMatrix4(g),w.direction.setFromMatrixPosition(M.matrixWorld),s.setFromMatrixPosition(M.target.matrixWorld),w.direction.sub(s),w.direction.transformDirection(g),m++}else if(M.isRectAreaLight){let w=n.rectArea[_];w.position.setFromMatrixPosition(M.matrixWorld),w.position.applyMatrix4(g),a.identity(),r.copy(M.matrixWorld),r.premultiply(g),a.extractRotation(r),w.halfWidth.set(M.width*.5,0,0),w.halfHeight.set(0,M.height*.5,0),w.halfWidth.applyMatrix4(a),w.halfHeight.applyMatrix4(a),_++}else if(M.isPointLight){let w=n.point[f];w.position.setFromMatrixPosition(M.matrixWorld),w.position.applyMatrix4(g),f++}else if(M.isHemisphereLight){let w=n.hemi[p];w.direction.setFromMatrixPosition(M.matrixWorld),w.direction.transformDirection(g),p++}}}return{setup:o,setupView:l,state:n}}function Td(i){let t=new A_(i),e=[],n=[],s=[];function r(d){h.camera=d,e.length=0,n.length=0,s.length=0}function a(d){d.isLightProbeGrid?s.push(d):e.push(d)}function o(d){n.push(d)}function l(){t.setup(e),s.sort((d,u)=>d.priority-u.priority||d.id-u.id)}function c(d){t.setupView(e,d)}let h={lightsArray:e,shadowsArray:n,lightProbeGridArray:s,camera:null,lights:t,transmissionRenderTarget:{},textureUnits:0};return{init:r,state:h,setupLights:l,setupLightsView:c,pushLight:a,pushShadow:o}}function R_(i){let t=new WeakMap;function e(s,r=0){let a=t.get(s),o;return a===void 0?(o=new Td(i),t.set(s,[o])):r>=a.length?(o=new Td(i),a.push(o)):o=a[r],o}function n(){t=new WeakMap}return{get:e,dispose:n}}var C_=`void main() {
	gl_Position = vec4( position, 1.0 );
}`,I_=`uniform sampler2D shadow_pass;
uniform vec2 resolution;
uniform float radius;
void main() {
	const float samples = float( VSM_SAMPLES );
	float mean = 0.0;
	float squared_mean = 0.0;
	float uvStride = samples <= 1.0 ? 0.0 : 2.0 / ( samples - 1.0 );
	float uvStart = samples <= 1.0 ? 0.0 : - 1.0;
	for ( float i = 0.0; i < samples; i ++ ) {
		float uvOffset = uvStart + i * uvStride;
		#ifdef HORIZONTAL_PASS
			vec2 distribution = texture2D( shadow_pass, ( gl_FragCoord.xy + vec2( uvOffset, 0.0 ) * radius ) / resolution ).rg;
			mean += distribution.x;
			squared_mean += distribution.y * distribution.y + distribution.x * distribution.x;
		#else
			float depth = texture2D( shadow_pass, ( gl_FragCoord.xy + vec2( 0.0, uvOffset ) * radius ) / resolution ).r;
			mean += depth;
			squared_mean += depth * depth;
		#endif
	}
	mean = mean / samples;
	squared_mean = squared_mean / samples;
	float std_dev = sqrt( max( 0.0, squared_mean - mean * mean ) );
	gl_FragColor = vec4( mean, std_dev, 0.0, 1.0 );
}`,P_=[new O(1,0,0),new O(-1,0,0),new O(0,1,0),new O(0,-1,0),new O(0,0,1),new O(0,0,-1)],L_=[new O(0,-1,0),new O(0,-1,0),new O(0,0,1),new O(0,0,-1),new O(0,-1,0),new O(0,-1,0)],Ad=new ae,jr=new O,Jc=new O;function D_(i,t,e){let n=new zi,s=new Zt,r=new Zt,a=new Ee,o=new ao,l=new oo,c={},h=e.maxTextureSize,d={[qi]:fn,[fn]:qi,[xn]:xn},u=new ri({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new Zt},radius:{value:4}},vertexShader:C_,fragmentShader:I_}),f=u.clone();f.defines.HORIZONTAL_PASS=1;let m=new Ne;m.setAttribute("position",new an(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));let _=new Jt(m,u),p=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=hs;let g=this.type;this.render=function(E,x,b){if(p.enabled===!1||p.autoUpdate===!1&&p.needsUpdate===!1||E.length===0)return;this.type===vu&&(Ht("WebGLShadowMap: PCFSoftShadowMap has been removed. Using PCFShadowMap instead."),this.type=hs);let P=i.getRenderTarget(),C=i.getActiveCubeFace(),D=i.getActiveMipmapLevel(),N=i.state;N.setBlending(us),N.buffers.depth.getReversed()===!0?N.buffers.color.setClear(0,0,0,0):N.buffers.color.setClear(1,1,1,1),N.buffers.depth.setTest(!0),N.setScissorTest(!1);let V=g!==this.type;V&&x.traverse(function(L){L.material&&(Array.isArray(L.material)?L.material.forEach(X=>X.needsUpdate=!0):L.material.needsUpdate=!0)});for(let L=0,X=E.length;L<X;L++){let Z=E[L],W=Z.shadow;if(W===void 0){Ht("WebGLShadowMap:",Z,"has no shadow.");continue}if(W.autoUpdate===!1&&W.needsUpdate===!1)continue;s.copy(W.mapSize);let at=W.getFrameExtents();s.multiply(at),r.copy(W.mapSize),(s.x>h||s.y>h)&&(s.x>h&&(r.x=Math.floor(h/at.x),s.x=r.x*at.x,W.mapSize.x=r.x),s.y>h&&(r.y=Math.floor(h/at.y),s.y=r.y*at.y,W.mapSize.y=r.y));let $=i.state.buffers.depth.getReversed();if(W.camera._reversedDepth=$,W.map===null||V===!0){if(W.map!==null&&(W.map.depthTexture!==null&&(W.map.depthTexture.dispose(),W.map.depthTexture=null),W.map.dispose()),this.type===Js){if(Z.isPointLight){Ht("WebGLShadowMap: VSM shadow maps are not supported for PointLights. Use PCF or BasicShadowMap instead.");continue}W.map=new An(s.x,s.y,{format:Yi,type:jn,minFilter:un,magFilter:un,generateMipmaps:!1}),W.map.texture.name=Z.name+".shadowMap",W.map.depthTexture=new wi(s.x,s.y,Vn),W.map.depthTexture.name=Z.name+".shadowMapDepth",W.map.depthTexture.format=vi,W.map.depthTexture.compareFunction=null,W.map.depthTexture.minFilter=qe,W.map.depthTexture.magFilter=qe}else Z.isPointLight?(W.map=new ta(s.x),W.map.depthTexture=new Ur(s.x,Kn)):(W.map=new An(s.x,s.y),W.map.depthTexture=new wi(s.x,s.y,Kn)),W.map.depthTexture.name=Z.name+".shadowMap",W.map.depthTexture.format=vi,this.type===hs?(W.map.depthTexture.compareFunction=$?Dc:Lc,W.map.depthTexture.minFilter=un,W.map.depthTexture.magFilter=un):(W.map.depthTexture.compareFunction=null,W.map.depthTexture.minFilter=qe,W.map.depthTexture.magFilter=qe);W.camera.updateProjectionMatrix()}W.map.isWebGLCubeRenderTarget!==!0&&(W.map.width!==s.x||W.map.height!==s.y)&&W.map.setSize(s.x,s.y);let et=W.map.isWebGLCubeRenderTarget?6:W.getViewportCount();Z.isPointLight!==!0&&W.updateMatrices(Z,b);let rt=W.camera.layers.mask&4294967294?W.camera.layers:b.layers;for(let Ct=0;Ct<et;Ct++){let Vt=W.getCamera(Ct);if(Z.isPointLight){let R=W.camera,F=W.matrix,Y=Z.distance||R.far;Y!==R.far&&(R.far=Y,R.updateProjectionMatrix()),jr.setFromMatrixPosition(Z.matrixWorld),R.position.copy(jr),Jc.copy(R.position),Jc.add(P_[Ct]),R.up.copy(L_[Ct]),R.lookAt(Jc),R.updateMatrixWorld(),F.makeTranslation(-jr.x,-jr.y,-jr.z),Ad.multiplyMatrices(R.projectionMatrix,R.matrixWorldInverse),W._frustum.setFromProjectionMatrix(Ad,R.coordinateSystem,R.reversedDepth)}if(W.map.isWebGLCubeRenderTarget)i.setRenderTarget(W.map,Ct),i.clear();else{Ct===0&&(i.setRenderTarget(W.map),i.clear());let R=W.getViewport(Ct);a.set(r.x*R.x,r.y*R.y,r.x*R.z,r.y*R.w),N.viewport(a)}n=W.getFrustum(Ct),M(x,b,Vt,Z,rt,this.type)}W.isPointLightShadow!==!0&&this.type===Js&&y(W,b),W.needsUpdate=!1}g=this.type,p.needsUpdate=!1,i.setRenderTarget(P,C,D)};function y(E,x){let b=t.update(_);u.defines.VSM_SAMPLES!==E.blurSamples&&(u.defines.VSM_SAMPLES=E.blurSamples,f.defines.VSM_SAMPLES=E.blurSamples,u.needsUpdate=!0,f.needsUpdate=!0),E.mapPass===null?E.mapPass=new An(s.x,s.y,{format:Yi,type:jn}):(E.mapPass.width!==E.map.width||E.mapPass.height!==E.map.height)&&E.mapPass.setSize(E.map.width,E.map.height),u.uniforms.shadow_pass.value=E.map.depthTexture,u.uniforms.resolution.value.set(E.map.width,E.map.height),u.uniforms.radius.value=E.radius,i.setRenderTarget(E.mapPass),i.clear(),i.renderBufferDirect(x,null,b,u,_,null),f.uniforms.shadow_pass.value=E.mapPass.texture,f.uniforms.resolution.value.set(E.map.width,E.map.height),f.uniforms.radius.value=E.radius,i.setRenderTarget(E.map),i.clear(),i.renderBufferDirect(x,null,b,f,_,null)}function T(E,x,b,P){let C=null,D=b.isPointLight===!0?E.customDistanceMaterial:E.customDepthMaterial;if(D!==void 0)C=D;else if(C=b.isPointLight===!0?l:o,i.localClippingEnabled&&x.clipShadows===!0&&Array.isArray(x.clippingPlanes)&&x.clippingPlanes.length!==0||x.displacementMap&&x.displacementScale!==0||x.alphaMap&&x.alphaTest>0||x.map&&x.alphaTest>0||x.alphaToCoverage===!0){let N=C.uuid,V=x.uuid,L=c[N];L===void 0&&(L={},c[N]=L);let X=L[V];X===void 0&&(X=C.clone(),L[V]=X,x.addEventListener("dispose",w)),C=X}if(C.visible=x.visible,C.wireframe=x.wireframe,P===Js?C.side=x.shadowSide!==null?x.shadowSide:x.side:C.side=x.shadowSide!==null?x.shadowSide:d[x.side],C.alphaMap=x.alphaMap,C.alphaTest=x.alphaToCoverage===!0?.5:x.alphaTest,C.map=x.map,C.clipShadows=x.clipShadows,C.clippingPlanes=x.clippingPlanes,C.clipIntersection=x.clipIntersection,C.displacementMap=x.displacementMap,C.displacementScale=x.displacementScale,C.displacementBias=x.displacementBias,C.wireframeLinewidth=x.wireframeLinewidth,C.linewidth=x.linewidth,b.isPointLight===!0&&C.isMeshDistanceMaterial===!0){let N=i.properties.get(C);N.light=b}return C}function M(E,x,b,P,C,D){if(E.visible===!1)return;if(E.layers.test(C)&&(E.isMesh||E.isLine||E.isPoints)&&(E.castShadow||E.receiveShadow&&D===Js)&&(!E.frustumCulled||E.intersectsFrustum(n))){E.modelViewMatrix.multiplyMatrices(b.matrixWorldInverse,E.matrixWorld);let L=t.update(E),X=E.material;if(Array.isArray(X)){let Z=L.groups;for(let W=0,at=Z.length;W<at;W++){let $=Z[W],et=X[$.materialIndex];if(et&&et.visible){let rt=T(E,et,P,D);E.onBeforeShadow(i,E,x,b,L,rt,$),i.renderBufferDirect(b,null,L,rt,E,$),E.onAfterShadow(i,E,x,b,L,rt,$)}}}else if(X.visible){let Z=T(E,X,P,D);E.onBeforeShadow(i,E,x,b,L,Z,null),i.renderBufferDirect(b,null,L,Z,E,null),E.onAfterShadow(i,E,x,b,L,Z,null)}}let V=E.children;for(let L=0,X=V.length;L<X;L++)M(V[L],x,b,P,C,D)}function w(E){E.target.removeEventListener("dispose",w);for(let b in c){let P=c[b],C=E.target.uuid;C in P&&(P[C].dispose(),delete P[C])}}}function N_(i,t){function e(){let I=!1,tt=new Ee,J=null,xt=new Ee(0,0,0,0);return{setMask:function(ft){J!==ft&&!I&&(i.colorMask(ft,ft,ft,ft),J=ft)},setLocked:function(ft){I=ft},setClear:function(ft,mt,Nt,Qt,ht){ht===!0&&(ft*=Qt,mt*=Qt,Nt*=Qt),tt.set(ft,mt,Nt,Qt),xt.equals(tt)===!1&&(i.clearColor(ft,mt,Nt,Qt),xt.copy(tt))},reset:function(){I=!1,J=null,xt.set(-1,0,0,0)}}}function n(){let I=!1,tt=!1,J=null,xt=null,ft=null;return{setReversed:function(mt){if(tt!==mt){let Nt=t.get("EXT_clip_control");mt?Nt.clipControlEXT(Nt.LOWER_LEFT_EXT,Nt.ZERO_TO_ONE_EXT):Nt.clipControlEXT(Nt.LOWER_LEFT_EXT,Nt.NEGATIVE_ONE_TO_ONE_EXT),tt=mt;let Qt=ft;ft=null,this.setClear(Qt)}},getReversed:function(){return tt},setTest:function(mt){mt?K(i.DEPTH_TEST):ut(i.DEPTH_TEST)},setMask:function(mt){J!==mt&&!I&&(i.depthMask(mt),J=mt)},setFunc:function(mt){if(tt&&(mt=td[mt]),xt!==mt){switch(mt){case qa:i.depthFunc(i.NEVER);break;case Ya:i.depthFunc(i.ALWAYS);break;case $a:i.depthFunc(i.LESS);break;case Os:i.depthFunc(i.LEQUAL);break;case Za:i.depthFunc(i.EQUAL);break;case Ja:i.depthFunc(i.GEQUAL);break;case Ka:i.depthFunc(i.GREATER);break;case ja:i.depthFunc(i.NOTEQUAL);break;default:i.depthFunc(i.LEQUAL)}xt=mt}},setLocked:function(mt){I=mt},setClear:function(mt){ft!==mt&&(ft=mt,tt&&(mt=1-mt),i.clearDepth(mt))},reset:function(){I=!1,J=null,xt=null,ft=null,tt=!1}}}function s(){let I=!1,tt=null,J=null,xt=null,ft=null,mt=null,Nt=null,Qt=null,ht=null;return{setTest:function(Ot){I||(Ot?K(i.STENCIL_TEST):ut(i.STENCIL_TEST))},setMask:function(Ot){tt!==Ot&&!I&&(i.stencilMask(Ot),tt=Ot)},setFunc:function(Ot,jt,bt){(J!==Ot||xt!==jt||ft!==bt)&&(i.stencilFunc(Ot,jt,bt),J=Ot,xt=jt,ft=bt)},setOp:function(Ot,jt,bt){(mt!==Ot||Nt!==jt||Qt!==bt)&&(i.stencilOp(Ot,jt,bt),mt=Ot,Nt=jt,Qt=bt)},setLocked:function(Ot){I=Ot},setClear:function(Ot){ht!==Ot&&(i.clearStencil(Ot),ht=Ot)},reset:function(){I=!1,tt=null,J=null,xt=null,ft=null,mt=null,Nt=null,Qt=null,ht=null}}}let r=new e,a=new n,o=new s,l={},c=new WeakMap,h={},d={},u={},f=new WeakMap,m=[],_=null,p=!1,g=null,y=null,T=null,M=null,w=null,E=null,x=null,b=new Gt(0,0,0),P=0,C=!1,D=null,N=null,V=null,L=null,X=null,Z=i.getParameter(i.MAX_COMBINED_TEXTURE_IMAGE_UNITS),W=!1,at=0,$=i.getParameter(i.VERSION);$.indexOf("WebGL")!==-1?(at=parseFloat(/^WebGL (\d)/.exec($)[1]),W=at>=1):$.indexOf("OpenGL ES")!==-1&&(at=parseFloat(/^OpenGL ES (\d)/.exec($)[1]),W=at>=2);let et=null,rt={},Ct=i.getParameter(i.SCISSOR_BOX),Vt=i.getParameter(i.VIEWPORT),R=new Ee().fromArray(Ct),F=new Ee().fromArray(Vt);function Y(I,tt,J,xt){let ft=new Uint8Array(4),mt=i.createTexture();i.bindTexture(I,mt),i.texParameteri(I,i.TEXTURE_MIN_FILTER,i.NEAREST),i.texParameteri(I,i.TEXTURE_MAG_FILTER,i.NEAREST);for(let Nt=0;Nt<J;Nt++)I===i.TEXTURE_3D||I===i.TEXTURE_2D_ARRAY?i.texImage3D(tt,0,i.RGBA,1,1,xt,0,i.RGBA,i.UNSIGNED_BYTE,ft):i.texImage2D(tt+Nt,0,i.RGBA,1,1,0,i.RGBA,i.UNSIGNED_BYTE,ft);return mt}let nt={};nt[i.TEXTURE_2D]=Y(i.TEXTURE_2D,i.TEXTURE_2D,1),nt[i.TEXTURE_CUBE_MAP]=Y(i.TEXTURE_CUBE_MAP,i.TEXTURE_CUBE_MAP_POSITIVE_X,6),nt[i.TEXTURE_2D_ARRAY]=Y(i.TEXTURE_2D_ARRAY,i.TEXTURE_2D_ARRAY,1,1),nt[i.TEXTURE_3D]=Y(i.TEXTURE_3D,i.TEXTURE_3D,1,1),r.setClear(0,0,0,1),a.setClear(1),o.setClear(0),K(i.DEPTH_TEST),a.setFunc(Os),tn(!1),_e(fc),K(i.CULL_FACE),Ce(us);function K(I){h[I]!==!0&&(i.enable(I),h[I]=!0)}function ut(I){h[I]!==!1&&(i.disable(I),h[I]=!1)}function Bt(I,tt){return u[I]!==tt?(i.bindFramebuffer(I,tt),u[I]=tt,I===i.DRAW_FRAMEBUFFER&&(u[i.FRAMEBUFFER]=tt),I===i.FRAMEBUFFER&&(u[i.DRAW_FRAMEBUFFER]=tt),!0):!1}function yt(I,tt){let J=m,xt=!1;if(I){J=f.get(tt),J===void 0&&(J=[],f.set(tt,J));let ft=I.textures;if(J.length!==ft.length||J[0]!==i.COLOR_ATTACHMENT0){for(let mt=0,Nt=ft.length;mt<Nt;mt++)J[mt]=i.COLOR_ATTACHMENT0+mt;J.length=ft.length,xt=!0}}else J[0]!==i.BACK&&(J[0]=i.BACK,xt=!0);xt&&i.drawBuffers(J)}function Ft(I){return _!==I?(i.useProgram(I),_=I,!0):!1}let re={[ds]:i.FUNC_ADD,[Su]:i.FUNC_SUBTRACT,[bu]:i.FUNC_REVERSE_SUBTRACT};re[wu]=i.MIN,re[Eu]=i.MAX;let zt={[Tu]:i.ZERO,[Au]:i.ONE,[Ru]:i.SRC_COLOR,[gc]:i.SRC_ALPHA,[Nu]:i.SRC_ALPHA_SATURATE,[Lu]:i.DST_COLOR,[Iu]:i.DST_ALPHA,[Cu]:i.ONE_MINUS_SRC_COLOR,[xc]:i.ONE_MINUS_SRC_ALPHA,[Du]:i.ONE_MINUS_DST_COLOR,[Pu]:i.ONE_MINUS_DST_ALPHA,[Uu]:i.CONSTANT_COLOR,[Fu]:i.ONE_MINUS_CONSTANT_COLOR,[Ou]:i.CONSTANT_ALPHA,[Bu]:i.ONE_MINUS_CONSTANT_ALPHA};function Ce(I,tt,J,xt,ft,mt,Nt,Qt,ht,Ot){if(I===us){p===!0&&(ut(i.BLEND),p=!1);return}if(p===!1&&(K(i.BLEND),p=!0),I!==Mu){if(I!==g||Ot!==C){if((y!==ds||w!==ds)&&(i.blendEquation(i.FUNC_ADD),y=ds,w=ds),Ot)switch(I){case Ks:i.blendFuncSeparate(i.ONE,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case Gn:i.blendFunc(i.ONE,i.ONE);break;case pc:i.blendFuncSeparate(i.ZERO,i.ONE_MINUS_SRC_COLOR,i.ZERO,i.ONE);break;case mc:i.blendFuncSeparate(i.DST_COLOR,i.ONE_MINUS_SRC_ALPHA,i.ZERO,i.ONE);break;default:Wt("WebGLState: Invalid blending: ",I);break}else switch(I){case Ks:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case Gn:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE,i.ONE,i.ONE);break;case pc:Wt("WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case mc:Wt("WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:Wt("WebGLState: Invalid blending: ",I);break}T=null,M=null,E=null,x=null,b.set(0,0,0),P=0,g=I,C=Ot}return}ft=ft||tt,mt=mt||J,Nt=Nt||xt,(tt!==y||ft!==w)&&(i.blendEquationSeparate(re[tt],re[ft]),y=tt,w=ft),(J!==T||xt!==M||mt!==E||Nt!==x)&&(i.blendFuncSeparate(zt[J],zt[xt],zt[mt],zt[Nt]),T=J,M=xt,E=mt,x=Nt),(Qt.equals(b)===!1||ht!==P)&&(i.blendColor(Qt.r,Qt.g,Qt.b,ht),b.copy(Qt),P=ht),g=I,C=!1}function Se(I,tt){I.side===xn?ut(i.CULL_FACE):K(i.CULL_FACE);let J=I.side===fn;tt&&(J=!J),tn(J),I.blending===Ks&&I.transparent===!1?Ce(us):Ce(I.blending,I.blendEquation,I.blendSrc,I.blendDst,I.blendEquationAlpha,I.blendSrcAlpha,I.blendDstAlpha,I.blendColor,I.blendAlpha,I.premultipliedAlpha),a.setFunc(I.depthFunc),a.setTest(I.depthTest),a.setMask(I.depthWrite),r.setMask(I.colorWrite);let xt=I.stencilWrite;o.setTest(xt),xt&&(o.setMask(I.stencilWriteMask),o.setFunc(I.stencilFunc,I.stencilRef,I.stencilFuncMask),o.setOp(I.stencilFail,I.stencilZFail,I.stencilZPass)),Re(I.polygonOffset,I.polygonOffsetFactor,I.polygonOffsetUnits),I.alphaToCoverage===!0?K(i.SAMPLE_ALPHA_TO_COVERAGE):ut(i.SAMPLE_ALPHA_TO_COVERAGE)}function tn(I){D!==I&&(I?i.frontFace(i.CW):i.frontFace(i.CCW),D=I)}function _e(I){I!==_u?(K(i.CULL_FACE),I!==N&&(I===fc?i.cullFace(i.BACK):I===yu?i.cullFace(i.FRONT):i.cullFace(i.FRONT_AND_BACK))):ut(i.CULL_FACE),N=I}function $e(I){I!==V&&(W&&i.lineWidth(I),V=I)}function Re(I,tt,J){I?(K(i.POLYGON_OFFSET_FILL),(L!==tt||X!==J)&&(L=tt,X=J,a.getReversed()&&(tt=-tt,J=-J),i.polygonOffset(tt,J))):ut(i.POLYGON_OFFSET_FILL)}function Pn(I){I?K(i.SCISSOR_TEST):ut(i.SCISSOR_TEST)}function Ln(I){I===void 0&&(I=i.TEXTURE0+Z-1),et!==I&&(i.activeTexture(I),et=I)}function Dn(I,tt,J){J===void 0&&(et===null?J=i.TEXTURE0+Z-1:J=et);let xt=rt[J];xt===void 0&&(xt={type:void 0,texture:void 0},rt[J]=xt),(xt.type!==I||xt.texture!==tt)&&(et!==J&&(i.activeTexture(J),et=J),i.bindTexture(I,tt||nt[I]),xt.type=I,xt.texture=tt)}function B(){let I=rt[et];I!==void 0&&I.type!==void 0&&(i.bindTexture(I.type,null),I.type=void 0,I.texture=void 0)}function Nn(){try{i.compressedTexImage2D(...arguments)}catch(I){Wt("WebGLState:",I)}}function be(){try{i.compressedTexImage3D(...arguments)}catch(I){Wt("WebGLState:",I)}}function we(){try{i.texSubImage2D(...arguments)}catch(I){Wt("WebGLState:",I)}}function St(){try{i.texSubImage3D(...arguments)}catch(I){Wt("WebGLState:",I)}}function Oe(){try{i.compressedTexSubImage2D(...arguments)}catch(I){Wt("WebGLState:",I)}}function kt(){try{i.compressedTexSubImage3D(...arguments)}catch(I){Wt("WebGLState:",I)}}function $t(){try{i.texStorage2D(...arguments)}catch(I){Wt("WebGLState:",I)}}function A(){try{i.texStorage3D(...arguments)}catch(I){Wt("WebGLState:",I)}}function v(){try{i.texImage2D(...arguments)}catch(I){Wt("WebGLState:",I)}}function H(){try{i.texImage3D(...arguments)}catch(I){Wt("WebGLState:",I)}}function lt(I){return d[I]!==void 0?d[I]:i.getParameter(I)}function it(I,tt){d[I]!==tt&&(i.pixelStorei(I,tt),d[I]=tt)}function pt(I){R.equals(I)===!1&&(i.scissor(I.x,I.y,I.z,I.w),R.copy(I))}function vt(I){F.equals(I)===!1&&(i.viewport(I.x,I.y,I.z,I.w),F.copy(I))}function j(I,tt){let J=c.get(tt);J===void 0&&(J=new WeakMap,c.set(tt,J));let xt=J.get(I);xt===void 0&&(xt=i.getUniformBlockIndex(tt,I.name),i.uniformBlockBinding(tt,xt,xt),J.set(I,xt))}function Q(I,tt,J){let ft=c.get(tt).get(I);l[ft]!==J&&(i.bindBufferBase(i.UNIFORM_BUFFER,ft,J),l[ft]=J)}function gt(){i.disable(i.BLEND),i.disable(i.CULL_FACE),i.disable(i.DEPTH_TEST),i.disable(i.POLYGON_OFFSET_FILL),i.disable(i.SCISSOR_TEST),i.disable(i.STENCIL_TEST),i.disable(i.SAMPLE_ALPHA_TO_COVERAGE),i.blendEquation(i.FUNC_ADD),i.blendFunc(i.ONE,i.ZERO),i.blendFuncSeparate(i.ONE,i.ZERO,i.ONE,i.ZERO),i.blendColor(0,0,0,0),i.colorMask(!0,!0,!0,!0),i.clearColor(0,0,0,0),i.depthMask(!0),i.depthFunc(i.LESS),a.setReversed(!1),i.clearDepth(1),i.stencilMask(4294967295),i.stencilFunc(i.ALWAYS,0,4294967295),i.stencilOp(i.KEEP,i.KEEP,i.KEEP),i.clearStencil(0),i.cullFace(i.BACK),i.frontFace(i.CCW),i.polygonOffset(0,0),i.activeTexture(i.TEXTURE0),i.bindFramebuffer(i.FRAMEBUFFER,null),i.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),i.bindFramebuffer(i.READ_FRAMEBUFFER,null),i.useProgram(null),i.lineWidth(1),i.scissor(0,0,i.canvas.width,i.canvas.height),i.viewport(0,0,i.canvas.width,i.canvas.height),i.pixelStorei(i.PACK_ALIGNMENT,4),i.pixelStorei(i.UNPACK_ALIGNMENT,4),i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,!1),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,!1),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,i.BROWSER_DEFAULT_WEBGL),i.pixelStorei(i.PACK_ROW_LENGTH,0),i.pixelStorei(i.PACK_SKIP_PIXELS,0),i.pixelStorei(i.PACK_SKIP_ROWS,0),i.pixelStorei(i.UNPACK_ROW_LENGTH,0),i.pixelStorei(i.UNPACK_IMAGE_HEIGHT,0),i.pixelStorei(i.UNPACK_SKIP_PIXELS,0),i.pixelStorei(i.UNPACK_SKIP_ROWS,0),i.pixelStorei(i.UNPACK_SKIP_IMAGES,0),h={},d={},et=null,rt={},u={},l={},f=new WeakMap,m=[],_=null,p=!1,g=null,y=null,T=null,M=null,w=null,E=null,x=null,b=new Gt(0,0,0),P=0,C=!1,D=null,N=null,V=null,L=null,X=null,R.set(0,0,i.canvas.width,i.canvas.height),F.set(0,0,i.canvas.width,i.canvas.height),r.reset(),a.reset(),o.reset()}return{buffers:{color:r,depth:a,stencil:o},enable:K,disable:ut,bindFramebuffer:Bt,drawBuffers:yt,useProgram:Ft,setBlending:Ce,setMaterial:Se,setFlipSided:tn,setCullFace:_e,setLineWidth:$e,setPolygonOffset:Re,setScissorTest:Pn,activeTexture:Ln,bindTexture:Dn,unbindTexture:B,compressedTexImage2D:Nn,compressedTexImage3D:be,texImage2D:v,texImage3D:H,pixelStorei:it,getParameter:lt,updateUBOMapping:j,uniformBlockBinding:Q,texStorage2D:$t,texStorage3D:A,texSubImage2D:we,texSubImage3D:St,compressedTexSubImage2D:Oe,compressedTexSubImage3D:kt,scissor:pt,viewport:vt,reset:gt}}function U_(i,t,e,n,s,r,a){let o=t.has("WEBGL_multisampled_render_to_texture")?t.get("WEBGL_multisampled_render_to_texture"):null,l=typeof navigator>"u"?!1:/OculusBrowser/g.test(navigator.userAgent),c=new Zt,h=new WeakMap,d=new Set,u,f=new WeakMap,m=new Set,_=new FinalizationRegistry(A=>m.delete(A)),p=!1;try{p=typeof OffscreenCanvas<"u"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch{}function g(A,v){return p?new OffscreenCanvas(A,v):Ar("canvas")}function y(A,v,H){let lt=1,it=$t(A);if((it.width>H||it.height>H)&&(lt=H/Math.max(it.width,it.height)),lt<1)if(typeof HTMLImageElement<"u"&&A instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&A instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&A instanceof ImageBitmap||typeof VideoFrame<"u"&&A instanceof VideoFrame){let pt=Math.floor(lt*it.width),vt=Math.floor(lt*it.height);u===void 0&&(u=g(pt,vt));let j=v?g(pt,vt):u;return j.width=pt,j.height=vt,j.getContext("2d").drawImage(A,0,0,pt,vt),Ht("WebGLRenderer: Texture has been resized from ("+it.width+"x"+it.height+") to ("+pt+"x"+vt+")."),j}else return"data"in A&&Ht("WebGLRenderer: Image in DataTexture is too big ("+it.width+"x"+it.height+")."),A;return A}function T(A){return A.generateMipmaps}function M(A){i.generateMipmap(A)}function w(A){return A.isWebGLCubeRenderTarget?i.TEXTURE_CUBE_MAP:A.isWebGL3DRenderTarget?i.TEXTURE_3D:A.isWebGLArrayRenderTarget||A.isCompressedArrayTexture?i.TEXTURE_2D_ARRAY:i.TEXTURE_2D}function E(A,v,H,lt,it,pt=!1){if(A!==null){if(i[A]!==void 0)return i[A];Ht("WebGLRenderer: Attempt to use non-existing WebGL internal format '"+A+"'")}let vt;lt&&(vt=t.get("EXT_texture_norm16"),vt||Ht("WebGLRenderer: Unable to use normalized textures without EXT_texture_norm16 extension"));let j=v;if(v===i.RED&&(H===i.FLOAT&&(j=i.R32F),H===i.HALF_FLOAT&&(j=i.R16F),H===i.UNSIGNED_BYTE&&(j=i.R8),H===i.UNSIGNED_SHORT&&vt&&(j=vt.R16_EXT),H===i.SHORT&&vt&&(j=vt.R16_SNORM_EXT)),v===i.RED_INTEGER&&(H===i.UNSIGNED_BYTE&&(j=i.R8UI),H===i.UNSIGNED_SHORT&&(j=i.R16UI),H===i.UNSIGNED_INT&&(j=i.R32UI),H===i.BYTE&&(j=i.R8I),H===i.SHORT&&(j=i.R16I),H===i.INT&&(j=i.R32I)),v===i.RG&&(H===i.FLOAT&&(j=i.RG32F),H===i.HALF_FLOAT&&(j=i.RG16F),H===i.UNSIGNED_BYTE&&(j=i.RG8),H===i.UNSIGNED_SHORT&&vt&&(j=vt.RG16_EXT),H===i.SHORT&&vt&&(j=vt.RG16_SNORM_EXT)),v===i.RG_INTEGER&&(H===i.UNSIGNED_BYTE&&(j=i.RG8UI),H===i.UNSIGNED_SHORT&&(j=i.RG16UI),H===i.UNSIGNED_INT&&(j=i.RG32UI),H===i.BYTE&&(j=i.RG8I),H===i.SHORT&&(j=i.RG16I),H===i.INT&&(j=i.RG32I)),v===i.RGB_INTEGER&&(H===i.UNSIGNED_BYTE&&(j=i.RGB8UI),H===i.UNSIGNED_SHORT&&(j=i.RGB16UI),H===i.UNSIGNED_INT&&(j=i.RGB32UI),H===i.BYTE&&(j=i.RGB8I),H===i.SHORT&&(j=i.RGB16I),H===i.INT&&(j=i.RGB32I)),v===i.RGBA_INTEGER&&(H===i.UNSIGNED_BYTE&&(j=i.RGBA8UI),H===i.UNSIGNED_SHORT&&(j=i.RGBA16UI),H===i.UNSIGNED_INT&&(j=i.RGBA32UI),H===i.BYTE&&(j=i.RGBA8I),H===i.SHORT&&(j=i.RGBA16I),H===i.INT&&(j=i.RGBA32I)),v===i.RGB&&(H===i.UNSIGNED_SHORT&&vt&&(j=vt.RGB16_EXT),H===i.SHORT&&vt&&(j=vt.RGB16_SNORM_EXT),H===i.UNSIGNED_INT_5_9_9_9_REV&&(j=i.RGB9_E5),H===i.UNSIGNED_INT_10F_11F_11F_REV&&(j=i.R11F_G11F_B10F)),v===i.RGBA){let Q=pt?Tr:ie.getTransfer(it);H===i.FLOAT&&(j=i.RGBA32F),H===i.HALF_FLOAT&&(j=i.RGBA16F),H===i.UNSIGNED_BYTE&&(j=Q===ue?i.SRGB8_ALPHA8:i.RGBA8),H===i.UNSIGNED_SHORT&&vt&&(j=vt.RGBA16_EXT),H===i.SHORT&&vt&&(j=vt.RGBA16_SNORM_EXT),H===i.UNSIGNED_SHORT_4_4_4_4&&(j=i.RGBA4),H===i.UNSIGNED_SHORT_5_5_5_1&&(j=i.RGB5_A1)}return(j===i.R16F||j===i.R32F||j===i.RG16F||j===i.RG32F||j===i.RGBA16F||j===i.RGBA32F)&&t.get("EXT_color_buffer_float"),j}function x(A,v){let H;return A?v===null||v===Kn||v===ms?H=i.DEPTH24_STENCIL8:v===Vn?H=i.DEPTH32F_STENCIL8:v===Qs&&(H=i.DEPTH24_STENCIL8,Ht("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):v===null||v===Kn||v===ms?H=i.DEPTH_COMPONENT24:v===Vn?H=i.DEPTH_COMPONENT32F:v===Qs&&(H=i.DEPTH_COMPONENT16),H}function b(A,v){return T(A)===!0||A.isFramebufferTexture&&A.minFilter!==qe&&A.minFilter!==un?Math.log2(Math.max(v.width,v.height))+1:A.mipmaps.length>0?A.mipmaps.length:A.isCompressedTexture&&Array.isArray(A.image)?v.mipmaps.length:1}function P(A){let v=new WeakRef(A);n.get(A).__ref=v,m.add(v),_.register(A,v,v)}function C(A){let v=n.get(A).__ref;v!==void 0&&(m.delete(v),_.unregister(v))}function D(A){V(A.target)}function N(A){L(A.target)}function V(A){A.removeEventListener("dispose",D),C(A),Z(A),A.isVideoTexture&&h.delete(A),A.isHTMLTexture&&d.delete(A)}function L(A){A.removeEventListener("dispose",N),C(A),at(A)}function X(){for(let A of m){let v=A.deref();v!==void 0&&(v.isRenderTarget===!0?L(v):V(v))}m.clear(),d.clear()}function Z(A){let v=n.get(A);if(v.__webglInit===void 0)return;let H=A.source,lt=f.get(H);if(lt){let it=lt[v.__cacheKey];it.usedTimes--,it.usedTimes===0&&W(A),Object.keys(lt).length===0&&f.delete(H)}n.remove(A)}function W(A){let v=n.get(A);i.deleteTexture(v.__webglTexture);let H=A.source,lt=f.get(H);delete lt[v.__cacheKey],a.memory.textures--}function at(A){let v=n.get(A);v.__depthDisposeCallback&&v.__depthDisposeCallback();let H=A.depthTexture;if(H&&H.renderTarget===A&&V(H),A.isWebGLCubeRenderTarget)for(let it=0;it<6;it++){if(Array.isArray(v.__webglFramebuffer[it]))for(let pt=0;pt<v.__webglFramebuffer[it].length;pt++)i.deleteFramebuffer(v.__webglFramebuffer[it][pt]);else i.deleteFramebuffer(v.__webglFramebuffer[it]);v.__webglDepthbuffer&&i.deleteRenderbuffer(v.__webglDepthbuffer[it])}else{if(Array.isArray(v.__webglFramebuffer))for(let it=0;it<v.__webglFramebuffer.length;it++)i.deleteFramebuffer(v.__webglFramebuffer[it]);else i.deleteFramebuffer(v.__webglFramebuffer);if(v.__webglDepthbuffer&&i.deleteRenderbuffer(v.__webglDepthbuffer),v.__webglMultisampledFramebuffer&&i.deleteFramebuffer(v.__webglMultisampledFramebuffer),v.__webglColorRenderbuffer)for(let it=0;it<v.__webglColorRenderbuffer.length;it++)v.__webglColorRenderbuffer[it]&&i.deleteRenderbuffer(v.__webglColorRenderbuffer[it]);v.__webglDepthRenderbuffer&&i.deleteRenderbuffer(v.__webglDepthRenderbuffer)}let lt=A.textures;for(let it=0,pt=lt.length;it<pt;it++){let vt=n.get(lt[it]);vt.__webglTexture&&(i.deleteTexture(vt.__webglTexture),a.memory.textures--),n.remove(lt[it])}n.remove(A)}let $=0;function et(){$=0}function rt(){return $}function Ct(A){$=A}function Vt(){let A=$;return A>=s.maxTextures&&Ht("WebGLTextures: Trying to use "+(A+1)+" texture units while this GPU supports only "+s.maxTextures),$+=1,A}function R(A){let v=[];return v.push(A.wrapS),v.push(A.wrapT),v.push(A.wrapR||0),v.push(A.magFilter),v.push(A.minFilter),v.push(A.anisotropy),v.push(A.internalFormat),v.push(A.format),v.push(A.type),v.push(A.generateMipmaps),v.push(A.mipmapsAutoUpdate),v.push(A.premultiplyAlpha),v.push(A.flipY),v.push(A.unpackAlignment),v.push(A.colorSpace),v.join()}function F(A,v){let H=n.get(A);if(A.isVideoTexture&&Oe(A),A.isRenderTargetTexture===!1&&A.isExternalTexture!==!0&&A.version>0&&H.__version!==A.version){let lt=A.image;if(lt===null)Ht("WebGLRenderer: Texture marked for update but no image data found.");else if(lt.complete===!1)Ht("WebGLRenderer: Texture marked for update but image is incomplete");else{Se(H,A,v);return}}else A.isExternalTexture&&(H.__webglTexture=A.sourceTexture?A.sourceTexture:null);e.bindTexture(i.TEXTURE_2D,H.__webglTexture,i.TEXTURE0+v)}function Y(A,v){let H=n.get(A);if(A.isRenderTargetTexture===!1&&A.version>0&&H.__version!==A.version){Se(H,A,v);return}else A.isExternalTexture&&(H.__webglTexture=A.sourceTexture?A.sourceTexture:null);e.bindTexture(i.TEXTURE_2D_ARRAY,H.__webglTexture,i.TEXTURE0+v)}function nt(A,v){let H=n.get(A);if(A.isRenderTargetTexture===!1&&A.version>0&&H.__version!==A.version){Se(H,A,v);return}e.bindTexture(i.TEXTURE_3D,H.__webglTexture,i.TEXTURE0+v)}function K(A,v){let H=n.get(A);if(A.version>0&&H.__version!==A.version){tn(H,A,v);return}e.bindTexture(i.TEXTURE_CUBE_MAP,H.__webglTexture,i.TEXTURE0+v)}let ut={[Bs]:i.REPEAT,[ii]:i.CLAMP_TO_EDGE,[Qa]:i.MIRRORED_REPEAT},Bt={[qe]:i.NEAREST,[Hu]:i.NEAREST_MIPMAP_NEAREST,[Xr]:i.NEAREST_MIPMAP_LINEAR,[un]:i.LINEAR,[Eo]:i.LINEAR_MIPMAP_NEAREST,[Ei]:i.LINEAR_MIPMAP_LINEAR},yt={[Xu]:i.NEVER,[Nc]:i.ALWAYS,[qu]:i.LESS,[Lc]:i.LEQUAL,[Yu]:i.EQUAL,[Dc]:i.GEQUAL,[$u]:i.GREATER,[Zu]:i.NOTEQUAL};function Ft(A,v){if(v.type===Vn&&t.has("OES_texture_float_linear")===!1&&(v.magFilter===un||v.magFilter===Eo||v.magFilter===Xr||v.magFilter===Ei||v.minFilter===un||v.minFilter===Eo||v.minFilter===Xr||v.minFilter===Ei)&&Ht("WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device."),i.texParameteri(A,i.TEXTURE_WRAP_S,ut[v.wrapS]),i.texParameteri(A,i.TEXTURE_WRAP_T,ut[v.wrapT]),(A===i.TEXTURE_3D||A===i.TEXTURE_2D_ARRAY)&&i.texParameteri(A,i.TEXTURE_WRAP_R,ut[v.wrapR]),i.texParameteri(A,i.TEXTURE_MAG_FILTER,Bt[v.magFilter]),i.texParameteri(A,i.TEXTURE_MIN_FILTER,Bt[v.minFilter]),v.compareFunction&&(i.texParameteri(A,i.TEXTURE_COMPARE_MODE,i.COMPARE_REF_TO_TEXTURE),i.texParameteri(A,i.TEXTURE_COMPARE_FUNC,yt[v.compareFunction])),t.has("EXT_texture_filter_anisotropic")===!0){if(v.magFilter===qe||v.minFilter!==Xr&&v.minFilter!==Ei||v.type===Vn&&t.has("OES_texture_float_linear")===!1)return;if(v.anisotropy>1||n.get(v).__currentAnisotropy){let H=t.get("EXT_texture_filter_anisotropic");i.texParameterf(A,H.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(v.anisotropy,s.getMaxAnisotropy())),n.get(v).__currentAnisotropy=v.anisotropy}}}function re(A,v){let H=!1;A.__webglInit===void 0&&(A.__webglInit=!0,v.addEventListener("dispose",D),P(v));let lt=v.source,it=f.get(lt);it===void 0&&(it={},f.set(lt,it));let pt=R(v);if(pt!==A.__cacheKey){it[pt]===void 0&&(it[pt]={texture:i.createTexture(),usedTimes:0},a.memory.textures++,H=!0),it[pt].usedTimes++;let vt=it[A.__cacheKey];vt!==void 0&&(it[A.__cacheKey].usedTimes--,vt.usedTimes===0&&W(v)),A.__cacheKey=pt,A.__webglTexture=it[pt].texture}return H}function zt(A,v,H){return Math.floor(Math.floor(A/H)/v)}function Ce(A,v,H,lt){let pt=A.updateRanges;if(pt.length===0)e.texSubImage2D(i.TEXTURE_2D,0,0,0,v.width,v.height,H,lt,v.data);else{pt.sort((I,tt)=>I.start-tt.start);let vt=0;for(let I=1;I<pt.length;I++){let tt=pt[vt],J=pt[I],xt=tt.start+tt.count,ft=zt(J.start,v.width,4),mt=zt(tt.start,v.width,4);J.start<=xt+1&&ft===mt&&zt(J.start+J.count-1,v.width,4)===ft?tt.count=Math.max(tt.count,J.start+J.count-tt.start):(++vt,pt[vt]=J)}pt.length=vt+1;let j=e.getParameter(i.UNPACK_ROW_LENGTH),Q=e.getParameter(i.UNPACK_SKIP_PIXELS),gt=e.getParameter(i.UNPACK_SKIP_ROWS);e.pixelStorei(i.UNPACK_ROW_LENGTH,v.width);for(let I=0,tt=pt.length;I<tt;I++){let J=pt[I],xt=Math.floor(J.start/4),ft=Math.ceil(J.count/4),mt=xt%v.width,Nt=Math.floor(xt/v.width),Qt=ft,ht=1;e.pixelStorei(i.UNPACK_SKIP_PIXELS,mt),e.pixelStorei(i.UNPACK_SKIP_ROWS,Nt),e.texSubImage2D(i.TEXTURE_2D,0,mt,Nt,Qt,ht,H,lt,v.data)}A.clearUpdateRanges(),e.pixelStorei(i.UNPACK_ROW_LENGTH,j),e.pixelStorei(i.UNPACK_SKIP_PIXELS,Q),e.pixelStorei(i.UNPACK_SKIP_ROWS,gt)}}function Se(A,v,H){let lt=i.TEXTURE_2D;(v.isDataArrayTexture||v.isCompressedArrayTexture)&&(lt=i.TEXTURE_2D_ARRAY),v.isData3DTexture&&(lt=i.TEXTURE_3D);let it=re(A,v),pt=v.source;e.bindTexture(lt,A.__webglTexture,i.TEXTURE0+H);let vt=n.get(pt);if(pt.version!==vt.__version||it===!0){if(e.activeTexture(i.TEXTURE0+H),(typeof ImageBitmap<"u"&&v.image instanceof ImageBitmap)===!1){let ht=ie.getPrimaries(ie.workingColorSpace),Ot=v.colorSpace===Ai?null:ie.getPrimaries(v.colorSpace),jt=v.colorSpace===Ai||ht===Ot?i.NONE:i.BROWSER_DEFAULT_WEBGL;e.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,v.flipY),e.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,v.premultiplyAlpha),e.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,jt)}e.pixelStorei(i.UNPACK_ALIGNMENT,v.unpackAlignment);let Q=y(v.image,!1,s.maxTextureSize);Q=kt(v,Q);let gt=r.convert(v.format,v.colorSpace),I=r.convert(v.type),tt=E(v.internalFormat,gt,I,v.normalized,v.colorSpace,v.isVideoTexture);Ft(lt,v);let J,xt=v.mipmaps,ft=v.isVideoTexture!==!0,mt=vt.__version===void 0||it===!0,Nt=pt.dataReady,Qt=b(v,Q);if(v.isDepthTexture)tt=x(v.format===Ti,v.type),mt&&(ft?e.texStorage2D(i.TEXTURE_2D,1,tt,Q.width,Q.height):e.texImage2D(i.TEXTURE_2D,0,tt,Q.width,Q.height,0,gt,I,null));else if(v.isDataTexture)if(xt.length>0){ft&&mt&&e.texStorage2D(i.TEXTURE_2D,Qt,tt,xt[0].width,xt[0].height);for(let ht=0,Ot=xt.length;ht<Ot;ht++)J=xt[ht],ft?Nt&&e.texSubImage2D(i.TEXTURE_2D,ht,0,0,J.width,J.height,gt,I,J.data):e.texImage2D(i.TEXTURE_2D,ht,tt,J.width,J.height,0,gt,I,J.data);v.generateMipmaps=!1}else ft?(mt&&e.texStorage2D(i.TEXTURE_2D,Qt,tt,Q.width,Q.height),Nt&&Ce(v,Q,gt,I)):e.texImage2D(i.TEXTURE_2D,0,tt,Q.width,Q.height,0,gt,I,Q.data);else if(v.isCompressedTexture)if(v.isCompressedArrayTexture){ft&&mt&&e.texStorage3D(i.TEXTURE_2D_ARRAY,Qt,tt,xt[0].width,xt[0].height,Q.depth);for(let ht=0,Ot=xt.length;ht<Ot;ht++)if(J=xt[ht],v.format!==Qn)if(gt!==null)if(ft){if(Nt)if(v.layerUpdates.size>0){let jt=Vc(J.width,J.height,v.format,v.type);for(let bt of v.layerUpdates){let de=J.data.subarray(bt*jt/J.data.BYTES_PER_ELEMENT,(bt+1)*jt/J.data.BYTES_PER_ELEMENT);e.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,ht,0,0,bt,J.width,J.height,1,gt,de)}}else e.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,ht,0,0,0,J.width,J.height,Q.depth,gt,J.data)}else e.compressedTexImage3D(i.TEXTURE_2D_ARRAY,ht,tt,J.width,J.height,Q.depth,0,J.data,0,0);else Ht("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else ft?Nt&&e.texSubImage3D(i.TEXTURE_2D_ARRAY,ht,0,0,0,J.width,J.height,Q.depth,gt,I,J.data):e.texImage3D(i.TEXTURE_2D_ARRAY,ht,tt,J.width,J.height,Q.depth,0,gt,I,J.data);v.layerUpdates.size>0&&v.clearLayerUpdates()}else{ft&&mt&&e.texStorage2D(i.TEXTURE_2D,Qt,tt,xt[0].width,xt[0].height);for(let ht=0,Ot=xt.length;ht<Ot;ht++)J=xt[ht],v.format!==Qn?gt!==null?ft?Nt&&e.compressedTexSubImage2D(i.TEXTURE_2D,ht,0,0,J.width,J.height,gt,J.data):e.compressedTexImage2D(i.TEXTURE_2D,ht,tt,J.width,J.height,0,J.data):Ht("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):ft?Nt&&e.texSubImage2D(i.TEXTURE_2D,ht,0,0,J.width,J.height,gt,I,J.data):e.texImage2D(i.TEXTURE_2D,ht,tt,J.width,J.height,0,gt,I,J.data)}else if(v.isDataArrayTexture)if(ft){if(mt&&e.texStorage3D(i.TEXTURE_2D_ARRAY,Qt,tt,Q.width,Q.height,Q.depth),Nt)if(v.layerUpdates.size>0){let ht=Vc(Q.width,Q.height,v.format,v.type);for(let Ot of v.layerUpdates){let jt=Q.data.subarray(Ot*ht/Q.data.BYTES_PER_ELEMENT,(Ot+1)*ht/Q.data.BYTES_PER_ELEMENT);e.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,Ot,Q.width,Q.height,1,gt,I,jt)}v.clearLayerUpdates()}else e.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,0,Q.width,Q.height,Q.depth,gt,I,Q.data)}else e.texImage3D(i.TEXTURE_2D_ARRAY,0,tt,Q.width,Q.height,Q.depth,0,gt,I,Q.data);else if(v.isData3DTexture)ft?(mt&&e.texStorage3D(i.TEXTURE_3D,Qt,tt,Q.width,Q.height,Q.depth),Nt&&e.texSubImage3D(i.TEXTURE_3D,0,0,0,0,Q.width,Q.height,Q.depth,gt,I,Q.data)):e.texImage3D(i.TEXTURE_3D,0,tt,Q.width,Q.height,Q.depth,0,gt,I,Q.data);else if(v.isFramebufferTexture){if(mt)if(ft)e.texStorage2D(i.TEXTURE_2D,Qt,tt,Q.width,Q.height);else{let ht=Q.width,Ot=Q.height;for(let jt=0;jt<Qt;jt++)e.texImage2D(i.TEXTURE_2D,jt,tt,ht,Ot,0,gt,I,null),ht>>=1,Ot>>=1}}else if(v.isHTMLTexture){if("texElementImage2D"in i){let ht=i.canvas;if(ht.hasAttribute("layoutsubtree")||ht.setAttribute("layoutsubtree","true"),Q.parentNode!==ht){ht.appendChild(Q),d.add(v),ht.onpaint=Ot=>{let jt=Ot.changedElements;for(let bt of d)jt.includes(bt.image)&&(bt.needsUpdate=!0)},ht.requestPaint();return}if(i.texElementImage2D.length===3)i.texElementImage2D(i.TEXTURE_2D,i.RGBA8,Q);else{let jt=i.RGBA,bt=i.RGBA,de=i.UNSIGNED_BYTE;i.texElementImage2D(i.TEXTURE_2D,0,jt,bt,de,Q)}i.texParameteri(i.TEXTURE_2D,i.TEXTURE_MIN_FILTER,i.LINEAR),i.texParameteri(i.TEXTURE_2D,i.TEXTURE_WRAP_S,i.CLAMP_TO_EDGE),i.texParameteri(i.TEXTURE_2D,i.TEXTURE_WRAP_T,i.CLAMP_TO_EDGE)}}else if(xt.length>0){if(ft&&mt){let ht=$t(xt[0]);e.texStorage2D(i.TEXTURE_2D,Qt,tt,ht.width,ht.height)}for(let ht=0,Ot=xt.length;ht<Ot;ht++)J=xt[ht],ft?Nt&&e.texSubImage2D(i.TEXTURE_2D,ht,0,0,gt,I,J):e.texImage2D(i.TEXTURE_2D,ht,tt,gt,I,J);v.generateMipmaps=!1}else if(ft){if(mt){let ht=$t(Q);e.texStorage2D(i.TEXTURE_2D,Qt,tt,ht.width,ht.height)}Nt&&e.texSubImage2D(i.TEXTURE_2D,0,0,0,gt,I,Q)}else e.texImage2D(i.TEXTURE_2D,0,tt,gt,I,Q);T(v)&&v.mipmapsAutoUpdate===!0&&M(lt),vt.__version=pt.version,v.onUpdate&&v.onUpdate(v)}A.__version=v.version}function tn(A,v,H){if(v.image.length!==6)return;let lt=re(A,v),it=v.source;e.bindTexture(i.TEXTURE_CUBE_MAP,A.__webglTexture,i.TEXTURE0+H);let pt=n.get(it);if(it.version!==pt.__version||lt===!0){e.activeTexture(i.TEXTURE0+H);let vt=ie.getPrimaries(ie.workingColorSpace),j=v.colorSpace===Ai?null:ie.getPrimaries(v.colorSpace),Q=v.colorSpace===Ai||vt===j?i.NONE:i.BROWSER_DEFAULT_WEBGL;e.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,v.flipY),e.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,v.premultiplyAlpha),e.pixelStorei(i.UNPACK_ALIGNMENT,v.unpackAlignment),e.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,Q);let gt=v.isCompressedTexture||v.image[0].isCompressedTexture,I=v.image[0]&&v.image[0].isDataTexture,tt=[];for(let bt=0;bt<6;bt++)!gt&&!I?tt[bt]=y(v.image[bt],!0,s.maxCubemapSize):tt[bt]=I?v.image[bt].image:v.image[bt],tt[bt]=kt(v,tt[bt]);let J=tt[0],xt=r.convert(v.format,v.colorSpace),ft=r.convert(v.type),mt=E(v.internalFormat,xt,ft,v.normalized,v.colorSpace),Nt=v.isVideoTexture!==!0,Qt=pt.__version===void 0||lt===!0,ht=it.dataReady,Ot=b(v,J);Ft(i.TEXTURE_CUBE_MAP,v);let jt;if(v.isDepthTexture){if(mt=x(v.format===Ti,v.type),Qt)if(Nt)e.texStorage2D(i.TEXTURE_CUBE_MAP,1,mt,J.width,J.height);else for(let bt=0;bt<6;bt++)e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,mt,J.width,J.height,0,xt,ft,null)}else if(gt){Nt&&Qt&&e.texStorage2D(i.TEXTURE_CUBE_MAP,Ot,mt,J.width,J.height);for(let bt=0;bt<6;bt++){jt=tt[bt].mipmaps;for(let de=0;de<jt.length;de++){let Ge=jt[de];v.format!==Qn?xt!==null?Nt?ht&&e.compressedTexSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de,0,0,Ge.width,Ge.height,xt,Ge.data):e.compressedTexImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de,mt,Ge.width,Ge.height,0,Ge.data):Ht("WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):Nt?ht&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de,0,0,Ge.width,Ge.height,xt,ft,Ge.data):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de,mt,Ge.width,Ge.height,0,xt,ft,Ge.data)}}}else{if(jt=v.mipmaps,Nt&&Qt){jt.length>0&&Ot++;let bt=$t(tt[0]);e.texStorage2D(i.TEXTURE_CUBE_MAP,Ot,mt,bt.width,bt.height)}for(let bt=0;bt<6;bt++)if(I){Nt?ht&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,0,0,tt[bt].width,tt[bt].height,xt,ft,tt[bt].data):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,mt,tt[bt].width,tt[bt].height,0,xt,ft,tt[bt].data);for(let de=0;de<jt.length;de++){let Li=jt[de].image[bt].image;Nt?ht&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de+1,0,0,Li.width,Li.height,xt,ft,Li.data):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de+1,mt,Li.width,Li.height,0,xt,ft,Li.data)}}else{Nt?ht&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,0,0,xt,ft,tt[bt]):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,mt,xt,ft,tt[bt]);for(let de=0;de<jt.length;de++){let Ge=jt[de];Nt?ht&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de+1,0,0,xt,ft,Ge.image[bt]):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de+1,mt,xt,ft,Ge.image[bt])}}}T(v)&&v.mipmapsAutoUpdate===!0&&M(i.TEXTURE_CUBE_MAP),pt.__version=it.version,v.onUpdate&&v.onUpdate(v)}A.__version=v.version}function _e(A,v,H,lt,it,pt){let vt=r.convert(H.format,H.colorSpace),j=r.convert(H.type),Q=E(H.internalFormat,vt,j,H.normalized,H.colorSpace),gt=n.get(v),I=n.get(H);if(I.__renderTarget=v,!gt.__hasExternalTextures){let tt=Math.max(1,v.width>>pt),J=Math.max(1,v.height>>pt);it===i.TEXTURE_3D||it===i.TEXTURE_2D_ARRAY?e.texImage3D(it,pt,Q,tt,J,v.depth,0,vt,j,null):e.texImage2D(it,pt,Q,tt,J,0,vt,j,null)}e.bindFramebuffer(i.FRAMEBUFFER,A),St(v)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,lt,it,I.__webglTexture,0,we(v)):(it===i.TEXTURE_2D||it>=i.TEXTURE_CUBE_MAP_POSITIVE_X&&it<=i.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&i.framebufferTexture2D(i.FRAMEBUFFER,lt,it,I.__webglTexture,pt),e.bindFramebuffer(i.FRAMEBUFFER,null)}function $e(A,v,H){if(i.bindRenderbuffer(i.RENDERBUFFER,A),v.depthBuffer){let lt=v.depthTexture,it=lt&&lt.isDepthTexture?lt.type:null,pt=x(v.stencilBuffer,it),vt=v.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;St(v)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,we(v),pt,v.width,v.height):H?i.renderbufferStorageMultisample(i.RENDERBUFFER,we(v),pt,v.width,v.height):i.renderbufferStorage(i.RENDERBUFFER,pt,v.width,v.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,vt,i.RENDERBUFFER,A)}else{let lt=v.textures;for(let it=0;it<lt.length;it++){let pt=lt[it],vt=r.convert(pt.format,pt.colorSpace),j=r.convert(pt.type),Q=E(pt.internalFormat,vt,j,pt.normalized,pt.colorSpace);St(v)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,we(v),Q,v.width,v.height):H?i.renderbufferStorageMultisample(i.RENDERBUFFER,we(v),Q,v.width,v.height):i.renderbufferStorage(i.RENDERBUFFER,Q,v.width,v.height)}}i.bindRenderbuffer(i.RENDERBUFFER,null)}function Re(A,v,H){let lt=v.isWebGLCubeRenderTarget===!0;if(e.bindFramebuffer(i.FRAMEBUFFER,A),!(v.depthTexture&&v.depthTexture.isDepthTexture))throw new Error("THREE.WebGLTextures: renderTarget.depthTexture must be an instance of THREE.DepthTexture.");let it=n.get(v.depthTexture);it.__renderTarget=v;let pt=lt?v.depthTexture.image[0]:v.depthTexture.image;(!it.__webglTexture||pt.width!==v.width||pt.height!==v.height)&&(pt.width=v.width,pt.height=v.height,v.depthTexture.needsUpdate=!0),lt?K(v.depthTexture,0):F(v.depthTexture,0);let vt=it.__webglTexture,j=we(v),Q=lt?i.TEXTURE_CUBE_MAP_POSITIVE_X+H:i.TEXTURE_2D,gt=v.depthTexture.format===Ti?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;if(v.depthTexture.format===vi)St(v)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,gt,Q,vt,0,j):i.framebufferTexture2D(i.FRAMEBUFFER,gt,Q,vt,0);else if(v.depthTexture.format===Ti)St(v)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,gt,Q,vt,0,j):i.framebufferTexture2D(i.FRAMEBUFFER,gt,Q,vt,0);else throw new Error("THREE.WebGLTextures: Unknown depthTexture format.")}function Pn(A){let v=n.get(A),H=A.isWebGLCubeRenderTarget===!0;if(v.__boundDepthTexture!==A.depthTexture){let lt=A.depthTexture;if(v.__depthDisposeCallback&&v.__depthDisposeCallback(),lt){let it=()=>{delete v.__boundDepthTexture,delete v.__depthDisposeCallback,lt.removeEventListener("dispose",it)};lt.addEventListener("dispose",it),v.__depthDisposeCallback=it}v.__boundDepthTexture=lt}if(A.depthTexture&&!v.__autoAllocateDepthBuffer)if(H)for(let lt=0;lt<6;lt++)Re(v.__webglFramebuffer[lt],A,lt);else A.texture.mipmaps.length>0?Re(v.__webglFramebuffer[0],A,0):Re(v.__webglFramebuffer,A,0);else if(H){v.__webglDepthbuffer=[];for(let lt=0;lt<6;lt++)if(e.bindFramebuffer(i.FRAMEBUFFER,v.__webglFramebuffer[lt]),v.__webglDepthbuffer[lt]===void 0)v.__webglDepthbuffer[lt]=i.createRenderbuffer(),$e(v.__webglDepthbuffer[lt],A,!1);else{let it=A.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,pt=v.__webglDepthbuffer[lt];i.bindRenderbuffer(i.RENDERBUFFER,pt),i.framebufferRenderbuffer(i.FRAMEBUFFER,it,i.RENDERBUFFER,pt)}}else if(A.texture.mipmaps.length>0?e.bindFramebuffer(i.FRAMEBUFFER,v.__webglFramebuffer[0]):e.bindFramebuffer(i.FRAMEBUFFER,v.__webglFramebuffer),v.__webglDepthbuffer===void 0)v.__webglDepthbuffer=i.createRenderbuffer(),$e(v.__webglDepthbuffer,A,!1);else{let it=A.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,pt=v.__webglDepthbuffer;i.bindRenderbuffer(i.RENDERBUFFER,pt),i.framebufferRenderbuffer(i.FRAMEBUFFER,it,i.RENDERBUFFER,pt)}e.bindFramebuffer(i.FRAMEBUFFER,null)}function Ln(A,v,H){let lt=n.get(A);v!==void 0&&_e(lt.__webglFramebuffer,A,A.texture,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,0),H!==void 0&&Pn(A)}function Dn(A){let v=A.texture,H=n.get(A),lt=n.get(v);A.addEventListener("dispose",N),P(A);let it=A.textures,pt=A.isWebGLCubeRenderTarget===!0,vt=it.length>1;if(vt||(lt.__webglTexture===void 0&&(lt.__webglTexture=i.createTexture()),lt.__version=v.version,a.memory.textures++),pt){H.__webglFramebuffer=[];for(let j=0;j<6;j++)if(v.mipmaps.length>0){H.__webglFramebuffer[j]=[];for(let Q=0;Q<v.mipmaps.length;Q++)H.__webglFramebuffer[j][Q]=i.createFramebuffer()}else H.__webglFramebuffer[j]=i.createFramebuffer()}else{if(v.mipmaps.length>0){H.__webglFramebuffer=[];for(let j=0;j<v.mipmaps.length;j++)H.__webglFramebuffer[j]=i.createFramebuffer()}else H.__webglFramebuffer=i.createFramebuffer();if(vt)for(let j=0,Q=it.length;j<Q;j++){let gt=n.get(it[j]);gt.__webglTexture===void 0&&(gt.__webglTexture=i.createTexture(),a.memory.textures++)}if(A.samples>0&&St(A)===!1){H.__webglMultisampledFramebuffer=i.createFramebuffer(),H.__webglColorRenderbuffer=[],e.bindFramebuffer(i.FRAMEBUFFER,H.__webglMultisampledFramebuffer);for(let j=0;j<it.length;j++){let Q=it[j];H.__webglColorRenderbuffer[j]=i.createRenderbuffer(),i.bindRenderbuffer(i.RENDERBUFFER,H.__webglColorRenderbuffer[j]);let gt=r.convert(Q.format,Q.colorSpace),I=r.convert(Q.type),tt=E(Q.internalFormat,gt,I,Q.normalized,Q.colorSpace,A.isXRRenderTarget===!0),J=we(A);i.renderbufferStorageMultisample(i.RENDERBUFFER,J,tt,A.width,A.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+j,i.RENDERBUFFER,H.__webglColorRenderbuffer[j])}i.bindRenderbuffer(i.RENDERBUFFER,null),A.depthBuffer&&(H.__webglDepthRenderbuffer=i.createRenderbuffer(),$e(H.__webglDepthRenderbuffer,A,!0)),e.bindFramebuffer(i.FRAMEBUFFER,null)}}if(pt){e.bindTexture(i.TEXTURE_CUBE_MAP,lt.__webglTexture),Ft(i.TEXTURE_CUBE_MAP,v);for(let j=0;j<6;j++)if(v.mipmaps.length>0)for(let Q=0;Q<v.mipmaps.length;Q++)_e(H.__webglFramebuffer[j][Q],A,v,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+j,Q);else _e(H.__webglFramebuffer[j],A,v,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+j,0);T(v)?M(i.TEXTURE_CUBE_MAP):v.mipmaps.length>0&&i.texParameteri(i.TEXTURE_CUBE_MAP,i.TEXTURE_MAX_LEVEL,v.mipmaps.length-1),e.unbindTexture()}else if(vt){for(let j=0,Q=it.length;j<Q;j++){let gt=it[j],I=n.get(gt),tt=i.TEXTURE_2D;(A.isWebGL3DRenderTarget||A.isWebGLArrayRenderTarget)&&(tt=A.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),e.bindTexture(tt,I.__webglTexture),Ft(tt,gt),_e(H.__webglFramebuffer,A,gt,i.COLOR_ATTACHMENT0+j,tt,0),T(gt)&&M(tt)}e.unbindTexture()}else{let j=i.TEXTURE_2D;if((A.isWebGL3DRenderTarget||A.isWebGLArrayRenderTarget)&&(j=A.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),e.bindTexture(j,lt.__webglTexture),Ft(j,v),v.mipmaps.length>0)for(let Q=0;Q<v.mipmaps.length;Q++)_e(H.__webglFramebuffer[Q],A,v,i.COLOR_ATTACHMENT0,j,Q);else _e(H.__webglFramebuffer,A,v,i.COLOR_ATTACHMENT0,j,0);T(v)?M(j):v.mipmaps.length>0&&i.texParameteri(j,i.TEXTURE_MAX_LEVEL,v.mipmaps.length-1),e.unbindTexture()}A.depthBuffer&&Pn(A)}function B(A){let v=A.textures;for(let H=0,lt=v.length;H<lt;H++){let it=v[H];if(T(it)&&it.mipmapsAutoUpdate===!0){let pt=w(A),vt=n.get(it).__webglTexture;e.bindTexture(pt,vt),M(pt),e.unbindTexture()}}}let Nn=[];function be(A){if(A.samples>0){if(St(A)===!1){let v=A.textures,H=A.width,lt=A.height,it=i.COLOR_BUFFER_BIT,pt=A.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,vt=n.get(A),j=v.length>1;if(j)for(let gt=0;gt<v.length;gt++)e.bindFramebuffer(i.FRAMEBUFFER,vt.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+gt,i.RENDERBUFFER,null),e.bindFramebuffer(i.FRAMEBUFFER,vt.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+gt,i.TEXTURE_2D,null,0);e.bindFramebuffer(i.READ_FRAMEBUFFER,vt.__webglMultisampledFramebuffer),A.texture.mipmaps.length>0?e.bindFramebuffer(i.DRAW_FRAMEBUFFER,vt.__webglFramebuffer[0]):e.bindFramebuffer(i.DRAW_FRAMEBUFFER,vt.__webglFramebuffer);for(let gt=0;gt<v.length;gt++){if(A.resolveDepthBuffer&&(A.depthBuffer&&(it|=i.DEPTH_BUFFER_BIT),A.stencilBuffer&&A.resolveStencilBuffer&&(it|=i.STENCIL_BUFFER_BIT)),j){i.framebufferRenderbuffer(i.READ_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.RENDERBUFFER,vt.__webglColorRenderbuffer[gt]);let I=n.get(v[gt]).__webglTexture;i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,I,0)}i.blitFramebuffer(0,0,H,lt,0,0,H,lt,it,i.NEAREST),l===!0&&(Nn.length=0,Nn.push(i.COLOR_ATTACHMENT0+gt),A.depthBuffer&&A.storeMultisampledDepthBuffer===!1&&Nn.push(pt),i.invalidateFramebuffer(i.READ_FRAMEBUFFER,Nn))}if(e.bindFramebuffer(i.READ_FRAMEBUFFER,null),e.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),j)for(let gt=0;gt<v.length;gt++){e.bindFramebuffer(i.FRAMEBUFFER,vt.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+gt,i.RENDERBUFFER,vt.__webglColorRenderbuffer[gt]);let I=n.get(v[gt]).__webglTexture;e.bindFramebuffer(i.FRAMEBUFFER,vt.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+gt,i.TEXTURE_2D,I,0)}e.bindFramebuffer(i.DRAW_FRAMEBUFFER,vt.__webglMultisampledFramebuffer)}else if(A.depthBuffer&&A.storeMultisampledDepthBuffer===!1&&l){let v=A.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,[v])}}}function we(A){return Math.min(s.maxSamples,A.samples)}function St(A){let v=n.get(A);return A.samples>0&&t.has("WEBGL_multisampled_render_to_texture")===!0&&v.__useRenderToTexture!==!1}function Oe(A){let v=a.render.frame;h.get(A)!==v&&(h.set(A,v),A.update())}function kt(A,v){let H=A.colorSpace,lt=A.format,it=A.type;return A.isCompressedTexture===!0||A.isVideoTexture===!0||H!==Er&&H!==Ai&&(ie.getTransfer(H)===ue?(lt!==Qn||it!==_n)&&Ht("WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):Wt("WebGLTextures: Unsupported texture color space:",H)),v}function $t(A){return typeof HTMLImageElement<"u"&&A instanceof HTMLImageElement?(c.width=A.naturalWidth||A.width,c.height=A.naturalHeight||A.height):typeof VideoFrame<"u"&&A instanceof VideoFrame?(c.width=A.displayWidth,c.height=A.displayHeight):(c.width=A.width,c.height=A.height),c}this.allocateTextureUnit=Vt,this.resetTextureUnits=et,this.getTextureUnits=rt,this.setTextureUnits=Ct,this.setTexture2D=F,this.setTexture2DArray=Y,this.setTexture3D=nt,this.setTextureCube=K,this.rebindTextures=Ln,this.setupRenderTarget=Dn,this.updateRenderTargetMipmap=B,this.updateMultisampleRenderTarget=be,this.setupDepthRenderbuffer=Pn,this.setupFrameBufferTexture=_e,this.useMultisampledRTT=St,this.dispose=X}function F_(i,t){function e(n,s=Ai){let r,a=ie.getTransfer(s);if(n===_n)return i.UNSIGNED_BYTE;if(n===Ao)return i.UNSIGNED_SHORT_4_4_4_4;if(n===Ro)return i.UNSIGNED_SHORT_5_5_5_1;if(n===Rc)return i.UNSIGNED_INT_5_9_9_9_REV;if(n===Cc)return i.UNSIGNED_INT_10F_11F_11F_REV;if(n===Tc)return i.BYTE;if(n===Ac)return i.SHORT;if(n===Qs)return i.UNSIGNED_SHORT;if(n===To)return i.INT;if(n===Kn)return i.UNSIGNED_INT;if(n===Vn)return i.FLOAT;if(n===jn)return i.HALF_FLOAT;if(n===Ic)return i.ALPHA;if(n===Pc)return i.RGB;if(n===Qn)return i.RGBA;if(n===vi)return i.DEPTH_COMPONENT;if(n===Ti)return i.DEPTH_STENCIL;if(n===Co)return i.RED;if(n===Io)return i.RED_INTEGER;if(n===Yi)return i.RG;if(n===Po)return i.RG_INTEGER;if(n===Lo)return i.RGBA_INTEGER;if(n===qr||n===Yr||n===$r||n===Zr)if(a===ue)if(r=t.get("WEBGL_compressed_texture_s3tc_srgb"),r!==null){if(n===qr)return r.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(n===Yr)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(n===$r)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(n===Zr)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else return null;else if(r=t.get("WEBGL_compressed_texture_s3tc"),r!==null){if(n===qr)return r.COMPRESSED_RGB_S3TC_DXT1_EXT;if(n===Yr)return r.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(n===$r)return r.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(n===Zr)return r.COMPRESSED_RGBA_S3TC_DXT5_EXT}else return null;if(n===Do||n===No||n===Uo||n===Fo)if(r=t.get("WEBGL_compressed_texture_pvrtc"),r!==null){if(n===Do)return r.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(n===No)return r.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(n===Uo)return r.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(n===Fo)return r.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}else return null;if(n===Oo||n===Bo||n===ko||n===zo||n===Ho||n===Jr||n===Go)if(r=t.get("WEBGL_compressed_texture_etc"),r!==null){if(n===Oo||n===Bo)return a===ue?r.COMPRESSED_SRGB8_ETC2:r.COMPRESSED_RGB8_ETC2;if(n===ko)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:r.COMPRESSED_RGBA8_ETC2_EAC;if(n===zo)return r.COMPRESSED_R11_EAC;if(n===Ho)return r.COMPRESSED_SIGNED_R11_EAC;if(n===Jr)return r.COMPRESSED_RG11_EAC;if(n===Go)return r.COMPRESSED_SIGNED_RG11_EAC}else return null;if(n===Vo||n===Wo||n===Xo||n===qo||n===Yo||n===$o||n===Zo||n===Jo||n===Ko||n===jo||n===Qo||n===tl||n===el||n===nl)if(r=t.get("WEBGL_compressed_texture_astc"),r!==null){if(n===Vo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:r.COMPRESSED_RGBA_ASTC_4x4_KHR;if(n===Wo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:r.COMPRESSED_RGBA_ASTC_5x4_KHR;if(n===Xo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:r.COMPRESSED_RGBA_ASTC_5x5_KHR;if(n===qo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:r.COMPRESSED_RGBA_ASTC_6x5_KHR;if(n===Yo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:r.COMPRESSED_RGBA_ASTC_6x6_KHR;if(n===$o)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:r.COMPRESSED_RGBA_ASTC_8x5_KHR;if(n===Zo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:r.COMPRESSED_RGBA_ASTC_8x6_KHR;if(n===Jo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:r.COMPRESSED_RGBA_ASTC_8x8_KHR;if(n===Ko)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:r.COMPRESSED_RGBA_ASTC_10x5_KHR;if(n===jo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:r.COMPRESSED_RGBA_ASTC_10x6_KHR;if(n===Qo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:r.COMPRESSED_RGBA_ASTC_10x8_KHR;if(n===tl)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:r.COMPRESSED_RGBA_ASTC_10x10_KHR;if(n===el)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:r.COMPRESSED_RGBA_ASTC_12x10_KHR;if(n===nl)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:r.COMPRESSED_RGBA_ASTC_12x12_KHR}else return null;if(n===il||n===sl||n===rl)if(r=t.get("EXT_texture_compression_bptc"),r!==null){if(n===il)return a===ue?r.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:r.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(n===sl)return r.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(n===rl)return r.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}else return null;if(n===al||n===ol||n===Kr||n===ll)if(r=t.get("EXT_texture_compression_rgtc"),r!==null){if(n===al)return r.COMPRESSED_RED_RGTC1_EXT;if(n===ol)return r.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(n===Kr)return r.COMPRESSED_RED_GREEN_RGTC2_EXT;if(n===ll)return r.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}else return null;return n===ms?i.UNSIGNED_INT_24_8:i[n]!==void 0?i[n]:null}return{convert:e}}var O_=`
void main() {

	gl_Position = vec4( position, 1.0 );

}`,B_=`
uniform sampler2DArray depthColor;
uniform float depthWidth;
uniform float depthHeight;

void main() {

	vec2 coord = vec2( gl_FragCoord.x / depthWidth, gl_FragCoord.y / depthHeight );

	if ( coord.x >= 1.0 ) {

		gl_FragDepth = texture( depthColor, vec3( coord.x - 1.0, coord.y, 1 ) ).r;

	} else {

		gl_FragDepth = texture( depthColor, vec3( coord.x, coord.y, 0 ) ).r;

	}

}`,ih=class{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(t,e){if(this.texture===null){let n=new Fr(t.texture);(t.depthNear!==e.depthNear||t.depthFar!==e.depthFar)&&(this.depthNear=t.depthNear,this.depthFar=t.depthFar),this.texture=n}}getMesh(t){if(this.texture!==null&&this.mesh===null){let e=t.cameras[0].viewport,n=new ri({vertexShader:O_,fragmentShader:B_,uniforms:{depthColor:{value:this.texture},depthWidth:{value:e.z},depthHeight:{value:e.w}}});this.mesh=new Jt(new Rn(20,20),n)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}},sh=class extends si{constructor(t,e){super();let n=this,s=null,r=1,a=null,o="local-floor",l=1,c=null,h=null,d=null,u=null,f=null,m=null,_=typeof XRWebGLBinding<"u",p=new ih,g={},y=e.getContextAttributes(),T=null,M=null,w=[],E=[],x=new Zt,b=null,P=null,C=new Je;C.viewport=new Ee;let D=new Je;D.viewport=new Ee;let N=[C,D],V=new vo,L=null,X=null;this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(R){let F=w[R];return F===void 0&&(F=new Ws,w[R]=F),F.getTargetRaySpace()},this.getControllerGrip=function(R){let F=w[R];return F===void 0&&(F=new Ws,w[R]=F),F.getGripSpace()},this.getHand=function(R){let F=w[R];return F===void 0&&(F=new Ws,w[R]=F),F.getHandSpace()};function Z(R){let F=E.indexOf(R.inputSource);if(F===-1)return;let Y=w[F];Y!==void 0&&(Y.update(R.inputSource,R.frame,c||a),Y.dispatchEvent({type:R.type,data:R.inputSource}))}function W(){s.removeEventListener("select",Z),s.removeEventListener("selectstart",Z),s.removeEventListener("selectend",Z),s.removeEventListener("squeeze",Z),s.removeEventListener("squeezestart",Z),s.removeEventListener("squeezeend",Z),s.removeEventListener("end",W),s.removeEventListener("inputsourceschange",at);for(let R=0;R<w.length;R++){let F=E[R];F!==null&&(E[R]=null,w[R].disconnect(F))}L=null,X=null,p.reset();for(let R in g)delete g[R];if(t.setRenderTarget(T),f=null,u=null,d=null,s=null,M=null,Vt.stop(),n.isPresenting=!1,t.setPixelRatio(b),t.setSize(x.width,x.height,!1),P!==null){let R=P.camera;R.fov=P.fov,R.zoom=P.zoom,R.updateProjectionMatrix(),P=null}n.dispatchEvent({type:"sessionend"})}this.setFramebufferScaleFactor=function(R){r=R,n.isPresenting===!0&&Ht("WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(R){o=R,n.isPresenting===!0&&Ht("WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return c||a},this.setReferenceSpace=function(R){c=R},this.getBaseLayer=function(){return u!==null?u:f},this.getBinding=function(){return d===null&&_&&(d=new XRWebGLBinding(s,e)),d},this.getFrame=function(){return m},this.getSession=function(){return s},this.setSession=async function(R){if(s=R,s!==null){if(T=t.getRenderTarget(),s.addEventListener("select",Z),s.addEventListener("selectstart",Z),s.addEventListener("selectend",Z),s.addEventListener("squeeze",Z),s.addEventListener("squeezestart",Z),s.addEventListener("squeezeend",Z),s.addEventListener("end",W),s.addEventListener("inputsourceschange",at),y.xrCompatible!==!0&&await e.makeXRCompatible(),b=t.getPixelRatio(),t.getSize(x),_&&"createProjectionLayer"in XRWebGLBinding.prototype){let Y=null,nt=null,K=null;y.depth&&(K=y.stencil?e.DEPTH24_STENCIL8:e.DEPTH_COMPONENT24,Y=y.stencil?Ti:vi,nt=y.stencil?ms:Kn);let ut={colorFormat:e.RGBA8,depthFormat:K,scaleFactor:r};d=this.getBinding(),u=d.createProjectionLayer(ut),s.updateRenderState({layers:[u]}),t.setPixelRatio(1),t.setSize(u.textureWidth,u.textureHeight,!1),M=new An(u.textureWidth,u.textureHeight,{format:Qn,type:_n,depthTexture:new wi(u.textureWidth,u.textureHeight,nt,void 0,void 0,void 0,void 0,void 0,void 0,Y),stencilBuffer:y.stencil,colorSpace:t.outputColorSpace,samples:y.antialias?4:0,resolveDepthBuffer:u.ignoreDepthValues===!1,resolveStencilBuffer:u.ignoreDepthValues===!1,storeMultisampledDepthBuffer:u.ignoreDepthValues===!1,storeMultisampledStencilBuffer:u.ignoreDepthValues===!1})}else{let Y={antialias:y.antialias,alpha:!0,depth:y.depth,stencil:y.stencil,framebufferScaleFactor:r};f=new XRWebGLLayer(s,e,Y),s.updateRenderState({baseLayer:f}),t.setPixelRatio(1),t.setSize(f.framebufferWidth,f.framebufferHeight,!1),M=new An(f.framebufferWidth,f.framebufferHeight,{format:Qn,type:_n,colorSpace:t.outputColorSpace,stencilBuffer:y.stencil,resolveDepthBuffer:f.ignoreDepthValues===!1,resolveStencilBuffer:f.ignoreDepthValues===!1,storeMultisampledDepthBuffer:f.ignoreDepthValues===!1,storeMultisampledStencilBuffer:f.ignoreDepthValues===!1})}M.isXRRenderTarget=!0,this.setFoveation(l),c=null,a=await s.requestReferenceSpace(o),Vt.setContext(s),Vt.start(),n.isPresenting=!0,n.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(s!==null)return s.environmentBlendMode},this.getDepthTexture=function(){return p.getDepthTexture()};function at(R){for(let F=0;F<R.removed.length;F++){let Y=R.removed[F],nt=E.indexOf(Y);nt>=0&&(E[nt]=null,w[nt].disconnect(Y))}for(let F=0;F<R.added.length;F++){let Y=R.added[F],nt=E.indexOf(Y);if(nt===-1){for(let ut=0;ut<w.length;ut++)if(ut>=E.length){E.push(Y),nt=ut;break}else if(E[ut]===null){E[ut]=Y,nt=ut;break}if(nt===-1)break}let K=w[nt];K&&K.connect(Y)}}function $(R,F){F===null?R.matrixWorld.copy(R.matrix):R.matrixWorld.multiplyMatrices(F.matrixWorld,R.matrix),R.matrixWorldInverse.copy(R.matrixWorld).invert()}this.updateCamera=function(R){if(s===null)return;let F=R.near,Y=R.far;p.texture!==null&&(p.depthNear>0&&(F=p.depthNear),p.depthFar>0&&(Y=p.depthFar)),V.near=D.near=C.near=F,V.far=D.far=C.far=Y,(L!==V.near||X!==V.far)&&(s.updateRenderState({depthNear:V.near,depthFar:V.far}),L=V.near,X=V.far),V.layers.mask=R.layers.mask|6,C.layers.mask=V.layers.mask&-5,D.layers.mask=V.layers.mask&-3;let nt=R.parent,K=V.cameras;$(V,nt);for(let ut=0;ut<K.length;ut++)$(K[ut],nt);V.projectionMatrix.copy(C.projectionMatrix),V.projectionMatrixInverse.copy(C.projectionMatrixInverse),P===null&&R.isPerspectiveCamera&&(P={camera:R,fov:R.fov,zoom:R.zoom}),et(R,V,nt)};function et(R,F,Y){Y===null?R.matrix.copy(F.matrixWorld):(R.matrix.copy(Y.matrixWorld),R.matrix.invert(),R.matrix.multiply(F.matrixWorld)),R.matrix.decompose(R.position,R.quaternion,R.scale),R.updateMatrixWorld(!0),R.projectionMatrix.copy(F.projectionMatrix),R.projectionMatrixInverse.copy(F.projectionMatrixInverse),R.isPerspectiveCamera&&(R.fov=Hs*2*Math.atan(1/R.projectionMatrix.elements[5]),R.zoom=1)}this.getCamera=function(){return V},this.getFoveation=function(){if(!(u===null&&f===null))return l},this.setFoveation=function(R){l=R,u!==null&&(u.fixedFoveation=R),f!==null&&f.fixedFoveation!==void 0&&(f.fixedFoveation=R)},this.hasDepthSensing=function(){return p.texture!==null},this.getDepthSensingMesh=function(){return p.getMesh(V)},this.getCameraTexture=function(R){return g[R]};let rt=null;function Ct(R,F){if(h=F.getViewerPose(c||a),m=F,h!==null){let Y=h.views;f!==null&&(t.setRenderTargetFramebuffer(M,f.framebuffer),t.setRenderTarget(M));let nt=!1;Y.length!==V.cameras.length&&(V.cameras.length=0,nt=!0);for(let yt=0;yt<Y.length;yt++){let Ft=Y[yt],re=null;if(f!==null)re=f.getViewport(Ft);else{let Ce=d.getViewSubImage(u,Ft);re=Ce.viewport,yt===0&&(t.setRenderTargetTextures(M,Ce.colorTexture,Ce.depthStencilTexture),t.setRenderTarget(M))}let zt=N[yt];zt===void 0&&(zt=new Je,zt.layers.enable(yt),zt.viewport=new Ee,N[yt]=zt),zt.matrix.fromArray(Ft.transform.matrix),zt.matrix.decompose(zt.position,zt.quaternion,zt.scale),zt.projectionMatrix.fromArray(Ft.projectionMatrix),zt.projectionMatrixInverse.copy(zt.projectionMatrix).invert(),zt.viewport.set(re.x,re.y,re.width,re.height),yt===0&&(V.matrix.copy(zt.matrix),V.matrix.decompose(V.position,V.quaternion,V.scale)),nt===!0&&V.cameras.push(zt)}let K=s.enabledFeatures;if(K&&K.includes("depth-sensing")&&s.depthUsage=="gpu-optimized"&&_){d=n.getBinding();let yt=d.getDepthInformation(Y[0]);yt&&yt.isValid&&yt.texture&&p.init(yt,s.renderState)}if(K&&K.includes("camera-access")&&_){t.state.unbindTexture(),d=n.getBinding();for(let yt=0;yt<Y.length;yt++){let Ft=Y[yt].camera;if(Ft){let re=g[Ft];re||(re=new Fr,g[Ft]=re);let zt=d.getCameraImage(Ft);re.sourceTexture=zt}}}}for(let Y=0;Y<w.length;Y++){let nt=E[Y],K=w[Y];nt!==null&&K!==void 0&&K.update(nt,F,c||a)}rt&&rt(R,F),F.detectedPlanes&&n.dispatchEvent({type:"planesdetected",data:F}),m=null}let Vt=new Rd;Vt.setAnimationLoop(Ct),this.setAnimationLoop=function(R){rt=R},this.dispose=function(){}}},k_=new ae,Bd=new Yt;Bd.set(-1,0,0,0,1,0,0,0,1);function z_(i,t){function e(p,g){p.matrixAutoUpdate===!0&&p.updateMatrix(),g.value.copy(p.matrix)}function n(p,g){g.color.getRGB(p.fogColor.value,zc(i)),g.isFog?(p.fogNear.value=g.near,p.fogFar.value=g.far):g.isFogExp2&&(p.fogDensity.value=g.density)}function s(p,g,y,T,M){g.isNodeMaterial?g.uniformsNeedUpdate=!1:g.isMeshBasicMaterial?r(p,g):g.isMeshLambertMaterial?(r(p,g),g.envMap&&(p.envMapIntensity.value=g.envMapIntensity)):g.isMeshToonMaterial?(r(p,g),d(p,g)):g.isMeshPhongMaterial?(r(p,g),h(p,g),g.envMap&&(p.envMapIntensity.value=g.envMapIntensity)):g.isMeshStandardMaterial?(r(p,g),u(p,g),g.isMeshPhysicalMaterial&&f(p,g,M)):g.isMeshMatcapMaterial?(r(p,g),m(p,g)):g.isMeshDepthMaterial?r(p,g):g.isMeshDistanceMaterial?(r(p,g),_(p,g)):g.isMeshNormalMaterial?r(p,g):g.isLineBasicMaterial?(a(p,g),g.isLineDashedMaterial&&o(p,g)):g.isPointsMaterial?l(p,g,y,T):g.isSpriteMaterial?c(p,g):g.isShadowMaterial?(p.color.value.copy(g.color),p.opacity.value=g.opacity):g.isShaderMaterial&&(g.uniformsNeedUpdate=!1)}function r(p,g){p.opacity.value=g.opacity,g.color&&p.diffuse.value.copy(g.color),g.emissive&&p.emissive.value.copy(g.emissive).multiplyScalar(g.emissiveIntensity),g.map&&(p.map.value=g.map,e(g.map,p.mapTransform)),g.alphaMap&&(p.alphaMap.value=g.alphaMap,e(g.alphaMap,p.alphaMapTransform)),g.bumpMap&&(p.bumpMap.value=g.bumpMap,e(g.bumpMap,p.bumpMapTransform),p.bumpScale.value=g.bumpScale,g.side===fn&&(p.bumpScale.value*=-1)),g.normalMap&&(p.normalMap.value=g.normalMap,e(g.normalMap,p.normalMapTransform),p.normalScale.value.copy(g.normalScale),g.side===fn&&p.normalScale.value.negate()),g.displacementMap&&(p.displacementMap.value=g.displacementMap,e(g.displacementMap,p.displacementMapTransform),p.displacementScale.value=g.displacementScale,p.displacementBias.value=g.displacementBias),g.emissiveMap&&(p.emissiveMap.value=g.emissiveMap,e(g.emissiveMap,p.emissiveMapTransform)),g.specularMap&&(p.specularMap.value=g.specularMap,e(g.specularMap,p.specularMapTransform)),g.alphaTest>0&&(p.alphaTest.value=g.alphaTest);let y=t.get(g),T=y.envMap,M=y.envMapRotation;T&&(p.envMap.value=T,p.envMapRotation.value.setFromMatrix4(k_.makeRotationFromEuler(M)).transpose(),T.isCubeTexture&&T.isRenderTargetTexture===!1&&p.envMapRotation.value.premultiply(Bd),p.reflectivity.value=g.reflectivity,p.ior.value=g.ior,p.refractionRatio.value=g.refractionRatio),g.lightMap&&(p.lightMap.value=g.lightMap,p.lightMapIntensity.value=g.lightMapIntensity,e(g.lightMap,p.lightMapTransform)),g.aoMap&&(p.aoMap.value=g.aoMap,p.aoMapIntensity.value=g.aoMapIntensity,e(g.aoMap,p.aoMapTransform))}function a(p,g){p.diffuse.value.copy(g.color),p.opacity.value=g.opacity,g.map&&(p.map.value=g.map,e(g.map,p.mapTransform))}function o(p,g){p.dashSize.value=g.dashSize,p.totalSize.value=g.dashSize+g.gapSize,p.scale.value=g.scale}function l(p,g,y,T){p.diffuse.value.copy(g.color),p.opacity.value=g.opacity,p.size.value=g.size*y,p.scale.value=T*.5,g.map&&(p.map.value=g.map,e(g.map,p.uvTransform)),g.alphaMap&&(p.alphaMap.value=g.alphaMap,e(g.alphaMap,p.alphaMapTransform)),g.alphaTest>0&&(p.alphaTest.value=g.alphaTest)}function c(p,g){p.diffuse.value.copy(g.color),p.opacity.value=g.opacity,p.rotation.value=g.rotation,g.map&&(p.map.value=g.map,e(g.map,p.mapTransform)),g.alphaMap&&(p.alphaMap.value=g.alphaMap,e(g.alphaMap,p.alphaMapTransform)),g.alphaTest>0&&(p.alphaTest.value=g.alphaTest)}function h(p,g){p.specular.value.copy(g.specular),p.shininess.value=Math.max(g.shininess,1e-4)}function d(p,g){g.gradientMap&&(p.gradientMap.value=g.gradientMap)}function u(p,g){p.metalness.value=g.metalness,g.metalnessMap&&(p.metalnessMap.value=g.metalnessMap,e(g.metalnessMap,p.metalnessMapTransform)),p.roughness.value=g.roughness,g.roughnessMap&&(p.roughnessMap.value=g.roughnessMap,e(g.roughnessMap,p.roughnessMapTransform)),g.envMap&&(p.envMapIntensity.value=g.envMapIntensity)}function f(p,g,y){p.ior.value=g.ior,g.diffuseRoughness>0&&(p.diffuseRoughness.value=g.diffuseRoughness,g.diffuseRoughnessMap&&(p.diffuseRoughnessMap.value=g.diffuseRoughnessMap,e(g.diffuseRoughnessMap,p.diffuseRoughnessMapTransform))),g.sheen>0&&(p.sheenColor.value.copy(g.sheenColor).multiplyScalar(g.sheen),p.sheenRoughness.value=g.sheenRoughness,g.sheenColorMap&&(p.sheenColorMap.value=g.sheenColorMap,e(g.sheenColorMap,p.sheenColorMapTransform)),g.sheenRoughnessMap&&(p.sheenRoughnessMap.value=g.sheenRoughnessMap,e(g.sheenRoughnessMap,p.sheenRoughnessMapTransform))),g.clearcoat>0&&(p.clearcoat.value=g.clearcoat,p.clearcoatRoughness.value=g.clearcoatRoughness,g.clearcoatMap&&(p.clearcoatMap.value=g.clearcoatMap,e(g.clearcoatMap,p.clearcoatMapTransform)),g.clearcoatRoughnessMap&&(p.clearcoatRoughnessMap.value=g.clearcoatRoughnessMap,e(g.clearcoatRoughnessMap,p.clearcoatRoughnessMapTransform)),g.clearcoatNormalMap&&(p.clearcoatNormalMap.value=g.clearcoatNormalMap,e(g.clearcoatNormalMap,p.clearcoatNormalMapTransform),p.clearcoatNormalScale.value.copy(g.clearcoatNormalScale),g.side===fn&&p.clearcoatNormalScale.value.negate())),g.dispersion>0&&(p.dispersion.value=g.dispersion),g.retroreflectivity>0&&(p.retroreflectivity.value=g.retroreflectivity),g.iridescence>0&&(p.iridescence.value=g.iridescence,p.iridescenceIOR.value=g.iridescenceIOR,p.iridescenceThicknessMinimum.value=g.iridescenceThicknessMinimum,p.iridescenceThicknessMaximum.value=g.iridescenceThicknessMaximum,g.iridescenceMap&&(p.iridescenceMap.value=g.iridescenceMap,e(g.iridescenceMap,p.iridescenceMapTransform)),g.iridescenceThicknessMap&&(p.iridescenceThicknessMap.value=g.iridescenceThicknessMap,e(g.iridescenceThicknessMap,p.iridescenceThicknessMapTransform))),g.transmission>0&&(p.transmission.value=g.transmission,p.transmissionSamplerMap.value=y.texture,p.transmissionSamplerSize.value.set(y.width,y.height),g.transmissionMap&&(p.transmissionMap.value=g.transmissionMap,e(g.transmissionMap,p.transmissionMapTransform)),p.thickness.value=g.thickness,g.thicknessMap&&(p.thicknessMap.value=g.thicknessMap,e(g.thicknessMap,p.thicknessMapTransform)),p.attenuationDistance.value=g.attenuationDistance,p.attenuationColor.value.copy(g.attenuationColor)),g.anisotropy>0&&(p.anisotropyVector.value.set(g.anisotropy*Math.cos(g.anisotropyRotation),g.anisotropy*Math.sin(g.anisotropyRotation)),g.anisotropyMap&&(p.anisotropyMap.value=g.anisotropyMap,e(g.anisotropyMap,p.anisotropyMapTransform))),p.specularIntensity.value=g.specularIntensity,p.specularColor.value.copy(g.specularColor),g.specularColorMap&&(p.specularColorMap.value=g.specularColorMap,e(g.specularColorMap,p.specularColorMapTransform)),g.specularIntensityMap&&(p.specularIntensityMap.value=g.specularIntensityMap,e(g.specularIntensityMap,p.specularIntensityMapTransform))}function m(p,g){g.matcap&&(p.matcap.value=g.matcap)}function _(p,g){let y=t.get(g).light;p.referencePosition.value.setFromMatrixPosition(y.matrixWorld),p.nearDistance.value=y.shadow.camera.near,p.farDistance.value=y.shadow.camera.far}return{refreshFogUniforms:n,refreshMaterialUniforms:s}}function H_(i,t,e,n){let s={},r={};function a(y,T){let M=T.program;n.uniformBlockBinding(y,M,s[y.id])}function o(y,T){let M=s[y.id];M===void 0&&(m(y),M=l(y),s[y.id]=M,y.addEventListener("dispose",p));let w=T.program;n.updateUBOMapping(y,w);let E=t.render.frame;r[y.id]!==E&&(c(y),r[y.id]=E)}function l(y){let T=i.createBuffer(),M=y.__size,w=y.usage;return i.bindBuffer(i.UNIFORM_BUFFER,T),i.bufferData(i.UNIFORM_BUFFER,M,w),i.bindBuffer(i.UNIFORM_BUFFER,null),T}function c(y){let T=s[y.id],M=y.uniforms,w=y.__cache;i.bindBuffer(i.UNIFORM_BUFFER,T);for(let E=0,x=M.length;E<x;E++){let b=M[E];if(Array.isArray(b))for(let P=0,C=b.length;P<C;P++)h(b[P],E,P,w);else h(b,E,0,w)}i.bindBuffer(i.UNIFORM_BUFFER,null)}function h(y,T,M,w){if(u(y,T,M,w)===!0){let E=y.__offset,x=y.value;if(Array.isArray(x)){let b=0;for(let P=0;P<x.length;P++){let C=x[P],D=_(C,!0);d(C,y.__data,b),b+=D.storage/Float32Array.BYTES_PER_ELEMENT}}else d(x,y.__data,0);i.bufferSubData(i.UNIFORM_BUFFER,E,y.__data)}}function d(y,T,M){typeof y=="number"||typeof y=="boolean"?T[M]=y:y.isMatrix3?(T[M]=y.elements[0],T[M+1]=y.elements[1],T[M+2]=y.elements[2],T[M+3]=0,T[M+4]=y.elements[3],T[M+5]=y.elements[4],T[M+6]=y.elements[5],T[M+7]=0,T[M+8]=y.elements[6],T[M+9]=y.elements[7],T[M+10]=y.elements[8],T[M+11]=0):ArrayBuffer.isView(y)?T.set(y.subarray(0,T.length-M),M):y.toArray(T,M)}function u(y,T,M,w){let E=y.value,x=T+"_"+M;if(Array.isArray(E)){w[x]===void 0&&(w[x]=[]);let b=w[x],P=!1;for(let C=0;C<E.length;C++)f(E[C],b,C)===!0&&(P=!0);return P}return f(E,w,x)}function f(y,T,M){if(T[M]===void 0)return typeof y=="number"||typeof y=="boolean"?T[M]=y:ArrayBuffer.isView(y)?T[M]=y.slice():T[M]=y.clone(),!0;{let w=T[M];if(typeof y=="number"||typeof y=="boolean"){if(w!==y)return T[M]=y,!0}else{if(ArrayBuffer.isView(y))return!0;if(w.equals(y)===!1)return w.copy(y),!0}}return!1}function m(y){let T=y.uniforms,M=0,w=16;for(let x=0,b=T.length;x<b;x++){let P=Array.isArray(T[x])?T[x]:[T[x]];for(let C=0,D=P.length;C<D;C++){let N=P[C],V=Array.isArray(N.value)?N.value:[N.value],L=Array.isArray(T[x])||Array.isArray(N.value),X=M;for(let W=0,at=V.length;W<at;W++){let $=V[W],et=_($,L),rt=M%w,Ct=rt%et.boundary,Vt=rt+Ct;M+=Ct,Vt!==0&&w-Vt<et.storage&&(M+=w-Vt),W===0&&(X=M),M+=et.storage}let Z=N.type==="int"?Int32Array:N.type==="uint"?Uint32Array:Float32Array;N.__data=new Z((M-X)/Float32Array.BYTES_PER_ELEMENT),N.__offset=X}}let E=M%w;return E>0&&(M+=w-E),y.__size=M,y.__cache={},this}function _(y,T){let M={boundary:0,storage:0};return typeof y=="number"||typeof y=="boolean"?(M.boundary=4,M.storage=4):y.isVector2?(M.boundary=8,M.storage=8):y.isVector3||y.isColor?(M.boundary=16,M.storage=12):y.isVector4?(M.boundary=16,M.storage=16):y.isMatrix3?(M.boundary=16,M.storage=48):y.isMatrix4?(M.boundary=16,M.storage=64):y.isTexture?Ht("WebGLRenderer: Texture samplers can not be part of an uniforms group."):ArrayBuffer.isView(y)?(M.boundary=16,M.storage=y.byteLength):Ht("WebGLRenderer: Unsupported uniform value type.",y),T===!0&&(M.boundary=16,M.storage=Math.ceil(M.storage/16)*16),M}function p(y){let T=y.target;T.removeEventListener("dispose",p),i.deleteBuffer(s[T.id]),delete s[T.id],delete r[T.id]}function g(){for(let y in s)i.deleteBuffer(s[y]);s={},r={}}return{bind:a,update:o,dispose:g}}var G_=new Uint16Array([12469,15057,12620,14925,13266,14620,13807,14376,14323,13990,14545,13625,14713,13328,14840,12882,14931,12528,14996,12233,15039,11829,15066,11525,15080,11295,15085,10976,15082,10705,15073,10495,13880,14564,13898,14542,13977,14430,14158,14124,14393,13732,14556,13410,14702,12996,14814,12596,14891,12291,14937,11834,14957,11489,14958,11194,14943,10803,14921,10506,14893,10278,14858,9960,14484,14039,14487,14025,14499,13941,14524,13740,14574,13468,14654,13106,14743,12678,14818,12344,14867,11893,14889,11509,14893,11180,14881,10751,14852,10428,14812,10128,14765,9754,14712,9466,14764,13480,14764,13475,14766,13440,14766,13347,14769,13070,14786,12713,14816,12387,14844,11957,14860,11549,14868,11215,14855,10751,14825,10403,14782,10044,14729,9651,14666,9352,14599,9029,14967,12835,14966,12831,14963,12804,14954,12723,14936,12564,14917,12347,14900,11958,14886,11569,14878,11247,14859,10765,14828,10401,14784,10011,14727,9600,14660,9289,14586,8893,14508,8533,15111,12234,15110,12234,15104,12216,15092,12156,15067,12010,15028,11776,14981,11500,14942,11205,14902,10752,14861,10393,14812,9991,14752,9570,14682,9252,14603,8808,14519,8445,14431,8145,15209,11449,15208,11451,15202,11451,15190,11438,15163,11384,15117,11274,15055,10979,14994,10648,14932,10343,14871,9936,14803,9532,14729,9218,14645,8742,14556,8381,14461,8020,14365,7603,15273,10603,15272,10607,15267,10619,15256,10631,15231,10614,15182,10535,15118,10389,15042,10167,14963,9787,14883,9447,14800,9115,14710,8665,14615,8318,14514,7911,14411,7507,14279,7198,15314,9675,15313,9683,15309,9712,15298,9759,15277,9797,15229,9773,15166,9668,15084,9487,14995,9274,14898,8910,14800,8539,14697,8234,14590,7790,14479,7409,14367,7067,14178,6621,15337,8619,15337,8631,15333,8677,15325,8769,15305,8871,15264,8940,15202,8909,15119,8775,15022,8565,14916,8328,14804,8009,14688,7614,14569,7287,14448,6888,14321,6483,14088,6171,15350,7402,15350,7419,15347,7480,15340,7613,15322,7804,15287,7973,15229,8057,15148,8012,15046,7846,14933,7611,14810,7357,14682,7069,14552,6656,14421,6316,14251,5948,14007,5528,15356,5942,15356,5977,15353,6119,15348,6294,15332,6551,15302,6824,15249,7044,15171,7122,15070,7050,14949,6861,14818,6611,14679,6349,14538,6067,14398,5651,14189,5311,13935,4958,15359,4123,15359,4153,15356,4296,15353,4646,15338,5160,15311,5508,15263,5829,15188,6042,15088,6094,14966,6001,14826,5796,14678,5543,14527,5287,14377,4985,14133,4586,13869,4257,15360,1563,15360,1642,15358,2076,15354,2636,15341,3350,15317,4019,15273,4429,15203,4732,15105,4911,14981,4932,14836,4818,14679,4621,14517,4386,14359,4156,14083,3795,13808,3437,15360,122,15360,137,15358,285,15355,636,15344,1274,15322,2177,15281,2765,15215,3223,15120,3451,14995,3569,14846,3567,14681,3466,14511,3305,14344,3121,14037,2800,13753,2467,15360,0,15360,1,15359,21,15355,89,15346,253,15325,479,15287,796,15225,1148,15133,1492,15008,1749,14856,1882,14685,1886,14506,1783,14324,1608,13996,1398,13702,1183]),oi=null;function V_(){return oi===null&&(oi=new Lr(G_,16,16,Yi,jn),oi.name="DFG_LUT",oi.minFilter=un,oi.magFilter=un,oi.wrapS=ii,oi.wrapT=ii,oi.generateMipmaps=!1,oi.needsUpdate=!0),oi}var nr=class{constructor(t={}){let{canvas:e=Ku(),context:n=null,depth:s=!0,stencil:r=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:l=!0,preserveDrawingBuffer:c=!1,powerPreference:h="default",failIfMajorPerformanceCaveat:d=!1,reversedDepthBuffer:u=!1,outputBufferType:f=_n}=t;this.isWebGLRenderer=!0;let m;if(n!==null){if(typeof WebGLRenderingContext<"u"&&n instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");m=n.getContextAttributes().alpha}else m=a;let _=f,p=new Set([Lo,Po,Io]),g=new Set([_n,Kn,Qs,ms,Ao,Ro]),y=new Uint32Array(4),T=new Int32Array(4),M={textures:[],min:[],max:[],resolution:[]},w=null,E=null,x=[],b=[],P=null;this.domElement=e,this.debug={checkShaderErrors:!0,diagnostics:{keywords:!1},onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=ai,this.toneMappingExposure=1,this.transmissionResolutionScale=1;let C=this,D=!1,N=null,V=null,L=null,X=null;this._outputColorSpace=Xe;let Z=0,W=0,at=null,$=-1,et=null,rt=new Ee,Ct=new Ee,Vt=null,R=new Gt(0),F=0,Y=e.width,nt=e.height,K=1,ut=null,Bt=null,yt=new Ee(0,0,Y,nt),Ft=new Ee(0,0,Y,nt),re=!1,zt=new zi,Ce=new so,Se=!1,tn=!1,_e=new ae,$e=new O,Re=new Ee,Pn={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0},Ln=!1;function Dn(){return at===null?K:1}let B=n;function Nn(S,U){return e.getContext(S,U)}let be,we,St,Oe,kt,$t,A,v,H,lt,it,pt,vt,j,Q,gt,I,tt,J,xt,ft,mt,Nt;try{let S={alpha:!0,depth:s,stencil:r,antialias:o,premultipliedAlpha:l,preserveDrawingBuffer:c,powerPreference:h,failIfMajorPerformanceCaveat:d};if("setAttribute"in e&&e.setAttribute("data-engine",`three.js r${So}`),e.addEventListener("webglcontextlost",Ot,!1),e.addEventListener("webglcontextrestored",jt,!1),e.addEventListener("webglcontextcreationerror",bt,!1),B===null){let U="webgl2";if(B=Nn(U,S),B===null)throw Nn(U)?new Error("THREE.WebGLRenderer: Error creating WebGL context with your selected attributes."):new Error("THREE.WebGLRenderer: Error creating WebGL context.")}Qt()}catch(S){throw e.removeEventListener("webglcontextlost",Ot,!1),e.removeEventListener("webglcontextrestored",jt,!1),e.removeEventListener("webglcontextcreationerror",bt,!1),Wt("WebGLRenderer: "+S.message),S}function Qt(){be=new tx(B),be.init(),ft=new F_(B,be),we=new Vg(B,be,t,ft),St=new N_(B,be),we.reversedDepthBuffer&&u&&St.buffers.depth.setReversed(!0),V=B.createFramebuffer(),L=B.createFramebuffer(),X=B.createFramebuffer(),Oe=new ix(B),kt=new v_,$t=new U_(B,be,St,kt,we,ft,Oe),A=new Qg(C),v=new rm(B),mt=new Hg(B,v),H=new ex(B,v,Oe,mt),lt=new rx(B,H,v,mt,Oe),tt=new sx(B,we,$t),Q=new Wg(kt),it=new y_(C,A,be,we,mt,Q),pt=new z_(C,kt),vt=new S_,j=new R_(be),I=new zg(C,A,St,lt,m,l),gt=new D_(C,lt,we),Nt=new H_(B,Oe,we,St),J=new Gg(B,be,Oe),xt=new nx(B,be,Oe),Oe.programs=it.programs,C.capabilities=we,C.extensions=be,C.properties=kt,C.renderLists=vt,C.shadowMap=gt,C.state=St,C.info=Oe}_!==_n&&(P=new ox(_,e.width,e.height,o,s,r));let ht=new sh(C,B);this.xr=ht,this.getContext=function(){return B},this.getContextAttributes=function(){return B.getContextAttributes()},this.forceContextLoss=function(){let S=be.get("WEBGL_lose_context");S&&S.loseContext()},this.forceContextRestore=function(){let S=be.get("WEBGL_lose_context");S&&S.restoreContext()},this.getPixelRatio=function(){return K},this.setPixelRatio=function(S){S!==void 0&&(K=S,this.setSize(Y,nt,!1))},this.getSize=function(S){return S.set(Y,nt)},this.setSize=function(S,U,q=!0){if(ht.isPresenting){Ht("WebGLRenderer: Can't change size while VR device is presenting.");return}Y=S,nt=U,e.width=Math.floor(S*K),e.height=Math.floor(U*K),q===!0&&(e.style.width=S+"px",e.style.height=U+"px"),P!==null&&P.setSize(e.width,e.height),this.setViewport(0,0,S,U)},this.getDrawingBufferSize=function(S){return S.set(Y*K,nt*K).floor()},this.setDrawingBufferSize=function(S,U,q){Y=S,nt=U,K=q,e.width=Math.floor(S*q),e.height=Math.floor(U*q),this.setViewport(0,0,S,U)},this.setEffects=function(S){if(_===_n){Wt("WebGLRenderer: setEffects() requires outputBufferType set to HalfFloatType or FloatType.");return}if(S){for(let U=0;U<S.length;U++)if(S[U].isOutputPass===!0){Ht("WebGLRenderer: OutputPass is not needed in setEffects(). Tone mapping and color space conversion are applied automatically.");break}}P.setEffects(S||[])},this.getCurrentViewport=function(S){return S.copy(rt)},this.getViewport=function(S){return S.copy(yt)},this.setViewport=function(S,U,q,z){S.isVector4?yt.set(S.x,S.y,S.z,S.w):yt.set(S,U,q,z),St.viewport(rt.copy(yt).multiplyScalar(Dn()).round())},this.getScissor=function(S){return S.copy(Ft)},this.setScissor=function(S,U,q,z){S.isVector4?Ft.set(S.x,S.y,S.z,S.w):Ft.set(S,U,q,z),St.scissor(Ct.copy(Ft).multiplyScalar(Dn()).round())},this.getScissorTest=function(){return re},this.setScissorTest=function(S){St.setScissorTest(re=S)},this.setOpaqueSort=function(S){ut=S},this.setTransparentSort=function(S){Bt=S},this.getClearColor=function(S){return S.copy(I.getClearColor())},this.setClearColor=function(){I.setClearColor(...arguments)},this.getClearAlpha=function(){return I.getClearAlpha()},this.setClearAlpha=function(){I.setClearAlpha(...arguments)},this.clear=function(S=!0,U=!0,q=!0){let z=0;if(S){let G=!1;if(at!==null){let Mt=at.texture.format;G=p.has(Mt)}if(G){let Mt=at.texture.type,It=g.has(Mt),_t=I.getClearColor(),Tt=I.getClearAlpha(),Dt=_t.r,Kt=_t.g,ee=_t.b;It?(y[0]=Dt,y[1]=Kt,y[2]=ee,y[3]=Tt,B.clearBufferuiv(B.COLOR,0,y)):(T[0]=Dt,T[1]=Kt,T[2]=ee,T[3]=Tt,B.clearBufferiv(B.COLOR,0,T))}else z|=B.COLOR_BUFFER_BIT}U&&(z|=B.DEPTH_BUFFER_BIT,this.state.buffers.depth.setMask(!0)),q&&(z|=B.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),z!==0&&B.clear(z)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.setNodesHandler=function(S){S.setRenderer(this),N=S},this.dispose=function(){e.removeEventListener("webglcontextlost",Ot,!1),e.removeEventListener("webglcontextrestored",jt,!1),e.removeEventListener("webglcontextcreationerror",bt,!1),I.dispose(),vt.dispose(),j.dispose(),$t.dispose(),kt.dispose(),A.dispose(),lt.dispose(),H.dispose(),mt.dispose(),Nt.dispose(),it.dispose(),ht.dispose(),ht.removeEventListener("sessionstart",Lh),ht.removeEventListener("sessionend",Dh),Qi.stop()};function Ot(S){S.preventDefault(),Fc("WebGLRenderer: Context Lost."),D=!0}function jt(){Fc("WebGLRenderer: Context Restored."),D=!1;let S=Oe.autoReset,U=gt.enabled,q=gt.autoUpdate,z=gt.needsUpdate,G=gt.type;Qt(),Oe.autoReset=S,gt.enabled=U,gt.autoUpdate=q,gt.needsUpdate=z,gt.type=G}function bt(S){Wt("WebGLRenderer: A WebGL context could not be created. Reason: ",S.statusMessage)}function de(S){let U=S.target;U.removeEventListener("dispose",de),Ge(U)}function Ge(S){Li(S),kt.remove(S)}function Li(S){let U=kt.get(S).programs;U!==void 0&&(U.forEach(function(q){it.releaseProgram(q)}),S.isShaderMaterial&&it.releaseShaderCache(S))}this.renderBufferDirect=function(S,U,q,z,G,Mt){U===null&&(U=Pn);let It=G.isMesh&&G.matrixWorld.determinantAffine()<0,_t=tp(S,U,q,z,G);St.setMaterial(z,It);let Tt=q.index,Dt=1;if(z.wireframe===!0){if(Tt=H.getWireframeAttribute(q),Tt===void 0)return;Dt=2}let Kt=q.drawRange,ee=q.attributes.position,Pt=Kt.start*Dt,ne=(Kt.start+Kt.count)*Dt;Mt!==null&&(Pt=Math.max(Pt,Mt.start*Dt),ne=Math.min(ne,(Mt.start+Mt.count)*Dt)),Tt!==null?(Pt=Math.max(Pt,0),ne=Math.min(ne,Tt.count)):ee!=null&&(Pt=Math.max(Pt,0),ne=Math.min(ne,ee.count));let Le=ne-Pt;if(Le<0||Le===1/0)return;mt.setup(G,z,_t,q,Tt);let ye,ge=J;if(Tt!==null&&(ye=v.get(Tt),ge=xt,ge.setIndex(ye)),G.isMesh)z.wireframe===!0?(St.setLineWidth(z.wireframeLinewidth*Dn()),ge.setMode(B.LINES)):ge.setMode(B.TRIANGLES);else if(G.isLine){let en=z.linewidth;en===void 0&&(en=1),St.setLineWidth(en*Dn()),G.isLineSegments?ge.setMode(B.LINES):G.isLineLoop?ge.setMode(B.LINE_LOOP):ge.setMode(B.LINE_STRIP)}else G.isPoints?ge.setMode(B.POINTS):G.isSprite&&ge.setMode(B.TRIANGLES);if(G.isBatchedMesh)if(be.get("WEBGL_multi_draw"))ge.renderMultiDraw(G._multiDrawStarts,G._multiDrawCounts,G._multiDrawCount);else{let en=G._multiDrawStarts,Lt=G._multiDrawCounts,hn=G._multiDrawCount,ce=Tt?v.get(Tt).bytesPerElement:1,ts=kt.get(z).currentProgram.getUniforms();for(let nn=0;nn<hn;nn++)ts.setValue(B,"_gl_DrawID",nn),ge.render(en[nn]/ce,Lt[nn])}else if(G.isInstancedMesh)ge.renderInstances(Pt,Le,G.count);else if(q.isInstancedBufferGeometry){let en=q._maxInstanceCount!==void 0?q._maxInstanceCount:1/0,Lt=Math.min(q.instanceCount,en);ge.renderInstances(Pt,Le,Lt)}else ge.render(Pt,Le)};function Ph(S,U,q,z){N!==null&&S.isNodeMaterial&&N.setObject(z,S),Se===!0&&Q.setState(S,q,!1),S.transparent===!0&&S.side===xn&&S.forceSinglePass===!1?(S.side=fn,S.needsUpdate=!0,pr(S,U,z),S.side=qi,S.needsUpdate=!0,pr(S,U,z),S.side=xn):pr(S,U,z)}this.compile=function(S,U,q=null){q===null&&(q=S),N!==null&&N.renderStart(S,U,q),E=j.get(q),E.init(U),b.push(E),q.traverseVisible(function(G){G.isLight&&G.layers.test(U.layers)&&(E.pushLight(G),G.castShadow&&E.pushShadow(G))}),S!==q&&S.traverseVisible(function(G){G.isLight&&G.layers.test(U.layers)&&(E.pushLight(G),G.castShadow&&E.pushShadow(G))}),E.setupLights(),N!==null&&N.updateLights(E.state.lightsArray),tn=this.localClippingEnabled,Se=Q.init(this.clippingPlanes,tn),Se===!0&&Q.setGlobalState(this.clippingPlanes,U),N!==null&&gt.render(E.state.shadowsArray,q,U);let z=new Set;return S.traverse(function(G){if(!(G.isMesh||G.isPoints||G.isLine||G.isSprite))return;let Mt=G.material;if(Mt)if(Array.isArray(Mt))for(let It=0;It<Mt.length;It++){let _t=Mt[It];Ph(_t,q,U,G),z.add(_t)}else Ph(Mt,q,U,G),z.add(Mt)}),E=b.pop(),N!==null&&N.renderEnd(),z},this.compileAsync=function(S,U,q=null){let z=this.compile(S,U,q);return new Promise(G=>{function Mt(){if(z.forEach(function(It){let Tt=kt.get(It).currentProgram;(Tt===void 0||Tt.isReady())&&z.delete(It)}),z.size===0){G(S);return}setTimeout(Mt,10)}be.get("KHR_parallel_shader_compile")!==null?Mt():setTimeout(Mt,10)})};let Fl=null;function jf(S){Fl&&Fl(S)}function Lh(){Qi.stop()}function Dh(){Qi.start()}let Qi=new Rd;Qi.setAnimationLoop(jf),typeof self<"u"&&Qi.setContext(self),this.setAnimationLoop=function(S){Fl=S,ht.setAnimationLoop(S),S===null?Qi.stop():Qi.start()},ht.addEventListener("sessionstart",Lh),ht.addEventListener("sessionend",Dh),this.render=function(S,U){if(U!==void 0&&U.isCamera!==!0){Wt("WebGLRenderer.render: camera is not an instance of THREE.Camera.");return}if(D===!0)return;N!==null&&N.renderStart(S,U);let q=ht.enabled===!0&&ht.isPresenting===!0,z=P!==null&&(at===null||q)&&P.begin(C,at);if(S.matrixWorldAutoUpdate===!0&&S.updateMatrixWorld(),U.parent===null&&U.matrixWorldAutoUpdate===!0&&U.updateMatrixWorld(),ht.enabled===!0&&ht.isPresenting===!0&&(P===null||P.isCompositing()===!1)&&(ht.cameraAutoUpdate===!0&&ht.updateCamera(U),U=ht.getCamera()),S.isScene===!0&&S.onBeforeRender(C,S,U,at),E=j.get(S,b.length),E.init(U),E.state.textureUnits=$t.getTextureUnits(),b.push(E),_e.multiplyMatrices(U.projectionMatrix,U.matrixWorldInverse),U.isArrayCamera?Ce.setFromArrayCamera(U):zt.setFromProjectionMatrix(_e,Fn,U.reversedDepth),tn=this.localClippingEnabled,Se=Q.init(this.clippingPlanes,tn),w=vt.get(S,x.length),w.init(),x.push(w),this.info.render.frame++,ht.enabled===!0&&ht.isPresenting===!0){let It=C.xr.getDepthSensingMesh();It!==null&&Ol(It,U,-1/0,C.sortObjects)}Ol(S,U,0,C.sortObjects),w.finish(),N!==null&&N.updateLights(E.state.lightsArray),C.sortObjects===!0&&w.sort(ut,Bt),Ln=ht.enabled===!1||ht.isPresenting===!1||ht.hasDepthSensing()===!1,Ln&&I.addToRenderList(w,S),this.info.autoReset===!0&&this.info.reset(),Se===!0&&Q.beginShadows();let G=E.state.shadowsArray;if(gt.render(G,S,U),Se===!0&&Q.endShadows(),(z&&P.hasRenderPass())===!1){let It=w.opaque,_t=w.transmissive;if(E.setupLights(),U.isArrayCamera){let Tt=U.cameras;if(_t.length>0)for(let Dt=0,Kt=Tt.length;Dt<Kt;Dt++){let ee=Tt[Dt];Uh(It,_t,S,ee)}Ln&&I.render(S);for(let Dt=0,Kt=Tt.length;Dt<Kt;Dt++){let ee=Tt[Dt];Nh(w,S,ee,ee.viewport)}}else _t.length>0&&Uh(It,_t,S,U),Ln&&I.render(S),Nh(w,S,U)}at!==null&&W===0&&($t.updateMultisampleRenderTarget(at),$t.updateRenderTargetMipmap(at)),z&&P.end(C),S.isScene===!0&&S.onAfterRender(C,S,U),mt.resetDefaultState(),$=-1,et=null,b.pop(),b.length>0?(E=b[b.length-1],$t.setTextureUnits(E.state.textureUnits),Se===!0&&Q.setGlobalState(C.clippingPlanes,E.state.camera)):E=null,x.pop(),x.length>0?w=x[x.length-1]:w=null,N!==null&&N.renderEnd()};function Ol(S,U,q,z){if(S.visible===!1)return;if(S.layers.test(U.layers)){if(S.isGroup)q=S.renderOrder;else if(S.isLOD)S.autoUpdate===!0&&S.update(U);else if(S.isLight)E.pushLight(S),S.castShadow&&E.pushShadow(S);else if(S.isSprite){let It=U.isArrayCamera?Ce:zt;if(!S.frustumCulled||S.intersectsFrustum(It)){z&&Re.setFromMatrixPosition(S.matrixWorld).applyMatrix4(_e);let _t=lt.update(S),Tt=S.material;Tt.visible&&w.push(S,_t,Tt,q,Re.z,null,U)}}else if(S.isMesh||S.isLine||S.isPoints){let It=U.isArrayCamera?Ce:zt;if(!S.frustumCulled||S.intersectsFrustum(It)){let _t=lt.update(S),Tt=S.material;if(z&&(S.boundingSphere!==void 0?(S.boundingSphere===null&&S.computeBoundingSphere(),Re.copy(S.boundingSphere.center)):(_t.boundingSphere===null&&_t.computeBoundingSphere(),Re.copy(_t.boundingSphere.center)),Re.applyMatrix4(S.matrixWorld).applyMatrix4(_e)),Array.isArray(Tt)){let Dt=_t.groups;for(let Kt=0,ee=Dt.length;Kt<ee;Kt++){let Pt=Dt[Kt],ne=Tt[Pt.materialIndex];ne&&ne.visible&&w.push(S,_t,ne,q,Re.z,Pt,U)}}else Tt.visible&&w.push(S,_t,Tt,q,Re.z,null,U)}}}let Mt=S.children;for(let It=0,_t=Mt.length;It<_t;It++)Ol(Mt[It],U,q,z)}function Nh(S,U,q,z){let{opaque:G,transmissive:Mt,transparent:It}=S;E.setupLightsView(q),Se===!0&&Q.setGlobalState(C.clippingPlanes,q),z&&St.viewport(rt.copy(z)),G.length>0&&ya(G,U,q),Mt.length>0&&ya(Mt,U,q),It.length>0&&ya(It,U,q),St.buffers.depth.setTest(!0),St.buffers.depth.setMask(!0),St.buffers.color.setMask(!0),St.setPolygonOffset(!1)}function Uh(S,U,q,z){if((q.isScene===!0?q.overrideMaterial:null)!==null)return;if(E.state.transmissionRenderTarget[z.id]===void 0){let Pt=be.has("EXT_color_buffer_half_float")||be.has("EXT_color_buffer_float");E.state.transmissionRenderTarget[z.id]=new An(1,1,{generateMipmaps:!0,type:Pt?jn:_n,minFilter:Ei,samples:Math.max(4,we.samples),stencilBuffer:r,resolveDepthBuffer:!1,resolveStencilBuffer:!1,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,colorSpace:ie.workingColorSpace})}let Mt=E.state.transmissionRenderTarget[z.id],It=z.viewport||rt;Mt.setSize(It.z*C.transmissionResolutionScale,It.w*C.transmissionResolutionScale);let _t=C.getRenderTarget(),Tt=C.getActiveCubeFace(),Dt=C.getActiveMipmapLevel();C.setRenderTarget(Mt),C.getClearColor(R),F=C.getClearAlpha(),F<1&&C.setClearColor(16777215,.5),C.clear(),Ln&&I.render(q);let Kt=C.toneMapping;C.toneMapping=ai;let ee=z.viewport;if(z.viewport!==void 0&&(z.viewport=void 0),E.setupLightsView(z),Se===!0&&Q.setGlobalState(C.clippingPlanes,z),ya(S,q,z),$t.updateMultisampleRenderTarget(Mt),$t.updateRenderTargetMipmap(Mt),be.has("WEBGL_multisampled_render_to_texture")===!1){let Pt=!1;for(let ne=0,Le=U.length;ne<Le;ne++){let ye=U[ne],{object:ge,geometry:en,material:Lt,group:hn}=ye;if(Lt.side===xn&&ge.layers.test(z.layers)){let ce=Lt.side;Lt.side=fn,Lt.needsUpdate=!0,Fh(ge,q,z,en,Lt,hn),Lt.side=ce,Lt.needsUpdate=!0,Pt=!0}}Pt===!0&&($t.updateMultisampleRenderTarget(Mt),$t.updateRenderTargetMipmap(Mt))}C.setRenderTarget(_t,Tt,Dt),C.setClearColor(R,F),ee!==void 0&&(z.viewport=ee),C.toneMapping=Kt}function ya(S,U,q){let z=U.isScene===!0?U.overrideMaterial:null;for(let G=0,Mt=S.length;G<Mt;G++){let It=S[G],{object:_t,geometry:Tt,group:Dt}=It,Kt=It.material;Kt.allowOverride===!0&&z!==null&&(Kt=z),_t.layers.test(q.layers)&&Fh(_t,U,q,Tt,Kt,Dt)}}function Fh(S,U,q,z,G,Mt){N!==null&&G.isNodeMaterial&&N.setObject(S,G),S.onBeforeRender(C,U,q,z,G,Mt),S.modelViewMatrix.multiplyMatrices(q.matrixWorldInverse,S.matrixWorld),S.normalMatrix.getNormalMatrix(S.modelViewMatrix),G.onBeforeRender(C,U,q,z,S,Mt),G.transparent===!0&&G.side===xn&&G.forceSinglePass===!1?(G.side=fn,G.needsUpdate=!0,C.renderBufferDirect(q,U,z,G,S,Mt),G.side=qi,G.needsUpdate=!0,C.renderBufferDirect(q,U,z,G,S,Mt),G.side=xn):C.renderBufferDirect(q,U,z,G,S,Mt),S.onAfterRender(C,U,q,z,G,Mt)}function Oh(S){let U=0;for(let q of S)q.texture!==null&&U++;return U}function pr(S,U,q){U.isScene!==!0&&(U=Pn);let z=kt.get(S),G=E.state.lights,Mt=E.state.shadowsArray,It=G.state.version,_t=it.getParameters(S,G.state,Mt,U,q,E.state.lightProbeGridArray),Tt=it.getProgramCacheKey(_t),Dt=z.programs;z.environment=S.isMeshStandardMaterial||S.isMeshLambertMaterial||S.isMeshPhongMaterial?U.environment:null,z.fog=U.fog;let Kt=S.isMeshStandardMaterial||S.isMeshLambertMaterial&&!S.envMap||S.isMeshPhongMaterial&&!S.envMap;z.envMap=A.get(S.envMap||z.environment,Kt),z.envMapRotation=z.environment!==null&&S.envMap===null?U.environmentRotation:S.envMapRotation,Dt===void 0&&(S.addEventListener("dispose",de),Dt=new Map,z.programs=Dt,z.programVariants=new Map);let ee=Dt.get(Tt);if(ee!==void 0){if(z.currentProgram===ee&&z.lightsStateVersion===It)return kh(S,_t),ee}else _t.uniforms=it.getUniforms(S),N!==null&&S.isNodeMaterial&&N.build(S,q,_t),S.onBeforeCompile(_t,C),ee=it.acquireProgram(_t,Tt),Dt.set(Tt,ee),z.uniforms=_t.uniforms;let Pt=z.uniforms;return(!S.isShaderMaterial&&!S.isRawShaderMaterial||S.clipping===!0)&&(Pt.clippingPlanes=Q.uniform),kh(S,_t),z.needsLights=np(S),z.lightsStateVersion=It,z.needsLights&&(Pt.ambientLightColor.value=G.state.ambient,Pt.lightProbe.value=G.state.probe,Pt.sunLights.value=G.state.sun,Pt.sunLightShadows.value=G.state.sunShadow,Pt.directionalLights.value=G.state.directional,Pt.directionalLightShadows.value=G.state.directionalShadow,Pt.spotLights.value=G.state.spot,Pt.spotLightShadows.value=G.state.spotShadow,Pt.rectAreaLights.value=G.state.rectArea,Pt.ltc_1.value=G.state.rectAreaLTC1,Pt.ltc_2.value=G.state.rectAreaLTC2,Pt.pointLights.value=G.state.point,Pt.pointLightShadows.value=G.state.pointShadow,Pt.hemisphereLights.value=G.state.hemi,Pt.sunShadowMatrix.value=G.state.sunShadowMatrix,Pt.sunShadowCascade.value=G.state.sunShadowCascade,Pt.directionalShadowMatrix.value=G.state.directionalShadowMatrix,Pt.spotLightMatrix.value=G.state.spotLightMatrix,Pt.spotLightMap.value=G.state.spotLightMap,Pt.pointShadowMatrix.value=G.state.pointShadowMatrix),z.numLightProbeGrids=Oh(E.state.lightProbeGridArray),z.currentProgram=ee,z.uniformsList=null,ee}function Qf(S,U,q,z,G){let Mt=kt.get(S),It=Mt.currentProgram.id+","+z+","+G,_t=Mt.programVariants.get(It);return _t===void 0?(_t=pr(S,U,q),Mt.programVariants.set(It,_t)):(Mt.currentProgram=_t,Mt.uniformsList=null,Mt.outputColorSpace=z,Mt.toneMapping=G),_t}function Bh(S){if(S.uniformsList===null){let U=S.currentProgram.getUniforms();S.uniformsList=er.seqWithValue(U.seq,S.uniforms)}return S.uniformsList}function kh(S,U){let q=kt.get(S);q.outputColorSpace=U.outputColorSpace,q.batching=U.batching,q.batchingColor=U.batchingColor,q.instancing=U.instancing,q.instancingColor=U.instancingColor,q.instancingMorph=U.instancingMorph,q.skinning=U.skinning,q.morphTargets=U.morphTargets,q.morphNormals=U.morphNormals,q.morphColors=U.morphColors,q.morphTargetsCount=U.morphTargetsCount,q.numClippingPlanes=U.numClippingPlanes,q.numIntersection=U.numClipIntersection,q.vertexAlphas=U.vertexAlphas,q.vertexTangents=U.vertexTangents,q.toneMapping=U.toneMapping}function tp(S,U,q,z,G){U.isScene!==!0&&(U=Pn),$t.resetTextureUnits();let Mt=U.fog,It=z.isMeshStandardMaterial||z.isMeshLambertMaterial||z.isMeshPhongMaterial?U.environment:null,_t=at===null?C.outputColorSpace:at.isXRRenderTarget===!0?at.texture.colorSpace:ie.workingColorSpace,Tt=z.isMeshStandardMaterial||z.isMeshLambertMaterial&&!z.envMap||z.isMeshPhongMaterial&&!z.envMap,Dt=A.get(z.envMap||It,Tt),Kt=z.vertexColors===!0&&!!q.attributes.color&&q.attributes.color.itemSize===4,ee=!!q.attributes.tangent&&(!!z.normalMap||z.anisotropy>0),Pt=!!q.morphAttributes.position,ne=!!q.morphAttributes.normal,Le=!!q.morphAttributes.color,ye=ai;z.toneMapped&&(at===null||at.isXRRenderTarget===!0)&&(ye=C.toneMapping);let ge=q.morphAttributes.position||q.morphAttributes.normal||q.morphAttributes.color,en=ge!==void 0?ge.length:0,Lt=kt.get(z),hn=E.state.lights;if(Se===!0&&(tn===!0||S!==et)){let Te=S===et&&z.id===$;Q.setState(z,S,Te)}let ce=!1,ts=!1;z.version===Lt.__version?Lt.needsLights&&Lt.lightsStateVersion!==hn.state.version||G.isBatchedMesh&&Lt.batching===!1||!G.isBatchedMesh&&Lt.batching===!0||G.isBatchedMesh&&Lt.batchingColor===!0&&G._colorsTexture===null||G.isBatchedMesh&&Lt.batchingColor===!1&&G._colorsTexture!==null||G.isInstancedMesh&&Lt.instancing===!1||!G.isInstancedMesh&&Lt.instancing===!0||G.isSkinnedMesh&&Lt.skinning===!1||!G.isSkinnedMesh&&Lt.skinning===!0||G.isInstancedMesh&&Lt.instancingColor===!0&&G.instanceColor===null||G.isInstancedMesh&&Lt.instancingColor===!1&&G.instanceColor!==null||G.isInstancedMesh&&Lt.instancingMorph===!0&&G.morphTexture===null||G.isInstancedMesh&&Lt.instancingMorph===!1&&G.morphTexture!==null||Lt.envMap!==Dt||z.fog===!0&&Lt.fog!==Mt||Lt.numClippingPlanes!==void 0&&(Lt.numClippingPlanes!==Q.numPlanes||Lt.numIntersection!==Q.numIntersection)||Lt.vertexAlphas!==Kt||Lt.vertexTangents!==ee||Lt.morphTargets!==Pt||Lt.morphNormals!==ne||Lt.morphColors!==Le||Lt.morphTargetsCount!==en||Lt.numLightProbeGrids!==Oh(E.state.lightProbeGridArray)?ce=!0:(Lt.outputColorSpace!==_t||Lt.toneMapping!==ye)&&(ts=!0):(ce=!0,Lt.__version=z.version);let nn=Lt.currentProgram;(ce===!0||ts===!0)&&(nn=ts===!0?Qf(z,U,G,_t,ye):pr(z,U,G),N&&z.isNodeMaterial&&N.onUpdateProgram(z,nn,Lt));let va=!1,Di=!1,es=!1,le=nn.getUniforms(),Ze=Lt.uniforms;if(St.useProgram(nn.program)&&(va=!0,Di=!0,es=!0),z.id!==$&&($=z.id,Di=!0),va||et!==S){St.buffers.depth.getReversed()&&S.reversedDepth!==!0&&(S._reversedDepth=!0,S.updateProjectionMatrix()),le.setValue(B,"projectionMatrix",S.projectionMatrix),le.setValue(B,"viewMatrix",S.matrixWorldInverse);let Ve=le.map.cameraPosition;Ve!==void 0&&Ve.setValue(B,$e.setFromMatrixPosition(S.matrixWorld)),we.logarithmicDepthBuffer&&le.setValue(B,"logDepthBufFC",2/(Math.log(S.far+1)/Math.LN2)),(z.isMeshPhongMaterial||z.isMeshToonMaterial||z.isMeshLambertMaterial||z.isMeshBasicMaterial||z.isMeshStandardMaterial||z.isShaderMaterial)&&le.setValue(B,"isOrthographic",S.isOrthographicCamera===!0),et!==S&&(et=S,Di=!0,es=!0)}if(Lt.needsLights&&(hn.state.sunShadowMap.length>0&&le.setValue(B,"sunShadowMap",hn.state.sunShadowMap,$t),hn.state.directionalShadowMap.length>0&&le.setValue(B,"directionalShadowMap",hn.state.directionalShadowMap,$t),hn.state.spotShadowMap.length>0&&le.setValue(B,"spotShadowMap",hn.state.spotShadowMap,$t),hn.state.pointShadowMap.length>0&&le.setValue(B,"pointShadowMap",hn.state.pointShadowMap,$t)),G.isSkinnedMesh){le.setOptional(B,G,"bindMatrix"),le.setOptional(B,G,"bindMatrixInverse");let Te=G.skeleton;Te&&(Te.boneTexture===null&&Te.computeBoneTexture(),le.setValue(B,"boneTexture",Te.boneTexture,$t))}G.isBatchedMesh&&(le.setOptional(B,G,"batchingTexture"),le.setValue(B,"batchingTexture",G._matricesTexture,$t),le.setOptional(B,G,"batchingIdTexture"),le.setValue(B,"batchingIdTexture",G._indirectTexture,$t),le.setOptional(B,G,"batchingColorTexture"),G._colorsTexture!==null&&le.setValue(B,"batchingColorTexture",G._colorsTexture,$t));let qn=q.morphAttributes;if((qn.position!==void 0||qn.normal!==void 0||qn.color!==void 0)&&tt.update(G,q,nn),(Di||Lt.receiveShadow!==G.receiveShadow)&&(Lt.receiveShadow=G.receiveShadow,le.setValue(B,"receiveShadow",G.receiveShadow)),(z.isMeshStandardMaterial||z.isMeshLambertMaterial||z.isMeshPhongMaterial)&&z.envMap===null&&U.environment!==null&&(Ze.envMapIntensity.value=U.environmentIntensity),Ze.dfgLUT!==void 0&&(Ze.dfgLUT.value=V_()),Di){if(le.setValue(B,"toneMappingExposure",C.toneMappingExposure),Lt.needsLights&&ep(Ze,es),Mt&&z.fog===!0&&pt.refreshFogUniforms(Ze,Mt),pt.refreshMaterialUniforms(Ze,z,K,nt,E.state.transmissionRenderTarget[S.id]),Lt.needsLights&&Lt.numLightProbeGrids>0){let Te=M,Ve=0;for(let fi of E.state.lightProbeGridArray)fi.texture!==null&&(Te.textures[Ve]=fi.texture,Te.min[Ve]=fi.boundingBox.min,Te.max[Ve]=fi.boundingBox.max,Te.resolution[Ve]=fi.resolution,Ve++);for(let fi in Te)Te[fi].length=Ve;Ze.probesSH.value=Te.textures,Ze.probesMin.value=Te.min,Ze.probesMax.value=Te.max,Ze.probesResolution.value=Te.resolution}er.upload(B,Bh(Lt),Ze,$t)}if(z.isShaderMaterial&&z.uniformsNeedUpdate===!0&&(er.upload(B,Bh(Lt),Ze,$t),z.uniformsNeedUpdate=!1),z.isSpriteMaterial&&le.setValue(B,"center",G.center),le.setValue(B,"modelViewMatrix",G.modelViewMatrix),le.setValue(B,"normalMatrix",G.normalMatrix),le.setValue(B,"modelMatrix",G.matrixWorld),z.uniformsGroups!==void 0){let Te=z.uniformsGroups;for(let Ve=0,fi=Te.length;Ve<fi;Ve++){let Hh=Te[Ve];Nt.update(Hh,nn),Nt.bind(Hh,nn)}}return nn}function ep(S,U){S.ambientLightColor.needsUpdate=U,S.lightProbe.needsUpdate=U,S.sunLights.needsUpdate=U,S.sunLightShadows.needsUpdate=U,S.directionalLights.needsUpdate=U,S.directionalLightShadows.needsUpdate=U,S.pointLights.needsUpdate=U,S.pointLightShadows.needsUpdate=U,S.spotLights.needsUpdate=U,S.spotLightShadows.needsUpdate=U,S.rectAreaLights.needsUpdate=U,S.hemisphereLights.needsUpdate=U}function np(S){return S.isMeshLambertMaterial||S.isMeshToonMaterial||S.isMeshPhongMaterial||S.isMeshStandardMaterial||S.isShadowMaterial||S.isShaderMaterial&&S.lights===!0}this.getActiveCubeFace=function(){return Z},this.getActiveMipmapLevel=function(){return W},this.getRenderTarget=function(){return at},this.setRenderTargetTextures=function(S,U,q){let z=kt.get(S);z.__autoAllocateDepthBuffer=S.resolveDepthBuffer===!1,z.__autoAllocateDepthBuffer===!1&&(z.__useRenderToTexture=!1),kt.get(S.texture).__webglTexture=U,kt.get(S.depthTexture).__webglTexture=z.__autoAllocateDepthBuffer?void 0:q,z.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(S,U){let q=kt.get(S);q.__webglFramebuffer=U,q.__useDefaultFramebuffer=U===void 0},this.setRenderTarget=function(S,U=0,q=0){at=S,Z=U,W=q;let z=null,G=!1,Mt=!1;if(S){let _t=kt.get(S);if(_t.__useDefaultFramebuffer!==void 0){St.bindFramebuffer(B.FRAMEBUFFER,_t.__webglFramebuffer),rt.copy(S.viewport),Ct.copy(S.scissor),Vt=S.scissorTest,St.viewport(rt),St.scissor(Ct),St.setScissorTest(Vt),$=-1;return}else if(_t.__webglFramebuffer===void 0)$t.setupRenderTarget(S);else if(_t.__hasExternalTextures)$t.rebindTextures(S,kt.get(S.texture).__webglTexture,kt.get(S.depthTexture).__webglTexture);else if(S.depthBuffer){let Kt=S.depthTexture;if(_t.__boundDepthTexture!==Kt){if(Kt!==null&&kt.has(Kt)&&(S.width!==Kt.image.width||S.height!==Kt.image.height))throw new Error("THREE.WebGLRenderer: Attached DepthTexture is initialized to the incorrect size.");$t.setupDepthRenderbuffer(S)}}let Tt=S.texture;(Tt.isData3DTexture||Tt.isDataArrayTexture||Tt.isCompressedArrayTexture)&&(Mt=!0);let Dt=kt.get(S).__webglFramebuffer;S.isWebGLCubeRenderTarget?(Array.isArray(Dt[U])?z=Dt[U][q]:z=Dt[U],G=!0):S.samples>0&&$t.useMultisampledRTT(S)===!1?z=kt.get(S).__webglMultisampledFramebuffer:Array.isArray(Dt)?z=Dt[q]:z=Dt,rt.copy(S.viewport),Ct.copy(S.scissor),Vt=S.scissorTest}else rt.copy(yt).multiplyScalar(K).floor(),Ct.copy(Ft).multiplyScalar(K).floor(),Vt=re;if(q!==0&&(z=V),St.bindFramebuffer(B.FRAMEBUFFER,z)&&St.drawBuffers(S,z),St.viewport(rt),St.scissor(Ct),St.setScissorTest(Vt),G){let _t=kt.get(S.texture);B.framebufferTexture2D(B.FRAMEBUFFER,B.COLOR_ATTACHMENT0,B.TEXTURE_CUBE_MAP_POSITIVE_X+U,_t.__webglTexture,q)}else if(Mt){let _t=U;for(let Tt=0;Tt<S.textures.length;Tt++){let Dt=kt.get(S.textures[Tt]);B.framebufferTextureLayer(B.FRAMEBUFFER,B.COLOR_ATTACHMENT0+Tt,Dt.__webglTexture,q,_t)}}else if(S!==null&&q!==0){let _t=kt.get(S.texture);B.framebufferTexture2D(B.FRAMEBUFFER,B.COLOR_ATTACHMENT0,B.TEXTURE_2D,_t.__webglTexture,q)}$=-1};function zh(S){let U=kt.get(S);return(U.__readFormat!==S.format||U.__readType!==S.type)&&(U.__readFormat=S.format,U.__readType=S.type,U.__formatReadable=we.textureFormatReadable(S.format),U.__typeReadable=we.textureTypeReadable(S.type)),U}this.readRenderTargetPixels=function(S,U,q,z,G,Mt,It,_t=0){if(!(S&&S.isWebGLRenderTarget)){Wt("WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");return}let Tt=kt.get(S).__webglFramebuffer;if(S.isWebGLCubeRenderTarget&&It!==void 0&&(Tt=Tt[It],Array.isArray(Tt)&&(Tt=Tt[0])),Tt){St.bindFramebuffer(B.FRAMEBUFFER,Tt);try{let Dt=S.textures[_t],Kt=Dt.format,ee=Dt.type;S.textures.length>1&&B.readBuffer(B.COLOR_ATTACHMENT0+_t);let Pt=zh(Dt);if(Pt.__formatReadable===!1){Wt("WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");return}if(Pt.__typeReadable===!1){Wt("WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");return}U>=0&&U<=S.width-z&&q>=0&&q<=S.height-G&&B.readPixels(U,q,z,G,ft.convert(Kt),ft.convert(ee),Mt)}finally{let Dt=at!==null?kt.get(at).__webglFramebuffer:null;St.bindFramebuffer(B.FRAMEBUFFER,Dt)}}},this.readRenderTargetPixelsAsync=async function(S,U,q,z,G,Mt,It,_t=0){if(!(S&&S.isWebGLRenderTarget))throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Tt=kt.get(S).__webglFramebuffer;if(S.isWebGLCubeRenderTarget&&It!==void 0&&(Tt=Tt[It],Array.isArray(Tt)&&(Tt=Tt[0])),Tt)if(U>=0&&U<=S.width-z&&q>=0&&q<=S.height-G){St.bindFramebuffer(B.FRAMEBUFFER,Tt);let Dt=S.textures[_t],Kt=Dt.format,ee=Dt.type;S.textures.length>1&&B.readBuffer(B.COLOR_ATTACHMENT0+_t);let Pt=zh(Dt);if(Pt.__formatReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(Pt.__typeReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");let ne=B.createBuffer();B.bindBuffer(B.PIXEL_PACK_BUFFER,ne),B.bufferData(B.PIXEL_PACK_BUFFER,Mt.byteLength,B.STREAM_READ),B.readPixels(U,q,z,G,ft.convert(Kt),ft.convert(ee),0),B.bindBuffer(B.PIXEL_PACK_BUFFER,null);let Le=at!==null?kt.get(at).__webglFramebuffer:null;St.bindFramebuffer(B.FRAMEBUFFER,Le);let ye=B.fenceSync(B.SYNC_GPU_COMMANDS_COMPLETE,0);return B.flush(),await Qu(B,ye,4),B.bindBuffer(B.PIXEL_PACK_BUFFER,ne),B.getBufferSubData(B.PIXEL_PACK_BUFFER,0,Mt),B.bindBuffer(B.PIXEL_PACK_BUFFER,null),B.deleteBuffer(ne),B.deleteSync(ye),Mt}else throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")},this.copyFramebufferToTexture=function(S,U=null,q=0){let z=Math.pow(2,-q),G=Math.floor(S.image.width*z),Mt=Math.floor(S.image.height*z),It=U!==null?U.x:0,_t=U!==null?U.y:0;$t.setTexture2D(S,0),B.copyTexSubImage2D(B.TEXTURE_2D,q,0,0,It,_t,G,Mt),St.unbindTexture()},this.copyTextureToTexture=function(S,U,q=null,z=null,G=0,Mt=0){let It,_t,Tt,Dt,Kt,ee,Pt,ne,Le,ye=S.isCompressedTexture?S.mipmaps[Mt]:S.image;if(q!==null)It=q.max.x-q.min.x,_t=q.max.y-q.min.y,Tt=q.isBox3?q.max.z-q.min.z:1,Dt=q.min.x,Kt=q.min.y,ee=q.isBox3?q.min.z:0;else{let le=Math.pow(2,-G);It=Math.floor(ye.width*le),_t=Math.floor(ye.height*le),S.isDataArrayTexture?Tt=ye.depth:S.isData3DTexture?Tt=Math.floor(ye.depth*le):Tt=1,Dt=0,Kt=0,ee=0}z!==null?(Pt=z.x,ne=z.y,Le=z.z):(Pt=0,ne=0,Le=0);let ge=ft.convert(U.format),en=ft.convert(U.type),Lt;U.isData3DTexture?($t.setTexture3D(U,0),Lt=B.TEXTURE_3D):U.isDataArrayTexture||U.isCompressedArrayTexture?($t.setTexture2DArray(U,0),Lt=B.TEXTURE_2D_ARRAY):($t.setTexture2D(U,0),Lt=B.TEXTURE_2D),St.activeTexture(B.TEXTURE0),St.pixelStorei(B.UNPACK_FLIP_Y_WEBGL,U.flipY),St.pixelStorei(B.UNPACK_PREMULTIPLY_ALPHA_WEBGL,U.premultiplyAlpha),St.pixelStorei(B.UNPACK_ALIGNMENT,U.unpackAlignment);let hn=St.getParameter(B.UNPACK_ROW_LENGTH),ce=St.getParameter(B.UNPACK_IMAGE_HEIGHT),ts=St.getParameter(B.UNPACK_SKIP_PIXELS),nn=St.getParameter(B.UNPACK_SKIP_ROWS),va=St.getParameter(B.UNPACK_SKIP_IMAGES);St.pixelStorei(B.UNPACK_ROW_LENGTH,ye.width),St.pixelStorei(B.UNPACK_IMAGE_HEIGHT,ye.height),St.pixelStorei(B.UNPACK_SKIP_PIXELS,Dt),St.pixelStorei(B.UNPACK_SKIP_ROWS,Kt),St.pixelStorei(B.UNPACK_SKIP_IMAGES,ee);let Di=S.isDataArrayTexture||S.isData3DTexture,es=U.isDataArrayTexture||U.isData3DTexture;if(S.isDepthTexture){let le=kt.get(S),Ze=kt.get(U),qn=kt.get(le.__renderTarget),Te=kt.get(Ze.__renderTarget);St.bindFramebuffer(B.READ_FRAMEBUFFER,qn.__webglFramebuffer),St.bindFramebuffer(B.DRAW_FRAMEBUFFER,Te.__webglFramebuffer);for(let Ve=0;Ve<Tt;Ve++)Di&&(B.framebufferTextureLayer(B.READ_FRAMEBUFFER,B.COLOR_ATTACHMENT0,kt.get(S).__webglTexture,G,ee+Ve),B.framebufferTextureLayer(B.DRAW_FRAMEBUFFER,B.COLOR_ATTACHMENT0,kt.get(U).__webglTexture,Mt,Le+Ve)),B.blitFramebuffer(Dt,Kt,Dt+It,Kt+_t,Pt,ne,Pt+It,ne+_t,B.DEPTH_BUFFER_BIT,B.NEAREST);St.bindFramebuffer(B.READ_FRAMEBUFFER,null),St.bindFramebuffer(B.DRAW_FRAMEBUFFER,null)}else if(G!==0||S.isRenderTargetTexture||kt.has(S)){let le=kt.get(S),Ze=kt.get(U);St.bindFramebuffer(B.READ_FRAMEBUFFER,L),St.bindFramebuffer(B.DRAW_FRAMEBUFFER,X);for(let qn=0;qn<Tt;qn++)Di?B.framebufferTextureLayer(B.READ_FRAMEBUFFER,B.COLOR_ATTACHMENT0,le.__webglTexture,G,ee+qn):B.framebufferTexture2D(B.READ_FRAMEBUFFER,B.COLOR_ATTACHMENT0,B.TEXTURE_2D,le.__webglTexture,G),es?B.framebufferTextureLayer(B.DRAW_FRAMEBUFFER,B.COLOR_ATTACHMENT0,Ze.__webglTexture,Mt,Le+qn):B.framebufferTexture2D(B.DRAW_FRAMEBUFFER,B.COLOR_ATTACHMENT0,B.TEXTURE_2D,Ze.__webglTexture,Mt),G!==0?B.blitFramebuffer(Dt,Kt,Dt+It,Kt+_t,Pt,ne,Pt+It,ne+_t,B.COLOR_BUFFER_BIT,B.NEAREST):es?B.copyTexSubImage3D(Lt,Mt,Pt,ne,Le+qn,Dt,Kt,It,_t):B.copyTexSubImage2D(Lt,Mt,Pt,ne,Dt,Kt,It,_t);St.bindFramebuffer(B.READ_FRAMEBUFFER,null),St.bindFramebuffer(B.DRAW_FRAMEBUFFER,null)}else es?S.isDataTexture||S.isData3DTexture?B.texSubImage3D(Lt,Mt,Pt,ne,Le,It,_t,Tt,ge,en,ye.data):U.isCompressedArrayTexture?B.compressedTexSubImage3D(Lt,Mt,Pt,ne,Le,It,_t,Tt,ge,ye.data):B.texSubImage3D(Lt,Mt,Pt,ne,Le,It,_t,Tt,ge,en,ye):S.isDataTexture?B.texSubImage2D(B.TEXTURE_2D,Mt,Pt,ne,It,_t,ge,en,ye.data):S.isCompressedTexture?B.compressedTexSubImage2D(B.TEXTURE_2D,Mt,Pt,ne,ye.width,ye.height,ge,ye.data):B.texSubImage2D(B.TEXTURE_2D,Mt,Pt,ne,It,_t,ge,en,ye);St.pixelStorei(B.UNPACK_ROW_LENGTH,hn),St.pixelStorei(B.UNPACK_IMAGE_HEIGHT,ce),St.pixelStorei(B.UNPACK_SKIP_PIXELS,ts),St.pixelStorei(B.UNPACK_SKIP_ROWS,nn),St.pixelStorei(B.UNPACK_SKIP_IMAGES,va),Mt===0&&U.generateMipmaps===!0&&U.mipmapsAutoUpdate===!0&&B.generateMipmap(Lt),St.unbindTexture()},this.initRenderTarget=function(S){kt.get(S).__webglFramebuffer===void 0&&$t.setupRenderTarget(S)},this.initTexture=function(S){S.isCubeTexture?$t.setTextureCube(S,0):S.isData3DTexture?$t.setTexture3D(S,0):S.isDataArrayTexture||S.isCompressedArrayTexture?$t.setTexture2DArray(S,0):$t.setTexture2D(S,0),St.unbindTexture()},this.resetState=function(){Z=0,W=0,at=null,St.reset(),mt.reset()},typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Fn}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(t){this._outputColorSpace=t;let e=this.getContext();e.drawingBufferColorSpace=ie._getDrawingBufferColorSpace(t),e.unpackColorSpace=ie._getUnpackColorSpace()}};function gl(i,t=!1){let e=i[0].index!==null,n=new Set(Object.keys(i[0].attributes)),s=new Set(Object.keys(i[0].morphAttributes)),r={},a={},o=i[0].morphTargetsRelative,l=new Ne;l.morphTargetsRelative=o;let c=0;for(let h=0;h<i.length;++h){let d=i[h],u=0,f=0;if(e!==(d.index!==null))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". All geometries must have compatible attributes; make sure index attribute exists among all geometries, or in none of them."),null;for(let m in d.attributes){if(!n.has(m))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+'. All geometries must have compatible attributes; make sure "'+m+'" attribute exists among all geometries, or in none of them.'),null;r[m]===void 0&&(r[m]=[]),r[m].push(d.attributes[m]),u++}if(u!==n.size)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". Make sure all geometries have the same number of attributes."),null;if(o!==d.morphTargetsRelative)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". .morphTargetsRelative must be consistent throughout all geometries."),null;for(let m in d.morphAttributes){if(!s.has(m))return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+".  .morphAttributes must be consistent throughout all geometries."),null;if(d.morphAttributes[m].length!==i[0].morphAttributes[m].length)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+'. All geometries must have the same number of morph targets for the "'+m+'" morph attribute.'),null;a[m]===void 0&&(a[m]=[]),a[m].push(d.morphAttributes[m]),f++}if(f!==s.size)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". Make sure all geometries have the same number of morph attributes."),null;if(t){let m;if(e)m=d.index.count;else if(d.attributes.position!==void 0)m=d.attributes.position.count;else return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed with geometry at index "+h+". The geometry must have either an index or a position attribute"),null;l.addGroup(c,m,h),c+=m}}if(e){let h=0,d=[];for(let u=0;u<i.length;++u){let f=i[u].index;for(let m=0;m<f.count;++m)d.push(f.getX(m)+h);h+=i[u].attributes.position.count}l.setIndex(d)}for(let h in r){let d=kd(r[h]);if(!d)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+h+" attribute."),null;l.setAttribute(h,d)}for(let h in a){let d=a[h][0].length;if(d!==0){l.morphAttributes=l.morphAttributes||{},l.morphAttributes[h]=[];for(let u=0;u<d;++u){let f=[];for(let _=0;_<a[h].length;++_)f.push(a[h][_][u]);let m=kd(f);if(!m)return console.error("THREE.BufferGeometryUtils: .mergeGeometries() failed while trying to merge the "+h+" morphAttribute."),null;l.morphAttributes[h].push(m)}}}return l}function kd(i){let t,e,n,s=-1,r=0;for(let c=0;c<i.length;++c){let h=i[c];if(t===void 0&&(t=h.array.constructor),t!==h.array.constructor)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.array must be of consistent array types across matching attributes."),null;if(e===void 0&&(e=h.itemSize),e!==h.itemSize)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.itemSize must be consistent across matching attributes."),null;if(n===void 0&&(n=h.normalized),n!==h.normalized)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.normalized must be consistent across matching attributes."),null;if(s===-1&&(s=h.gpuType),s!==h.gpuType)return console.error("THREE.BufferGeometryUtils: .mergeAttributes() failed. BufferAttribute.gpuType must be consistent across matching attributes."),null;r+=h.count*e}let a=new t(r),o=new an(a,e,n),l=0;for(let c=0;c<i.length;++c){let h=i[c];if(h.isInterleavedBufferAttribute){let d=l/e;for(let u=0,f=h.count;u<f;u++)for(let m=0;m<e;m++){let _=h.getComponent(u,m);o.setComponent(u+d,m,_)}}else a.set(h.array,l);l+=h.count*e}return s!==void 0&&(o.gpuType=s),o}var Ye={rifle:{name:"Archer Tower",short:"Archers",icon:"\u{1F3F9}",cost:70,unlock:1,desc:"Rapid arrows at one target. Hits ground and air.",targets:"both",dmgType:"phys",proj:"bullet",levels:[{dmg:8,rate:2.2,range:2.4,upgrade:60},{dmg:13,rate:2.6,range:2.6,upgrade:110},{dmg:20,rate:3.2,range:2.9}]},artillery:{name:"Cannon Bastion",short:"Cannon",icon:"\u{1F4A3}",cost:120,unlock:1,desc:"Slow cannonballs that splash a crowd. Ground only.",targets:"ground",dmgType:"phys",proj:"shell",levels:[{dmg:30,rate:.55,range:3.3,splash:.9,upgrade:110},{dmg:52,rate:.6,range:3.6,splash:1.05,upgrade:180},{dmg:90,rate:.65,range:4,splash:1.2}]},emp:{name:"Frost Spire",short:"Frost",icon:"\u2744\uFE0F",cost:100,unlock:2,desc:"Icy pulses that slow everything nearby. Ignores armor.",targets:"both",dmgType:"magic",proj:"pulse",levels:[{dmg:5,rate:.85,range:1.9,slow:.35,slowTime:1.5,upgrade:90},{dmg:9,rate:.9,range:2.1,slow:.45,slowTime:1.6,upgrade:140},{dmg:15,rate:1,range:2.3,slow:.55,slowTime:1.8}]},tank:{name:"Ballista",short:"Ballista",icon:"\u{1F3AF}",cost:150,unlock:3,desc:"Huge bolts that pierce armor. Ground only.",targets:"ground",dmgType:"pierce",proj:"apshell",levels:[{dmg:45,rate:.8,range:2.7,upgrade:130},{dmg:80,rate:.9,range:2.9,upgrade:200},{dmg:140,rate:1,range:3.2}]},sam:{name:"Arcane Spire",short:"Arcane",icon:"\u{1F52E}",cost:110,unlock:4,desc:"Homing arcane bolts that shred flyers. Air only.",targets:"air",dmgType:"phys",proj:"missile",levels:[{dmg:28,rate:1.4,range:3.6,upgrade:100},{dmg:48,rate:1.7,range:3.9,upgrade:160},{dmg:80,rate:2,range:4.3,missiles:2}]}},xs=["rifle","artillery","emp","tank","sam"];var Fe={inf:{name:"Raider",hp:34,speed:.75,armor:0,bounty:5,lives:1,desc:"Rebel foot soldier with a club."},mech:{name:"Berserker",hp:70,speed:.68,armor:.1,bounty:8,lives:1,desc:"Tougher raider with an axe and shoulder plates."},recon:{name:"Wolf Rider",hp:45,speed:1.6,armor:0,bounty:7,lives:1,desc:"Very fast. Punishes slow towers."},apc:{name:"War Wagon",hp:140,speed:.9,armor:.4,bounty:14,lives:2,desc:"Armored. Releases 3 raiders when destroyed.",spawnOnDeath:{type:"inf",count:3}},medic:{name:"Shaman",hp:110,speed:.8,armor:.2,bounty:15,lives:1,desc:"Heals nearby raiders. Kill it first!",heal:{radius:1.6,perSec:.06}},tank:{name:"Battering Ram",hp:260,speed:.6,armor:.6,bounty:22,lives:2,desc:"Heavy armor. Use Frost Spires or Ballistas."},heli:{name:"Fire Drake",hp:110,speed:.95,armor:0,bounty:14,lives:1,fly:!0,desc:"Flies straight to your castle. Archers, Frost and Arcane Spires can hit it."},jet:{name:"Giant Bat",hp:60,speed:2,armor:0,bounty:12,lives:1,fly:!0,desc:"Extremely fast flyer."},boss:{name:"Stone Golem",hp:1100,speed:.36,armor:.5,bounty:200,lives:10,boss:!0,desc:"Boss. Massive armor and health."}},ze={airstrike:{name:"Meteor",icon:"\u2604\uFE0F",cooldown:40,dmg:160,radius:1.6,unlock:1,desc:"Tap the map to drop a meteor on an area."},empblast:{name:"Frost Nova",icon:"\u{1F300}",cooldown:60,stun:3,unlock:5,desc:"Freezes every enemy for 3 seconds."}},na=[{id:"rifle",name:"Fletching",desc:"+15% Archer Tower damage per rank.",costs:[1,2,3,4,6],tower:"rifle",dmgPer:.15},{id:"artillery",name:"Black Powder",desc:"+15% Cannon damage per rank.",costs:[1,2,3,4,6],tower:"artillery",dmgPer:.15},{id:"emp",name:"Deep Frost",desc:"+15% Frost Spire damage and slow time per rank.",costs:[1,2,3,4,6],tower:"emp",dmgPer:.15},{id:"tank",name:"Steel Bolts",desc:"+15% Ballista damage per rank.",costs:[1,2,3,4,6],tower:"tank",dmgPer:.15},{id:"sam",name:"Runecraft",desc:"+15% Arcane Spire damage per rank.",costs:[1,2,3,4,6],tower:"sam",dmgPer:.15},{id:"gold",name:"Royal Treasury",desc:"+50 starting gold per rank.",costs:[2,3,5,7]},{id:"lives",name:"Stone Walls",desc:"+5 lives per rank.",costs:[2,4,6]},{id:"air",name:"Star Lore",desc:"Meteor: -25% cooldown and +25% damage per rank.",costs:[2,3,5]},{id:"logistics",name:"Guild Masons",desc:"All towers cost 8% less per rank.",costs:[3,6]}];function zd(i,t){let e=i/t;return e>=.9?3:e>=.5?2:1}var yn={arrows:{name:"Sharp Arrows",icon:"\u{1F3F9}",rar:0,max:3,tower:"rifle",desc:"Archer Towers deal 25% more damage.",dmg:["rifle",.25]},powder:{name:"Hot Powder",icon:"\u{1F4A3}",rar:0,max:3,tower:"artillery",desc:"Cannons deal 25% more damage.",dmg:["artillery",.25]},frost:{name:"Bitter Cold",icon:"\u2744\uFE0F",rar:0,max:3,tower:"emp",desc:"Frost Spires deal 40% more damage.",dmg:["emp",.4]},bolts:{name:"Heavy Bolts",icon:"\u{1F3AF}",rar:0,max:3,tower:"tank",desc:"Ballistas deal 25% more damage.",dmg:["tank",.25]},runes:{name:"Storm Runes",icon:"\u{1F52E}",rar:0,max:3,tower:"sam",desc:"Arcane Spires deal 25% more damage.",dmg:["sam",.25]},cart:{name:"Treasure Cart",icon:"\u{1F4B0}",rar:0,max:9,desc:"Gold arrives right now.",gold:!0},well:{name:"Healing Well",icon:"\u2764\uFE0F",rar:0,max:9,desc:"Win back 5 lives.",lives:5},eyes:{name:"Eagle Eyes",icon:"\u{1F985}",rar:0,max:3,desc:"Every tower sees 10% further.",add:["range",.1]},drums:{name:"War Drums",icon:"\u{1F941}",rar:1,max:3,desc:"Every tower attacks 15% faster.",add:["rate",.15]},tax:{name:"Royal Tax",icon:"\u{1F451}",rar:1,max:3,desc:"Kills pay 25% more gold.",add:["bounty",.25]},masons:{name:"Cheap Stone",icon:"\u{1F9F1}",rar:1,max:2,desc:"Towers and upgrades cost 12% less.",cost:.88},stars:{name:"Falling Stars",icon:"\u2604\uFE0F",rar:1,max:2,desc:"Meteor returns 35% sooner and hits a wider area.",meteor:!0},lucky:{name:"Lucky Strike",icon:"\u{1F340}",rar:1,max:2,desc:"10% of hits deal triple damage.",add:["crit",.1]},builder:{name:"Master Builder",icon:"\u{1F528}",rar:1,max:9,desc:"Two of your towers level up for free.",free:2},twin:{name:"Twin Arrows",icon:"\u{1F387}",rar:2,max:2,tower:"rifle",desc:"Archers shoot one more enemy with every volley.",add:["multi",1]},fire:{name:"Burning Shells",icon:"\u{1F525}",rar:2,max:2,tower:"artillery",desc:"Cannonballs set enemies on fire.",add:["burn",.5]},deep:{name:"Deep Freeze",icon:"\u{1F9CA}",rar:2,max:2,tower:"emp",desc:"Frost pulses can freeze enemies solid.",add:["freeze",.12]},guard:{name:"Castle Guard",icon:"\u{1F3F0}",rar:2,max:3,desc:"Your castle shoots at enemies that come close.",add:["castle",1]}},Hd=Object.keys(yn),ia=[{name:"Common",w:60},{name:"Rare",w:30},{name:"Epic",w:10}],Gd=12,Ri=[{name:"Squire",xp:0},{name:"Knight",xp:120,scrolls:2},{name:"Captain",xp:320,scrolls:2,look:"crimson"},{name:"Baron",xp:640,scrolls:3},{name:"Count",xp:1100,scrolls:3,look:"emerald"},{name:"Marquis",xp:1750,scrolls:4},{name:"Duke",xp:2600,scrolls:4,look:"violet"},{name:"Prince",xp:3800,scrolls:5},{name:"King",xp:5400,scrolls:6,look:"golden"},{name:"High King",xp:7800,scrolls:8},{name:"Emperor",xp:11e3,scrolls:10,look:"midnight"}],rr={royal:{name:"Royal Blue",a:3104708,b:15185212},crimson:{name:"Crimson",a:12005946,b:15784360},emerald:{name:"Emerald",a:2067035,b:15185212},violet:{name:"Violet",a:7618744,b:14212326},golden:{name:"Golden",a:14262566,b:9056042},midnight:{name:"Midnight",a:2304589,b:8378344}},ci=[1,1,2,1,2,2,5],sa=3,xl=[{id:"win",text:"Win 2 battles",n:2},{id:"kill",text:"Defeat 120 raiders",n:120},{id:"early",text:"Call 5 waves early",n:5},{id:"meteor",text:"Hit raiders with 4 meteors",n:4},{id:"build",text:"Build 12 towers",n:12},{id:"up",text:"Upgrade towers 10 times",n:10},{id:"perfect",text:"Finish 8 waves without a leak",n:8},{id:"boon",text:"Pick 6 blessings",n:6}];function yl(i){return i.split(",").map(t=>{let e=t.trim(),n=e.match(/^(\w+)\*(\d+)@([\d.]+)(?:\^([\d.]+))?(?:~([\d.]+))?(?::(\d+))?$/);if(!n)throw new Error("Bad wave group: "+e);let s=n[1];if(!Fe[s])throw new Error("Unknown enemy: "+s);return{type:s,count:+n[2],spacing:+n[3],hp:n[4]?+n[4]:1,delay:n[5]?+n[5]:0,path:n[6]!==void 0?+n[6]:null}})}function ar(i){let t=i.map(([s,r])=>({x:s,y:r})),e=[],n=0;for(let s=0;s<t.length-1;s++){let r=Math.hypot(t[s+1].x-t[s].x,t[s+1].y-t[s].y);e.push(r),n+=r}return{pts:t,segLen:e,length:n}}function ra(i,t){if(t<=0){let s=i.pts[0],r=i.pts[1],a=i.segLen[0]||1;return{x:s.x,y:s.y,dx:(r.x-s.x)/a,dy:(r.y-s.y)/a}}let e=t;for(let s=0;s<i.segLen.length;s++){let r=i.segLen[s],a=i.pts[s],o=i.pts[s+1];if(e<=r||s===i.segLen.length-1){let l=Math.min(e/r,1);return{x:a.x+(o.x-a.x)*l,y:a.y+(o.y-a.y)*l,dx:(o.x-a.x)/r,dy:(o.y-a.y)/r}}e-=r}let n=i.pts[i.pts.length-1];return{x:n.x,y:n.y,dx:1,dy:0}}function aa(i){let t=new Set;for(let e=0;e<i.length-1;e++){let[n,s]=i[e],[r,a]=i[e+1],o=Math.sign(r-n),l=Math.sign(a-s),c=n,h=s;for(t.add(c+","+h);c!==r||h!==a;)c+=o,h+=l,t.add(c+","+h)}return t}function Vd(i,t,e,n,s){let r=null,a=-1/0;for(let o of t){if(!o.alive||s==="ground"&&o.fly||s==="air"&&!o.fly)continue;let l=Math.hypot(o.x-i.x,o.y-i.y);if(l>n)continue;let c;e==="last"?c=-o.progressRatio:e==="strongest"?c=o.hp:e==="closest"?c=-l:c=o.progressRatio,c>a&&(a=c,r=o)}return r}function $_(i){let t=n=>i[n]||0,e={};for(let n of na)n.tower&&(e[n.tower]=1+t(n.id)*n.dmgPer);return{dmg:e,startGold:t("gold")*50,lives:t("lives")*5,airCooldown:Math.pow(.75,t("air")),airDmg:1+.25*t("air"),costMul:1-.08*t("logistics"),empSlowTime:1+t("emp")*.15,rate:1,range:1,bounty:1,crit:0,multi:0,burn:0,freeze:0,castle:0,meteorR:1}}function Z_(i,t,e){let n=yl(i.waves[t]),s=[],r=0,a=0;for(let o of n){r+=o.delay;for(let l=0;l<o.count;l++){let c=o.path!==null?Math.min(o.path,e-1):a++%e;s.push({t:r,type:o.type,path:c,hp:o.hp}),r+=o.spacing}}return s}var _l=class{constructor(t,e={}){this.level=t,this.mods=$_(e),this.paths=this.level.paths.map(ar),this.airPaths=this.level.paths.map(n=>ar([n[0],n[n.length-1]])),this.gold=this.level.startGold+this.mods.startGold,this.maxLives=20+this.mods.lives,this.lives=this.maxLives,this.wave=0,this.totalWaves=this.level.waves.length,this.countdown=null,this.queue=[],this.waveClock=0,this.remaining={},this.enemies=[],this.towers=new Array(this.level.pads.length).fill(null),this.projectiles=[],this.events=[],this.time=0,this.nextId=1,this.over=null,this.spells={airstrike:{cd:0,max:ze.airstrike.cooldown*this.mods.airCooldown},empblast:{cd:0,max:ze.empblast.cooldown}},this.pendingStrikes=[],this.stats={kills:0,leaks:0,built:0,goldEarned:0,upgrades:0,early:0,meteors:0,perfect:0},this.boons={},this.leaked={},this.streak=0,this.castleCd=0}emit(t,e={}){this.events.push({type:t,...e})}towerCost(t){return Math.round(Ye[t].cost*this.mods.costMul)}upgradeCost(t){let e=Ye[t.type].levels[t.level];return e.upgrade?Math.round(e.upgrade*this.mods.costMul):null}sellValue(t){return Math.floor(t.spent*.7)}rangeOf(t){return Ye[t.type].levels[t.level].range*this.mods.range}offerBoons(t=Math.random){let e=Hd.filter(s=>{let r=yn[s];return!((this.boons[s]||0)>=r.max||r.tower&&(Ye[r.tower].unlock>(this.level.sector||1)||r.rar===0&&!this.towers.some(a=>a&&a.type===r.tower))||r.lives&&this.lives>=this.maxLives||r.free&&!this.towers.some(a=>a&&a.level<2))}),n=[];for(;n.length<3&&e.length;){let s=e.reduce((o,l)=>o+ia[yn[l].rar].w,0),r=t()*s,a=0;for(;a<e.length-1&&(r-=ia[yn[e[a]].rar].w)>0;)a++;n.push(e.splice(a,1)[0])}return n}boonGold(){return 70+15*this.wave}takeBoon(t){let e=yn[t],n=this.mods;if(this.boons[t]=(this.boons[t]||0)+1,e.dmg&&(n.dmg[e.dmg[0]]=(n.dmg[e.dmg[0]]||1)+e.dmg[1]),e.add&&(n[e.add[0]]+=e.add[1]),e.cost&&(n.costMul*=e.cost),e.gold&&(this.gold+=this.boonGold()),e.lives&&(this.lives=Math.min(this.maxLives,this.lives+e.lives)),e.meteor&&(n.meteorR+=.25,this.spells.airstrike.max*=.65,this.spells.airstrike.cd*=.65),e.free){let s=this.towers.filter(r=>r&&r.level<2).sort((r,a)=>a.spent-r.spent).slice(0,e.free);for(let r of s)r.level++,this.emit("upgrade",{tower:r,free:!0})}this.emit("boon",{id:t})}build(t,e){if(this.towers[t]||this.over)return!1;let n=this.towerCost(e);if(this.gold<n)return!1;let[s,r]=this.level.pads[t];this.gold-=n;let a={id:this.nextId++,pad:t,type:e,level:0,x:s,y:r,cd:.3,mode:"first",spent:n,facing:0,shots:0};return this.towers[t]=a,this.stats.built++,this.emit("build",{tower:a}),!0}upgrade(t){let e=this.towers[t];if(!e)return!1;let n=this.upgradeCost(e);return n===null||this.gold<n?!1:(this.gold-=n,e.spent+=n,e.level++,this.stats.upgrades++,this.emit("upgrade",{tower:e}),!0)}sell(t){let e=this.towers[t];return e?(this.gold+=this.sellValue(e),this.towers[t]=null,this.emit("sell",{tower:e}),!0):!1}cycleMode(t){let e=this.towers[t];if(!e)return;let n=["first","last","strongest","closest"];e.mode=n[(n.indexOf(e.mode)+1)%n.length]}canCallWave(){return!this.over&&this.wave<this.totalWaves&&(this.countdown!==null||this.wave===0)&&this.queue.length===0}callWave(){if(!this.canCallWave())return 0;let t=0;return this.countdown!==null&&this.wave>0&&(t=Math.ceil(this.countdown)*3,this.gold+=t,this.stats.early++),this.startWave(),t}startWave(){let t=this.wave,e=Z_(this.level,t,this.paths.length);this.queue=e.map(n=>({...n,wave:t})),this.remaining[t]=e.length,this.waveClock=0,this.countdown=null,this.wave++,this.emit("waveStart",{wave:this.wave,boss:e.some(n=>Fe[n.type].boss)})}nextWavePreview(){if(this.wave>=this.totalWaves)return null;let t=yl(this.level.waves[this.wave]),e={};for(let n of t)e[n.type]=(e[n.type]||0)+n.count;return e}enemyHp(t,e){return Fe[t].hp*this.level.hpMul*Math.pow(this.level.growth,e)}spawnEnemy(t,e,n,s=0,r=1){let a=Fe[t],o=a.fly?this.airPaths[e]:this.paths[e],l=this.enemyHp(t,n)*r,c=ra(o,s),h={id:this.nextId++,type:t,def:a,wave:n,pathIdx:e,path:o,fly:!!a.fly,d:s,x:c.x,y:c.y,dx:c.dx,dy:c.dy,progressRatio:s/o.length,hp:l,maxHp:l,armor:a.armor,speed:a.speed*(this.level.speedMul||1),slowT:0,slowAmt:0,stunT:0,hitT:0,alive:!0,age:0};return this.enemies.push(h),this.emit("spawn",{enemy:h}),h}damage(t,e,n){if(!t.alive)return;this.mods.crit&&n!=="burn"&&Math.random()<this.mods.crit&&(e*=3,this.emit("crit",{enemy:t}));let s=n==="phys"?e*(1-t.armor):e;t.hp-=s,t.hitT=.09,t.hp<=0&&this.kill(t)}kill(t){t.alive=!1;let e=Math.round(t.def.bounty*(this.level.bountyMul||1)*this.mods.bounty);this.gold+=e,this.stats.kills++,this.stats.goldEarned+=e,this.emit("kill",{enemy:t,bounty:e});let n=t.def.spawnOnDeath;if(n)for(let s=0;s<n.count;s++)this.remaining[t.wave]=(this.remaining[t.wave]||0)+1,this.spawnEnemy(n.type,t.pathIdx,t.wave,Math.max(0,t.d-s*.22),.6);this.resolve(t)}leak(t){t.alive=!1,this.lives=Math.max(0,this.lives-t.def.lives),this.stats.leaks++,this.leaked[t.wave]=!0,this.emit("leak",{enemy:t,lives:t.def.lives}),this.resolve(t),this.lives<=0&&!this.over&&(this.over="defeat",this.emit("defeat"))}resolve(t){if(this.remaining[t.wave]--,this.remaining[t.wave]===0&&this.lives>0){let e=15+4*(t.wave+1);this.gold+=e;let n=0;this.leaked[t.wave]?this.streak=0:(this.streak++,this.stats.perfect++,n=Gd+4*Math.min(5,this.streak-1),this.gold+=n),this.emit("waveClear",{wave:t.wave+1,bonus:e,perfect:n,streak:this.streak})}}castAirstrike(t,e){let n=this.spells.airstrike;return n.cd>0||this.over?!1:(n.cd=n.max,this.stats.meteors++,this.pendingStrikes.push({x:t,y:e,t:.9}),this.emit("airstrike",{x:t,y:e}),!0)}castEmpBlast(){let t=this.spells.empblast;if(t.cd>0||this.over)return!1;t.cd=t.max;for(let e of this.enemies)e.alive&&(e.stunT=Math.max(e.stunT,ze.empblast.stun));return this.emit("empblast"),!0}update(t){if(!this.over){this.time+=t;for(let e in this.spells)this.spells[e].cd=Math.max(0,this.spells[e].cd-t);if(this.queue.length){for(this.waveClock+=t;this.queue.length&&this.queue[0].t<=this.waveClock;){let e=this.queue.shift();this.spawnEnemy(e.type,e.path,e.wave,0,e.hp||1)}!this.queue.length&&this.wave<this.totalWaves&&(this.countdown=18)}else this.countdown!==null&&(this.countdown-=t,this.countdown<=0&&this.startWave());for(let e of this.enemies){if(!e.alive)continue;if(e.age+=t,e.hitT=Math.max(0,e.hitT-t),e.def.heal){let r=e.def.heal;for(let a of this.enemies)a===e||!a.alive||a.fly||Math.hypot(a.x-e.x,a.y-e.y)<=r.radius&&(a.hp=Math.min(a.maxHp,a.hp+a.maxHp*r.perSec*t))}if(e.burnT>0&&(e.burnT-=t,this.damage(e,e.burnDps*t,"burn"),!e.alive))continue;if(e.stunT>0){e.stunT-=t;continue}let n=e.speed;if(e.slowT>0&&(e.slowT-=t,n*=1-e.slowAmt),e.d+=n*t,e.d>=e.path.length){this.leak(e);continue}let s=ra(e.path,e.d);e.x=s.x,e.y=s.y,e.dx=s.dx,e.dy=s.dy,e.progressRatio=e.d/e.path.length}for(let e of this.towers){if(!e)continue;let n=Ye[e.type],s=n.levels[e.level],r=s.range*this.mods.range,a=s.rate*this.mods.rate;if(e.cd-=t,e.cd>0)continue;let o=this.mods.dmg[e.type]||1;if(n.proj==="pulse"){let h=!1;for(let d of this.enemies)!d.alive||Math.hypot(d.x-e.x,d.y-e.y)>r||(h=!0,d.slowAmt=d.slowT>0?Math.max(d.slowAmt,s.slow):s.slow,d.slowT=Math.max(d.slowT,s.slowTime*this.mods.empSlowTime),this.mods.freeze&&!d.def.boss&&Math.random()<this.mods.freeze&&(d.stunT=Math.max(d.stunT,1.1)),this.damage(d,s.dmg*o,n.dmgType));h?(e.cd=1/a,this.emit("pulse",{tower:e,range:r})):e.cd=0;continue}let l=Vd(e,this.enemies,e.mode,r,n.targets);if(!l){e.cd=0;continue}e.cd=1/a,e.facing=Math.atan2(l.y-e.y,l.x-e.x),e.shots++;let c=s.dmg*o;if(n.proj==="bullet"){if(this.emit("shot",{tower:e,target:l}),this.damage(l,c,n.dmgType),this.mods.multi){let h=this.mods.multi;for(let d of this.enemies){if(!h)break;d===l||!d.alive||Math.hypot(d.x-e.x,d.y-e.y)>r||(h--,this.emit("shot",{tower:e,target:d}),this.damage(d,c,n.dmgType))}}}else if(n.proj==="shell"){let d=ra(l.path,l.d+l.speed*(l.slowT>0?1-l.slowAmt:1)*.9);this.projectiles.push({kind:"shell",sx:e.x,sy:e.y,x:e.x,y:e.y,tx:d.x,ty:d.y,t:0,dur:.9,dmg:c,splash:s.splash,dmgType:n.dmgType,h:0}),this.emit("fire",{tower:e})}else if(n.proj==="apshell")this.projectiles.push({kind:"apshell",x:e.x,y:e.y,target:l,speed:9,dmg:c,dmgType:n.dmgType}),this.emit("fire",{tower:e});else if(n.proj==="missile"){let h=s.missiles||1;for(let d=0;d<h;d++)this.projectiles.push({kind:"missile",x:e.x,y:e.y,h:.6,target:l,speed:5.5,dmg:c,dmgType:n.dmgType,wobble:(d-(h-1)/2)*.9,age:0});this.emit("fire",{tower:e})}}if(this.mods.castle&&(this.castleCd-=t,this.castleCd<=0)){let e=this.paths[0].pts,n=e[e.length-1],s=Vd(n,this.enemies,"first",3.6,"both");s&&(this.castleCd=.55,this.emit("castleShot",{target:s}),this.damage(s,18*this.mods.castle*Math.pow(this.level.growth,this.wave),"magic"))}for(let e of this.projectiles)if(!e.done)if(e.kind==="shell"){e.t+=t;let n=Math.min(e.t/e.dur,1);if(e.x=e.sx+(e.tx-e.sx)*n,e.y=e.sy+(e.ty-e.sy)*n,e.h=Math.sin(n*Math.PI)*1.8,n>=1){e.done=!0;for(let s of this.enemies){if(!s.alive||s.fly)continue;let r=Math.hypot(s.x-e.x,s.y-e.y);r>e.splash||(this.mods.burn&&(s.burnT=3,s.burnDps=Math.max(s.burnDps||0,e.dmg*this.mods.burn/3)),this.damage(s,e.dmg*(1-.5*r/e.splash),e.dmgType))}this.emit("explode",{x:e.x,y:e.y,size:e.splash})}}else{let n=e.target;if(!n.alive){if(e.kind==="missile"){let l=this.enemies.find(c=>c.alive&&c.fly&&Math.hypot(c.x-e.x,c.y-e.y)<3);l?e.target=l:(e.done=!0,this.emit("fizzle",{x:e.x,y:e.y}))}else e.done=!0;continue}e.kind==="missile"&&(e.age+=t);let s=n.x-e.x,r=n.y-e.y,a=Math.hypot(s,r),o=e.speed*t;if(a<=o+.05)e.done=!0,this.damage(n,e.dmg,e.dmgType),this.emit(e.kind==="missile"?"missileHit":"apHit",{x:n.x,y:n.y,fly:n.fly});else{let l=s/a,c=r/a;if(e.kind==="missile"&&e.age<.35){let h=e.wobble*(.35-e.age)*3;l+=-c*h,c+=l*h;let d=Math.hypot(l,c);l/=d,c/=d}e.x+=l*o,e.y+=c*o}}this.projectiles=this.projectiles.filter(e=>!e.done);for(let e of this.pendingStrikes)if(e.t-=t,e.t<=0&&!e.done){e.done=!0;let n=ze.airstrike;for(let s of this.enemies){if(!s.alive)continue;let r=Math.hypot(s.x-e.x,s.y-e.y),a=n.radius*this.mods.meteorR;r<=a&&this.damage(s,n.dmg*this.mods.airDmg*Math.pow(this.level.growth,this.wave)*(1-.4*r/a),"magic")}this.emit("bombs",{x:e.x,y:e.y})}this.pendingStrikes=this.pendingStrikes.filter(e=>!e.done),this.enemies=this.enemies.filter(e=>e.alive),!this.over&&this.wave>=this.totalWaves&&!this.queue.length&&this.enemies.length===0&&this.lives>0&&(this.over="victory",this.emit("victory"))}}};var Wd=8,Xd=8,ah=20+Wd*2,oh=11+Xd*2,vn=(i,t=1)=>{let e=new Gt(i);return`rgba(${Math.round(e.r**(1/2.2)*255)},${Math.round(e.g**(1/2.2)*255)},${Math.round(e.b**(1/2.2)*255)},${t})`},rh=(i,t,e,n=1)=>`hsla(${(i%1+1)%1*360},${t*100}%,${e*100}%,${n})`;function oa(i){let t=document.createElement("canvas");t.width=t.height=64;let e=t.getContext("2d"),n=e.createRadialGradient(32,32,0,32,32,32);return n.addColorStop(0,i(1)),n.addColorStop(.5,i(.55)),n.addColorStop(1,i(0)),e.fillStyle=n,e.fillRect(0,0,64,64),t}function qd(i,t,e,n){let s=document.createElement("canvas");s.width=ah*n,s.height=oh*n;let r=s.getContext("2d"),a=w=>(w+.5+Wd)*n,o=w=>(w+.5+Xd)*n,[l,c,h]=t.ground;r.fillStyle=rh(l,c,h),r.fillRect(0,0,s.width,s.height);let d=[[-.025,.05,-.075],[.02,.02,.07],[.045,-.02,.035],[-.045,.02,-.04]].map(([w,E,x])=>oa(b=>rh(l+w,c+E,h+x,b)));for(let w=0;w<520;w++){let E=(.7+e()*2.4)*n;r.globalAlpha=.22+e()*.3,r.drawImage(d[Math.floor(e()*4)],e()*s.width-E,e()*s.height-E,E*2,E*1.5)}r.lineCap="round";for(let w=0;w<9e3;w++){let E=e()*s.width,x=e()*s.height,b=e();r.globalAlpha=.2+e()*.25,r.strokeStyle=rh(l+(e()-.5)*.05,c,h+(b<.5?-.1:.1)*(.5+e()*.6)),r.lineWidth=(.018+e()*.022)*n,r.beginPath(),r.moveTo(E,x),r.lineTo(E+(e()-.5)*.09*n,x-(.06+e()*.1)*n),r.stroke()}r.globalAlpha=1;for(let[w,E,x,b]of i.water){let P=(C,D,N)=>{let V=a(w-.5)-C*n,L=o(E-.5)-C*n,X=(x+C*2)*n,Z=(b+C*2)*n,W=Math.min(X,Z)*.36;r.fillStyle=D,r.beginPath();let at=64;for(let $=0;$<=at;$++){let et=$/at*Math.PI*2,rt=Math.cos(et),Ct=Math.sin(et),Vt=.34,R=Math.sign(rt)*Math.abs(rt)**Vt,F=Math.sign(Ct)*Math.abs(Ct)**Vt,Y=1+Math.sin(et*5+w)*N+Math.sin(et*9+E)*N*.6,nt=V+X/2+R*(X/2)*Y,K=L+Z/2+F*(Z/2)*Y;$?r.lineTo(nt,K):r.moveTo(nt,K)}return r.closePath(),r.fill(),W};P(.16,vn(t.soil,.5),.02),P(.06,vn(t.road,.95),.02),P(-.06,vn(t.foam||15267570,.75),.015),P(-.11,vn(t.water[0]),.015),r.globalAlpha=.35,P(-.45,vn(t.deep||1862290),.02),r.globalAlpha=.3,P(-.8,vn(t.deep||1862290),.02),r.globalAlpha=1,r.strokeStyle="rgba(255,255,255,.35)",r.lineWidth=.03*n;for(let C=0;C<x*b*1.6;C++){let D=a(w-.2+e()*(x-.6)),N=o(E-.1+e()*(b-.8)),V=(.12+e()*.2)*n;r.beginPath(),r.moveTo(D,N),r.quadraticCurveTo(D+V/2,N-V*.3,D+V,N),r.stroke()}}let u=w=>{let[E,x]=w,b=Math.sign(E[0]-x[0]),P=Math.sign(E[1]-x[1]);return[[E[0]+b*12,E[1]+P*12],...w]},f=w=>{r.beginPath(),w.forEach(([E,x],b)=>b?r.lineTo(a(E),o(x)):r.moveTo(a(E),o(x)))};r.lineJoin="round";for(let[w,E]of[[1.26,vn(t.soil,.28)],[1.08,vn(t.soil,.55)],[.94,vn(t.road)]])for(let x of i.paths)r.strokeStyle=E,r.lineWidth=w*n,f(u(x)),r.stroke();let m=(w,E,x)=>{let b=u(w);for(let P=0;P<b.length-1;P++){let[C,D]=b[P],[N,V]=b[P+1],L=Math.hypot(N-C,V-D),X=(N-C)/L,Z=(V-D)/L;for(let W=0;W<L;W+=E)x(C+X*W,D+Z*W,-Z,X)}},_=oa(w=>vn(t.road,w)),p=oa(w=>vn(t.soil,w)),g=oa(w=>vn(t.cobble[2],w));for(let w of i.paths)m(w,.12,(E,x,b,P)=>{for(let C of[-1,1]){let D=C*(.42+e()*.14),N=(.07+e()*.12)*n;r.globalAlpha=.75,r.drawImage(e()<.6?_:p,a(E+b*D)-N,o(x+P*D)-N,N*2,N*2)}}),m(w,.2,(E,x,b,P)=>{let C=(.2+e()*.25)*n,D=(e()-.5)*.4;r.globalAlpha=.3,r.drawImage(e()<.65?g:p,a(E+b*D)-C,o(x+P*D)-C,C*2,C*2);for(let N of[-.2,.2]){let V=.07*n;r.globalAlpha=.4,r.drawImage(p,a(E+b*(N+(e()-.5)*.04))-V,o(x+P*N)-V,V*2,V*2)}}),m(w,.055,(E,x,b,P)=>{if(e()<.45)return;let C=(e()-.5)*.84,D=(.018+e()*.04)*n,N=a(E+b*C),V=o(x+P*C);r.globalAlpha=.28,r.fillStyle=vn(t.soil),r.beginPath(),r.ellipse(N+D*.3,V+D*.45,D*1.1,D*.8,0,0,7),r.fill(),r.globalAlpha=.85,r.fillStyle=vn(t.cobble[Math.floor(e()*3)]),r.beginPath(),r.ellipse(N,V,D,D*.75,e()*3,0,7),r.fill()});let[y,T]=i.paths[0][i.paths[0].length-1];for(let[w,E,x]of[...i.pads.map(([b,P])=>[b,P,.72]),[y,T,2]]){let b=x*n;r.globalAlpha=.6,r.drawImage(p,a(w)-b,o(E)-b,b*2,b*2)}r.globalAlpha=1;let M=new os(s);return M.colorSpace=Xe,M.anisotropy=8,M}function Yd(){let i=document.createElement("canvas");i.width=i.height=256;let t=i.getContext("2d"),e=oa(a=>`rgba(10,20,40,${a})`),n=7,s=()=>(n=n*16807%2147483647)/2147483647;for(let a=0;a<26;a++){let o=s()*256,l=s()*256,c=24+s()*38;t.globalAlpha=.5;for(let h of[-256,0,256])for(let d of[-256,0,256])t.drawImage(e,o+h-c,l+d-c,c*2,c*1.3)}let r=new os(i);return r.wrapS=r.wrapT=Bs,r.repeat.set(1.6,1.2),r}function $d(){let i=document.createElement("canvas");i.width=4,i.height=64;let t=i.getContext("2d"),e=t.createLinearGradient(0,0,0,64);return e.addColorStop(0,"rgba(255,255,255,0)"),e.addColorStop(1,"rgba(255,255,255,.9)"),t.fillStyle=e,t.fillRect(0,0,4,64),new os(i)}var lh=new Map;function ot(i,{rough:t=.75,metal:e=0,emissive:n=0,emissiveIntensity:s=1,transparent:r=!1,opacity:a=1}={}){let o=[i,t,e,n,s,r,a].join("|");return lh.has(o)||lh.set(o,new Hn({color:i,roughness:t,metalness:e,emissive:n,emissiveIntensity:s,flatShading:!0,transparent:r,opacity:a})),lh.get(o)}var ch=new Map;function or(i,t){return ch.has(i)||ch.set(i,t()),ch.get(i)}var ct=(i,t,e)=>or(`box${i},${t},${e}`,()=>new je(i,t,e)),he=(i,t,e,n=10)=>or(`cyl${i},${t},${e},${n}`,()=>new me(i,t,e,n)),Mn=(i,t=10,e=8)=>or(`sph${i},${t},${e}`,()=>new zn(i,t,e)),Pe=(i,t,e=8)=>or(`cone${i},${t},${e}`,()=>new Ue(i,t,e)),dh=(i,t,e=6,n=14,s=Math.PI*2)=>or(`tor${i},${t},${e},${n},${s}`,()=>new Br(i,t,e,n,s)),la=i=>or(`oct${i}`,()=>new Gi(i,0)),Et={royal:3104708,royalDark:2047878,gold:15185212,rebel:11745834,rebelDark:8004632,leather:9067061,leatherDark:6175520,skin:15777935,steel:11450050,iron:4935511,black:2367774,wood:10119999,woodDark:7030311,stone:12432547,stoneDark:9274742,bronze:11565626,cream:15392708,red:12597547,ice:9169407,arcane:11824383,hay:14267466,yellow:15185212,concrete:12102548,white:15987958};function k(i,t,e,n=0,s=0,r=0,a={}){let o=new Jt(t,e);return o.position.set(n,s,r),a.rx&&(o.rotation.x=a.rx),a.ry&&(o.rotation.y=a.ry),a.rz&&(o.rotation.z=a.rz),a.s&&o.scale.setScalar(a.s),a.sc&&o.scale.set(...a.sc),o.castShadow=a.shadow!==!1,o.receiveShadow=!!a.receive,i.add(o),o}function ca({tunic:i,trim:t=Et.leatherDark,pants:e=4864554,skin:n=Et.skin,hat:s="hood",hatColor:r=i,weapon:a="sword",robe:o=!1}){let l=new Xt,c=new Xt;c.position.set(0,.11,.04);let h=new Xt;h.position.set(0,.11,-.04);let d=ot(e),u=ot(Et.leatherDark);for(let g of[c,h])k(g,ct(.05,.08,.05),d,0,-.04,0),k(g,ct(.06,.035,.055),u,.005,-.09,0);l.add(c,h);let f=ot(i);o&&k(l,Pe(.1,.2,8),f,0,.16,0),k(l,ct(.1,.12,.14),f,0,.19,0),k(l,ct(.105,.025,.145),ot(t),0,.14,0),k(l,ct(.05,.1,.04),f,.01,.19,.09),k(l,ct(.05,.1,.04),f,.01,.19,-.09),k(l,Mn(.068,10,8),ot(n,{rough:.6}),.005,.31,0),k(l,ct(.012,.02,.02),ot(Et.black),.067,.32,.025,{shadow:!1}),k(l,ct(.012,.02,.02),ot(Et.black),.067,.32,-.025,{shadow:!1});let m=ot(r),_=ot(Et.steel,{metal:.5,rough:.4});s==="hood"?(k(l,Mn(.075,10,6),m,-.008,.335,0,{sc:[1,.85,1]}),k(l,Pe(.05,.08,6),m,-.045,.4,0,{rz:.6})):s==="helmet"?(k(l,Mn(.074,10,6),_,0,.345,0,{sc:[1,.75,1]}),k(l,ct(.02,.06,.016),_,.07,.31,0)):s==="horned"?(k(l,Mn(.074,10,6),ot(Et.iron,{metal:.4}),0,.345,0,{sc:[1,.75,1]}),k(l,Pe(.02,.09,6),ot(Et.cream),0,.4,.07,{rx:.7}),k(l,Pe(.02,.09,6),ot(Et.cream),0,.4,-.07,{rx:-.7})):s==="plume"?(k(l,Mn(.074,10,6),ot(Et.gold,{metal:.6,rough:.35}),0,.345,0,{sc:[1,.8,1]}),k(l,ct(.1,.05,.02),ot(Et.red),-.02,.41,0)):s==="bandana"&&k(l,he(.072,.072,.035,10),m,0,.35,0);let p=ot(Et.wood);return a==="sword"?(k(l,ct(.018,.17,.018),_,.06,.24,-.11,{rz:-.5}),k(l,ct(.02,.012,.06),ot(Et.gold),.03,.18,-.11)):a==="club"?k(l,he(.03,.014,.2,6),p,.06,.24,-.11,{rz:-.6}):a==="axe"?(k(l,he(.012,.012,.26,6),p,.05,.25,-.11,{rz:-.4}),k(l,ct(.07,.07,.015),_,.11,.35,-.11,{rz:-.4})):a==="bow"?(k(l,dh(.11,.009,4,12,Math.PI),p,.07,.22,-.06,{rz:-Math.PI/2}),k(l,ct(.004,.22,.004),ot(Et.cream),.07,.22,-.06,{shadow:!1}),k(l,ct(.08,.06,.04),ot(Et.leather),-.07,.22,.05,{rz:.3})):a==="staff"&&(k(l,he(.012,.014,.4,6),ot(Et.woodDark),.07,.24,-.1),k(l,la(.04),ot(8188028,{emissive:3985212,emissiveIntensity:1.8}),.07,.46,-.1,{shadow:!1})),{group:l,legs:[c,h]}}function hh(i,t,e,n,s,r=n){for(let a of t)for(let o of[1,-1])k(i,he(n,n,.04,10),s,a,r,e*o,{rx:Math.PI/2}),k(i,he(n*.3,n*.3,.05,6),ot(Et.iron),a,r,e*o,{rx:Math.PI/2})}function uh(i,t,e,n,s,r=.07){for(let a=0;a<n;a++){let o=a/n*Math.PI*2;k(i,ct(r,r,r),s,Math.cos(o)*t,e,Math.sin(o)*t,{ry:-o})}}function vl(i){let t=new Xt,e={legs:null,wings:null,swing:null,body:null},n=ot(Et.leather),s=ot(Et.wood),r=ot(Et.woodDark),a=ot(Et.iron,{metal:.4});switch(i){case"inf":{let o=ca({tunic:Et.rebel,hat:"hood",hatColor:Et.leather,weapon:"club"});t.add(o.group),e.legs=o.legs,t.userData.height=.44;break}case"mech":{let o=ca({tunic:Et.rebelDark,trim:Et.iron,pants:3811870,hat:"horned",weapon:"axe"});k(o.group,ct(.11,.05,.18),n,0,.25,0),o.group.scale.setScalar(1.18),t.add(o.group),e.legs=o.legs,t.userData.height=.5;break}case"recon":{let o=ot(9080726),l=ot(6251627),c=ot(16767050,{emissive:16756736});k(t,ct(.3,.12,.13),o,0,.17,0),k(t,ct(.12,.11,.11),o,.19,.23,0),k(t,ct(.08,.05,.07),l,.28,.21,0),k(t,Pe(.025,.06,4),l,.17,.31,.035),k(t,Pe(.025,.06,4),l,.17,.31,-.035),k(t,ct(.012,.015,.015),c,.25,.25,.04,{shadow:!1}),k(t,ct(.012,.015,.015),c,.25,.25,-.04,{shadow:!1}),k(t,he(.02,.035,.16,6),l,-.2,.22,0,{rz:1});let h=new Xt,d=new Xt;h.position.y=d.position.y=.12;for(let[f,m]of[[h,[[.1,.045],[-.1,-.045]]],[d,[[.1,-.045],[-.1,.045]]]]){for(let[_,p]of m)k(f,ct(.04,.12,.04),l,_,-.05,p);t.add(f)}e.legs=[h,d];let u=ca({tunic:Et.rebel,hat:"bandana",hatColor:Et.rebelDark,weapon:"sword"});u.legs.forEach(f=>{f.visible=!1}),u.group.scale.setScalar(.85),u.group.position.set(-.02,.13,0),t.add(u.group),t.userData.height=.48;break}case"apc":{k(t,ct(.52,.07,.3),r,0,.14,0),k(t,ct(.5,.1,.02),s,0,.21,.14),k(t,ct(.5,.1,.02),s,0,.21,-.14),k(t,he(.15,.15,.46,10),ot(Et.cream,{rough:.95}),-.02,.27,0,{rz:Math.PI/2});for(let o of[-.16,0,.16])k(t,he(.153,.153,.03,10),ot(Et.rebel),o-.02,.27,0,{rz:Math.PI/2});k(t,ct(.06,.06,.26),a,.27,.16,0);for(let o of[-.08,0,.08])k(t,Pe(.02,.08,4),ot(Et.steel,{metal:.5}),.33,.16,o,{rz:-Math.PI/2});hh(t,[.16,-.16],.17,.075,s),t.userData.height=.44;break}case"medic":{let o=ca({tunic:5204783,trim:3030298,pants:3811870,hat:"hood",hatColor:3824164,weapon:"staff",robe:!0});k(o.group,dh(.07,.01,4,10),ot(Et.cream),0,.25,0,{rx:Math.PI/2}),t.add(o.group),e.legs=o.legs,t.userData.height=.5;break}case"tank":{let o=ot(8016434,{rough:.95});for(let[c,h]of[[.2,.15],[-.2,.15],[.2,-.15],[-.2,-.15]])k(t,ct(.04,.26,.04),r,c,.2,h);k(t,ct(.5,.025,.2),o,0,.36,.085,{rx:-.55}),k(t,ct(.5,.025,.2),o,0,.36,-.085,{rx:.55}),k(t,ct(.52,.04,.04),r,0,.42,0);let l=new Xt;l.position.y=.2,t.add(l),k(l,he(.055,.055,.56,8),s,.04,0,0,{rz:Math.PI/2}),k(l,he(.075,.06,.1,8),a,.34,0,0,{rz:Math.PI/2}),k(l,ct(.04,.04,.12),a,.37,.04,0),hh(t,[.17,-.17],.18,.07,s),e.swing=l,t.userData.height=.46;break}case"heli":{let o=new Xt;o.position.y=1.15,t.add(o);let l=ot(10173243),c=ot(14727288),h=ot(Et.cream),d=ot(16767050,{emissive:16752640,emissiveIntensity:2});k(o,Mn(.13,10,8),l,0,0,0,{sc:[1.5,.85,.85]}),k(o,Mn(.1,8,6),c,.02,-.04,0,{sc:[1.4,.6,.8]}),k(o,ct(.14,.06,.06),l,.2,.05,0,{rz:.5}),k(o,ct(.13,.08,.09),l,.3,.1,0),k(o,ct(.08,.025,.07),c,.33,.06,0),k(o,Pe(.016,.07,4),h,.27,.16,.03,{rz:.9}),k(o,Pe(.016,.07,4),h,.27,.16,-.03,{rz:.9}),k(o,ct(.012,.015,.015),d,.365,.12,.035,{shadow:!1}),k(o,ct(.012,.015,.015),d,.365,.12,-.035,{shadow:!1});let u=new Xt;u.position.set(-.18,0,0),o.add(u),k(u,Pe(.05,.3,6),l,-.14,-.02,0,{rz:Math.PI/2}),k(u,Pe(.04,.06,4),h,-.3,-.02,0,{rz:Math.PI/2}),e.wings=[1,-1].map(f=>{let m=new Xt;return m.position.set(0,.05,.08*f),m.userData.side=f,o.add(m),k(m,ct(.03,.02,.32),l,.02,0,.16*f),k(m,ct(.22,.008,.3),ot(13793882,{rough:.9}),-.08,-.005,.17*f),m}),e.body=o,t.userData.height=1.35,t.userData.fly=!0;break}case"jet":{let o=new Xt;o.position.y=1.5,t.add(o);let l=ot(4009807),c=ot(5914483,{rough:.9}),h=ot(16726843,{emissive:16711680,emissiveIntensity:2});k(o,Mn(.08,8,6),l,0,0,0,{sc:[1.3,1,1]}),k(o,Mn(.06,8,6),l,.09,.03,0),k(o,Pe(.025,.07,4),l,.08,.1,.03),k(o,Pe(.025,.07,4),l,.08,.1,-.03),k(o,ct(.012,.015,.015),h,.15,.04,.025,{shadow:!1}),k(o,ct(.012,.015,.015),h,.15,.04,-.025,{shadow:!1}),e.wings=[1,-1].map(d=>{let u=new Xt;return u.position.set(0,.02,.05*d),u.userData.side=d,o.add(u),k(u,ct(.2,.008,.34),c,-.02,0,.17*d),k(u,ct(.02,.02,.34),l,.06,.005,.17*d),u}),e.body=o,e.fast=!0,t.userData.height=1.65,t.userData.fly=!0;break}case"boss":{let o=ot(9077880,{rough:.95}),l=ot(7038556,{rough:.95}),c=ot(6195770),h=ot(16747050,{emissive:16738816,emissiveIntensity:2.2}),d=new Xt;d.position.set(0,.13,.07);let u=new Xt;u.position.set(0,.13,-.07),k(d,ct(.09,.13,.09),l,0,-.06,0),k(u,ct(.09,.13,.09),l,0,-.06,0),t.add(d,u),k(t,ct(.2,.18,.26),o,0,.24,0),k(t,ct(.14,.05,.2),c,-.02,.34,0),k(t,ct(.02,.07,.04),h,.1,.25,0,{shadow:!1}),k(t,ct(.12,.1,.12),o,.03,.38,0),k(t,ct(.015,.02,.025),h,.095,.4,.03,{shadow:!1}),k(t,ct(.015,.02,.025),h,.095,.4,-.03,{shadow:!1}),k(t,ct(.08,.2,.08),l,.03,.2,.17,{rz:-.2}),k(t,ct(.08,.2,.08),l,.03,.2,-.17,{rz:-.2}),k(t,ct(.1,.08,.1),o,.06,.09,.18),k(t,ct(.1,.08,.1),o,.06,.09,-.18),t.scale.setScalar(1.75),e.legs=[d,u],t.userData.height=.78;break}}return t.userData.anim=e,t}function ha(i,t){let e=new Xt,n=ot(Et.stone),s=ot(Et.stoneDark),r=ot(Et.wood),a=ot(Et.woodDark),o=ot(Et.royal),l=ot(Et.gold,{metal:.5,rough:.4}),c=ot(Et.bronze,{metal:.6,rough:.35}),h=new Xt,d={turret:h,barrels:[],spin:null,glow:null,soldiers:[]};switch(i){case"rifle":{let u;if(t===0){u=.2;for(let[m,_]of[[.22,.22],[-.22,.22],[.22,-.22],[-.22,-.22]])k(e,ct(.05,.2,.05),a,m,.1,_);k(e,ct(.52,.04,.52),r,0,.2,0,{receive:!0});for(let m of[1,-1])k(e,ct(.5,.06,.03),a,0,.26,.24*m),k(e,ct(.03,.06,.5),a,.24*m,.26,0)}else if(t===1){u=.44,k(e,he(.3,.32,.1,8),s,0,.05,0,{receive:!0});for(let[m,_]of[[.2,.2],[-.2,.2],[.2,-.2],[-.2,-.2]])k(e,ct(.05,.36,.05),a,m,.27,_);k(e,ct(.06,.4,.04),r,0,.26,.2,{rx:.6}),k(e,ct(.5,.04,.5),r,0,.44,0,{receive:!0});for(let m of[1,-1])k(e,ct(.5,.06,.03),a,0,.5,.24*m),k(e,ct(.03,.06,.5),a,.24*m,.5,0);k(e,ct(.02,.3,.02),a,-.22,.65,-.22),k(e,ct(.14,.09,.01),o,-.15,.75,-.22)}else{u=.56,k(e,he(.27,.31,.56,10),n,0,.28,0,{receive:!0}),k(e,he(.29,.29,.04,10),s,0,.2,0),k(e,ct(.02,.1,.06),ot(Et.black),.29,.34,0),uh(e,.27,.6,10,n,.08);for(let[m,_]of[[.2,.2],[-.2,.2],[.2,-.2],[-.2,-.2]])k(e,ct(.03,.34,.03),a,m,.75,_);k(e,Pe(.36,.3,8),o,0,1.06,0,{ry:Math.PI/8}),k(e,Mn(.035,6,4),l,0,1.23,0)}h.position.y=u+.02,e.add(h);let f=t===0?1:2;for(let m=0;m<f;m++){let _=ca({tunic:Et.royal,trim:Et.gold,pants:2830138,hat:t===2?"plume":t===1?"helmet":"hood",hatColor:Et.royalDark,weapon:"bow"});_.group.scale.setScalar(1.15),_.group.position.set(.02,0,f===1?0:m?-.11:.11),h.add(_.group),d.soldiers.push(_.group)}d.muzzle=new O(.2,u+.28,0);break}case"artillery":{let u=.14+t*.06;k(e,he(.36,.4,u,10),n,0,u/2,0,{receive:!0}),uh(e,.36,u+.035,12,s,.07),h.position.y=u,e.add(h),k(h,ct(.26,.08,.24),a,-.02,.06,0),hh(h,[-.02],.13,.08,r,.08);let f=t===2?2:1;for(let m=0;m<f;m++){let _=new Xt;_.position.set(0,.15,f===1?0:m?-.07:.07),_.rotation.z=.3,h.add(_);let p=.34+t*.06;k(_,he(.045+t*.005,.065+t*.006,p,10),c,p/2-.05,0,0,{rz:-Math.PI/2}),k(_,he(.062,.062,.03,10),c,p-.05,0,0,{rz:-Math.PI/2}),k(_,Mn(.07,8,6),c,-.06,0,0),d.barrels.push(_)}k(h,Mn(.04,6,4),ot(Et.black),-.16,.05,.12),k(h,Mn(.04,6,4),ot(Et.black),-.16,.05,.03),d.muzzle=new O(.38,u+.25,0);break}case"emp":{let u=.62+t*.12,f=ot(Et.ice,{rough:.2,emissive:2795720,emissiveIntensity:.6});k(e,he(.3,.34,.12,8),s,0,.06,0,{receive:!0}),k(e,he(.13,.2,u-.1,8),n,0,.12+(u-.1)/2,0);for(let m=0;m<3+t;m++){let _=m/(3+t)*Math.PI*2;k(e,la(.07),f,Math.cos(_)*.24,.16,Math.sin(_)*.24,{sc:[.7,1.6,.7]})}if(k(e,he(.17,.12,.06,8),s,0,u+.04,0),d.glow=k(e,la(.11+t*.02),ot(Et.ice,{emissive:4184304,emissiveIntensity:2.2,rough:.2}),0,u+.22,0,{shadow:!1,sc:[1,1.5,1]}),t>=1){let m=new Xt;m.position.y=u+.22,e.add(m);for(let _=0;_<2+t;_++){let p=_/(2+t)*Math.PI*2;k(m,la(.04),ot(Et.ice,{emissive:4184304,emissiveIntensity:1.8}),Math.cos(p)*.24,0,Math.sin(p)*.24,{shadow:!1})}d.spin=m}e.add(h),d.muzzle=new O(0,u+.22,0);break}case"tank":{if(k(e,ct(.62,.12,.62),s,0,.06,0,{receive:!0}),t>=1)for(let f of[1,-1])k(e,ct(.62,.1,.06),n,0,.17,.28*f);h.position.y=.12,e.add(h),k(h,he(.06,.08,.14,8),a,0,.07,0);let u=t===2?2:1;for(let f=0;f<u;f++){let m=new Xt;m.position.set(0,.17,u===1?0:f?-.1:.1),h.add(m),k(m,ct(.44,.05,.07),r,.04,0,0);let _=.26+t*.04;k(m,ct(.04,.035,_),a,.18,.02,_/2-.02,{ry:.35}),k(m,ct(.04,.035,_),a,.18,.02,-_/2+.02,{ry:-.35}),k(m,ct(.005,.005,_*1.7),ot(Et.cream),.06,.03,0,{shadow:!1}),k(m,he(.014,.014,.46,6),a,.1,.045,0,{rz:Math.PI/2}),k(m,Pe(.03,.08,4),ot(Et.steel,{metal:.6}),.36,.045,0,{rz:-Math.PI/2}),d.barrels.push(m)}d.muzzle=new O(.45,.32,0);break}case"sam":{let u=.75+t*.12;k(e,he(.3,.34,.1,8),s,0,.05,0,{receive:!0}),k(e,he(.08,.15,u,6),n,0,u/2+.1,0);for(let m=0;m<3;m++)k(e,ct(.04,u*.6,.04),l,Math.cos(m*2.09)*.13,.1+u*.3,Math.sin(m*2.09)*.13);d.glow=k(e,la(.1+t*.02),ot(Et.arcane,{emissive:10178047,emissiveIntensity:2.2,rough:.2}),0,u+.28,0,{shadow:!1,sc:[1,1.4,1]});let f=new Xt;f.position.y=u+.28,e.add(f);for(let m=0;m<=t;m++)k(f,dh(.17+m*.05,.012,4,20),ot(Et.gold,{emissive:7031296}),0,0,0,{rx:Math.PI/2+m*.6,shadow:!1});d.spin=f,e.add(h),d.muzzle=new O(0,u+.28,0);break}}for(let u=0;u<=t;u++)k(e,ct(.07,.03,.07),ot(Et.gold,{emissive:7033344}),-.36,.13,(u-t/2)*.1,{shadow:!1});return e.userData.parts=d,e}function Zd(i=null){let t=new Xt,e=ot(Et.stone),n=ot(Et.stoneDark),s=ot(i?i.a:Et.royal),r=ot(i?i.b:Et.gold,{metal:.5,rough:.4});k(t,ct(.96,.1,.96),n,0,.05,0,{receive:!0}),k(t,ct(.58,.56,.58),e,0,.38,0);for(let[l,c]of[[1,1],[1,-1],[-1,1],[-1,-1]]){let h=new Xt;h.position.set(l*.3,0,c*.3),t.add(h),k(h,he(.12,.13,.8,8),e,0,.5,0),uh(h,.12,.93,6,n,.05),k(h,Pe(.16,.26,8),s,0,1.06,0)}for(let l=0;l<4;l++){let c=l*Math.PI/2;for(let h of[-.12,.02,.16])k(t,ct(.07,.08,.07),n,Math.cos(c)*.29-Math.sin(c)*h,.7,Math.sin(c)*.29+Math.cos(c)*h)}k(t,ct(.02,.2,.16),ot(Et.woodDark),-.3,.2,0),k(t,ct(.02,.04,.18),r,-.305,.31,0),k(t,ct(.02,.08,.05),ot(Et.black),-.3,.48,.15),k(t,ct(.02,.08,.05),ot(Et.black),-.3,.48,-.15),k(t,ct(.01,.22,.12),s,-.31,.5,0),k(t,ct(.012,.05,.05),r,-.315,.52,0),k(t,he(.012,.012,.6),ot(Et.woodDark),0,.95,0);let a=k(t,ct(.28,.17,.01),s,.14,1.15,0);k(a,ct(.08,.08,.014),r,0,0,0,{shadow:!1});let o=new Xt;return o.position.set(.3,1.19,.3),t.add(o),k(o,he(.008,.008,.1),r,0,.05,0),k(o,ct(.14,.02,.01),r,0,.1,0),k(o,Pe(.02,.04,4),r,.08,.1,0,{rz:-Math.PI/2}),t.userData.flag=a,t.userData.dish=o,t}function Jd(){let i=new Xt,t=ot(Et.wood),e=ot(Et.woodDark),n=ot(Et.rebel,{rough:.95}),s=ot(16753200,{emissive:16738816,emissiveIntensity:2.4});for(let a of[1,-1]){k(i,he(.06,.07,.8,6),e,0,.4,.46*a),k(i,Pe(.065,.1,6),e,0,.85,.46*a);for(let o=0;o<3;o++)k(i,he(.04,.05,.42-o*.07,5),t,-.06-o*.05,.2,(.58+o*.1)*a);k(i,he(.02,.02,.12,5),e,.08,.92,.46*a)}k(i,ct(.1,.1,1.06),e,0,.74,0),k(i,ct(.02,.24,.46),n,.06,.58,0),k(i,Mn(.05,6,4),ot(Et.cream),.075,.62,0);let r=new Xt;return i.add(r),k(r,Pe(.045,.1,6),s,.08,1.02,.46,{shadow:!1}),k(r,Pe(.045,.1,6),s,.08,1.02,-.46,{shadow:!1}),i.userData.light=r,i}function Kd(i,t=!1){let e=[];if(i===2){let s=new me(.07,.08,.5,7);s.translate(0,.25,0);let r=new me(.045,.045,.2,6);r.rotateZ(Math.PI/2),r.translate(-.1,.24,0);let a=new me(.045,.045,.16,6);a.translate(-.19,.31,0);let o=new me(.04,.04,.16,6);o.rotateZ(Math.PI/2),o.translate(.09,.32,0);let l=new me(.04,.04,.12,6);l.translate(.16,.38,0);let c=new zn(.07,7,4,0,Math.PI*2,0,Math.PI/2);return c.translate(0,.5,0),e.push([s,"cactus"],[r,"cactus"],[a,"cactus"],[o,"cactus"],[l,"cactus"],[c,"cactus"]),e}if(i===3){let s=new me(.03,.06,.5,5);s.translate(0,.25,0);let r=new me(.015,.025,.25,4);r.rotateZ(.9),r.translate(-.09,.38,0);let a=new me(.012,.02,.2,4);a.rotateZ(-.8),a.translate(.08,.44,.02);let o=new me(.01,.018,.16,4);return o.rotateX(.8),o.translate(0,.3,.07),e.push([s,"dead"],[r,"dead"],[a,"dead"],[o,"dead"]),e}let n=new me(.04,.06,.25,6);if(n.translate(0,.125,0),e.push([n,"trunk"]),i===0||i===4){let s=new Ue(.28,.4,7);s.translate(0,.38,0);let r=new Ue(.22,.34,7);r.translate(0,.58,0);let a=new Ue(.14,.26,7);if(a.translate(0,.76,0),e.push([s,"pine"],[r,"pine"],[a,"pine"]),i===4){let o=new Ue(.155,.15,7);o.translate(0,.84,0);let l=new Ue(.235,.12,7);l.translate(0,.7,0);let c=new Ue(.295,.1,7);c.translate(0,.5,0),e.push([o,"snow"],[l,"snow"],[c,"snow"])}}else{let s=i===5?"leaf2":"leaf";for(let[r,a,o,l]of[[.25,0,.44,0],[.19,.17,.5,.06],[.18,-.16,.52,-.05],[.17,.02,.66,.03],[.15,.03,.46,.19]]){let c=new Bn(r,t?0:1);c.scale(1,.88,1),c.rotateY(a*9),c.translate(a,o,l),e.push([c,s])}}return e}function Wn(i,t={}){let e=[],n=(s,r,a,o,l,c,h,d=0)=>{let u=new je(s,r,a);d&&u.rotateY(d),u.translate(o,l,c),e.push([u,h])};if(i==="cottage"){if(t.ruined)return n(.4,.12,.3,0,.06,0,"wall"),n(.08,.22,.06,.16,.11,.12,"wall"),n(.06,.04,.05,.05,.02,-.2,"stone"),n(.3,.02,.04,-.05,.13,.05,"timber",.5),e;n(.4,.26,.3,0,.13,0,"wall");for(let[s,r]of[[.19,.14],[-.19,.14],[.19,-.14],[-.19,-.14]])n(.03,.26,.03,s,.13,r,"timber");n(.41,.025,.31,0,.15,0,"timber"),n(.025,.26,.31,0,.13,0,"timber"),n(.07,.12,.012,-.08,.06,.152,"timber");for(let s of[.152,-.152])n(.05,.05,.012,.1,.2,s,"window"),n(.05,.05,.012,-.1,.2,s,"window");for(let s of[.202,-.202])n(.012,.05,.05,s,.2,0,"window");if(t.flat)n(.44,.05,.34,0,.265,0,"roof");else{let s=new me(.24,.24,.46,3);s.rotateZ(Math.PI/2),s.rotateX(-Math.PI/2),s.scale(1,.55,.88),s.translate(0,.325,0),e.push([s,"roof"]),n(.06,.16,.06,-.12,.4,.07,"stone")}}else if(i==="hay")for(let[s,r,a]of[[0,0,0],[.17,.06,.6]]){let o=new me(.08,.08,.13,8);o.rotateZ(Math.PI/2),o.rotateY(a),o.translate(s,.08,r),e.push([o,"hay"])}else if(i==="well"){let s=new me(.11,.12,.12,8);s.translate(0,.06,0),e.push([s,"stone"]),n(.02,.24,.02,.1,.18,0,"timber"),n(.02,.24,.02,-.1,.18,0,"timber");let r=new Ue(.17,.1,4);r.rotateY(Math.PI/4),r.translate(0,.33,0),e.push([r,"roof"])}else if(i==="fence"){for(let s of[-.4,-.13,.13,.4])n(.03,.13,.03,s,.065,0,"timber");n(.84,.02,.02,0,.09,0,"timber"),n(.84,.02,.02,0,.045,0,"timber")}else if(i==="crates"){n(.1,.1,.1,0,.05,0,"timber",.3),n(.08,.08,.08,.1,.04,.06,"timber",.8);let s=new me(.045,.045,.11,8);s.translate(-.08,.055,.08),e.push([s,"timber"])}else if(i==="field"){n(.86,.012,.86,0,.004,0,"soil");for(let s=-3;s<=3;s++)n(.8,.07+(s&1)*.02,.06,0,.04,s*.115,"wheat")}else if(i==="wall"){n(1,.26,.16,0,.13,0,"stone");for(let s=0;s<4;s++)n(.12,.08,.17,-.375+s*.25,.3,0,"stone")}else if(i==="tent"){let s=new Ue(.3,.38,4);s.rotateY(Math.PI/4),s.translate(0,.19,0),e.push([s,"tent"]);let r=new me(.012,.012,.16,4);r.translate(0,.44,0),e.push([r,"timber"]),n(.1,.16,.012,.15,.08,0,"timber",Math.PI/2);let a=new Ue(.05,.12,5);a.translate(.38,.06,.2),e.push([a,"flame"]);for(let o=0;o<5;o++){let l=new Hi(.03,0);l.translate(.38+Math.cos(o*1.26)*.07,.015,.2+Math.sin(o*1.26)*.07),e.push([l,"stone"])}}else if(i==="flame"){let s=new Ue(.05,.12,5);s.translate(0,.06,0),e.push([s,"flame"])}else if(i==="walltower"){let s=new me(.17,.19,.42,8);s.translate(0,.21,0),e.push([s,"stone"]);let r=new Ue(.22,.24,8);r.translate(0,.54,0),e.push([r,"banner"])}return e}function jd(){let i=new Xt;k(i,he(.15,.22,.7,8),ot(Et.cream),0,.35,0),k(i,Pe(.2,.25,8),ot(10503215),0,.82,0),k(i,ct(.02,.14,.08),ot(Et.woodDark),.2,.08,0);let t=new Xt;t.position.set(.21,.62,0),i.add(t);for(let e=0;e<4;e++){let n=new Xt;n.rotation.x=e*Math.PI/2,t.add(n),k(n,ct(.015,.42,.02),ot(Et.woodDark),.01,.21,0),k(n,ct(.008,.3,.09),ot(Et.cream,{rough:.95}),.015,.26,.05)}return i.userData.sails=t,i}function Qd(){let i=new Xt;k(i,new Bn(.28,0),ot(5913386,{emissive:16730624,emissiveIntensity:1.2,rough:.9}));let t=k(i,new Bn(.4,1),new ve({color:16752704,transparent:!0,opacity:.4,blending:Gn,depthWrite:!1}),0,0,0,{shadow:!1});return t.userData.halo=!0,i}var fe=(i,t)=>new O(i-19/2,0,t-10/2),J_=i=>({x:i.x+19/2,y:i.z+10/2});function K_(i){let t=i>>>0||1;return()=>(t^=t<<13,t^=t>>>17,t^=t<<5,(t>>>0)%1e5/1e5)}var Ml={meadow:{ground:[.24,.36,.34],motes:[16774080,.05,.25],tuft:1,grass:[.27,.55,.48],soil:9071173,rim:7230006,road:12096614,cobble:[12169376,10327174,13616820],water:[3842256,{rough:.15,metal:.1,transparent:!0,opacity:.92}],fog:12575730,sky:["#8fc6e0","#bfe3f2","#d8ecd9"],trees:[0,0,1,1,5,5],density:1,flowers:!0,mats:{trunk:8016434,pine:3107648,leaf:6001472,leaf2:8822853,rock:10133670,bush:5016133,flower:16179294},village:{wall:15853260,timber:7030311,roof:12866874,roof2:4157365,fields:!0,mill:!0}},desert:{ground:[.085,.46,.5],motes:[15980962,.05,.9],tuft:.25,deep:1342080,grass:[.085,.55,.5],soil:9396016,light:{sunI:2,hemiI:1},rim:9071166,road:14530682,cobble:[15125912,13149548,15785134],water:[2864560,{rough:.15,metal:.1,transparent:!0,opacity:.92}],fog:15916208,sky:["#e9b872","#f4d9a8","#f6ead0"],trees:[2,2,2,3],density:.55,flowers:!1,mats:{cactus:6134602,dead:9071173,rock:12753514,bush:10133578},village:{wall:14926991,timber:9067061,roof:13214826,roof2:11896399,stone:13810058,flat:!0,mill:!0}},snow:{ground:[.58,.2,.8],motes:[16777215,.075,.5,-.5],tuft:.2,deep:9226724,foam:16777215,grass:[.58,.18,.83],soil:8885924,rim:7043206,road:10129286,cobble:[9213600,8029068,10923702],water:[13167863,{rough:.25,metal:.05}],fog:14871795,sky:["#9fb9d0","#d8e5ef","#eef3f7"],trees:[4,4,4,3],density:.9,flowers:!1,mats:{trunk:5914672,pine:2973256,snow:16054523,rock:9213600,bush:12176336,dead:5917248},village:{wall:14207925,timber:5914672,roof:16054523,roof2:14937074,stone:10986911}},autumn:{ground:[.145,.42,.33],motes:[14715444,.1,.5,-.4],tuft:.9,grass:[.16,.48,.46],soil:8018490,rim:6177577,road:11108952,cobble:[11051158,9406332,12498344],water:[3837872,{rough:.15,metal:.1,transparent:!0,opacity:.92}],fog:15785156,sky:["#e3a376","#f2cfae","#efe3cf"],trees:[1,5,1,5,0],density:1,flowers:!0,mats:{trunk:7029801,pine:4025141,leaf:14246443,leaf2:15247418,rock:10130056,bush:11883306,flower:16765286},village:{wall:15391936,timber:6175520,roof:9059114,roof2:7031343,fields:!0,mill:!0}},wasteland:{ground:[.045,.17,.27],motes:[16747066,.055,.35,.5],tuft:.2,deep:16761418,foam:2759188,grass:[.04,.22,.17],soil:4011312,light:{sun:16762010,sunI:2.2,hemiI:1},rim:2761760,road:8810591,cobble:[6248016,4998464,7234912],water:[16734751,{rough:.6,emissive:16724736,emissiveIntensity:.9}],fog:9072482,sky:["#3f3434","#6e544a","#8f7766"],trees:[3,3,3],density:.6,flowers:!1,mats:{dead:3813162,rock:6248016,bush:5195320},village:{wall:7036757,timber:3024416,roof:3813162,roof2:3024416,stone:6248016,ruined:!0}}},tf={wall:15853260,timber:7030311,roof:12866874,roof2:4157365,stone:12432547,window:16765562,hay:14267466,wheat:14861146,soil:8017204,banner:3104708,tent:11745834,flame:16753200},ef={fog:1778227,sky:["#0b1424","#1b2a44","#2b3a52"]},Sl=class{constructor(t){this.renderer=new nr({canvas:t,antialias:!0,alpha:!0,powerPreference:"high-performance"}),this.pixelCap=1.5,this.renderer.setPixelRatio(Math.min(window.devicePixelRatio,this.pixelCap)),this.renderer.shadowMap.enabled=!0,this.renderer.shadowMap.type=hs,this.renderer.toneMapping=fs,this.renderer.toneMappingExposure=1.05,this.scene=new as,this.scene.fog=new Cr(12575730,27,56),this.camera=new Je(38,1,.1,100),this.camTarget=new O(0,0,0),this.zoom=1,this.pan=new Zt(0,0),this.shakeOffset=new O,this.hemi=new ls(15135999,5982774,1.35),this.scene.add(this.hemi);let e=new cs(16774108,2.6);e.position.set(-9,13,7),e.castShadow=!0,e.shadow.mapSize.set(2048,2048);let n=e.shadow.camera;n.near=2,n.far=40,n.left=-16,n.right=16,n.top=12,n.bottom=-12,e.shadow.bias=-6e-4,e.shadow.normalBias=.02,this.scene.add(e,e.target),this.sun=e,this.wind={value:0},this.clouds=new Jt(new Rn(60,44),new ve({map:Yd(),transparent:!0,opacity:.34,depthWrite:!1,fog:!1})),this.clouds.rotation.x=-Math.PI/2,this.clouds.position.y=2.6,this.clouds.renderOrder=5,this.scene.add(this.clouds);let s=110,r=new Float32Array(s*3);for(let a=0;a<s;a++)r[a*3]=(Math.random()-.5)*26,r[a*3+1]=Math.random()*5,r[a*3+2]=(Math.random()-.5)*16;this.motes=new Dr(new Ne().setAttribute("position",new an(r,3)),new Ys({size:.07,transparent:!0,opacity:.85,depthWrite:!1})),this.motes.frustumCulled=!1,this.scene.add(this.motes),this.level=new Xt,this.scene.add(this.level),this.glow={ring:new ve({color:16758815,transparent:!0,depthWrite:!1}),beam:new ve({color:16756768,map:$d(),transparent:!0,depthWrite:!1,side:xn,blending:Gn}),plus:new Hn({color:16765773,emissive:16754688,emissiveIntensity:.9,roughness:.4}),ringGeo:new kn(.4,.56,28),beamGeo:new me(.5,.44,.75,20,1,!0).translate(0,.375,0),plusGeo:gl([new je(.34,.1,.1),new je(.1,.34,.1)])},this.raycaster=new Wr,this.groundPlane=new Tn(new O(0,1,0),-.1),this.resize(),window.addEventListener("resize",()=>this.resize()),Object.assign(window,{renderer:this.renderer,scene:this.scene})}resize(){let t=window.innerWidth,e=window.innerHeight;this.renderer.setSize(t,e,!1),this.renderer.domElement.style.width=t+"px",this.renderer.domElement.style.height=e+"px",this.camera.aspect=t/e,this.camera.updateProjectionMatrix(),this.fitDistance()}fitDistance(){let t=In.clamp((this.camera.aspect-.6)/.9,0,1);this.tilt=In.degToRad(In.lerp(56,43,t));let e=Math.tan(In.degToRad(this.camera.fov)/2),n=e*this.camera.aspect,s=Math.sin(this.tilt),r=Math.cos(this.tilt),a=this.area||[[-10,-5.5],[10,-5.5],[-10,5.5],[10,5.5]],o=null,l=window.innerHeight<520?.7:.78;for(let c=-2;c<=2;c+=.25)for(let h=-6;h<=6;h+=.2){let d=0;for(let[_,p]of a)d=Math.max(d,Math.max(Math.abs(_-c)/n,Math.abs(p-h)*s/e/l)+(p-h)*r);let u=-9,f=9;for(let[,_]of a){let p=-(_-h)*s/(d-(_-h)*r)/e;u=Math.max(u,p),f=Math.min(f,p)}let m=d+Math.abs(u+f)*8;(!o||m<o.cost)&&(o={cost:m,d,ax:c,az:h})}this.baseDist=Math.max(o.d,12),this.aimX=o.ax,this.aimZ=o.az}updateCamera(){let t=this.baseDist/this.zoom,e=new Zt(20/2*(1-1/this.zoom),11/2*(1-1/this.zoom));this.pan.x=In.clamp(this.pan.x,-e.x,e.x),this.pan.y=In.clamp(this.pan.y,-e.y,e.y);let n=this.camTarget.clone().add(new O(this.pan.x+this.aimX,0,this.pan.y+this.aimZ));this.camera.position.set(n.x,n.y+Math.sin(this.tilt)*t,n.z+Math.cos(this.tilt)*t),this.camera.position.add(this.shakeOffset),this.camera.lookAt(n.x+this.shakeOffset.x*.5,0,n.z+this.shakeOffset.z*.5)}pick(t,e){let n=new Zt(t/window.innerWidth*2-1,-(e/window.innerHeight)*2+1);this.raycaster.setFromCamera(n,this.camera);let s=new O;if(!this.raycaster.ray.intersectPlane(this.groundPlane,s))return null;let r=J_(s);return{x:r.x,y:r.y,cx:Math.round(r.x),cy:Math.round(r.y)}}project(t){let e=t.clone().project(this.camera);return{x:(e.x+1)/2*window.innerWidth,y:(1-e.y)/2*window.innerHeight,visible:e.z<1}}clearLevel(){this.level.traverse(t=>{t.isMesh&&t.userData.ownGeo&&t.geometry.dispose(),t.userData.ownMat&&(t.material.map&&t.material.map.dispose(),t.material.dispose())}),this.scene.remove(this.level),this.level=new Xt,this.scene.add(this.level)}setAtmosphere(t,e){let n=e?ef.sky:t.sky;this.scene.fog.color.setHex(e?ef.fog:t.fog),this.hemi.color.setHex(e?8361417:15135999),this.hemi.intensity=e?1.25:1.35;let s=t.light||{};this.hemi.intensity=e?1.25:s.hemiI??1.35,this.sun.color.setHex(e?11190271:s.sun??16774108),this.sun.intensity=e?1.7:s.sunI??2.6,this.renderer.toneMappingExposure=e?1.1:1.05,this.clouds.visible=!e&&this.quality!==0;let[r,a,o,l=0]=t.motes;this.motes.material.color.setHex(e?12574858:r),this.motes.material.size=a*1.6,this.moteMove=[o,l],document.body.style.background=`linear-gradient(180deg, ${n[0]} 0%, ${n[1]} 55%, ${n[2]} 100%)`}buildLevel(t){this.clearLevel();let e=Ml[t.biome]||Ml.meadow,n=t.paths[0][t.paths[0].length-1],s=(R,F)=>[R-19/2,F-10/2];this.area=[...t.paths.flat().map(R=>[...R,.1]),...t.pads.map(R=>[...R,.75])].flatMap(([R,F,Y])=>[s(R-Y,F-.8),s(R+Y,F-.8),s(R-Y,F+.5),s(R+Y,F+.5)]).concat([s(n[0]+1.3,n[1]-1.4),s(n[0]+1.3,n[1]+1)]),this.fitDistance(),this.setAtmosphere(e,!!t.night);let r=K_(t.decorSeed*7919),a=new Set;for(let R of t.paths)for(let F of aa(R))a.add(F);let o=new Set;for(let[R,F,Y,nt]of t.water)for(let K=R;K<R+Y;K++)for(let ut=F;ut<F+nt;ut++)o.add(K+","+ut);let l=new Set(t.pads.map(([R,F])=>R+","+F)),c=t.paths[0][t.paths[0].length-1],h=Math.min(this.renderer.capabilities.maxTextureSize,4096)>=4096&&!document.body.classList.contains("touch")?72:52,d=new Jt(new Rn(ah,oh),new Hn({map:qd(t,e,r,h),roughness:.96}));d.rotation.x=-Math.PI/2,d.position.y=.1,d.receiveShadow=!0,d.userData.ownGeo=d.userData.ownMat=!0,this.level.add(d);let u=new Jt(new Rn(160,120),new Hn({color:new Gt().setHSL(...e.ground,Xe),roughness:1}));u.rotation.x=-Math.PI/2,u.position.y=.02,u.userData.ownGeo=u.userData.ownMat=!0,this.level.add(u);let f=new ae,m=new Gt;for(let[R,F,Y,nt]of t.water){let K=fe(R+(Y-1)/2,F+(nt-1)/2),ut=new Jt(new Rn(Y-.5,nt-.5),ot(e.water[0],{...e.water[1],rough:.12,transparent:!0,opacity:.28}));ut.rotation.x=-Math.PI/2,ut.position.set(K.x,.112,K.z),ut.userData.ownGeo=!0,this.level.add(ut)}let _=[...a].map(R=>R.split(",").map(Number)),p=[];for(let[R,F]of _)if(o.has(R+","+F))for(let Y=-2;Y<=2;Y++)p.push({x:R,y:F,k:Y});let g=new gn,y=new O,T=new O(0,1,0),M=new je(.17,.03,.96);if(p.length){let R=new bi(M,ot(9067061),p.length);p.forEach((F,Y)=>{let nt=fe(F.x,F.y),K=a.has(F.x-1+","+F.y)||a.has(F.x+1+","+F.y);g.setFromAxisAngle(T,K?0:Math.PI/2),y.set(1,1,1),f.compose(new O(nt.x+(K?F.k*.19:0),.155,nt.z+(K?0:F.k*.19)),g,y),R.setMatrixAt(Y,f)}),R.receiveShadow=!0,R.userData.ownGeo=!0,this.level.add(R)}for(let[R,F]of _){if(!o.has(R+","+F))continue;let Y=fe(R,F),nt=a.has(R-1+","+F)||a.has(R+1+","+F);for(let K of[1,-1]){let ut=new Jt(nf,ot(Et.woodDark));ut.scale.set(nt?1:.06,.12,nt?.06:1),ut.position.set(Y.x+(nt?0:.47*K),.24,Y.z+(nt?.47*K:0)),ut.castShadow=!0,this.level.add(ut)}}let w=new me(.44,.47,.1,8);w.rotateY(Math.PI/8);let E=new me(.36,.36,.012,8);E.rotateY(Math.PI/8),this.padMeshes=t.pads.map(([R,F])=>{let Y=new Xt;Y.position.copy(fe(R,F));let nt=new Jt(w,ot(e.village?.stone??tf.stone,{rough:.9}));nt.position.y=.1,nt.receiveShadow=!0,nt.castShadow=!0,Y.add(nt);let K=new Jt(E,ot(Et.stoneDark,{rough:.9}));K.position.y=.156,K.receiveShadow=!0,Y.add(K);for(let Ft=0;Ft<4;Ft++){let re=Math.PI/4+Ft*Math.PI/2,zt=new Jt(nf,ot(Et.gold,{emissive:4864e3}));zt.scale.set(.06,.03,.06),zt.position.set(Math.cos(re)*.4,.16,Math.sin(re)*.4),Y.add(zt)}let ut=new Jt(this.glow.ringGeo,this.glow.ring);ut.rotation.x=-Math.PI/2,ut.position.y=.172;let Bt=new Jt(this.glow.beamGeo,this.glow.beam);Bt.position.y=.16;let yt=new Jt(this.glow.plusGeo,this.glow.plus);return yt.castShadow=!0,ut.visible=Bt.visible=yt.visible=!1,Y.add(ut,Bt,yt),Object.assign(Y.userData,{ring:ut,beam:Bt,plus:yt}),this.level.add(Y),Y}),this.hq=Zd(this.castle),this.hq.scale.setScalar(1.3),this.hq.position.copy(fe(c[0],c[1])),this.hq.position.y=.06,this.level.add(this.hq),this.gates=t.paths.map(R=>{let F=Jd(),[Y,nt]=R[0],[K,ut]=R[1];return F.position.copy(fe(Y,nt)),F.rotation.y=-Math.atan2(ut-nt,K-Y),this.level.add(F),F});let x=new Set([...a,...o,...l]);x.add(c.join(","));let b=(R,F)=>R>=0&&F>=0&&R<20&&F<11&&!x.has(R+","+F),P={...tf,...e.village||{}},C={},D=R=>Kd(e.trees[Math.floor(r()*e.trees.length)],R),N=(R,F,Y,nt,K,ut=.1,Bt="")=>{let yt=fe(F,Y);for(let[Ft,re]of R){let zt=Ft.clone();zt.scale(nt,nt,nt),zt.rotateY(K);let Ce=zt.attributes.position,Se=new Float32Array(Ce.count*3),tn=.93+r()*.14,_e=(r()-.5)*.1;for(let $e=0;$e<Ce.count;$e++){let Re=(.62+.5*Math.min(1,Ce.getY($e)/(.85*nt)))*tn;Se[$e*3]=Re*(1+_e),Se[$e*3+1]=Re,Se[$e*3+2]=Re*(1-_e)}zt.setAttribute("color",new an(Se,3)),zt.translate(yt.x,ut,yt.z),(C[Bt+re]||=[]).push(zt),Ft.dispose()}},V=(R,F)=>l.has(R+","+(F-1))?.5:a.has(R+","+(F-1))?.72:1,L=(R,F,Y)=>R.map(([nt,K])=>[nt,K===F?Y:K]),X=(R,F)=>x.add(R+","+F),[Z,W]=c;for(let R=-1;R<=1;R++)for(let F=-1;F<=1;F++){if(!R&&!F)continue;let Y=Z+R,nt=W+F;if(!b(Y,nt))continue;if(R&&F){let ut=Wn("walltower");ut.push(...Wn("flame").map(([Bt,yt])=>(Bt.translate(0,.72,0),[Bt,yt]))),N(ut,Y-R*.2,nt-F*.2,1.05,0)}else N(Wn("wall"),Y-R*.25,nt-F*.25,1,F?0:Math.PI/2);X(Y,nt)}for(let R of t.paths){let[F,Y]=R[0],nt=0;for(let[K,ut]of[[0,-1],[0,1],[1,-1],[1,1],[-1,0],[0,-2],[0,2]]){if(nt>=2)break;let Bt=F+K,yt=Y+ut;b(Bt,yt)&&(N(Wn("tent"),Bt,yt,.9+r()*.2,r()*6.28),X(Bt,yt),nt++)}}if(this.spinners=[],P.mill){let R=[];for(let F=1;F<17;F++)for(let Y=1;Y<10;Y++){let nt=b(F,Y);for(let[K,ut]of[[1,0],[-1,0],[0,1],[0,-1]])nt=nt&&b(F+K,Y+ut);nt&&R.push([F,Y])}if(R.length){let[F,Y]=R[Math.floor(r()*R.length)],nt=jd();nt.position.copy(fe(F,Y)).setY(.1),nt.scale.setScalar(1.45),nt.rotation.y=Math.PI*.75,nt.traverse(K=>{K.isMesh&&(K.castShadow=!0,K.receiveShadow=!0)}),this.level.add(nt),this.spinners.push(nt.userData.sails),X(F,Y)}}let at=(R,F,Y)=>{let nt=Math.max(Math.abs(R-Z),Math.abs(F-W));if(nt<=4&&R>=Z-6&&r()<(nt<=2?.75:.5)){let yt=r();if(yt<.62){let Ft=r()<.5?"roof":"roof2";N(L(Wn("cottage",{flat:P.flat,ruined:P.ruined}),"roof",Ft),R+(r()-.5)*.2,F+(r()-.5)*.2,1.25+r()*.25,Math.floor(r()*4)*Math.PI/2+(r()-.5)*.3)}else yt<.74?N(Wn("well"),R,F,1.1,r()*6.28):yt<.88?N(Wn("hay"),R,F,1.2,r()*6.28):N(Wn("crates"),R,F,1.3,r()*6.28);return}if(P.fields&&!Y&&r()<.11){N(Wn("field"),R,F,1,0,.1),r()<.7&&N(Wn("fence"),R,F+(r()<.5?-.46:.46),1,0);return}let K=r(),ut=R+(r()-.5)*.5,Bt=F+(r()-.5)*.5;if(K<(Y?.55:.32)*e.density)N(D(),ut,Bt,(.8+r()*.6)*V(R,F),r()*6.28),r()<.4&&N(D(),R+(r()-.5)*.7,F+(r()-.5)*.7,(.6+r()*.4)*V(R,F),r()*6.28);else if(K<(Y?.68:.42)){let yt=new Hi(.12+r()*.12,0);yt.scale(1,.7,1),yt.translate(0,.06,0),N([[yt,"rock"]],ut,Bt,1,r()*6.28)}else if(K<(Y?.78:.55)){let yt=new Bn(.13,0);yt.scale(1,.75,1),yt.translate(0,.08,0),N([[yt,"bush"]],ut,Bt,.8+r()*.5,0)}else if(K<.62&&e.flowers)for(let yt=0;yt<3;yt++){let Ft=new zn(.03,5,4);Ft.translate((r()-.5)*.5,.03,(r()-.5)*.5),N([[Ft,"flower"]],R,F,1,0)}else K<.66&&P.fields&&N(Wn("fence"),R,F,1,r()<.5?0:Math.PI/2)};for(let R=0;R<20;R++)for(let F=0;F<11;F++){if(!b(R,F))continue;let Y=R===0||F===0||R===19||F===10;at(R,F,Y)}let $=document.body.classList.contains("touch"),et=t.paths.map(([R,F])=>[R,Math.sign(R[0]-F[0]),Math.sign(R[1]-F[1])]);for(let R=-20;R<16;R++)for(let F=-7+Math.min(0,R);F<27-Math.min(0,R);F++){let Y=R<-7;if(Y&&(F+R)%2||F>=0&&R>=0&&F<20&&R<11||et.some(([Ft,re,zt])=>re?Math.sign(F-Ft[0])===re&&Math.abs(R-Ft[1])<2:zt&&Math.sign(R-Ft[1])===zt&&Math.abs(F-Ft[0])<2))continue;let nt=F>=-1&&R>=-1&&F<=20&&R<=11,K=R>=11,ut=F+(r()-.5)*.7,Bt=R+(r()-.5)*.7,yt=r();if(yt<(nt?.4:.78)*(.35+e.density*.65))N(D(Y||$),ut,Bt,(K?.7:Y?1.9:1.15)+r()*.75,r()*6.28,.1,Y||F<-3||F>22?"~":"");else if(yt<.9){let Ft=new Bn(.17,0);Ft.scale(1,.75,1),Ft.translate(0,.1,0),N([[Ft,"bush"]],ut,Bt,.9+r()*.8,0)}else{let Ft=new Hi(.2,0);Ft.scale(1,.7,1),Ft.translate(0,.08,0),N([[Ft,"rock"]],ut,Bt,.8+r(),r()*6.28)}}let rt=[];for(let R=0;R<2600*e.tuft;R++){let F=r()*26-3.5,Y=r()*16-3,nt=Math.round(F)+","+Math.round(Y);a.has(nt)||o.has(nt)||l.has(nt)||rt.push([F,Y])}if(rt.length){let R=(Y,nt)=>{let K=new Ne;return K.setAttribute("position",new oe([-.022,0,0,.022,0,0,nt,.17,0,.022,0,0,-.022,0,0,nt,.17,0],3)),K.rotateY(Y),K.setAttribute("normal",new oe([0,1,0,0,1,0,0,1,0,0,1,0,0,1,0,0,1,0],3)),K},F=new bi(gl([R(0,.05),R(1.1,-.04),R(2.2,.03),R(2.8,-.06)]),this.windy(new Hn({roughness:1}),!0),rt.length);rt.forEach(([Y,nt],K)=>{let ut=fe(Y,nt),Bt=.7+r()*.8;g.setFromAxisAngle(T,r()*6.28),F.setMatrixAt(K,f.compose(new O(ut.x,.1,ut.z),g,y.set(Bt,Bt,Bt))),F.setColorAt(K,m.setHSL(e.ground[0]+(r()-.5)*.04,e.ground[1]+.06,e.ground[2]+.02+r()*.12,Xe))}),F.receiveShadow=!1,F.userData.ownGeo=F.userData.ownMat=!0,this.level.add(F)}let Ct=R=>e.mats[R]??P[R]??8947848,Vt=R=>R==="flower"?{emissive:3813376}:R==="window"?{emissive:16752640,emissiveIntensity:t.night?1.6:.35}:R==="flame"?{emissive:16738816,emissiveIntensity:2.4}:R==="tent"||R==="wheat"?{rough:.95}:{};for(let R in C){let F=R[0]==="~",Y=F?R.slice(1):R,nt=gl(C[R].map(Bt=>Bt.index?Bt.toNonIndexed():Bt),!1),K=ot(Ct(Y),Vt(Y)).clone();K.vertexColors=!0;let ut=new Jt(nt,["leaf","leaf2","pine","snow","bush","wheat"].includes(Y)?this.windy(K):K);ut.userData.ownMat=!0,ut.castShadow=!F&&Y!=="flower"&&Y!=="flame"&&Y!=="soil",ut.receiveShadow=!0,ut.userData.ownGeo=!0,this.level.add(ut);for(let Bt of C[R])Bt.dispose()}this.rangeRing=new Jt(new Or(1,48),new ve({color:16777215,transparent:!0,opacity:.16,depthWrite:!1})),this.rangeRing.rotation.x=-Math.PI/2,this.rangeRing.position.y=.13,this.rangeRing.visible=!1,this.rangeEdge=new Jt(new kn(.97,1,64),new ve({color:16777215,transparent:!0,opacity:.7,depthWrite:!1})),this.rangeEdge.rotation.x=-Math.PI/2,this.rangeEdge.position.y=.135,this.rangeEdge.visible=!1,this.level.add(this.rangeRing,this.rangeEdge),this.marker=new Jt(new kn(.8,1,40),new ve({color:16731469,transparent:!0,opacity:.8,depthWrite:!1})),this.marker.rotation.x=-Math.PI/2,this.marker.position.y=.16,this.marker.visible=!1,this.level.add(this.marker),this.zoom=1,this.pan.set(0,0),this.renderer.shadowMap.needsUpdate=!0}windy(t,e=!1){return t.onBeforeCompile=n=>{n.uniforms.uWind=this.wind,n.vertexShader=`uniform float uWind;
`+n.vertexShader.replace("#include <begin_vertex>",`#include <begin_vertex>
        ${e?"vec3 wp = instanceMatrix[3].xyz; float lift = position.y * .55;":"vec3 wp = position; float lift = max(0., position.y - .3) * .075;"}
        float gust = sin(uWind * .55 + wp.x * .22 + wp.z * .1) * .5 + .6;
        transformed.x += (sin(uWind * 1.5 + wp.x * .9 + wp.z * .7) * .6 + .5) * gust * lift;
        transformed.z += cos(uWind * 1.2 + wp.z * .8) * .35 * gust * lift;`)},t.customProgramCacheKey=()=>"wind"+e,t}padGlow(t,e,n,s){let r=t.userData;r.ring.visible=r.beam.visible=e,r.plus.visible=e&&!n,r.plus.visible&&(r.plus.position.y=.52+Math.sin(s*3)*.06,r.plus.rotation.set(-.9,0,0),r.plus.scale.setScalar(1.15+Math.sin(s*3)*.1))}showRange(t,e,n,s=16777215){let r=fe(t,e);for(let a of[this.rangeRing,this.rangeEdge])a.visible=!0,a.position.x=r.x,a.position.z=r.z,a.scale.setScalar(n),a.material.color.setHex(s)}hideRange(){this.rangeRing&&(this.rangeRing.visible=!1,this.rangeEdge.visible=!1)}tick(t){this.wind.value+=t;let e=this.wind.value,n=.5+.5*Math.sin(e*3.2);this.glow.ring.opacity=.6+.4*n,this.glow.beam.opacity=.35+.35*n,this.clouds.material.map.offset.set(e*.006,e*.0025);let s=this.motes.geometry.attributes.position,[r,a]=this.moteMove||[.3,0];for(let o=0;o<s.count;o++){let l=s.getX(o)+t*r*(.6+o%5*.2),c=s.getY(o)+t*(a*(.7+o%3*.3)+Math.sin(e+o)*.08);l>13&&(l=-13),c<.1&&(c=5),c>5&&(c=.1),s.setXYZ(o,l,c,s.getZ(o)+Math.sin(e*.8+o*2)*t*.2)}s.needsUpdate=!0}watch(t){if(document.hidden||(this.slowT=(this.slowT||0)+t,this.slowN=(this.slowN||0)+1,this.slowT<3))return;let e=this.slowN/this.slowT;if(this.slowT=this.slowN=0,e>40||this.quality===0){this.badRounds=0;return}(this.badRounds=(this.badRounds||0)+1)<2||(this.badRounds=0,this.quality=(this.quality??3)-1,this.quality===2&&(this.renderer.setPixelRatio(Math.min(window.devicePixelRatio,1)),this.resize()),this.quality===1&&(this.sun.shadow.mapSize.set(512,512),this.sun.shadow.map&&(this.sun.shadow.map.dispose(),this.sun.shadow.map=null),this.renderer.shadowMap.autoUpdate=!1,this.renderer.shadowMap.needsUpdate=!0),this.quality===0&&(this.renderer.setPixelRatio(.75),this.resize(),this.clouds.visible=this.motes.visible=!1))}render(){this.renderer.render(this.scene,this.camera)}},nf=new je(1,1,1);var fh=700,bl=class{constructor(t,e){this.scene=t,this.camera=e,this.settings={shake:.8,reduceFlash:!1},this.trauma=0,this.shakeT=0;let n=new je(1,1,1);this.pMesh=new bi(n,new Hn({roughness:.8,flatShading:!0}),fh),this.pMesh.instanceMatrix.setUsage(hl),this.pMesh.frustumCulled=!1,this.pMesh.castShadow=!1,this.particles=[];let s=new ae().makeScale(0,0,0);for(let r=0;r<fh;r++)this.pMesh.setMatrixAt(r,s),this.pMesh.setColorAt(r,new Gt(1,1,1));t.add(this.pMesh),this.gMesh=new bi(new Bn(1,0),new ve({transparent:!0,blending:Gn,depthWrite:!1}),300),this.gMesh.instanceMatrix.setUsage(hl),this.gMesh.frustumCulled=!1;for(let r=0;r<300;r++)this.gMesh.setMatrixAt(r,s),this.gMesh.setColorAt(r,new Gt(1,1,1));this.glows=[],t.add(this.gMesh),this.pools={},this.active=[],this.tmpM=new ae,this.tmpQ=new gn,this.tmpS=new O,this.tmpP=new O,this.tmpC=new Gt,this.tmpE=new Jn}addTrauma(t){this.trauma=Math.min(1,this.trauma+t)}shakeOffset(t,e){this.trauma=Math.max(0,this.trauma-1.25*t),this.shakeT+=t*30;let n=this.trauma*this.trauma*this.settings.shake;return e.set(.32*n*(.6*Math.sin(this.shakeT*1.7)+.4*Math.sin(this.shakeT*3.1+1.3)),.16*n*Math.sin(this.shakeT*2.3+.7),.24*n*(.6*Math.sin(this.shakeT*1.3+2.1)+.4*Math.sin(this.shakeT*2.9))),e}burst(t,{count:e=10,color:n=11184810,speed:s=2,up:r=2,size:a=.06,life:o=.7,gravity:l=6,spread:c=1,smoke:h=!1}){let d=new Gt(n);for(let u=0;u<e;u++){this.particles.length>=fh&&this.particles.shift();let f=Math.random()*Math.PI*2,m=s*(.3+Math.random()*.7)*c;this.particles.push({x:t.x,y:t.y,z:t.z,vx:Math.cos(f)*m,vy:r*(.4+Math.random()*.8),vz:Math.sin(f)*m,rx:Math.random()*6,ry:Math.random()*6,spin:(Math.random()-.5)*12,size:a*(.6+Math.random()*.8),life:o*(.6+Math.random()*.6),t:0,gravity:l,color:d.clone().offsetHSL(0,0,(Math.random()-.5)*.12),smoke:h})}}glow(t,{count:e=6,color:n=16755251,size:s=.15,life:r=.35,speed:a=1.5,up:o=1}){for(let l=0;l<e;l++){this.glows.length>=300&&this.glows.shift();let c=Math.random()*Math.PI*2,h=a*Math.random();this.glows.push({x:t.x,y:t.y,z:t.z,vx:Math.cos(c)*h,vy:o*Math.random(),vz:Math.sin(c)*h,size:s*(.6+Math.random()*.8),life:r*(.7+Math.random()*.6),t:0,color:new Gt(n)})}}explosion(t,e=1){this.glow(t.clone().setY(t.y+.15),{count:Math.round(10*e),color:16756782,size:.22*e,life:.35,speed:2*e,up:1.5}),this.glow(t.clone().setY(t.y+.15),{count:Math.round(5*e),color:16731418,size:.3*e,life:.25,speed:1*e}),this.burst(t,{count:Math.round(10*e),color:5987163,speed:1.2*e,up:1.4,size:.12*e,life:1,gravity:-.6,smoke:!0}),this.burst(t,{count:Math.round(8*e),color:7032618,speed:2.5*e,up:3,size:.05,life:.8,gravity:9}),this.ring(t,{color:16765066,r0:.1,r1:.9*e,life:.3,opacity:.6})}pooled(t,e){let s=(this.pools[t]||(this.pools[t]=[])).pop()||e();return s.visible=!0,s.parent||this.scene.add(s),s}release(t,e){e.visible=!1,(this.pools[t]||(this.pools[t]=[])).push(e)}ring(t,{color:e=2282478,r0:n=.2,r1:s=2,life:r=.5,opacity:a=.7,y:o=.18}){let l=this.pooled("ring",()=>{let c=new Jt(new kn(.85,1,40),new ve({transparent:!0,depthWrite:!1,side:xn}));return c.rotation.x=-Math.PI/2,c});l.material.color.setHex(e),l.position.set(t.x,o,t.z),this.active.push({kind:"ring",obj:l,t:0,life:r,r0:n,r1:s,opacity:a})}dome(t,e,n,s){let r=this.pooled("dome",()=>new Jt(new zn(1,24,12,0,Math.PI*2,0,Math.PI/2),new ve({transparent:!0,depthWrite:!1,blending:Gn})));r.material.color.setHex(e),r.position.copy(t),this.active.push({kind:"dome",obj:r,t:0,life:s,r0:.2,r1:n,opacity:.5})}tracer(t,e,n=16769162){let s=this.pooled("tracer",()=>new Jt(new je(1,1,1),new ve({transparent:!0,blending:Gn,depthWrite:!1})));s.material.color.setHex(n);let r=t.distanceTo(e);s.position.copy(t).lerp(e,.5),s.scale.set(.025,.025,r),s.lookAt(e),this.active.push({kind:"tracer",obj:s,t:0,life:.07,opacity:1})}muzzle(t,e,n=.12){let s=this.pooled("muzzle",()=>new Jt(new Ue(1,2,6),new ve({color:16765803,transparent:!0,blending:Gn,depthWrite:!1})));s.position.copy(t),s.rotation.set(0,-e,-Math.PI/2),s.scale.setScalar(n),this.active.push({kind:"muzzle",obj:s,t:0,life:.06,opacity:1,size:n})}screenFlash(t,e){t&&(t.style.background=this.settings.reduceFlash?`radial-gradient(ellipse at center, transparent 60%, ${e}55 100%)`:`radial-gradient(ellipse at center, transparent 45%, ${e} 100%)`,t.classList.remove("flash"),t.offsetWidth,t.classList.add("flash"))}update(t,e){let n=this.pMesh,s=0;for(let l=this.particles.length-1;l>=0;l--){let c=this.particles[l];if(c.t+=t,c.t>=c.life){this.particles.splice(l,1);continue}c.vy-=c.gravity*t,c.smoke?(c.vx*=.94,c.vz*=.94):(c.vx*=.98,c.vz*=.98),c.x+=c.vx*t,c.y+=c.vy*t,c.z+=c.vz*t,c.y<.12&&!c.smoke&&(c.y=.12,c.vy*=-.3,c.vx*=.6,c.vz*=.6,c.spin*=.6),c.rx+=c.spin*t,c.ry+=c.spin*t*.7}for(let l of this.particles){let c=l.t/l.life,h=l.smoke?l.size*(1+c*2.2)*(1-c*.7):l.size*(1-c*c);this.tmpQ.setFromEuler(this.tmpE.set(l.rx,l.ry,0)),this.tmpM.compose(this.tmpP.set(l.x,l.y,l.z),this.tmpQ,this.tmpS.set(h,h,h)),n.setMatrixAt(s,this.tmpM),n.setColorAt(s,l.color),s++}let r=this.tmpM.makeScale(0,0,0);for(let l=s;l<(this.lastP||0);l++)n.setMatrixAt(l,r);this.lastP=s,n.instanceMatrix.needsUpdate=!0,n.instanceColor&&(n.instanceColor.needsUpdate=!0);let a=0;for(let l=this.glows.length-1;l>=0;l--){let c=this.glows[l];if(c.t+=t,c.t>=c.life){this.glows.splice(l,1);continue}c.x+=c.vx*t,c.y+=c.vy*t,c.z+=c.vz*t,c.vx*=.9,c.vz*=.9}for(let l of this.glows){let c=l.t/l.life,h=l.size*(1-c);this.tmpM.compose(this.tmpP.set(l.x,l.y,l.z),this.tmpQ.identity(),this.tmpS.set(h,h,h)),this.gMesh.setMatrixAt(a,this.tmpM),this.tmpC.copy(l.color).multiplyScalar(1-c*.5),this.gMesh.setColorAt(a,this.tmpC),a++}let o=this.tmpM.makeScale(0,0,0);for(let l=a;l<(this.lastG||0);l++)this.gMesh.setMatrixAt(l,o);this.lastG=a,this.gMesh.instanceMatrix.needsUpdate=!0,this.gMesh.instanceColor&&(this.gMesh.instanceColor.needsUpdate=!0);for(let l=this.active.length-1;l>=0;l--){let c=this.active[l];c.t+=t;let h=Math.min(c.t/c.life,1);if(c.kind==="ring"||c.kind==="dome"){let d=1-Math.pow(1-h,3);c.obj.scale.setScalar(c.r0+(c.r1-c.r0)*d),c.obj.material.opacity=c.opacity*(1-h)}else c.kind==="tracer"?c.obj.material.opacity=1-h:c.kind==="muzzle"&&(c.obj.material.opacity=1-h,c.obj.scale.setScalar(c.size*(1+h)));h>=1&&(this.release(c.kind,c.obj),this.active.splice(l,1))}}clear(){this.particles.length=0,this.glows.length=0;for(let t of this.active)this.release(t.kind,t.obj);this.active.length=0,this.trauma=0}},Ib=new ve({color:16777215}),sf=new ve({color:6809849,transparent:!0,opacity:.6,depthWrite:!1});var j_=6e3;var rf=(i,t)=>Promise.race([i,new Promise((e,n)=>setTimeout(()=>n(new Error("timeout")),t))]);function Q_({onPause:i,onResume:t},e){return new Promise(n=>{let s=!1,r=!1,a=()=>{s=!0,i()},o=()=>{s&&l()},l=()=>{s&&(s=!1,t()),r||(r=!0,n())};setTimeout(()=>{s||l()},j_);try{e(a,l,o)}catch{l()}})}var ty=null,ey=null,ny={first:!0,held:!1,onHold:null,cache:{},on:null,async init(i){if(!window.bridge)return;let t=window.bridge;await rf(t.initialize(),1e4),this.b=t;try{let n=await rf(t.storage.get(i),5e3);i.forEach((s,r)=>{n[r]!=null&&(this.cache[s]=typeof n[r]=="string"?n[r]:JSON.stringify(n[r]))}),this.canSave=!0}catch{}let e=()=>{this.held=t.platform.isAudioEnabled===!1||!!this.paused,this.onHold&&this.onHold(!!this.paused)};t.platform.on(t.EVENT_NAME.AUDIO_STATE_CHANGED,e),t.platform.on(t.EVENT_NAME.PAUSE_STATE_CHANGED,n=>{this.paused=n,e()}),t.advertisement.on(t.EVENT_NAME.INTERSTITIAL_STATE_CHANGED,n=>{this.on&&(n==="opened"?this.on.begin():(n==="closed"||n==="failed")&&this.on.end())}),e()},storage(){return{get:i=>i in this.cache?this.cache[i]:null,set:(i,t)=>{this.cache[i]=t,this.canSave&&this.b.storage.set(i,t).catch(()=>{})},remove:i=>{delete this.cache[i]}}},progress(i){this.b&&this.b.setGameLoadingProgress(i)},tell(i){this.b&&this.b.platform.sendMessage(i)},ad(i){return!this.b||!this.b.advertisement.isInterstitialSupported?Promise.resolve():Q_(i,(t,e)=>{this.on={begin:t,end:e},this.b.advertisement.showInterstitial("level_completed")})}},pe=ty||ey||ny;var ti="tinyFrontline.save",ua=3,wl={},lr=null,hi={get:i=>lr?lr.getItem(i):i in wl?wl[i]:null,set:(i,t)=>{lr?lr.setItem(i,t):wl[i]=t},remove:i=>{lr?lr.removeItem(i):delete wl[i]}};function ph(){return{version:ua,seed:af(),sector:1,best:0,starTotal:0,sectorStars:{},history:[],research:{},settings:{music:.6,sfx:.8,shake:.8,reduceFlash:!1},tutorialDone:!1,seenEnemies:[],bonus:0,xp:0,castle:"royal",gift:{step:0,day:""},daily:{day:"",won:!1,best:0,wins:0},tasks:{day:"",list:[],all:!1}}}function $i(i=new Date){return`${i.getFullYear()}-${String(i.getMonth()+1).padStart(2,"0")}-${String(i.getDate()).padStart(2,"0")}`}var iy={0:i=>({...i,version:1}),1:i=>{let t=Array.isArray(i.stars)?i.stars.reduce((s,r)=>s+(r|0),0):0,{stars:e,...n}=i;return{...n,starTotal:t,version:2}},2:i=>({...i,xp:Math.max(0,(i.best|0)*70),version:3})};function af(){return Math.random()*2147483647>>>0||1}function sy(i){let t=ph();if(!i||typeof i!="object")return t;let e={...t,...i};e.seed=Number.isInteger(i.seed)&&i.seed>0?i.seed:af(),e.sector=Math.max(1,i.sector|0||1),e.best=Math.max(0,i.best|0),e.starTotal=Math.max(0,i.starTotal|0),e.sectorStars=i.sectorStars&&typeof i.sectorStars=="object"?{...i.sectorStars}:{},e.history=Array.isArray(i.history)?i.history.filter(s=>s&&typeof s=="object").slice(0,12):[],e.research=i.research&&typeof i.research=="object"?{...i.research}:{},e.settings={...t.settings,...i.settings||{}},e.seenEnemies=Array.isArray(i.seenEnemies)?i.seenEnemies.filter(s=>typeof s=="string"):[],e.tutorialDone=!!i.tutorialDone;let n=s=>s&&typeof s=="object"&&!Array.isArray(s)?s:{};return e.bonus=Math.max(0,i.bonus|0),e.xp=Math.max(0,i.xp|0),e.castle=typeof i.castle=="string"?i.castle:"royal",e.gift={step:Math.max(0,n(i.gift).step|0),day:String(n(i.gift).day||"")},e.daily={...t.daily,...n(i.daily)},e.tasks={...t.tasks,...n(i.tasks)},Array.isArray(e.tasks.list)||(e.tasks={...t.tasks}),e.version=ua,e}function ry(i){if(!i)return null;let t;try{t=JSON.parse(i)}catch{return null}if(!t||typeof t!="object")return null;let e=Number.isInteger(t.version)?t.version:0;if(e>ua)return{tooNew:!0};for(;e<ua;){let n=iy[e];if(!n)return null;t=n(t),e++}return sy(t)}function mh(){for(let i of[ti,ti+".bak"]){let t=null;try{t=hi.get(i)}catch{}let e=ry(t);if(e&&e.tooNew)return{...ph(),readOnly:!0};if(e)return e}return ph()}function of(i){if(i.readOnly)return!1;let t=JSON.stringify({...i,version:ua});if(pe&&pe.storage)return t!==hi.get(ti)&&hi.set(ti,t),!0;try{if(hi.set(ti+".tmp",t),hi.get(ti+".tmp")!==t)return!1;let e=hi.get(ti);return e&&hi.set(ti+".bak",e),hi.set(ti,t),hi.remove(ti+".tmp"),!0}catch{return!1}}var Xn={sdk:null,ready:!1,inGameplay:!1,async init(){try{await pe.init([ti])}catch{}pe.storage&&(hi=pe.storage())},call(i){try{this.ready&&i(this.sdk)}catch{}},loadingStart(){this.call(i=>i.game.loadingStart())},loadingStop(){this.call(i=>i.game.loadingStop())},gameplayStart(){this.inGameplay||(this.inGameplay=!0,this.call(i=>i.game.gameplayStart()))},gameplayStop(){this.inGameplay&&(this.inGameplay=!1,this.call(i=>i.game.gameplayStop()))},happytime(){this.call(i=>i.game.happytime())},midgameAd({onPause:i,onResume:t}){return pe.ad({onPause:i,onResume:t})}};function ay(i){let t=Math.min(30,Math.round((i-1)*2.5));return{dmgMul:1+Math.min(.3,t*.02),gold:t>=14?100:t>=7?50:0,costMul:t>=22?.92:1}}function lf(i,t=i.waves.length){let e=ay(i.sector||1),n=Math.min(...i.paths.map(o=>ar(o).length)),s=i.speedMul||1,r=i.bountyMul||1,a=i.waves.slice(0,t).map((o,l)=>({groups:yl(o).map(c=>({hp:Fe[c.type].hp*i.hpMul*Math.pow(i.growth,l)*c.hp,count:c.count,speed:Fe[c.type].speed*s,spacing:c.spacing,bounty:Fe[c.type].bounty*r,armor:Fe[c.type].armor/2})),clear_bonus:15+4*(l+1)}));return{start_gold:i.startGold+e.gold,tower:{cost:Math.round(100*e.costMul),dps:Math.round(26*e.dmgMul*10)/10},kill_zone:Math.round(Math.min(n,24)*.6*10)/10,efficiency:.6,waves:a}}function cf(i){let t=i.start_gold,e=0,n=[];for(let s of i.waves){let r=Math.floor(t/i.tower.cost);e+=r,t-=r*i.tower.cost;let a=e*i.tower.dps*i.efficiency,o=0,l=0,c=0,h=0;for(let m of s.groups){let _=m.hp/(1-m.armor),p=i.kill_zone/m.speed;o+=_*m.count,l+=m.spacing*m.count,c=Math.max(c,_/p),h=p}l-=s.groups[s.groups.length-1].spacing;let d=Math.max(o/(Math.max(l,0)+h),c),u=a?d/a:1/0;n.push(u);let f=u<=1?1:1/u;t+=f*s.groups.reduce((m,_)=>m+_.bounty*_.count,0)+(u<=1?s.clear_bonus:0)}return n}function hr(i){let t=i>>>0;return()=>{t=t+1831565813>>>0;let e=t;return e=Math.imul(e^e>>>15,e|1),e^=e+Math.imul(e^e>>>7,e|61),((e^e>>>14)>>>0)/4294967296}}var Zi=(...i)=>{let t=2166136261;for(let e of i)t^=e>>>0,t=Math.imul(t,16777619),t^=t>>>13;return t>>>0},Ci=(i,t,e)=>t+Math.floor(i()*(e-t+1)),El=(i,t)=>t[Math.floor(i()*t.length)];function hf(i,t){let e=t.slice();for(let n=e.length-1;n>0;n--){let s=Math.floor(i()*(n+1));[e[n],e[s]]=[e[s],e[n]]}return e}function mf(i,t){let e=t.reduce((s,[,r])=>s+r,0),n=i()*e;for(let[s,r]of t)if(n-=r,n<=0)return s;return t[t.length-1][0]}var da={meadow:{name:"Green Vale",icon:"\u{1F33F}"},desert:{name:"Sun Dunes",icon:"\u{1F3DC}\uFE0F"},snow:{name:"Frostlands",icon:"\u2744\uFE0F"},autumn:{name:"Amber Wood",icon:"\u{1F342}"},wasteland:{name:"Ashlands",icon:"\u{1F30B}"}},uf=Object.keys(da),Ji={standard:{name:"Raid",icon:"\u2694\uFE0F",desc:"A classic rebel assault on your castle."},pincer:{name:"Pincer",icon:"\u{1F531}",min:3,roads:2,desc:"Two rebel columns attack from different camps."},blitz:{name:"Blitz",icon:"\u26A1",min:2,speedMul:1.2,bountyMul:1.15,weights:{recon:3,jet:2},desc:"Enemies move 20% faster but pay 15% more gold."},armored:{name:"Siege Train",icon:"\u{1F6E1}\uFE0F",min:3,gold:80,weights:{tank:3,apc:3},desc:"Rams and war wagons roll in. +80 starting gold."},airraid:{name:"Sky Raid",icon:"\u{1F409}",min:4,weights:{heli:4,jet:3},desc:"The sky fills with drakes and giant bats."},swarm:{name:"Horde",icon:"\u{1FA93}",min:2,spacingMul:.65,weights:{inf:4,recon:2,mech:2},desc:"Huge, tightly packed waves of raiders."},night:{name:"Night Raid",icon:"\u{1F319}",min:2,night:!0,bountyMul:1.1,desc:"Fight in the dark. Enemies pay 10% more gold."},supply:{name:"Lean Harvest",icon:"\u{1F33E}",min:3,goldMul:.75,bountyMul:1.3,desc:"Less starting gold, but every kill pays 30% more."},longmarch:{name:"Long March",icon:"\u{1F97E}",min:2,legs:[5,6],minGap:2,extraWaves:2,desc:"A long winding road. Towers can cover two lanes at once."},close:{name:"Close Quarters",icon:"\u{1F3AF}",min:3,legs:[1,2],desc:"A short road straight to the castle. Build fast!"}},cr={inf:1,recon:1,mech:1,apc:2,tank:3,heli:4,medic:5,jet:6},oy={inf:1,mech:2,recon:1.4,apc:4,medic:3.5,tank:7,heli:3.5,jet:2.4,boss:30},df={inf:.9,mech:1.3,recon:.8,apc:1.7,medic:2.2,tank:2,heli:1.4,jet:1,boss:6},ly=["Oak","Raven","Stone","Wolf","Thorn","Ash","Elder","Frost","Gold","Red","Black","Iron","Silver","Storm","Briar","Hollow","Mill","Eagle","Kings","Dragon"],cy=["ford","vale","moor","hold","wick","field","brook","haven","reach","crest","fall","gate","march","wood","barrow","helm","stead","watch","mere","dale"],xh=18;function hy(i){return i<=12?.6+.025*(i-1):Math.min(1.4,.875+.016*(i-12))}function ff(i,{legs:t=[2,4],minGap:e=3,side:n=null,endRow:s=null}={}){for(let r=0;r<400;r++){let a=n||El(i,["left","left","left","top","bottom"]),o=a==="left"?3:2,c=xh-3-o,h=Math.floor(c/e)+1,d=Math.min(h,Ci(i,t[0],t[1])),u=c-e*(d-1),f=new Array(d+1).fill(0);for(;u-- >0;)f[Math.floor(i()*f.length)]++;let m=[],_=o+f[0];for(let T=0;T<d;T++)m.push(_),_+=e+f[T+1];let p=a==="left"?Ci(i,1,9):a==="top"?0:10;if(a==="left"&&s!==null&&d===1&&p===s)continue;let g=a==="left"?[[0,p]]:[[m[0],p]],y=!0;for(let T=0;T<d;T++){let M=m[T];(a==="left"||T>0)&&g.push([M,p]);let w;if(s!==null&&T===d-1)w=s;else{let E=[];for(let x=1;x<=9;x++)Math.abs(x-p)<2||s!==null&&T===d-2&&x===s||E.push(x);w=El(i,E)}if(w===p){y=!1;break}g.push([M,w]),p=w}if(y&&(g.push([xh,p]),!(ar(g).length<20)))return{pts:g,side:a}}return null}function _h(i){let t=new Set;for(let e of i)for(let n of aa(e))t.add(n);return t}function uy(i,t,e,n,s,r){let a=[...t].map(h=>h.split(",").map(Number)),o=(h,d)=>t.has(h+","+d)||e.has(h+","+d)||Math.abs(h-n[0])<=1&&Math.abs(d-n[1])<=1||s.some(([u,f])=>Math.abs(u-h)<=1&&Math.abs(f-d)<=1),l=[];for(let h=0;h<20;h++)for(let d=0;d<11;d++){if(o(h,d))continue;let u=!1,f=0;for(let[m,_]of a){let p=Math.hypot(m-h,_-d);Math.max(Math.abs(m-h),Math.abs(_-d))<=1&&(u=!0),p<=2.6&&f++}u&&l.push({x:h,y:d,score:f+i()*3})}l.sort((h,d)=>d.score-h.score);let c=[];for(let h of l){if(c.length>=r)break;c.some(([d,u])=>Math.max(Math.abs(d-h.x),Math.abs(u-h.y))<=1)||c.push([h.x,h.y])}return c}function dy(i,t,e){let n=[],s=e==="desert"?Ci(i,0,1):Ci(i,0,2),r=t.flat(),a=t[0][t[0].length-1],o=_h(t);for(let l=0;l<s;l++)for(let c=0;c<40;c++){let h=Ci(i,2,5),d=Ci(i,2,3),u=Ci(i,1,18-h),f=Ci(i,0,11-d),m=(p,g)=>p>=u&&p<u+h&&g>=f&&g<f+d;if(r.some(([p,g])=>m(p,g))||Math.abs(a[0]-u)<3+h&&Math.abs(a[1]-f)<2+d&&m(a[0],a[1])||n.some(([p,g,y,T])=>u<p+y+1&&u+h+1>p&&f<g+T+1&&f+d+1>g))continue;let _=0;for(let p=u;p<u+h;p++)for(let g=f;g<f+d;g++)o.has(p+","+g)&&_++;if(!(_>3)){n.push([u,f,h,d]);break}}return n}function fy(i,t,e,n,s){let r=Object.keys(cr).filter(c=>cr[c]<=t),a=r.filter(c=>cr[c]===t),o={};a.forEach((c,h)=>{o[c]=t===1?[0,2,4][h]??4:1+h*2});let l=[];for(let c=0;c<n;c++){let h=r.filter(g=>o[g]===void 0||c>=o[g]),d=[],u=n>1?c/(n-1):1,f=(1-.35*u)*(e.spacingMul||1),m=5+2.2*c,_=Object.keys(o).find(g=>o[g]===c),p;if(_)p=[_];else{let g=Math.min(h.length,1+(c>=2?1:0)+(u>.6&&i()<.5?1:0)),y=h.map(T=>{let M=1;return Fe[T].fly&&!(e.weights&&e.weights[T])&&(M=.55),cr[T]>=t-2&&t>1&&(M*=1.5),e.weights&&e.weights[T]&&(M*=e.weights[T]),T==="inf"&&t>6&&(M*=.6),[T,M]});for(p=[];p.length<g;){let T=mf(i,y.filter(([M])=>!p.includes(M)));p.push(T)}}if(s&&c===n-1){let g=t>=40?3:t>=20?2:1;d.push({type:"boss",base:g,spacing:df.boss,delay:0,fixed:!0})}p.forEach((g,y)=>{d.push({type:g,base:Math.max(1,m/p.length/oy[g]),spacing:Math.max(.35,Math.round(df[g]*f*100)/100),delay:d.length?Math.round((1.2+i()*2)*10)/10:0,fixed:!1})}),l.push(d)}return l}var gh=24,pf=(i,t)=>i.map(e=>{let n,s=1;if(e.fixed)n=e.base,s=Math.min(3,Math.max(.3,t));else{let r=e.base*t;r>gh?(n=gh,s=r/gh):r<1?(n=1,s=Math.max(.4,r)):(n=Math.round(r),s=r/n)}return s=Math.round(s*100)/100,`${e.type}*${n}@${e.spacing}${s!==1?"^"+s:""}${e.delay?"~"+e.delay:""}`}).join(", ");function py(i,t,e){let n=hy(e),s=t.length;i.waves=[];for(let r=0;r<s;r++){let a=r===0?.55:.62+(n-.62)*(r/(s-1));r%4===3&&r!==s-1&&(a-=.08);let o=.05,l=40;for(let c=0;c<20;c++){let h=(o+l)/2;i.waves[r]=pf(t[r],h),cf(lf(i,r+1))[r]>a?l=h:o=h}i.waves[r]=pf(t[r],o)}}function my(i,t){if(t===1)return"meadow";let e=Math.floor((t-1)/5),n=hf(hr(Zi(i,e,77)),uf);if(e>0){let s=hf(hr(Zi(i,e-1,77)),uf);n[0]===s[s.length-1]&&([n[0],n[1]]=[n[1],n[0]])}return n[(t-1)%5]}function gf(i,t){if(t===1)return"standard";let e=hr(Zi(i,t,31)),n=t>2?gf(i,t-1):"standard",s=Object.entries(Ji).filter(([r,a])=>(a.min||1)<=t&&r!==n).map(([r])=>[r,r==="standard"?1.4:1]);return mf(e,s)}function Ii(i,t){let e=hr(Zi(i,t,1)),n=my(i,t),s=gf(i,t),r=Ji[s],a=t%5===0,o=null;for(let p=0;p<60&&!o;p++){let g=r.legs||(t===1?[3,3]:[2,4]),y=ff(e,{legs:g,minGap:r.minGap||3,side:t===1||r.roads===2?"left":null});if(y)if(r.roads===2){let T=y.pts[y.pts.length-1][1],M=_h([y.pts]),w=null;for(let E=0;E<80&&!w;E++){let x=ff(e,{legs:[1,3],side:e()<.5?"top":"bottom",endRow:T});if(!x)continue;let b=0;for(let P of aa(x.pts)){if(M.has(P))continue;let[C,D]=P.split(",").map(Number);[[1,0],[-1,0],[0,1],[0,-1]].some(([N,V])=>M.has(C+N+","+(D+V)))&&b++}b<=4&&(w=x)}if(!w)continue;o=[y.pts,w.pts]}else o=[y.pts]}o||(o=[[[0,2],[5,2],[5,8],[11,8],[11,3],[xh,3]]]);let l=dy(e,o,n),c=new Set;for(let[p,g,y,T]of l)for(let M=p;M<p+y;M++)for(let w=g;w<g+T;w++)c.add(M+","+w);let h=_h(o),d=o[0][o[0].length-1],u=s==="close"?12:s==="longmarch"?16:Ci(e,13,15),f=uy(e,h,c,d,o.map(p=>p[0]),u),m=Math.min(12,7+Math.floor((t+1)/2))+(r.extraWaves||0),_={sector:t,seed:i,name:"Siege of "+El(e,ly)+El(e,cy),biome:n,mode:s,boss:a,night:!!r.night,startGold:Math.round((t===1?260:230+12*Math.min(t-1,12))*(r.goldMul||1)+(r.gold||0)),hpMul:2.1,growth:1.08,speedMul:r.speedMul||1,bountyMul:r.bountyMul||1,intro:Object.keys(cr).filter(p=>cr[p]===t).concat(a&&t===5?["boss"]:[]),newTowers:Object.keys(Ye).filter(p=>t>1&&Ye[p].unlock===t),newSpells:Object.keys(ze).filter(p=>t>1&&ze[p].unlock===t),paths:o,pads:f,water:l,decorSeed:Zi(i,t,5)%1e5,waves:[]};return _.desc=r.desc+(a?" A Stone Golem leads the final wave!":""),py(_,fy(e,t,r,m,a),t),_}function Ki(i){let t=0;for(;t<Ri.length-1&&i>=Ri[t+1].xp;)t++;let e=Ri[t],n=Ri[t+1]||null;return{i:t,name:e.name,next:n,from:e.xp,part:n?(i-e.xp)/(n.xp-e.xp):1}}var xf=(i,t,e,n)=>Math.round(i.wave*3+i.stats.kills*.15+(t?25+e*8+Math.min(40,n*2):0));function _f(i,t){let e=Ki(i.xp).i;i.xp+=t;let n=Ki(i.xp).i,s=[];for(let r=e+1;r<=n;r++)i.bonus+=Ri[r].scrolls||0,s.push(Ri[r]);return s}function yf(i){let t=Ki(i.xp).i;return Object.keys(rr).map(e=>{let n=Ri.findIndex(s=>s.look===e);return{id:e,...rr[e],open:n<0||t>=n,rank:n<0?null:Ri[n].name}})}var fa=(i,t=$i())=>i.best>0&&i.gift.day!==t;function vf(i,t=$i()){if(!fa(i,t))return 0;let e=ci[i.gift.step%ci.length];return i.bonus+=e,i.gift={step:i.gift.step+1,day:t},e}function Mf(i,t=$i()){let e=Zi(...[...t].map(r=>r.charCodeAt(0))),n=Math.max(2,Math.min(i.best+1,30)),s=Ii(e,n);return s.daily=!0,s.name="Battle of the Day",s.intro=[],s.newTowers=[],s.newSpells=[],s}var yh=(i,t=$i())=>i.daily.day===t&&i.daily.won;function Sf(i,t,e=$i()){let n=!yh(i,e),s=i.daily.day===e?i.daily.best:0;return i.daily={day:e,won:!0,best:Math.max(s,t),wins:i.daily.wins+(n?1:0)},n&&(i.bonus+=sa),n?sa:0}function vh(i,t=$i()){if(i.tasks.day!==t||i.tasks.list.length!==3){let e=hr(Zi(i.seed,...[...t].map(r=>r.charCodeAt(0)))),n=xl.slice(),s=[];for(;s.length<3;)s.push({id:n.splice(Math.floor(e()*n.length),1)[0].id,got:0,paid:!1});i.tasks={day:t,list:s,all:!1}}return i.tasks.list.map(e=>({...xl.find(n=>n.id===e.id),...e}))}function bf(i,t,e=$i()){vh(i,e);let n=[];for(let r of i.tasks.list){let a=xl.find(o=>o.id===r.id);!a||r.paid||(r.got=Math.min(a.n,r.got+(t[r.id]||0)),r.got>=a.n&&(r.paid=!0,i.bonus+=1,n.push(a)))}let s=!1;return!i.tasks.all&&i.tasks.list.every(r=>r.paid)&&(i.tasks.all=!0,i.bonus+=2,s=!0),{done:n,all:s}}function ur(i=new Date){let t=new Date(i.getFullYear(),i.getMonth(),i.getDate()+1),e=Math.max(1,Math.round((t-i)/6e4));return e>=60?Math.round(e/60)+" h":e+" min"}var Tl=class{constructor(){this.ctx=null,this.vol={music:.6,sfx:.8},this.last={},this.activeCount={},this.combat=0,this.musicOn=!1,this.mode="menu"}init(){if(this.ctx){this.ctx.state==="suspended"&&this.ctx.resume();return}let t=window.AudioContext||window.webkitAudioContext;if(!t)return;let e=this.ctx=new t;this.master=e.createGain(),this.master.gain.value=this.paused?0:.9;let n=e.createDynamicsCompressor();n.threshold.value=-6,n.ratio.value=12,n.attack.value=.003,n.release.value=.2,this.master.connect(n),n.connect(e.destination),this.musicBus=e.createGain(),this.musicDuck=e.createGain(),this.musicBus.connect(this.musicDuck),this.musicDuck.connect(this.master),this.sfxBus=e.createGain(),this.sfxBus.connect(this.master),this.uiBus=e.createGain(),this.uiBus.connect(this.master),this.baseLayer=e.createGain(),this.baseLayer.connect(this.musicBus),this.combatLayer=e.createGain(),this.combatLayer.gain.value=0,this.combatLayer.connect(this.musicBus);let s=e.sampleRate;this.noise=e.createBuffer(1,s,e.sampleRate);let r=this.noise.getChannelData(0);for(let a=0;a<s;a++)r[a]=Math.random()*2-1;this.applyVolumes(),this.startMusic()}setVolume(t,e){this.vol[t]=e,this.applyVolumes()}applyVolumes(){if(!this.ctx)return;let t=e=>e<=0?0:e*e;this.musicBus.gain.setTargetAtTime(t(this.vol.music)*.55,this.ctx.currentTime,.05),this.sfxBus.gain.setTargetAtTime(t(this.vol.sfx),this.ctx.currentTime,.05),this.uiBus.gain.setTargetAtTime(t(this.vol.sfx)*.8,this.ctx.currentTime,.05)}setPaused(t){this.paused=t,this.ctx&&this.master.gain.setTargetAtTime(t?0:.9,this.ctx.currentTime,.05)}setCombat(t){this.ctx&&(this.combat=t?1:0,this.combatLayer.gain.setTargetAtTime(t?.9:0,this.ctx.currentTime,1.2))}setMode(t){this.mode=t,t!=="game"&&this.setCombat(!1)}duck(t=.45,e=.6){if(!this.ctx)return;let n=this.ctx.currentTime;this.musicDuck.gain.cancelScheduledValues(n),this.musicDuck.gain.setTargetAtTime(t,n,.02),this.musicDuck.gain.setTargetAtTime(1,n+e,.3)}gate(t,e=.035,n=6){let s=this.ctx.currentTime;return this.last[t]&&s-this.last[t]<e||(this.activeCount[t]||0)>=n?!1:(this.last[t]=s,this.activeCount[t]=(this.activeCount[t]||0)+1,setTimeout(()=>{this.activeCount[t]--},400),!0)}vary(t=.06){return 1+(Math.random()*2-1)*t}osc(t,e,n,s,r,a=this.sfxBus,o=this.ctx.currentTime){let l=this.ctx.createOscillator(),c=this.ctx.createGain();l.type=t,l.frequency.setValueAtTime(e,o),n!==e&&l.frequency.exponentialRampToValueAtTime(Math.max(20,n),o+s),c.gain.setValueAtTime(1e-4,o),c.gain.exponentialRampToValueAtTime(r,o+.008),c.gain.exponentialRampToValueAtTime(1e-4,o+s),l.connect(c),c.connect(a),l.start(o),l.stop(o+s+.05)}noiseHit(t,e,n,s,r,a=this.sfxBus,o=this.ctx.currentTime,l){let c=this.ctx.createBufferSource();c.buffer=this.noise,c.playbackRate.value=this.vary(.1);let h=this.ctx.createBiquadFilter();h.type=t,h.frequency.setValueAtTime(e,o),h.Q.value=n,l&&h.frequency.exponentialRampToValueAtTime(l,o+s);let d=this.ctx.createGain();d.gain.setValueAtTime(r,o),d.gain.exponentialRampToValueAtTime(1e-4,o+s),c.connect(h),h.connect(d),d.connect(a),c.start(o,Math.random()*.5),c.stop(o+s+.05)}play(t){if(!this.ctx||this.ctx.state!=="running")return;let e=this.vary();switch(t){case"rifle":if(!this.gate(t,.05,5))return;this.noiseHit("highpass",1800*e,.7,.07,.22),this.osc("square",220*e,90,.04,.05);break;case"artillery":if(!this.gate(t,.08,4))return;this.noiseHit("lowpass",900*e,.8,.35,.45),this.osc("sine",120*e,40,.3,.4);break;case"tankshot":if(!this.gate(t,.07,4))return;this.noiseHit("bandpass",1300*e,1.2,.18,.4),this.osc("sawtooth",180*e,60,.15,.15);break;case"missile":if(!this.gate(t,.06,5))return;this.noiseHit("bandpass",600*e,2,.45,.22,this.sfxBus,this.ctx.currentTime,2400);break;case"emp":if(!this.gate(t,.08,4))return;this.osc("sawtooth",900*e,120,.28,.08),this.osc("sine",1400*e,300,.2,.06);break;case"explode":if(!this.gate(t,.05,6))return;this.noiseHit("lowpass",700*e,.6,.5,.5,this.sfxBus,this.ctx.currentTime,120),this.osc("sine",90*e,35,.4,.35);break;case"bigboom":this.noiseHit("lowpass",600,.5,1.2,.8,this.sfxBus,this.ctx.currentTime,60),this.osc("sine",70,25,1,.6),this.duck(.35,.8);break;case"hit":if(!this.gate(t,.04,6))return;this.noiseHit("bandpass",2500*e,3,.05,.12);break;case"kill":if(!this.gate(t,.04,5))return;this.osc("square",880*e,880*e,.05,.05,this.uiBus),this.osc("square",1320*e,1320*e,.07,.05,this.uiBus,this.ctx.currentTime+.05);break;case"build":this.noiseHit("lowpass",500,1,.2,.4),this.osc("triangle",440,440,.1,.15,this.uiBus,this.ctx.currentTime+.08),this.osc("triangle",660,660,.15,.15,this.uiBus,this.ctx.currentTime+.16);break;case"upgrade":[523,659,784,1046].forEach((n,s)=>this.osc("triangle",n,n,.14,.13,this.uiBus,this.ctx.currentTime+s*.06));break;case"sell":this.osc("square",660,330,.18,.08,this.uiBus);break;case"click":this.osc("triangle",700,900,.05,.1,this.uiBus);break;case"deny":this.osc("square",180,140,.15,.08,this.uiBus);break;case"leak":this.osc("square",520,520,.12,.1,this.uiBus),this.osc("square",390,390,.18,.1,this.uiBus,this.ctx.currentTime+.13);break;case"wave":{let n=this.ctx.currentTime;[[392,0],[392,.14],[523,.28]].forEach(([s,r])=>{this.osc("sawtooth",s,s,.22,.09,this.uiBus,n+r),this.osc("sawtooth",s*1.5,s*1.5,.22,.05,this.uiBus,n+r)});break}case"boss":{let n=this.ctx.currentTime;for(let s=0;s<3;s++)this.osc("sawtooth",220,110,.5,.12,this.uiBus,n+s*.55);this.duck(.4,1.6);break}case"clear":[784,988,1175].forEach((n,s)=>this.osc("triangle",n,n,.18,.1,this.uiBus,this.ctx.currentTime+s*.08));break;case"plane":this.noiseHit("bandpass",300,1.5,1.6,.35,this.sfxBus,this.ctx.currentTime,1600);break;case"empblast":this.osc("sine",60,600,.6,.3),this.osc("sawtooth",1200,80,.9,.12),this.duck(.4,.8);break;case"victory":{let n=this.ctx.currentTime;[523,659,784,1046,784,1046].forEach((s,r)=>this.osc("triangle",s,s,.3,.15,this.uiBus,n+r*.13)),this.duck(.2,1.4);break}case"defeat":{let n=this.ctx.currentTime;[392,349,311,262].forEach((s,r)=>this.osc("sawtooth",s,s*.98,.4,.1,this.uiBus,n+r*.28)),this.duck(.2,1.6);break}case"star":this.osc("triangle",1046*e,1568*e,.25,.14,this.uiBus);break}}startMusic(){if(this.musicOn)return;this.musicOn=!0,this.bpm=104,this.step=0,this.nextTime=this.ctx.currentTime+.1;let t=()=>{if(this.ctx)for(;this.nextTime<this.ctx.currentTime+.15;)this.scheduleStep(this.step,this.nextTime),this.nextTime+=60/this.bpm/4,this.step=(this.step+1)%128};this.timer=setInterval(t,30)}scheduleStep(t,e){let n=this.ctx,s=[[57,60,64],[53,57,60],[48,52,55],[55,59,62]],r=Math.floor(t/16)%8,a=s[Math.floor(r/2)%4],o=t%16,l=d=>440*Math.pow(2,(d-69)/12),c=(d,u,f,m,_,p=e)=>{let g=n.createOscillator(),y=n.createGain(),T=n.createBiquadFilter();g.type=u,g.frequency.value=l(f),T.type="lowpass",T.frequency.value=u==="sine"?4e3:1800,y.gain.setValueAtTime(1e-4,p),y.gain.exponentialRampToValueAtTime(_,p+.01),y.gain.exponentialRampToValueAtTime(1e-4,p+m),g.connect(T),T.connect(y),y.connect(d),g.start(p),g.stop(p+m+.05)},h=(d,u,f,m=e,_=!1)=>{if(_){let T=n.createOscillator(),M=n.createGain();T.frequency.setValueAtTime(140,m),T.frequency.exponentialRampToValueAtTime(40,m+u),M.gain.setValueAtTime(f,m),M.gain.exponentialRampToValueAtTime(1e-4,m+u),T.connect(M),M.connect(this.combatLayer),T.start(m),T.stop(m+u+.05);return}let p=n.createBufferSource();p.buffer=this.noise;let g=n.createBiquadFilter();g.type="bandpass",g.frequency.value=d,g.Q.value=.8;let y=n.createGain();y.gain.setValueAtTime(f,m),y.gain.exponentialRampToValueAtTime(1e-4,m+u),p.connect(g),g.connect(y),y.connect(this.combatLayer),p.start(m,Math.random()*.5),p.stop(m+u+.05)};if((o===0||o===8)&&c(this.baseLayer,"triangle",a[0]-24,.45,.22),o===12&&r%2===1&&c(this.baseLayer,"triangle",a[0]-17,.2,.15),o===0&&r%2===0)for(let d of a)c(this.baseLayer,"sine",d,2.2,.035);this.mode==="menu"&&o%4===2&&c(this.baseLayer,"sine",a[(o/4|0)%3]+12,.25,.03),(o===0||o===8)&&h(0,.25,.5,e,!0),(o===4||o===12)&&h(1800,.14,.28),(o===14||o===15)&&h(2200,.06,.12),o%2===0&&h(8e3,.03,.05),o%2===0&&c(this.combatLayer,"square",a[o/2%3]+12+(o>=8?12:0),.12,.025),r%4===3&&o===0&&[69,72,76,74].forEach((u,f)=>c(this.combatLayer,"sawtooth",u,.22,.03,e+f*(60/this.bpm/2)))}};var dt=i=>document.getElementById(i),Sn=i=>{let t=dt(i);t.classList.remove("hidden");let e=t.querySelector(".screen-in");e&&(e.style.animation="none",e.offsetWidth,e.style.animation="")},pn=i=>dt(i).classList.add("hidden"),Ef=i=>!dt(i).classList.contains("hidden");function Tf(i,t){dt("loadFill").style.width=i+"%",t&&(dt("loadText").textContent=t)}async function Af(i){let e=new nr({antialias:!0,alpha:!0,preserveDrawingBuffer:!0});e.setPixelRatio(1),e.setSize(128,128,!1),e.toneMapping=fs;let n=new as;n.add(new ls(16777215,7035460,1.7));let s=new cs(16774108,2.6);s.position.set(-3,6,5),n.add(s);let r=new Je(28,1,.01,100),a=new O(.15,.62,1).normalize(),o=(h,d=-.55)=>{h.rotation.y=d,n.add(h),h.updateMatrixWorld(!0);let u=new On().setFromObject(h),f=u.getCenter(new O),_=u.getSize(new O).length()/2/Math.sin(In.degToRad(r.fov/2))*.92;r.position.copy(f).addScaledVector(a,_),r.lookAt(f),e.render(n,r);let p=e.domElement.toDataURL("image/png");return n.remove(h),p},l={tower:{},towerMax:{},enemy:{}},c=[];for(let h of xs)c.push(()=>{l.tower[h]=o(ha(h,0))}),c.push(()=>{l.towerMax[h]=o(ha(h,2))});for(let h of Object.keys(Fe))c.push(()=>{l.enemy[h]=o(vl(h),-.75)});for(let h=0;h<c.length;h++)c[h](),i&&i((h+1)/c.length),h%4===3&&await new Promise(d=>setTimeout(d,0));return e.dispose(),e.forceContextLoss(),l}var Al=class{constructor(t){this.layer=t,this.pool=[],this.live=[]}spawn(t,e,n,s=""){this.live.length>40&&this.recycle(this.live.shift());let r=this.pool.pop()||document.createElement("div");r.className="float "+s,r.textContent=t,r.style.opacity="1",this.layer.appendChild(r),this.live.push({el:r,x:e,y:n,t:0,life:s.includes("big")?1.4:.95})}recycle(t){t.el.remove(),this.pool.push(t.el)}update(t){for(let e=this.live.length-1;e>=0;e--){let n=this.live[e];n.t+=t;let s=n.t/n.life;if(s>=1){this.recycle(n),this.live.splice(e,1);continue}let r=s<.15?.6+s/.15*.5:1.1-Math.min(.1,s-.15);n.el.style.transform=`translate(${n.x}px, ${n.y-46*s}px) translate(-50%, -50%) scale(${r})`,n.el.style.opacity=s>.7?String(1-(s-.7)/.3):"1"}}clear(){for(let t of this.live)this.recycle(t);this.live.length=0}};function dr(i,t="",e=""){let n=dt("banner");n.innerHTML="";let s=document.createElement("div");if(s.className="b "+e,s.textContent=i,t){let r=document.createElement("small");r.textContent=t,s.appendChild(r)}n.appendChild(s)}var wf=0;function ei(i,t=0){let e=dt("hint");if(clearTimeout(wf),!i){e.classList.add("hidden");return}e.textContent=i,e.classList.remove("hidden"),e.style.animation="none",e.offsetWidth,e.style.animation="",t&&(wf=setTimeout(()=>e.classList.add("hidden"),t*1e3))}function pa(i,t="bump"){let e=dt(i);e.classList.remove("bump","hurt"),e.offsetWidth,e.classList.add(t)}function Qe(i,t,e){let n=document.createElement(i);return t&&(n.className=t),e!==void 0&&(n.innerHTML=e),n}var Rt=mh(),Ut=new Tl,At,qt,Pi,Cl,st=null,xe="loading",Rf=new Map;function gy(i){let t=Rf.get(i);return t||(t=i.clone(),t.emissive&&(t.emissive.setHex(16769712),t.emissiveIntensity=.16),Rf.set(i,t)),t}var Uf=1,xy=matchMedia("(pointer: coarse)").matches,_y=matchMedia("(orientation: portrait) and (max-width: 760px)"),yy={get matches(){return xy&&_y.matches}},ji=O,Cf=i=>1+2.70158*Math.pow(i-1,3)+1.70158*Math.pow(i-1,2),If=(i,t,e)=>{let n=(t-i+Math.PI)%(Math.PI*2)-Math.PI;return n<-Math.PI&&(n+=Math.PI*2),i+n*e},_s=(i,t,e)=>Math.max(t,Math.min(e,i)),vy=1.45,ma=i=>i==="jet"?1.4:1.1,My=new Rn(1,1),Sy=new Rn(1,1).translate(.5,0,0),by=new ve({color:1118481,transparent:!0,opacity:.7,depthWrite:!1,depthTest:!1}),Rl=[7266394,16106818,15749951].map(i=>new ve({color:i,transparent:!0,depthWrite:!1,depthTest:!1})),wy=new kn(.28,.36,20),Ey=new Gi(.045,0),Ty=new ve({color:16773754}),Ay=new zn(.07,8,6),Ry=new me(.014,.014,.3,5).rotateZ(Math.PI/2),Cy=new Ue(.03,.08,4).rotateZ(-Math.PI/2).translate(.18,0,0),Iy=new Gi(.06,0),Py=new kn(.95,1,40),Ly=new ve({color:8188028,transparent:!0,opacity:.35,depthWrite:!1});function Ff(){let i=Rt.starTotal+Rt.bonus,t=0;for(let e of na)for(let n=0;n<(Rt.research[e.id]||0);n++)t+=e.costs[n];return{earned:i,spent:t,free:i-t}}var di=()=>of(Rt),Ll=class{constructor(t,e=!1){this.L=t,this.sector=t.sector,this.demo=e,this.sim=new _l(t,e?{}:Rt.research),At.castle=rr[Rt.castle]||rr.royal,At.buildLevel(this.L),qt.clear(),Cl.clear(),this.enemyViews=new Map,this.towerViews=new Array(this.L.pads.length).fill(null),this.projViews=new Map,this.planes=[],this.timed=[],this.speed=1,this.hitStop=0,this.selected=-1,this.armed=null,this.time=0,this.hud={},this.overT=0,this.lastFlash=0,this.tutorial=!e&&!t.daily&&this.sector===1&&!Rt.tutorialDone?0:-1,this.boonWait=!1,this.idle=0,this.tutorial===0&&this.setupFirstBattle(),e&&this.setupDemo()}setupDemo(){let t=this.sim;t.gold=99999,t.maxLives=t.lives=9999;let e=["rifle","artillery","rifle","emp","tank","rifle","sam","artillery"];this.L.pads.forEach((n,s)=>{s%2===0&&(t.build(s,e[s/2%e.length]),s%4===0&&t.upgrade(s))}),t.gold=99999,At.zoom=1.18}bestPads(){let t=this.sim.paths[0],e=[];for(let n=2;n<t.length*.75;n+=.5)e.push(ra(t,n));return this.L.pads.map(([n,s],r)=>[r,e.filter(a=>Math.hypot(a.x-n,a.y-s)<2.4).length]).sort((n,s)=>s[1]-n[1]).map(n=>n[0])}setupFirstBattle(){let[t,e]=this.bestPads(),n=this.sim;n.gold+=n.towerCost("rifle"),n.build(t,"rifle"),n.stats.built=0,this.arrowPad=e,this.skipBuild=!0}update(t){let e=this.sim;if(this.demo){if(e.canCallWave()&&e.callWave(),e.over){Ah();return}At.pan.set(Math.sin(this.time*.07)*1.6,Math.sin(this.time*.05)*.6)}let n=xe==="playing"&&!yy.matches||this.demo,s=0;if(n){let r=this.hitStop>0?.08:1;this.hitStop=Math.max(0,this.hitStop-t),s=t*(this.demo?1:this.speed)*r;let a=Math.min(10,Math.max(1,Math.ceil(s/.02)));for(let o=0;o<a;o++){e.update(s/a);let l=e.events;e.events=[];for(let c of l)this.onEvent(c)}this.time+=s,this.tutorial===0&&this.sim.wave===0&&(this.idle+=s)>14&&this.sim.callWave(),this.boonWait&&!this.demo&&!this.sim.over&&(this.boonWait=!1,Oy())}this.syncView(s,t),this.demo||(this.updateHud(),e.over&&xe==="playing"&&(this.overT+=t,this.overT>1.4&&$f())),qt.update(s,t),Cl.update(t)}screenOf(t){return At.project(t)}enemyPos(t){let e=this.enemyViews.get(t.id),n=fe(t.x,t.y),s=t.fly?ma(t.type):e?e.h*.5:.2;return n.setY(.1+s)}floatAt(t,e,n){if(this.demo)return;let s=At.project(e);s.visible&&Cl.spawn(t,s.x,s.y,n)}sfx(t){this.demo||Ut.play(t)}shake(t){this.demo||qt.addTrauma(t)}flash(t){if(this.demo)return;let e=performance.now();e-this.lastFlash<340||(this.lastFlash=e,qt.screenFlash(dt("flash"),t))}onEvent(t){let e=this.sim;switch(t.type){case"build":{this.setTowerModel(t.tower);let n=fe(t.tower.x,t.tower.y);qt.burst(n.setY(.2),{count:14,color:11901546,speed:1.6,up:1.6,size:.07,life:.6,gravity:5}),this.sfx("build"),this.skipBuild?this.skipBuild=!1:this.tutorial===0&&(this.tutorial=1,this.tutorialHint(),e.wave===0&&e.callWave());break}case"upgrade":{this.setTowerModel(t.tower);let n=fe(t.tower.x,t.tower.y);qt.glow(n.clone().setY(.4),{count:14,color:16769126,size:.09,life:.6,speed:1.2,up:2}),qt.ring(n,{color:16769126,r0:.2,r1:.8,life:.4}),this.floatAt("LEVEL "+(t.tower.level+1),n.setY(1),"big"),this.sfx("upgrade"),this.tutorial===3&&(this.tutorial=4,this.tutorialHint());break}case"sell":{let n=this.towerViews[t.tower.pad];n&&(At.level.remove(n.obj),this.towerViews[t.tower.pad]=null);let s=fe(t.tower.x,t.tower.y);qt.burst(s.setY(.25),{count:16,color:7047738,speed:1.8,up:2,size:.06,life:.7}),this.floatAt("+"+e.sellValue(t.tower),s.setY(.8)),this.sfx("sell");break}case"waveStart":{if(this.demo)break;t.boss?(dr("Boss incoming!",Fe.boss.name,"boss"),this.sfx("boss"),this.shake(.35)):dr("Wave "+t.wave,t.wave===e.totalWaves?"Final wave!":""),t.boss||this.sfx("wave"),this.demo||Ut.setCombat(!0);for(let n of At.gates)qt.ring(n.position,{color:16733508,r0:.3,r1:1.4,life:.6});this.tutorial===0?(this.tutorial=1,this.tutorialHint()):this.tutorial===3&&(this.tutorial=4,this.tutorialHint());break}case"spawn":{this.makeEnemyView(t.enemy);break}case"kill":this.onKill(t.enemy,t.bounty);break;case"leak":{let n=this.enemyViews.get(t.enemy.id),s=At.hq.position;qt.explosion(s.clone().setY(.4),.8),this.shake(.3),this.flash("#e5484d"),this.floatAt("-"+t.lives+" \u2764",s.clone().setY(1.2),"red big"),this.sfx("leak"),this.demo||pa("livesStat","hurt"),n&&(n.dead=!0);break}case"waveClear":{if(!this.demo){if(this.floatAt("Wave cleared +"+t.bonus,At.hq.position.clone().setY(1.4),"big"),t.perfect){let n=At.hq.position.clone().setY(2.1);this.timed.push({t:.35,fn:()=>{this.floatAt(`Perfect${t.streak>1?" \xD7"+t.streak:""}! +${t.perfect}`,n,"big green"),this.sfx("star")}})}t.wave%2===1&&t.wave<e.totalWaves&&(this.boonWait=!0),this.sfx("clear"),e.queue.length===0&&e.enemies.length===0&&Ut.setCombat(!1),(this.tutorial===1||this.tutorial===2)&&(this.tutorial=3,this.tutorialHint())}break}case"victory":this.demo||(this.sfx("victory"),Ut.setCombat(!1));break;case"defeat":{qt.explosion(At.hq.position.clone().setY(.5),2.2),this.shake(.9),this.flash("#e5484d"),this.sfx("defeat"),Ut.setCombat(!1);break}case"shot":{let n=this.towerViews[t.tower.pad];if(!n)break;let s=this.muzzleWorld(n),r=this.enemyPos(t.target);qt.tracer(s,r,16773312),qt.glow(r,{count:2,color:16769696,size:.04,life:.12,speed:.5}),n.recoil=1,this.sfx("rifle");break}case"fire":{let n=this.towerViews[t.tower.pad];if(!n)break;let s=this.muzzleWorld(n);n.recoil=1,n.type==="artillery"?(qt.muzzle(s,-n.yaw,.2),qt.burst(s,{count:6,color:10132122,speed:.6,up:.8,size:.09,life:.9,gravity:-.5,smoke:!0}),this.sfx("artillery"),this.shake(.04)):n.type==="tank"?(qt.burst(s,{count:3,color:10119999,speed:.5,up:.4,size:.04,life:.4,gravity:3}),this.sfx("tankshot")):n.type==="sam"&&(qt.glow(s,{count:8,color:12946431,size:.07,life:.35,speed:1.2}),this.sfx("missile"));break}case"castleShot":{let n=At.hq.position.clone().setY(1.1),s=this.enemyPos(t.target);qt.tracer(n,s,16769162),qt.glow(s,{count:5,color:16766814,size:.07,life:.25,speed:1.2}),this.sfx("rifle");break}case"crit":this.floatAt("\xD73!",this.enemyPos(t.enemy),"red");break;case"pulse":{let n=fe(t.tower.x,t.tower.y);qt.ring(n,{color:4184304,r0:.3,r1:t.range,life:.45,opacity:.75});let s=this.towerViews[t.tower.pad];s&&(s.recoil=1),this.sfx("emp");break}case"explode":{let n=fe(t.x,t.y).setY(.15);qt.explosion(n,.6+t.size*.5),this.shake(.1),this.sfx("explode");break}case"apHit":{let n=fe(t.x,t.y).setY(.3);qt.burst(n,{count:7,color:10119999,speed:1.4,up:1.2,size:.05,life:.5,gravity:5}),qt.glow(n,{count:6,color:16773544,size:.07,life:.2,speed:2}),this.sfx("hit");break}case"missileHit":{let n=fe(t.x,t.y).setY(t.fly?1.3:.3);qt.glow(n,{count:12,color:12946431,size:.08,life:.35,speed:2}),qt.ring(n,{color:11824383,r0:.1,r1:.5,life:.3,opacity:.8}),this.sfx("explode");break}case"fizzle":qt.burst(fe(t.x,t.y).setY(1),{count:4,color:11184810,speed:.3,up:.2,size:.08,life:.6,gravity:-.2,smoke:!0});break;case"airstrike":this.launchPlane(t.x,t.y);break;case"bombs":{let n=fe(t.x,t.y);for(let s=0;s<6;s++){let r=Math.random()*Math.PI*2,a=Math.random()*ze.airstrike.radius*e.mods.meteorR*.8;this.timed.push({t:s*.05,fn:()=>qt.explosion(new ji(n.x+Math.cos(r)*a,.15,n.z+Math.sin(r)*a),1.1)})}qt.ring(n,{color:16756782,r0:.2,r1:ze.airstrike.radius*e.mods.meteorR*1.2,life:.5}),this.shake(.55),this.flash("#ffb02e"),this.sfx("bigboom"),At.marker.visible=!1;break}case"empblast":{qt.dome(new ji(0,.1,0),4184304,13,.9),qt.ring(new ji(0,0,0),{color:4184304,r0:.5,r1:12,life:.8}),this.flash("#3fd8f0"),this.shake(.3),this.sfx("empblast");break}}}onKill(t,e){let n=this.enemyViews.get(t.id),s=this.enemyPos(t);if(n&&(n.dead=!0),t.type==="inf"||t.type==="mech")qt.burst(s,{count:9,color:t.type==="mech"?8004632:11745834,speed:1.5,up:2.2,size:.05,life:.7}),qt.burst(s,{count:3,color:10066329,speed:.4,up:.6,size:.07,life:.6,gravity:-.5,smoke:!0}),this.sfx("kill");else if(t.def.boss)qt.explosion(s,2.8),this.timed.push({t:.15,fn:()=>qt.explosion(s.clone().add(new ji(.4,0,.2)),1.8)}),this.timed.push({t:.3,fn:()=>qt.explosion(s.clone().add(new ji(-.3,0,-.3)),1.8)}),this.shake(.9),this.flash("#ffb02e"),this.hitStop=.18,this.sfx("bigboom");else{let r={recon:.55,apc:.9,medic:.5,tank:1.1,heli:.9,jet:.6}[t.type]||1;qt.explosion(s,r);let a={apc:10119999,tank:7030311,heli:10173243,jet:4009807,recon:9080726,medic:5204783}[t.type]||9334334;qt.burst(s,{count:10,color:a,speed:1.4,up:1.4,size:.07,life:1.1,gravity:5}),this.shake(t.type==="tank"?.22:.12),this.sfx("explode"),this.sfx("kill")}this.demo||(this.floatAt("+"+e,s.clone().setY(s.y+.3)),pa("goldStat"))}makeEnemyView(t){let e=new Xt,n=vl(t.type),s=t.fly?1.15:vy;n.scale.multiplyScalar(s),e.add(n);let r=[];n.traverse(g=>{g.isMesh&&(r.push(g),g.userData.baseMat=g.material)});let a=(n.userData.height||.4)*s,o=t.def.boss?.9:.5,l=new Xt;l.position.y=a+.18;let c=new Jt(My,by);c.scale.set(o+.04,.085,1),c.renderOrder=10;let h=new Jt(Sy,Rl[0]);h.position.set(-o/2,0,.002),h.scale.set(o,.055,1),h.renderOrder=11,l.add(c,h),l.visible=!1,e.add(l);let d=new Jt(wy,sf);d.rotation.x=-Math.PI/2,d.position.y=.04,d.visible=!1,t.def.boss&&d.scale.setScalar(2),e.add(d);let u=new Xt;u.position.y=a+.05,u.visible=!1;for(let g=0;g<3;g++){let y=new Jt(Ey,Ty),T=g/3*Math.PI*2;y.position.set(Math.cos(T)*.14,0,Math.sin(T)*.14),u.add(y)}e.add(u);let f=null;t.def.heal&&(f=new Jt(Py,Ly),f.rotation.x=-Math.PI/2,f.position.y=.03,f.scale.setScalar(t.def.heal.radius),e.add(f));let m=fe(t.x,t.y);e.position.set(m.x,.1,m.z);let _=-Math.atan2(t.dy,t.dx);n.rotation.y=_,e.scale.setScalar(.01),At.level.add(e);let p={e:t,holder:e,obj:n,meshes:r,anim:n.userData.anim,h:a,W:o,bar:l,fill:h,slow:d,stun:u,heal:f,yaw:_,phase:Math.random()*6,flashOn:!1,flashT:0,flashCd:0,lastHp:t.hp,us:s,spawnT:0,dead:!1};this.enemyViews.set(t.id,p),!t.fly&&t.d===0&&qt.burst(m.setY(.15),{count:5,color:11901546,speed:.6,up:.6,size:.06,life:.5,gravity:2})}setTowerModel(t){let e=this.towerViews[t.pad];e&&At.level.remove(e.obj);let n=ha(t.type,t.level),s=fe(t.x,t.y);n.position.set(s.x,.15,s.z),n.traverse(o=>{o.isMesh&&(o.castShadow=!0)}),At.level.add(n);let r=n.userData.parts;for(let o of r.barrels)o.userData.bx=o.position.x;let a=e?e.yaw:-t.facing;r.turret&&t.type!=="emp"&&(r.turret.rotation.y=a),this.towerViews[t.pad]={t,obj:n,parts:r,type:t.type,yaw:a,pop:0,recoil:0}}muzzleWorld(t){let e=t.parts.muzzle||new ji(0,.4,0),n=Math.cos(t.yaw),s=Math.sin(t.yaw),r=t.obj.position;return new ji(r.x+e.x*n+e.z*s,r.y+e.y,r.z-e.x*s+e.z*n)}launchPlane(t,e){let n=fe(t,e),s=Qd();s.scale.setScalar(1.4);let r=new ji(n.x-3.5,8,n.z-2);s.position.copy(r),At.level.add(s),this.planes.push({obj:s,from:r,to:n.clone().setY(.2),t:0,dur:.9}),At.marker.visible=!0,At.marker.position.set(n.x,.16,n.z),At.marker.scale.setScalar(ze.airstrike.radius*this.sim.mods.meteorR),this.sfx("plane")}syncView(t,e){let n=this.sim,s=At.camera.quaternion;for(let[d,u]of this.enemyViews){let f=u.e;if(u.dead||!f.alive){At.level.remove(u.holder),this.enemyViews.delete(d);continue}let m=fe(f.x,f.y);u.holder.position.set(m.x,.1,m.z),u.spawnT+=t;let _=u.spawnT<.3?Math.max(.01,Cf(Math.min(1,u.spawnT/.3))):1;u.holder.scale.setScalar(_),u.yaw=If(u.yaw,-Math.atan2(f.dy,f.dx),1-Math.exp(-10*t)),u.obj.rotation.y=u.yaw;let p=f.stunT<=0,g=p?f.speed*(f.slowT>0?1-f.slowAmt:1):0;u.phase+=t*g*16;let y=u.anim;if(y.legs){let w=Math.sin(u.phase)*.7;y.legs[0].rotation.z=w,y.legs[1].rotation.z=-w,u.obj.position.y=Math.abs(Math.sin(u.phase))*.025}else f.fly||(u.obj.position.y=p?Math.abs(Math.sin(u.phase*1.3))*.01:0);if(y.wings){let w=Math.sin(this.time*(y.fast?22:11)+d)*(p?.6:.25);for(let E of y.wings)E.rotation.x=w*E.userData.side}y.tail&&(y.tail.rotation.y=Math.sin(this.time*3+d)*.3),y.swing&&(y.swing.position.x=p?Math.sin(u.phase*.5)*.04:0),y.body&&(y.body.position.y=(ma(f.type)+Math.sin(this.time*2+d)*.05)/u.us,f.type==="jet"?y.body.rotation.x=Math.sin(this.time*2.5+d)*.18:y.body.rotation.z=.06),y.turret&&(y.turret.rotation.y=Math.sin(this.time*.8+d)*.25),u.flashT-=e,u.flashCd-=e,f.hp<u.lastHp-.01&&u.flashCd<=0&&(u.flashT=.06,u.flashCd=.2),u.lastHp=f.hp;let T=u.flashT>0;if(T!==u.flashOn){for(let w of u.meshes)w.material=T?gy(w.userData.baseMat):w.userData.baseMat;u.flashOn=T}let M=Math.max(0,f.hp/f.maxHp);if(u.bar.visible=M<.999||!!f.def.boss,u.bar.visible&&(u.bar.quaternion.copy(s),u.fill.scale.x=Math.max(.001,u.W*M),u.fill.material=M>.55?Rl[0]:M>.25?Rl[1]:Rl[2],f.fly&&(u.bar.position.y=ma(f.type)+.35)),u.slow.visible=f.slowT>0&&!f.fly,u.stun.visible=f.stunT>0,u.stun.visible&&(u.stun.rotation.y+=e*5,f.fly&&(u.stun.position.y=ma(f.type)+.25)),u.heal){let w=this.time*.8%1;u.heal.scale.setScalar(f.def.heal.radius*(.4+.6*w)),u.heal.material.opacity=.4*(1-w)}}for(let d of this.towerViews){if(!d)continue;d.pop+=e;let u=Math.min(1,d.pop/.35);d.obj.scale.setScalar(.4+.6*Cf(u)),d.parts.turret&&d.type!=="emp"&&(d.yaw=If(d.yaw,-d.t.facing,1-Math.exp(-14*Math.max(t,1e-4))),d.parts.turret.rotation.y=d.yaw),d.recoil=Math.max(0,d.recoil-t*7);for(let f of d.parts.barrels)f.position.x=f.userData.bx-d.recoil*.07;for(let f of d.parts.soldiers)f.position.x=.02-d.recoil*.02;d.parts.glow&&d.parts.glow.scale.setScalar(1+d.recoil*.6+Math.sin(this.time*4)*.08),d.parts.spin&&(d.parts.spin.rotation.y+=t*(d.type==="emp"?3:1.2))}let r=new Set;for(let d of n.projectiles){r.add(d);let u=this.projViews.get(d);u||(d.kind==="shell"?u=new Jt(Ay,ot(2829099,{metal:.3})):d.kind==="apshell"?(u=new Xt,u.add(new Jt(Ry,ot(7030311)),new Jt(Cy,ot(11450050,{metal:.6})))):(u=new Xt,u.add(new Jt(Iy,ot(14267391,{emissive:10178047,emissiveIntensity:2.4}))),u.userData.y=.75),u.castShadow=!0,At.level.add(u),this.projViews.set(d,u));let f=fe(d.x,d.y);if(d.kind==="shell")u.position.set(f.x,.55+d.h,f.z),Math.random()<.3&&qt.burst(u.position,{count:1,color:12303291,speed:.05,up:.1,size:.05,life:.4,gravity:0,smoke:!0});else{let m=d.target,_=m.fly?ma(m.type):.3;d.kind==="missile"&&(u.userData.y+=(_-u.userData.y)*Math.min(1,t*4));let p=d.kind==="missile"?u.userData.y:.35;u.position.set(f.x,p,f.z),u.rotation.y=-Math.atan2(m.y-d.y,m.x-d.x),d.kind==="missile"&&(u.rotation.x+=t*8,Math.random()<.8&&qt.glow(u.position,{count:1,color:11824383,size:.06,life:.3,speed:.1}))}}for(let[d,u]of this.projViews)r.has(d)||(At.level.remove(u),this.projViews.delete(d));for(let d=this.planes.length-1;d>=0;d--){let u=this.planes[d];u.t+=t;let f=Math.min(1,u.t/u.dur);u.obj.position.lerpVectors(u.from,u.to,f*f),u.obj.rotation.x+=t*6,u.obj.rotation.z+=t*4,Math.random()<.9&&qt.burst(u.obj.position,{count:1,color:16747050,speed:.1,up:.2,size:.12,life:.45,gravity:-.3,smoke:!0}),f>=1&&(At.level.remove(u.obj),this.planes.splice(d,1))}for(let d=this.timed.length-1;d>=0;d--){let u=this.timed[d];u.t-=t,u.t<=0&&(u.fn(),this.timed.splice(d,1))}At.marker.visible&&(At.marker.material.opacity=.5+.4*Math.sin(performance.now()/90));let a=At.hq;if(a&&(a.userData.flag.rotation.y=Math.sin(performance.now()/260)*.25,a.userData.dish.rotation.y+=e*.8),At.spinners)for(let d of At.spinners)d.rotation.x+=e*1.4;let o=n.queue.length>0;for(let d of At.gates)d.userData.light.visible=!o||Math.sin(performance.now()/120)>0;let l=Math.min(...xs.filter(d=>this.unlocked(d)).map(d=>n.towerCost(d)));At.padMeshes.forEach((d,u)=>{let f=!this.demo&&!n.towers[u]&&n.gold>=l;At.padGlow(d,f||u===this.selected,u===this.selected,performance.now()/1e3+u*.35)});let c=dt("arrow"),h=this.tutorial===0&&xe==="playing"&&this.selected<0;if(c.classList.toggle("hidden",!h),h){let[d,u]=this.L.pads[this.arrowPad],f=At.project(fe(d,u).setY(.2));c.style.transform=`translate(${f.x}px, ${f.y}px)`}}unlocked(t){return Ye[t].unlock<=this.sector}spellUnlocked(t){return ze[t].unlock<=this.sector}updateHud(){let t=this.sim,e=this.hud,n=(l,c,h)=>{e[l]!==c&&(e[l]=c,h(c))};n("lives",t.lives,l=>{dt("lives").textContent=l}),n("gold",t.gold,l=>{dt("gold").textContent=l,this.selected>=0&&vs()}),n("wave",t.wave+"/"+t.totalWaves,l=>{dt("wave").textContent=l});let s,r,a=t.canCallWave(),o=!1;if(t.wave===0&&!t.queue.length)s="Start wave 1",r=document.body.classList.contains("touch")?"Raiders are waiting":"Space",o=!0;else if(t.countdown!==null){let l=Math.ceil(t.countdown)*3;s="Call wave "+(t.wave+1),r=`+${l} gold early \xB7 ${Math.ceil(t.countdown)}s`}else t.wave>=t.totalWaves?(s="Final wave",r="Hold the line!"):(s="Wave "+t.wave+" incoming",r="Next wave after this one");n("waveLabel",s,l=>{dt("waveLabel").textContent=l}),n("waveSub",r,l=>{dt("waveSub").textContent=l}),n("waveEnabled",a,l=>{dt("waveBtn").classList.toggle("disabled",!l)}),n("waveAttn",o,l=>{dt("waveBtn").classList.toggle("attention",l)}),n("preview",t.wave,()=>{let l=dt("preview");l.innerHTML="";let c=t.nextWavePreview();if(!c){l.classList.add("hidden");return}l.classList.remove("hidden"),l.appendChild(Qe("span","lab","Next"));for(let[h,d]of Object.entries(c)){let u=Qe("span","p");u.title=Fe[h].name,u.innerHTML=`<img alt="" src="${Pi.enemy[h]}">\xD7${d}`,l.appendChild(u)}});for(let l of Object.keys(ze)){let c=dt("spell-"+l);if(!c)continue;let h=t.spells[l],d=Math.round(h.cd/h.max*100);n("sp"+l,d+(this.armed===l?"a":""),()=>{c.querySelector(".cd").style.setProperty("--p",d+"%"),c.querySelector(".cdt").textContent=h.cd>0?Math.ceil(h.cd):"",c.classList.toggle("ready",h.cd<=0),c.classList.toggle("armed",this.armed===l)})}this.tutorial===4&&t.spells.airstrike.cd<=0&&t.wave>=2&&(this.tutorial=5,this.tutorialHint()),this.selected>=0&&ys()}tutorialHint(){let t=this.tutorial,e={0:"Raiders are coming! Tap the glowing plot to build a tower.",1:"Every raider that reaches the castle costs a life. Spend your gold on more towers!",3:"Tap one of your towers to upgrade it or change who it targets.",4:"Gold flows in from every kill. Spend it before the next wave!",5:"Meteor ready! Tap \u2604\uFE0F (or press Q), then tap the road."};e[t]&&ei(e[t],t===1||t===4?6:t===3?9:0),t===6&&(ei(""),Rt.tutorialDone=!0,di())}dispose(){for(let t of this.enemyViews.values())At.level.remove(t.holder);this.enemyViews.clear();for(let t of this.projViews.values())At.level.remove(t);this.projViews.clear()}},Ae=null,bn=null;function cn(){Ae&&(Ae.remove(),Ae=null),bn&&(bn.remove(),bn=null),st&&(st.selected=-1),At.hideRange()}function Dy(i){cn(),st.selected=i,Ut.play("click"),st.sim.towers[i]?Uy(i):Ny(i);let e=performance.now();Ae.addEventListener("click",n=>{performance.now()-e<300&&(n.stopPropagation(),n.preventDefault())},!0),ys()}function Ny(i){let t=st.sim;Ae=Qe("div","radial");let e=Qe("button","center","\u2715");e.setAttribute("aria-label","Close"),e.onclick=o=>{o.stopPropagation(),cn()},Ae.appendChild(e);let n=xs.filter(o=>st.unlocked(o)),s=st.sector===1?n:xs.slice(0,n.length+1),r=s.length,a=84;s.forEach((o,l)=>{let c=Ye[o],h=(r===2?Math.PI:-Math.PI/2)+l/r*Math.PI*2,d=Qe("button","opt");d.dataset.type=o,d.style.left=Math.cos(h)*a+"px",d.style.top=Math.sin(h)*a+"px",d.style.animationDelay=l*.03+"s";let u=!st.unlocked(o);d.innerHTML=u?`<img alt="" src="${Pi.tower[o]}"><span class="cost">\u{1F512} ${c.unlock}</span>`:`<img alt="" src="${Pi.tower[o]}"><span class="cost">${t.towerCost(o)}</span>`,d.title=c.name,u&&d.classList.add("locked"),d.onpointerenter=()=>Pf(o,i),d.onfocus=()=>Pf(o,i),d.onpointerleave=()=>{bn&&(bn.remove(),bn=null),At.hideRange()},d.onclick=f=>{f.stopPropagation(),Of(i,o)},Ae.appendChild(d)}),dt("overlay").appendChild(Ae),vs()}function Pf(i,t){let e=Ye[i],n=e.levels[0];bn&&bn.remove();let s=e.targets==="both"?"Ground + air":e.targets==="air"?"Air only":"Ground only";bn=Qe("div","tip",`<b>${e.name}</b><br>${e.desc}<br><span class="muted">${s} \xB7 Range ${(n.range*st.sim.mods.range).toFixed(1)}</span>`),dt("overlay").appendChild(bn);let[r,a]=st.L.pads[t];At.showRange(r,a,n.range*st.sim.mods.range,16777215),ys()}function Of(i,t){st.unlocked(t)&&(st.sim.build(i,t)?cn():(Ut.play("deny"),pa("goldStat","hurt")))}function Uy(i){Ae=Qe("div","tower-panel"),Ae.addEventListener("pointerdown",t=>t.stopPropagation()),dt("overlay").appendChild(Ae),vs()}function vs(){if(!Ae||!st||st.selected<0)return;let i=st.sim,t=st.selected,e=i.towers[t];if(Ae.classList.contains("radial")){Ae.querySelectorAll(".opt").forEach(f=>f.classList.toggle("poor",i.gold<i.towerCost(f.dataset.type)));return}if(!e){cn();return}let n=Ye[e.type],s=n.levels[e.level],r=n.levels[e.level+1],a=i.upgradeCost(e),o=i.mods.dmg[e.type]||1,l=(f,m,_,p=g=>g)=>`<span class="muted">${f}</span><span>${p(m)}${_!==void 0&&_!==m?` <span class="up">\u2192 ${p(_)}</span>`:""}</span>`,c=f=>Math.round(f*10)/10,h=f=>c(f*i.mods.range),d=l("Damage",Math.round(s.dmg*o),r&&Math.round(r.dmg*o));d+=l("Fire rate",c(s.rate*i.mods.rate),r&&c(r.rate*i.mods.rate),f=>f+"/s"),d+=l("Range",h(s.range),r&&h(r.range)),s.splash&&(d+=l("Splash",s.splash,r&&r.splash)),s.slow&&(d+=l("Slow",Math.round(s.slow*100),r&&Math.round(r.slow*100),f=>f+"%")),n.proj==="missile"&&(d+=l("Missiles",s.missiles||1,r&&(r.missiles||1)));let u=n.proj==="pulse"?"":`<button class="btn small mode" data-act="mode">\u{1F3AF} Target: ${e.mode}</button>`;Ae.innerHTML=`
    <div class="hdr"><img alt="" src="${e.level===2?Pi.towerMax[e.type]:Pi.tower[e.type]}"><div><b>${n.name}</b><span class="muted">Level ${e.level+1}${e.level===2?" (max)":""}</span></div></div>
    <div class="tstats">${d}</div>
    <div class="btns">
      ${u}
      <button class="btn primary ${a===null||i.gold<a?"disabled":""}" data-act="up">${a===null?"Max level":`Upgrade<span class="c">\u{1F4B0} ${a}</span>`}</button>
      <button class="btn danger" data-act="sell">Sell<span class="c">+${i.sellValue(e)}</span></button>
    </div>`,Ae.querySelectorAll("button").forEach(f=>{f.onclick=m=>{m.stopPropagation();let _=f.dataset.act;_==="up"?i.upgrade(t)?vs():Ut.play("deny"):_==="sell"?(i.sell(t),cn()):_==="mode"&&(i.cycleMode(t),Ut.play("click"),vs())}}),At.showRange(e.x,e.y,i.rangeOf(e),10215773)}function ys(){if(!Ae||!st||st.selected<0)return;let[i,t]=st.L.pads[st.selected],e=At.project(fe(i,t).setY(.3)),n=window.innerWidth,s=window.innerHeight;if(Ae.classList.contains("radial")){let r=_s(e.x,130,n-130),a=_s(e.y,140,s-140);if(Ae.style.left=r+"px",Ae.style.top=a+"px",bn){let o=a<s/2;bn.style.left=_s(r,115,n-115)+"px",bn.style.top=(o?a+136:a-136-bn.offsetHeight)+"px"}}else{let r=Ae.offsetHeight||240,a=e.y-r-40>60;Ae.style.left=_s(e.x,125,n-125)+"px",Ae.style.top=_s(a?e.y-r-40:e.y+40,60,s-r-10)+"px"}}function wh(i){if(!st||xe!=="playing")return;let t=st.sim;if(st.spellUnlocked(i)){if(t.spells[i].cd>0){Ut.play("deny");return}if(cn(),i==="empblast"){t.castEmpBlast();return}st.armed=st.armed===i?null:i,Ut.play("click"),st.armed?ei("Tap the battlefield to call down the meteor.",4):At.marker.visible=!1}}function Fy(){let i=dt("spells");i.innerHTML="";for(let[t,e]of Object.entries(ze)){if(!st.spellUnlocked(t))continue;let n=Qe("button","spell",`${e.icon}<span class="lbl">${e.name}</span><span class="cd"></span><span class="cdt"></span>`);n.id="spell-"+t,n.title=`${e.name} (${t==="airstrike"?"Q":"W"}): ${e.desc}`,n.onclick=s=>{s.stopPropagation(),wh(t)},i.appendChild(n)}}function Oy(){let i=st.sim.offerBoons();if(!i.length)return;cn(),st.armed=null,At.marker.visible=!1,ei(""),xe="boon";let t=dt("boonRow");t.innerHTML="",i.forEach((e,n)=>{let s=yn[e],r=s.gold?`${st.sim.boonGold()} gold arrives right now.`:s.desc,a=Qe("button","boon-card r"+s.rar,`<span class="r">${ia[s.rar].name}</span><span class="i">${s.icon}</span><b>${s.name}</b><span class="d">${r}</span><span class="k">${document.body.classList.contains("touch")?"":"Key "+(n+1)}</span>`);a.onclick=o=>{o.stopPropagation(),Bf(e,a)},t.appendChild(a)}),st.offer=i,st.offerAt=performance.now(),Sn("boon"),Ut.play("clear")}function Bf(i,t){if(!(xe!=="boon"||!st.offer||performance.now()-st.offerAt<350)){st.offer=null;for(let e of dt("boonRow").children)e.classList.add(e===t?"taken":"gone");Ut.play("upgrade"),setTimeout(()=>{pn("boon"),xe==="boon"&&(xe="playing",st.sim.takeBoon(i),st.boonCount=(st.boonCount||0)+1,kf(),dr(yn[i].name,yn[i].gold?"Gold for the crown":yn[i].desc),st.tutorial===3&&st.tutorialHint())},260)}}function kf(){dt("boonBar").innerHTML=Object.entries(st.sim.boons).map(([i,t])=>`<span class="r${yn[i].rar}" title="${yn[i].name}">${yn[i].icon}${t>1?`<i>${t}</i>`:""}</span>`).join("")}function Ul(){for(let i of["title","levels","research","settings","intro","pause","result","boon","gift"])pn(i)}function Ah(){st&&st.dispose();let i=Math.random()*1e9|0;st=new Ll(Ii(i,3+Math.floor(Math.random()*10)),!0)}function Eh(){Ul(),cn(),ei(""),pn("hud"),xe="title",(!st||!st.demo)&&Ah(),dt("playBtn").textContent=Rt.sector>1?`\u25B6 Continue \xB7 Realm ${Rt.sector}`:"\u25B6 Play",dt("titleStats").textContent=Rt.best>0?`Best: Realm ${Rt.best} \xB7 \u2B50 ${Rt.starTotal}`:"An endless siege. Every realm is a new battlefield.",Sn("title"),Ut.setMode("menu"),Xn.gameplayStop()}var zf=i=>`${da[i.biome].icon} ${da[i.biome].name}`,Rh=i=>`${Ji[i.mode].icon} ${Ji[i.mode].name}`;function By(i,t){let e=i.getContext("2d"),n=i.width/20,s=Ml[t.biome],r=c=>"#"+c.toString(16).padStart(6,"0"),a=`hsl(${s.grass[0]*360}, ${s.grass[1]*100}%, ${s.grass[2]*100}%)`;e.fillStyle=t.night?"#1d2a3c":a,e.fillRect(0,0,i.width,i.height),e.fillStyle=r(s.water[0]);for(let[c,h,d,u]of t.water)e.fillRect(c*n,h*n,d*n,u*n);e.strokeStyle=t.night?"#8a93a8":"#4b4f5e",e.lineWidth=n*.8,e.lineCap="square",e.lineJoin="miter";for(let c of t.paths)e.beginPath(),c.forEach(([h,d],u)=>(u?e.lineTo:e.moveTo).call(e,(h+.5)*n,(d+.5)*n)),e.stroke();e.fillStyle="#9aa1ab",e.strokeStyle="#facc15",e.lineWidth=1.5;for(let[c,h]of t.pads)e.fillRect((c+.15)*n,(h+.15)*n,n*.7,n*.7),e.strokeRect((c+.15)*n,(h+.15)*n,n*.7,n*.7);e.fillStyle="#e5484d";for(let c of t.paths){let[h,d]=c[0];e.beginPath(),e.arc((h+.5)*n,(d+.5)*n,n*.45,0,7),e.fill()}let[o,l]=t.paths[0][t.paths[0].length-1];e.fillStyle="#5f8f2f",e.strokeStyle="#facc15",e.lineWidth=2,e.fillRect((o+.05)*n,(l+.05)*n,n*.9,n*.9),e.strokeRect((o+.05)*n,(l+.05)*n,n*.9,n*.9)}function Il(){Ul(),cn(),ei(""),pn("hud"),(!st||!st.demo)&&Ah(),xe="levels";let i=Ii(Rt.seed,Rt.sector);dt("nextNum").textContent="Realm "+i.sector+(i.boss?" \xB7 Boss":""),dt("nextName").textContent=i.name,dt("nextTags").innerHTML=`<span class="chip">${zf(i)}</span><span class="chip">${Rh(i)}</span>${i.night&&i.mode!=="night"?'<span class="chip">\u{1F319} Night</span>':""}<span class="chip">\u{1F6A9} ${i.waves.length} waves</span>`,dt("nextDesc").textContent=i.desc;let t=dt("nextIcons");t.innerHTML="";let e=new Set;for(let n of i.waves)for(let s of n.split(","))e.add(s.trim().split("*")[0]);for(let n of Object.keys(Fe))e.has(n)&&(t.appendChild(Qe("img","",void 0)).src=Pi.enemy[n]);By(dt("minimap"),i),dt("bestSector").textContent=Rt.best,ky("rankName","rankBar","rankNext"),dt("road").innerHTML=[0,1,2,3,4,5].map(n=>{let s=Rt.sector+n,r=Ii(Rt.seed,s),a=s>1&&r.newTowers.length?"\u{1F5FC} "+Ye[r.newTowers[0]].short:r.newSpells.length&&s>1?ze[r.newSpells[0]].icon+" "+ze[r.newSpells[0]].name:r.boss?"\u{1F479} Boss":Ji[r.mode].icon+" "+Ji[r.mode].name;return`<div class="${n?"":"now"} ${r.boss?"boss":""}"><b>${s}</b>${a}</div>`}).join(""),Hf(),Sn("levels"),Ut.setMode("menu"),Xn.gameplayStop(),fa(Rt)&&Gf()}function ky(i,t,e){let n=Ki(Rt.xp);dt(i).textContent="\u{1F396}\uFE0F "+n.name,dt(t).style.width=Math.round(n.part*100)+"%",dt(e).textContent=n.next?`${n.next.name}: ${n.next.xp-Rt.xp} honour to go`:"Highest rank"}function Hf(){let i=Rt.best<1,t=yh(Rt),e=fa(Rt);dt("dailyText").textContent=i?"Opens after your first victory.":t?`Won today ${"\u2605".repeat(Rt.daily.best)}. A new map in ${ur()}.`:`One map for every player today. Win ${sa} scrolls.`,dt("dailyBtn").textContent=t?"Fight again":"Fight",dt("dailyBtn").classList.toggle("disabled",i),dt("dailyBtn").classList.toggle("primary",!i&&!t),dt("dailyCard").classList.toggle("hot",!i&&!t),dt("giftText").textContent=e?`${ci[Rt.gift.step%ci.length]} scroll${ci[Rt.gift.step%ci.length]>1?"s":""} waiting for you.`:i?"Opens after your first victory.":`Next gift in ${ur()}.`,dt("giftBtn").textContent=e?"Open":"Look",dt("giftBtn").classList.toggle("primary",e),dt("giftCard").classList.toggle("hot",e),dt("taskTime").textContent="new in "+ur(),dt("taskList").innerHTML=vh(Rt).map(n=>`<div class="task ${n.paid?"ok":""}"><span>${n.paid?"\u2714 ":""}${n.text}</span><span>${n.paid?"+1 \u{1F4DC}":n.got+"/"+n.n}</span><div class="xpbar"><i style="width:${Math.round(n.got/n.n*100)}%"></i></div></div>`).join("")}function Gf(){let i=fa(Rt),t=Rt.gift.step%ci.length;dt("giftRow").innerHTML=ci.map((e,n)=>`<div class="${n<t?"got":n===t&&i?"now":""}">Day ${n+1}<b>${n===6?"\u{1F451}":"\u{1F4DC}"}</b>${n<t?"\u2714":"+"+e}</div>`).join(""),dt("giftMsg").textContent=i?"Scrolls pay for studies at the Royal Academy. Missing a day never sends you back.":`Next gift in ${ur()}.`,dt("giftClaim").textContent=i?"Take it":"Close",Sn("gift")}function zy(){let i=vf(Rt);if(pn("gift"),!i){Ut.play("click");return}di(),Ut.play("victory"),xe==="levels"&&Hf(),ei(`+${i} scroll${i>1?"s":""}! Spend them at the Royal Academy.`,4)}function Mh(i){Ul(),xe="research",Vf=i,Dl(),Sn("research")}var Vf="title";function Dl(){let i=Ff();dt("rpoints").textContent=i.free;let t=dt("resGrid");t.innerHTML="";for(let n of na){let s=Rt.research[n.id]||0,r=n.costs.length,a=n.costs[s],o=Qe("div","res-card");o.innerHTML=`<h3>${n.name}</h3><p>${n.desc}</p><div class="row"><div class="pips">${n.costs.map((c,h)=>`<span class="pip ${h<s?"on":""}"></span>`).join("")}</div></div>`;let l=Qe("button","btn small"+(s<r&&i.free>=a?" primary":" disabled"),s>=r?"Maxed":`Study \xB7 ${a}\u{1F4DC}`);l.onclick=()=>{if(s>=r||i.free<a){Ut.play("deny");return}Rt.research[n.id]=s+1,di(),Ut.play("upgrade"),Dl()},o.querySelector(".row").appendChild(l),t.appendChild(o)}let e=dt("looks");e.innerHTML="";for(let n of yf(Rt)){let s=a=>"#"+a.toString(16).padStart(6,"0"),r=Qe("button","look"+(Rt.castle===n.id?" on":"")+(n.open?"":" shut"),`<i style="background:linear-gradient(135deg, ${s(n.a)} 55%, ${s(n.b)} 55%)"></i>${n.open?n.name:"\u{1F512} "+n.rank}`);r.onclick=()=>{if(!n.open){Ut.play("deny");return}Rt.castle=n.id,di(),Ut.play("click"),Dl()},e.appendChild(r)}}function Lf(i){Wf=i,pn(i);let t=Rt.settings,e=(n,s,r=100)=>{let a=dt(n),o=dt(n+"V");a.value=Math.round(t[s]*r),o.textContent=a.value,a.oninput=()=>{t[s]=a.value/r,o.textContent=a.value,Th(),s==="sfx"&&Ut.play("click"),s==="shake"&&qt.addTrauma(.4)},a.onchange=di};e("setMusic","music"),e("setSfx","sfx"),e("setShake","shake"),dt("setFlash").checked=t.reduceFlash,dt("setFlash").onchange=()=>{t.reduceFlash=dt("setFlash").checked,Th(),di()},Sn("settings")}var Wf="title";function Th(){let i=Rt.settings;Ut.setVolume("music",i.music),Ut.setVolume("sfx",i.sfx),qt.settings.shake=i.shake,qt.settings.reduceFlash=i.reduceFlash}function fr(i){qf(Ii(Rt.seed,i))}function Xf(){qf(Mf(Rt))}var Df=()=>st.L.daily?Xf():fr(st.sector);function qf(i){Ul(),cn(),ei(""),st&&st.dispose();let t=i.sector;st=new Ll(i);let e=dt("introList");e.innerHTML="";for(let n of i.newTowers)e.appendChild(Qe("div","intro-item",`<img alt="" src="${Pi.tower[n]}"><div><b>${Ye[n].name}<span class="tag">NEW TOWER</span></b><span class="muted">${Ye[n].desc}</span></div>`));for(let n of i.newSpells){let s=ze[n];e.appendChild(Qe("div","intro-item",`<div style="font-size:44px;width:64px;text-align:center">${s.icon}</div><div><b>${s.name}<span class="tag">NEW ABILITY</span></b><span class="muted">${s.desc}</span></div>`))}if(t>1)for(let n of i.intro)e.appendChild(Qe("div","intro-item",`<img alt="" src="${Pi.enemy[n]}"><div><b>${Fe[n].name}<span class="tag" style="background:#ff8a7a">ENEMY</span></b><span class="muted">${Fe[n].desc}</span></div>`));if(!e.children.length||Rt.best>=t){Ch();return}dt("introNum").textContent=`Realm ${t} \xB7 ${zf(i)} \xB7 ${Rh(i)}`,dt("introName").textContent=i.name,dt("introDesc").textContent=i.desc,xe="intro",Sn("intro"),Ut.setMode("menu")}function Ch(){pn("intro"),Sn("hud"),Fy(),st.hud={},st.speed=st.tutorial===0?1:Uf,dt("speedBtn").textContent=st.speed+"x",kf(),xe="playing",Ut.setMode("game"),Xn.gameplayStart(),Ih("level_started"),st.tutorial===0?st.tutorialHint():dr(st.L.daily?"Battle of the day":"Realm "+st.sector,st.L.daily?Rh(st.L):st.L.name)}function Ms(){xe==="playing"&&(cn(),xe="paused",Sn("pause"),Ut.setCombat(!1),Xn.gameplayStop())}function Yf(){pn("pause"),pn("settings"),xe="playing",(st.sim.queue.length||st.sim.enemies.length)&&Ut.setCombat(!0),Xn.gameplayStart()}function $f(){let i=st.sim,t=st.L,e=st.sector,n=!!t.daily;xe="result",cn(),ei(""),pn("boon"),Xn.gameplayStop();let s=i.over==="victory",r=s?zd(i.lives,i.maxLives):0,a=n?0:Rt.sectorStars[e]||0,o=!1,l=0,c=0;s&&n&&(c=Sf(Rt,r)),s&&!n&&(r>a&&(l=r-a,Rt.sectorStars[e]=r,Rt.starTotal+=l),e>Rt.best&&(Rt.best=e,o=e>1),e>=Rt.sector&&(Rt.sector=e+1),Rt.history=[{n:e,name:t.name,biome:t.biome,mode:t.mode,stars:Math.max(r,a)},...Rt.history.filter(M=>M.n!==e)].slice(0,12),e===1&&(Rt.tutorialDone=!0));let h=Ki(Rt.xp),d=xf(i,s,r,e),u=_f(Rt,d),f=i.stats,m=bf(Rt,{win:s?1:0,kill:f.kills,early:f.early,meteor:f.meteors,build:f.built,up:f.upgrades,perfect:f.perfect,boon:st.boonCount||0});di(),s&&Xn.happytime(),Ih(s?"level_completed":"level_failed"),dt("resultTitle").textContent=s?n?"Battle of the day won!":`Realm ${e} defended!`:"The castle has fallen";let _=dt("resultStars");_.innerHTML=s?[0,1,2].map(M=>`<span class="${M<r?"star-on":"star-off"}">\u2605</span>`).join(""):'<span class="show" style="transform:none">\u{1F4A5}</span>',s&&[0,1,2].forEach(M=>setTimeout(()=>{let w=_.children[M];w&&(w.classList.add("show"),M<r&&Ut.play("star"))},350+M*320));let p=s&&!n?Ii(Rt.seed,e+1):null,g=Math.max(1,i.totalWaves-i.wave+1);dt("resultMsg").textContent=p?p.newTowers.length?`Next realm unlocks the ${Ye[p.newTowers[0]].name}!`:`Next: ${p.name}, ${da[p.biome].name} \xB7 ${Ji[p.mode].name}${p.boss?" \xB7 Boss":""}`:s?`A new map waits in ${ur()}.`:g<=2?`So close! Only ${g===1?"the last wave":g+" waves"} left.`:`You held out until wave ${i.wave} of ${i.totalWaves}. You still earned honour.`;let y=[];for(let M of u)y.push(`<span class="up">\u{1F396}\uFE0F New rank: ${M.name}! +${M.scrolls} \u{1F4DC}${M.look?" and new castle colours":""}</span>`);o&&y.push('<span class="win">\u{1F3C6} Your furthest realm yet</span>'),l&&y.push(`<span class="win">+${l} \u{1F4DC} for stars</span>`),c&&y.push(`<span class="win">+${c} \u{1F4DC} for the battle of the day</span>`);for(let M of m.done)y.push(`<span class="win">\u2714 ${M.text}: +1 \u{1F4DC}</span>`);m.all&&y.push('<span class="up">All three tasks done: +2 \u{1F4DC}</span>'),dt("earned").innerHTML=y.join(""),dt("resBar").style.transition="none",dt("resBar").style.width=(u.length?0:Math.round(h.part*100))+"%",dt("resBar").offsetWidth,dt("resBar").style.transition="",dt("resRank").textContent="\u{1F396}\uFE0F "+Ki(Rt.xp).name,dt("resXp").textContent=`+${d} honour`,setTimeout(()=>{dt("resBar").style.width=Math.round(Ki(Rt.xp).part*100)+"%"},500),dt("resultStats").innerHTML=`<span>Raiders defeated</span><span>${f.kills}</span><span>Perfect waves</span><span>${f.perfect}/${i.totalWaves}</span><span>Lives left</span><span>${i.lives}/${i.maxLives}</span>`,dt("resNext").classList.toggle("hidden",!s||n),dt("resNext").textContent=`Realm ${e+1} \u25B6`,dt("resRetry").textContent=s?"\u21BB Replay":"\u21BB Retry",dt("resRetry").classList.toggle("primary",!s);let T=Ff().free;dt("resStudy").classList.toggle("hidden",T<1),dt("resStudy").textContent=`\u{1F4DC} Study (${T})`,pn("hud"),Sn("result")}var Sh=!1,Nl=!1,Zf=!1,Nf=!!(pe&&pe.preroll),_a=()=>Ut.setPaused(Nl||Zf||!!(pe&&pe.held)),Ih=i=>{pe&&pe.tell&&pe.tell(i)},ga=(i,t)=>{Tf(i,t),pe&&pe.progress&&pe.progress(i)};async function Pl(i){Sh||(Sh=!0,await Xn.midgameAd({onPause:()=>{Nl=!0,Ms(),_a()},onResume:()=>{Nl=!1,_a()}}),Sh=!1,i())}function Hy(){let i=()=>Rt.best===0&&!Rt.tutorialDone&&pe&&pe.preroll?fr(1):Il();if(!Nf)return i();Nf=!1,Pl(i)}function bh(i){Zf=i,i&&Ms(),_a()}var ui=new Map,mn=null,xa=null;function Gy(i){i.addEventListener("contextmenu",e=>e.preventDefault()),i.addEventListener("pointerdown",e=>{if(Ut.init(),i.setPointerCapture(e.pointerId),ui.set(e.pointerId,{x:e.clientX,y:e.clientY}),ui.size===1&&(mn={x:e.clientX,y:e.clientY,sx:e.clientX,sy:e.clientY,moved:!1}),ui.size===2){let[n,s]=[...ui.values()];xa={d:Math.hypot(n.x-s.x,n.y-s.y),zoom:At.zoom},mn=null}}),i.addEventListener("pointermove",e=>{if(ui.has(e.pointerId)&&ui.set(e.pointerId,{x:e.clientX,y:e.clientY}),xa&&ui.size===2){let[n,s]=[...ui.values()];At.zoom=_s(xa.zoom*Math.hypot(n.x-s.x,n.y-s.y)/xa.d,1,2.2),ys();return}if(mn){if(!mn.moved&&Math.hypot(e.clientX-mn.sx,e.clientY-mn.sy)>8&&(mn.moved=!0),mn.moved&&xe==="playing"){let n=2*(At.baseDist/At.zoom)*Math.tan(In.degToRad(At.camera.fov/2))/window.innerHeight;At.pan.x-=(e.clientX-mn.x)*n,At.pan.y-=(e.clientY-mn.y)*n/Math.sin(At.tilt),ys()}mn.x=e.clientX,mn.y=e.clientY}else if(st&&xe==="playing"&&st.armed==="airstrike"&&e.pointerType==="mouse"){let n=At.pick(e.clientX,e.clientY);if(n){At.marker.visible=!0;let s=fe(n.x,n.y);At.marker.position.set(s.x,.16,s.z),At.marker.scale.setScalar(ze.airstrike.radius*st.sim.mods.meteorR)}}});let t=e=>{ui.delete(e.pointerId),ui.size<2&&(xa=null),mn&&!mn.moved&&e.type==="pointerup"&&Vy(e.clientX,e.clientY),mn=null};i.addEventListener("pointerup",t),i.addEventListener("pointercancel",t),i.addEventListener("wheel",e=>{xe==="playing"&&(e.preventDefault(),At.zoom=_s(At.zoom*(e.deltaY>0?.9:1.1),1,2.2),ys())},{passive:!1})}function Vy(i,t){if(!st||xe!=="playing")return;let e=At.pick(i,t);if(st.armed==="airstrike"){e&&e.x>-.5&&e.y>-.5&&e.x<19.5&&e.y<10.5&&st.sim.castAirstrike(e.x,e.y)&&(st.armed=null,ei(""),st.tutorial===5&&(st.tutorial=6,st.tutorialHint()));return}if(!e){cn();return}let n=-1,s=.62;st.L.pads.forEach(([r,a],o)=>{let l=Math.max(Math.abs(r-e.x),Math.abs(a-e.y));l<s&&(s=l,n=o)}),n>=0&&n!==st.selected?Dy(n):cn()}function Wy(){window.addEventListener("keydown",i=>{if(Ut.init(),[" ","ArrowUp","ArrowDown","ArrowLeft","ArrowRight"].includes(i.key)&&i.preventDefault(),i.repeat)return;let t=i.key.toLowerCase();if(xe==="playing"){if(t==="escape"){st.armed?(st.armed=null,At.marker.visible=!1):st.selected>=0?cn():Ms();return}if(t==="p")return Ms();if(t===" ")return Jf();if(t==="f")return Kf();if(t==="q")return wh("airstrike");if(t==="w")return wh("empblast");if(st.selected>=0){let e=st.sim.towers[st.selected];if(!e&&t>="1"&&t<="5")return Of(st.selected,xs[+t-1]);if(e&&t==="u"){st.sim.upgrade(st.selected)?vs():Ut.play("deny");return}if(e&&t==="s"){st.sim.sell(st.selected),cn();return}if(e&&t==="t"){st.sim.cycleMode(st.selected),vs();return}}}else if(xe==="boon"&&t>="1"&&t<="3"){let e=st.offer&&st.offer[+t-1];e&&Bf(e,dt("boonRow").children[+t-1])}else xe==="paused"&&(t==="escape"||t==="p")?Ef("settings")?(pn("settings"),di(),Sn("pause")):Yf():xe==="intro"&&(t==="enter"||t===" ")&&Ch()})}function Jf(){if(!st||xe!=="playing")return;let i=st.sim;if(!i.canCallWave()){Ut.play("deny");return}let t=i.callWave();t>0&&(st.floatAt("+"+t+" early",At.gates[0].position.clone().setY(1),"big"),pa("goldStat"))}function Kf(){st.speed=st.speed===1?2:st.speed===2?3:1,Uf=st.speed,dt("speedBtn").textContent=st.speed+"x",Ut.play("click")}function Xy(){let i=(t,e)=>dt(t).addEventListener("click",n=>{n.stopPropagation(),Ut.init(),e()});i("playBtn",()=>{Ut.play("click"),Hy()}),i("deployBtn",()=>{Ut.play("click"),fr(Rt.sector)}),i("researchBtn",()=>{Ut.play("click"),Mh("title")}),i("settingsBtn",()=>{Ut.play("click"),Lf("title")}),i("levelsBack",()=>{Ut.play("click"),Eh()}),i("levelsResearch",()=>{Ut.play("click"),Mh("levels")}),i("resBack",()=>{Ut.play("click"),Vf==="levels"?Il():Eh()}),i("resReset",()=>{Rt.research={},di(),Ut.play("sell"),Dl()}),i("setBack",()=>{di(),Ut.play("click"),pn("settings"),Wf==="pause"?Sn("pause"):Sn("title")}),i("introGo",()=>{Ut.play("click"),Ch()}),i("pauseBtn",()=>{Ut.play("click"),Ms()}),i("resumeBtn",()=>{Ut.play("click"),Yf()}),i("restartBtn",()=>{Pl(Df)}),i("pauseSettings",()=>{Ut.play("click"),Lf("pause")}),i("quitBtn",()=>{Ut.play("click"),Il()}),i("speedBtn",Kf),i("waveBtn",Jf),i("resMenu",()=>{Ut.play("click"),Il()}),i("resStudy",()=>{Ut.play("click"),Mh("levels")}),i("dailyBtn",()=>{if(Rt.best<1){Ut.play("deny");return}Ut.play("click"),Xf()}),i("giftBtn",()=>{Ut.play("click"),Gf()}),i("giftClaim",zy),i("resRetry",()=>{Pl(Df)}),i("resNext",()=>{let t=st.sector+1;Pl(()=>fr(t))}),document.addEventListener("visibilitychange",()=>{pe?bh(document.hidden):document.hidden&&Ms()}),pe&&(window.addEventListener("blur",()=>bh(!0)),window.addEventListener("focus",()=>bh(!1))),window.addEventListener("resize",()=>ys())}async function qy(){matchMedia("(pointer: coarse)").matches&&document.body.classList.add("touch"),ga(5,"Summoning the royal court\u2026");let i=Xn.init();pe&&pe.first&&(await i,document.body.classList.remove("waiting")),pe&&"onHold"in pe&&(pe.onHold=e=>{e&&Ms(),_a()},_a()),At=new Sl(dt("scene")),qt=new bl(At.scene,At.camera),Cl=new Al(dt("overlay")),ga(15,"Raising the castle walls\u2026"),Pi=await Af(e=>ga(15+e*60)),ga(80,"Sounding the horns\u2026"),await i,Xn.loadingStart(),Object.assign(Rt,mh()),Th(),Gy(At.renderer.domElement),Wy(),Xy(),At.renderer.domElement.addEventListener("webglcontextlost",e=>e.preventDefault());let t=new Vr;t.connect(document),At.renderer.setAnimationLoop(e=>{if(t.update(e),Nl)return;let n=Math.min(t.getDelta(),.1);st&&st.update(n),qt.shakeOffset(n,At.shakeOffset),At.tick(n),At.watch(n),At.updateCamera(),At.render()}),ga(100,"Ready!"),Xn.loadingStop(),pn("loading"),Rt.best===0&&!Rt.tutorialDone&&!(pe&&pe.preroll)?(fr(1),dr("Tiny Bastion","Protect the castle!")):Eh(),requestAnimationFrame(()=>Ih("game_ready")),window.__tf={get game(){return st},fx:qt,world:At,save:Rt,startSector:fr,showResult:$f,generateSector:Ii}}qy();
/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */
