# all sound made here in numpy; writes audio_raw.wav (48 kHz stereo). Times follow SEQ.
import os,numpy as np, wave
HI=os.environ.get('VOICE')=='hi'  # VOICE=hi: the reflection speaks
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000;rng=np.random.default_rng(13);LEAD,GAP,GAP2,TITLE=1.0,32/24,14/24,(184 if HI else 101)/24
D=dict(s1=125,s2=62,s3=91,s4=182,s5=115,s6=115,s7=58,s8=120,s9=115,s10=131,s11=192);T={};p=LEAD
for k,n in D.items():
    if k=='s11':p+=GAP
    T[k]=p;p+=n/24
END=p;T['title']=p+GAP2;TOT=T['title']+TITLE;N=int(TOT*SR)
tt=lambda d:np.arange(int(d*SR))/SR
no=lambda d:rng.standard_normal(int(d*SR))
def bp(x,a,b,o=2):return sosfilt(butter(o,[a,b],'band',fs=SR,output='sos'),x)
def lp(x,f,o=2):return sosfilt(butter(o,f,'low',fs=SR,output='sos'),x)
def hp(x,f,o=2):return sosfilt(butter(o,f,'high',fs=SR,output='sos'),x)
dry=np.zeros((N,2));wet=np.zeros((N,2))
def put(at,s,g=1,pan=0,rv=.3):
    i=int(at*SR);s=s[:max(0,N-i)];L=np.cos((pan+1)*np.pi/4)*1.414;R=np.sin((pan+1)*np.pi/4)*1.414
    for c,k in((0,L),(1,R)):dry[i:i+len(s),c]+=g*k*s*(1-rv*.4);wet[i:i+len(s),c]+=g*k*s*rv
def env(*K):
    x=np.arange(N)/SR;return np.interp(x,[a for a,_ in K],[b for _,b in K])
def fade(s,a=.005,b=.05):
    n=len(s);u=np.ones(n);A=max(1,int(a*SR));B=max(1,int(b*SR));u[:A]*=np.linspace(0,1,A);u[-B:]*=np.linspace(1,0,B);return s*u
# ---- sounds
def footstep(h=1.):
    t=tt(.3);s=np.sin(2*np.pi*(78*t-40*t*t))*np.exp(-t*26)*.9+lp(no(.3),420)*np.exp(-t*30)*2.2+bp(no(.3),900,2600)*np.exp(-((t-.09)/.03)**2)*.10;return fade(s)*h
def creak(d=.7,f0=210):
    t=tt(d);f=f0*(1+.35*t/d+.05*np.sin(2*np.pi*5*t));ph=np.cumsum(f)/SR;pulses=np.maximum(0,np.sin(2*np.pi*ph))**14*(1+.5*np.sin(2*np.pi*31*t));s=bp(pulses,350,1700)+.4*bp(pulses,1900,3200);return fade(s*np.sin(np.pi*t/d)**1.4,.02,.1)
def tick(hi):
    t=tt(.12);f=1750 if hi else 1350;return (np.sin(2*np.pi*f*t)*np.exp(-t*95)+.5*np.sin(2*np.pi*310*t)*np.exp(-t*60)+.5*no(.12)*np.exp(-t*420))
def knock(h=1.):
    t=tt(.5);s=sum(a*np.sin(2*np.pi*f*t+q)*np.exp(-t*k) for f,a,k,q in((172,1.,24,0),(415,.7,30,1),(930,.45,42,2),(2280,.28,60,0),(3650,.12,75,1)));return (s+.7*bp(no(.5),700,4000)*np.exp(-t*160))*h
def pound():
    t=tt(.6);return lp(np.sin(2*np.pi*(95*t-22*t*t))*np.exp(-t*13)+.8*no(.6)*np.exp(-t*38),420)*1.3
def buzz(d):
    t=tt(d);g=(rng.random(int(d*24)+1)>.4).astype(float);m=np.repeat(g,SR//24)[:len(t)];s=(np.sign(np.sin(2*np.pi*100*t))*.25+bp(no(d),2500,7000)*.5)*m;return fade(hp(s,300),.002,.02)
def pop():
    t=tt(.9);return np.exp(-t*60)*no(.9)*.8+np.sin(2*np.pi*(240*t*np.exp(-t*1.5)))*np.exp(-t*6)*.4+sum(np.sin(2*np.pi*f*t)*np.exp(-t*9) for f in(3120,4170,5230))*.05
def click():
    t=tt(.08);return no(.08)*np.exp(-t*330)*.8+np.sin(2*np.pi*2100*t)*np.exp(-t*120)*.4
def breath(d,inn=True,shake=0):
    t=tt(d);u=t/d;x=no(d);s=bp(x,700 if inn else 450,2300 if inn else 1500)+.4*bp(x,2800,5200)*(1 if inn else .4);e=np.sin(np.pi*u**(1.4 if inn else .6))**1.3;return s*e*(1+shake*np.sin(2*np.pi*8.5*t))
def heart(h=1.):
    s=np.zeros(int(.7*SR))
    for a,g,f in((0,1,50),(.24,.65,58)):
        t=tt(.32);i=int(a*SR);s[i:i+len(t)]+=g*np.sin(2*np.pi*(f*t-22*t*t))*np.exp(-t*15)*np.minimum(1,t/.006)
    return lp(.6*s+.75*np.tanh(4*s),700)*h
def thunder(d,crack=0.):
    t=tt(d);r=lp(no(d),110,2)*4.5;m=np.zeros(len(t))
    for a in np.r_[.05,np.sort(rng.random(7)*d*.55)]:m+=(t>a)*np.exp(-np.maximum(0,t-a)*2.6)*(.5+.5*rng.random())
    s=r*m*np.exp(-t*1.0)
    if crack:s+=crack*(hp(no(d),500)*np.exp(-t*13)+bp(no(d),180,1500)*np.exp(-t*4.5)*1.4)
    return fade(s,.004,.5)
def box(f,d=2.6,wow=.004):
    t=tt(d);w=1+wow*np.sin(2*np.pi*1.1*t+rng.random()*6);ph=2*np.pi*np.cumsum(f*w)/SR;return fade(np.sin(ph)*np.exp(-t*1.9)+.45*np.sin(ph*3.01)*np.exp(-t*5)+.2*np.sin(ph*5.4)*np.exp(-t*11)+.05*no(d)*np.exp(-t*300),.001,.2)
def strings(fs,d,a,b,vib=5.4):
    t=tt(d);s=0
    for f in fs:
        for k in range(3):s=s+sum(np.sin(2*np.pi*f*(1+.003*(k-1))*h*t+.12*h*np.sin(2*np.pi*vib*t+k)+rng.random()*6)/h**1.25 for h in range(1,9))
    return fade(s/len(fs)/3,a,b)
hz=lambda m:440*2**((m-69)/12)
# ---- beds
x=np.arange(N)/SR
rainE=env((0,0),(1.2,1),(T['s5'],.8),(T['s6'],.5),(T['s8'],.35),(T['s9']+.8,.35),(T['s10']+4.2,.25),(T['s10']+4.7,.08),(T['s10']+5.0,1.2),(T['s11']-.9,.0),(T['s11'],.0),(T['s11']+1,.55),(END,.5),(END+.05,.0),(TOT,0))
for c in(0,1):
    r=bp(no(TOT+.01)[:N],900,6500)*.05+bp(no(TOT+.01)[:N],250,900)*.045;dr=np.zeros(N);ii=rng.integers(0,N-900,int(TOT*42));t=tt(.015)
    for i in ii:dr[i:i+len(t)]+=np.sin(2*np.pi*rng.uniform(900,2900)*t)*np.exp(-t*380)*rng.random()**3*.16
    w=bp(no(TOT+.01)[:N],180,420)*(.4+.6*np.sin(2*np.pi*x/7.3+c)**2)*.12
    dry[:,c]+=(r+dr+w)*rainE*1.15;wet[:,c]+=(dr+w)*rainE*.3
ts=T['s4']+3.36
dE=env((0,0),(2,.35),(ts-.2,.4),(ts+.1,.12),(ts+2.2,.8),(T['s5'],.35),(T['s6'],.6),(T['s6']+2.8,.65),(T['s7'],.95),(T['s8'],.55),(T['s8']+2.5,1.0),(T['s9'],1.1),(T['s9']+.8,.0),(T['s9']+2.3,.12),(T['s9']+4.7,.6),(T['s10']+3,.95),(T['s10']+4.3,1.2),(T['s10']+4.42,0),(T['s11'],0),(T['s11']+1.4,.3),(T['s11']+5,.6),(END,.75),(END+.4,.55),(TOT-.3,0))
for c in(0,1):
    s=sum(a*np.sin(2*np.pi*f*x+c*.7+1.5*np.sin(2*np.pi*x*.07+f)) for f,a in((36.7,1.),(38.9,.55),(55.2,.5),(73.6,.4),(77.8,.28),(110.5,.13),(116.4,.10)))
    dry[:,c]+=(s*.10+lp(no(TOT+.01)[:N],140)*.35)*dE*.72
# ---- clock: stops dead when the reflection stops
k=0;a=.55
while a<ts-.05:put(a,tick(k%2),.20 if a<T['s2'] else .22,.35,.35);a+=1;k+=1
a=T['s11']+.5
while a<T['s11']+6.3:put(a,tick(k%2),.18,-.4,.35);a+=1;k+=1
# ---- steps
def steps(s,t0,t1,g,pan=0,rv=.4,off=0):
    n=0
    while True:
        a=n*.56+off;n+=1
        if a>t1:break
        if a>=t0:put(T[s]+a,footstep(rng.uniform(.85,1.1)),g,pan+(.08 if n%2 else -.08),rv)
        if a>t1-.0:break
steps('s1',0,5.1,.16,0,.7);steps('s2',0,2.5,.55,0,.25);steps('s3',0,3.7,.32,0,.35);steps('s4',0,4.2,.34,-.25,.35);steps('s4',4.3,5.4,.17,-.7,.6)
put(T['s1']+2.1,creak(.8,190),.10,-.3,.8);put(T['s2']+1.05,creak(.6,240),.30,.1,.4);put(T['s3']+.75,creak(1.0,150),.20,-.7,.8);put(T['s4']+5.7,creak(.9,165),.16,.4,.7)
# ---- light
for s,a,d,g in(('s1',3.1,.5,.10),('s3',2.7,.45,.22),('s4',3.36+1.75,.3,.22),('s8',1.7,.3,.22),('s8',2.45,.17,.26),('s9',.35,.45,.32),('s11',6.9,.35,.22)):put(T[s]+a,buzz(d),g,.1,.3)
put(T['s9']+.78,pop(),.6,0,.5)
for a,g in((2.33,.45),(2.73,.5)):put(T['s9']+a,click(),g,.2,.25)
put(T['s1']+2.0,thunder(4.5),.42,.2,.5)
# ---- the reflection stops: one low bowed note
put(ts+.9,strings([hz(38),hz(44)],3.6,2.2,.35),.16,.2,.6)
# ---- knuckles on glass
for a,g in((1.13,.42),(1.33,.36),(2.38,.5),(2.56,.44),(2.80,.56)):put(T['s5']+a,knock(),g,.55,.45)
put(T['s5']+1.42,breath(.38),.55,-.1,.15);put(T['s5']+3.3,breath(1.1,False,.35),.28,-.1,.15)
# ---- fear: breath and heart
put(T['s6']+.3,breath(.9,True,.2),.25,.3,.15);put(T['s6']+1.5,breath(1.1,False,.3),.22,.3,.15);put(T['s6']+3.2,strings([hz(74),hz(75)],3.0,2.3,.3),.05,-.3,.7)
put(T['s7']+1.30,breath(.45),.8,0,.12)
a=T['s6']+2.9;gap=1.0
while a<T['s10']+4.2:
    if not T['s8']+2.4<a<T['s8']+3.0 and not T['s9']+.6<a<T['s9']+1.5:put(a,heart(),float(np.interp(a,[T['s6']+3,T['s7']+1.3,T['s9'],T['s10'],T['s10']+4],[.25,.55,.42,.5,.85])),0,.1)
    gap=float(np.interp(a,[T['s6'],T['s7']+1.3,T['s10'],T['s10']+4],[1.05,.80,.74,.50]));a+=gap
# ---- the grin: air sucked backwards into the black, then a sick low chord
r=(no(1.0)*np.exp(-tt(1.0)*5))[::-1];put(T['s8']+1.60,fade(bp(r,300,3000),.05,.008),.5,0,.5)
put(T['s8']+2.62,strings([hz(33),hz(39),hz(45)],2.5,.05,.7),.34,0,.6);put(T['s8']+2.62,heart(1.2),.8,0,.3)
for i,m in enumerate((81,80,76)):put(T['s8']+3.3+.5*i,box(hz(m)*.985),.10,.35,.8)
# ---- dark
put(T['s9']+.95,breath(.5,True,.4),.5,.4,.12);put(T['s9']+1.55,breath(.7,False,.5),.38,.4,.12);put(T['s9']+3.3,breath(.6,True,.5),.42,.4,.12);put(T['s9']+4.1,breath(.8,False,.5),.32,.4,.12)
put(T['s9']+4.35,creak(1.1,120),.22,-.8,.7)
for a,i,d in((.25,1,.55),(.95,0,.7),(1.8,1,.5),(2.4,0,.6)):put(T['s10']+a,breath(d,bool(i),.5),.34,-.35,.1)
b=breath(1.7,False,.12);put(T['s10']+2.7,bp(b,120,800)*2.2,.60,.65,.35)            # not his
for i in range(4):put(T['s10']+3.12+.16*i,bp(no(.12),300,1500)*np.hanning(int(.12*SR)),.22,.45,.1)
put(T['s10']+2.4,strings([hz(50),hz(51),hz(56),hz(57)],2.02,1.9,.02),.20,0,.4)
# ---- the one stinger: everything stops for half a second, then
c=T['s10']+5.0;t=tt(.46)
u=tt(1.9);scr=sum(np.sin(2*np.pi*np.cumsum(f*(1-.10*u+.012*np.sin(2*np.pi*(9+k)*u)))/SR*1.0+k) for k,f in enumerate((587,622,659,880,932,1244,1319)))*np.exp(-u*3.4)*np.minimum(1,u/.004)
put(c,scr,.27,0,.5);put(c,thunder(3.4,1.2),.62,0,.35);v=tt(1.6);put(c,np.sin(2*np.pi*(62*v-9*v*v))*np.exp(-v*3),.75,0,.2)
# ---- morning-calm and wrong: the music box plays while he bangs on the inside
mot=[(0,69),(.5,72),(1.0,76),(1.5,75),(2.5,72),(3.0,69),(3.5,68),(4.5,69),(5.0,72),(5.6,75)]
for a,m in mot:put(T['s11']+.4+a,box(hz(m)*(1-.004*a)),.17,.15,.6);
for a,m in((0,45),(2.5,44),(4.5,45)):put(T['s11']+.4+a,box(hz(m+12)),.10,-.2,.6)
for a in(2.6,3.5,4.9,5.35,5.8,6.2,6.6):put(T['s11']+a-.02,pound(),.62 if a<4 else .85,-.15,.25)
steps('s11',4.5,7.3,.30,.35,.45,off=.05)
put(T['s11']+6.35,pop(),.40,-.5,.6);put(T['s11']+7.2,pop(),.55,0,.6)
v=tt(3.2);put(END-.02,np.sin(2*np.pi*(46*v-3*v*v))*np.exp(-v*1.5),.7,0,.3)
# opening motif, sparse, far away
for a,m in((1.6,69),(2.3,72),(3.0,76),(3.9,75)):put(T['s1']+a-.6,box(hz(m)),.055,-.3,1.)
# title: silence, then three knocks from inside the screen
for a,g in((1.55,.40),(1.77,.40),(2.15,.62))+(((7.0,.8),) if HI else ()):put(T['title']+a,knock(),g,0,.35)
# ---- room
t=tt(2.6);ir=np.stack([lp(rng.standard_normal(len(t)),4200)*np.exp(-t*2.7)*np.minimum(1,t/.012) for _ in(0,1)],1);ir/=np.sqrt((ir**2).sum(0))
rev=np.stack([fftconvolve(wet[:,c],ir[:,c])[:N] for c in(0,1)],1);H=T['s10']+5.0;hush=env((0,1),(T['s8'],.9),(H-1.5,.72),(H-.62,.72),(H-.5,.06),(H-.004,.06),(H,1.45),(H+2.2,1.2),(T['s11'],1),(TOT-.25,1),(TOT,0))[:,None]
mix=hp((dry+rev*.9).T,34).T;mix=mix-.42*lp(mix.T,95,1).T;mix=mix*hush;mix=np.tanh(mix*1.1/np.percentile(abs(mix),99.93)*.9);mix*=.9/abs(mix).max()
# ---- the voice: (cut from, to, film time, pan, room)
VO=[(0,1.24,1.9,-.05,.35),(1.69,3.98,3.4,-.05,.35),(4.86,6.24,8.95,.1,.25),(6.92,8.36,10.5,.1,.25),(8.80,9.85,12.72,.2,.25),(10.56,11.76,13.92,.2,.25),(12.58,13.80,15.42,.2,.25),(14.50,15.62,16.78,.2,.25),(16.26,17.26,18.25,.2,.2),(17.81,18.32,19.6,.2,.2),(18.92,19.84,26.75,-.1,.2),(20.43,22.15,27.95,-.1,.2),(22.62,23.50,35.55,0,.12),(24.06,24.99,43.95,.45,.06),(25.37,26.03,49.45,-.1,.12),(26.32,27.03,50.2,-.1,.12),(27.56,28.25,51.45,-.1,.12),(28.64,30.10,60.35,0,.2),(30.71,31.25,61.95,0,.2),(31.56,32.70,62.6,0,.2)]
if HI:
    from scipy.signal import resample_poly
    w=wave.open('voice_hi.wav');v=np.frombuffer(w.readframes(w.getnframes()),'<i2')/32768;v=resample_poly(v,2,1);v=hp(v,85);v=v+.25*bp(v,2500,6500)
    vd=np.zeros((N,2));vw=np.zeros((N,2));gate=np.zeros(N)
    for a,b,at,pan,room in VO:
        s=fade(v[int(a*SR):int(b*SR)].copy(),.015,.05);act=abs(s)>.04*abs(s).max();s*=.135/np.sqrt((s[act]**2).mean());s=np.tanh(s*1.5)/1.5;i=int(at*SR);L=np.cos((pan+1)*np.pi/4)*1.414;R=np.sin((pan+1)*np.pi/4)*1.414
        for c,k in((0,L),(1,R)):vd[i:i+len(s),c]+=s*k;vw[i:i+len(s),c]+=s*k*room
        hard=(35<at<52);gate[i:i+len(s)]=1.36 if hard else 1;m=1.3 if hard else 1;vd[i:i+len(s)]*=m;vw[i:i+len(s)]*=m
    g=np.convolve(gate,np.hanning(int(.36*SR)),'same');g=np.clip(g/np.hanning(int(.36*SR)).sum()*1.0,0,1.36)
    bed=mix*(1-.55*g[:,None]);vrev=np.stack([fftconvolve(vw[:,c],ir[:,c])[:N] for c in(0,1)],1);vo=vd+vrev
    act=gate>0;print('voice over bed dB:',[round(20*np.log10(np.sqrt((vd[int(at*SR):int((at+b-a)*SR)]**2).mean()/(bed[int(at*SR):int((at+b-a)*SR)]**2).mean())),1) for a,b,at,_,_ in VO]);mix=bed+vo;mix*=min(1,.97/abs(mix).max())
if __name__=='__main__':
    w=wave.open('audio_raw.wav','wb');w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes((mix*32767).astype('<i2').tobytes());w.close();print({k:round(v,2) for k,v in T.items()},round(TOT,2))
    for a in range(int(TOT)):print(a,round(20*np.log10(1e-6+np.sqrt((mix[a*SR:(a+1)*SR]**2).mean())),1),end=' | ')
