#!/usr/bin/env python3
"""Synthesises every sound and the music for Zombie Express. Nothing is sampled: run it again to rebuild audio/."""
import numpy as np, wave, os
R=32000; rng=np.random.default_rng(7); OUT=os.path.join(os.path.dirname(__file__),'..','audio')
def T(s): return np.arange(int(R*s))/R
def noise(s): return rng.uniform(-1,1,int(R*s))
def band(x,lo,hi,soft=.25):
    f=np.fft.rfftfreq(len(x),1/R)+1e-6; l=np.log2(f)
    g=1/(1+np.exp(-(l-np.log2(max(lo,1)))/soft))/(1+np.exp((l-np.log2(hi))/soft))
    return np.fft.irfft(np.fft.rfft(x)*g,len(x))
def env(n,a,d,p=1.): t=np.arange(n)/R; return np.minimum(1,t/max(a,1e-4))*np.exp(-np.maximum(0,t-a)/d)**p
def N(x): return x/max(1e-6,np.abs(x).max())
def room(x,s=.5,mix=.25,hi=4000):
    ir=band(noise(s),150,hi)*np.exp(-T(s)/(s/5)); n=len(x)+len(ir); y=np.fft.irfft(np.fft.rfft(x,n)*np.fft.rfft(ir,n),n)
    o=np.zeros(n); o[:len(x)]=x; return N(o)+N(y)*mix
def loopfold(x,n):   # wrap the tail round to the start so loops are seamless
    y=x[:n].copy(); r=x[n:]
    while len(r): k=min(n,len(r)); y[:k]+=r[:k]; r=r[k:]
    return y
def save(name,x,g=.9,loop=False):
    x=np.tanh(N(x)*1.15)/np.tanh(1.15)*g
    if not loop: k=min(len(x),int(.01*R)); x[-k:]*=np.linspace(1,0,k)
    w=wave.open(f'{OUT}/{name}.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32000).astype('<i2').tobytes()); w.close()
def sweep(f0,f1,s,p=1.): t=T(s); f=f0*(f1/f0)**((t/s)**p); return np.sin(2*np.pi*np.cumsum(f)/R)
def gun(body,crack,s,low,bright):
    n=int(R*s); b=band(noise(s),80,bright)*env(n,.0005,body); c=band(noise(s),1800,11000)*env(n,.0003,crack); th=sweep(low*2.4,low*.6,s,.4)*env(n,.001,body*1.6)
    return room(np.tanh((N(b)*1.1+N(c)*.8+th*1.2)*2.2),.6,.22)
def blast(i,boom,crack,ring,s,low,hi,far):
    # crack of the round, body of the charge, the action cycling, and the report rolling back off the buildings
    global rng; rng=np.random.default_rng(100+i); n=int(R*s); nz=noise(s); j=1+.06*(i%3-1)
    x=N(band(nz,1400,12000))*env(n,.0002,crack)*1.1+N(band(noise(s),140,hi*j))*env(n,.0006,boom)*1.2+sweep(low*3.2*j,low*.55,s,.3)*env(n,.0008,boom*2.2)*1.5
    x=np.tanh(x*3.0); m=np.zeros(n); k=int(R*.035); c=sum(np.sin(2*np.pi*f*j*T(.1))*env(int(R*.1),.0004,d) for f,d in((2150,.012),(3470,.008),(1120,.016)))+N(band(noise(.1),2500,9000))*env(int(R*.1),.0004,.006); m[k:k+len(c)]+=c*ring
    x=x+m; y=np.zeros(n+int(R*.9)); y[:n]+=x
    for d,g,c_ in((.083,.20,2600),(.151,.15,1700),(.262,.11,1100),(.41,.07,800)): q=int(R*d*j); e=band(x,80,c_); y[q:q+n]+=e*g*far
    return room(y,.9,.16*far,2600)
def click(t0,f,s,total): 
    x=np.zeros(int(R*total)); k=int(R*t0); m=band(noise(s),f*.6,f*2)*env(int(R*s),.0005,s/6); x[k:k+len(m)]+=N(m); return x
def growl(f,s,rough,formants,bend=.8):
    t=T(s); jit=band(noise(s),1,18); fr=f*(1+.18*N(jit))*(1+(bend-1)*t/s); ph=2*np.pi*np.cumsum(fr)/R
    src=2*((ph/(2*np.pi))%1)-1; src=src*(1+rough*N(band(noise(s),20,70)))+.35*noise(s)
    y=sum(N(band(src,a*.8,a*1.25,.12))*g for a,g in formants); return room(N(y)*np.sin(np.pi*np.clip(t/s,0,1))**.6,.4,.18)
save('turret',gun(.06,.01,.36,60,4200))
for i in range(3): save(f'ar{i}',blast(i,.05,.014,.16,.34,72,4600,1.)); save(f'shotgun{i}',blast(i+3,.12,.022,.10,.6,46,3300,1.5)); save(f'pistol{i}',blast(i+6,.055,.013,.20,.3,88,5600,.9),.85)
rng=np.random.default_rng(7)
save('casing',sum(np.roll(sum(np.sin(2*np.pi*f*T(.6))*g for f,g in((4200,1),(6900,.6),(9100,.3)))*env(int(R*.6),.0003,.018),int(R*d))*k for d,k in((.22,1),(.31,.6),(.37,.35))),.35)
t=T(.5); save('ricochet',(np.sin(2*np.pi*np.cumsum(3400-4200*t+500*np.sin(60*t))/R)*env(len(t),.001,.09)+N(band(noise(.5),2500,9000))*env(len(t),.0003,.012)+sum(np.sin(2*np.pi*f*t) for f in(820,1430,2210))*env(len(t),.0005,.04)*.4),.6)
save('thud',N(band(noise(.25),150,2200))*env(int(R*.25),.0005,.025)+N(band(noise(.25),2000,7000))*env(int(R*.25),.02,.03)*.3,.6)
n=int(R*.2); save('step_hard',sweep(190,70,.2)*env(n,.001,.02)+N(band(noise(.2),700,4200))*env(n,.002,.018)*.7,.45)
n=int(R*.5); save('land',sweep(130,45,.5)*env(n,.001,.06)*1.3+N(band(noise(.5),200,3800))*env(n,.002,.05)+N(band(noise(.5),900,5000))*env(n,.08,.06)*.4,.8)
s=.9; save('heart',sum(np.roll(sweep(78,40,s,.5)*env(int(R*s),.004,.06),int(R*d))*g for d,g in((0,1),(.2,.75))),.9)
s=2.6; t=T(s); save('steam',N(band(noise(s),900,9000))*np.minimum(1,t/.03)*(np.exp(-t/.35)+.45*np.exp(-t/1.0))+N(band(noise(s),120,900))*np.exp(-t/.25)*.6,.75)
s=.42; n=int(R*s); save('chuff',room(N(band(noise(s),110,1700))*env(n,.012,.075)+N(band(noise(s),1800,6000))*env(n,.01,.05)*.35+sweep(95,50,s)*env(n,.005,.07)*.7,.4,.2),.8)
s=.5; t=T(s); save('radio',N(band(noise(s),900,3200))*(np.exp(-((t-.05)/.04)**2)+.35*np.exp(-((t-.2)/.12)**2))+.4*np.sin(2*np.pi*1180*t)*(t>.05)*(t<.1),.4)
s=3.2; t=T(s); H=sum(np.pad(growl(rng.uniform(58,130),rng.uniform(1.2,2.0),1.,[(rng.uniform(280,560),1),(rng.uniform(700,1300),.6),(2300,.15)],rng.uniform(.6,1.3)),(int(R*rng.uniform(0,.9)),int(R*s)))[:int(R*s)]*rng.uniform(.4,1) for _ in range(11)); save('horde',room(band(H,90,2600)*np.sin(np.pi*t/s)**.5,1.8,.6,1800),.85)
save('reload',click(.02,1800,.07,.9)+click(.1,900,.09,.9)*.8+click(.55,1400,.08,.9)+click(.74,2600,.07,.9)*1.1,.6); save('dry',click(0,3000,.06,.1),.4)
n=int(R*.16); save('step',band(noise(.16),200,2600)*env(n,.004,.03)+sweep(110,60,.16)*env(n,.002,.025),.45)
n=int(R*.3); save('swing',band(noise(.3),500,2800)*np.sin(np.pi*T(.3)/.3)**3,.5)
n=int(R*.22); save('hit',band(noise(.22),120,1500)*env(n,.001,.035)+sweep(170,60,.22)*env(n,.001,.05),.7); save('crit',band(noise(.22),500,6000)*env(n,.0005,.03)+sweep(900,240,.22)*env(n,.001,.03)*.7+sweep(170,50,.22)*env(n,.001,.06),.8)
save('hurt',growl(150,.35,.4,[(500,1),(1100,.6),(2400,.2)],.7),.8)
save('growl1',growl(82,1.3,.8,[(380,1),(850,.6),(2100,.15)])); save('growl2',growl(46,1.6,1.,[(240,1),(600,.6),(1500,.12)],.7)); save('growl3',growl(105,1.,.9,[(520,1),(1250,.6),(2700,.2)],1.2)); save('zdeath',growl(120,1.1,.9,[(480,1),(1000,.6),(2300,.2)],.45))
s=1.7; t=T(s); f=620+520*np.sin(np.pi*t/s)**.7+60*np.sin(2*np.pi*23*t); ph=2*np.pi*np.cumsum(f)/R
save('scream',room((np.sin(ph)+.6*np.sin(2.01*ph)+.45*np.sin(3.03*ph)+.35*band(noise(s),900,5000))*np.sin(np.pi*t/s)**.4*(1+.4*np.sign(np.sin(2*np.pi*37*t))),.9,.4),.8)
s=1.6; n=int(R*s); save('explode',room(np.tanh((N(band(noise(s),30,900))*env(n,.002,.28)+N(band(noise(s),900,7000))*env(n,.001,.05)+sweep(90,24,s,.5)*env(n,.002,.4)*1.3)*2.5),1.1,.35))
s=.6; n=int(R*s); save('slam',room(np.tanh((N(band(noise(s),40,700))*env(n,.001,.09)+sweep(95,32,s,.5)*env(n,.001,.16)*1.4)*2),.5,.25))
s=.4; n=int(R*s); save('spit',band(noise(s),500,3400)*env(n,.03,.08)+sweep(420,160,s)*env(n,.01,.06)*.5,.6)
s=.8; n=int(R*s); bub=sum(np.roll(sweep(300+i*90,700+i*120,s)*env(n,.005,.04),int(R*(.05+i*.055)))for i in range(8)); save('splash',N(band(noise(s),300,4200))*env(n,.004,.14)+N(bub)*.5,.7)
def tones(fs,step,d,s,g=.6):
    x=np.zeros(int(R*s))
    for i,f in enumerate(fs):
        k=int(R*i*step); t=np.arange(len(x)-k)/R; x[k:]+=(np.sin(2*np.pi*f*t)+.3*np.sin(4*np.pi*f*t)+.12*np.sin(6.02*np.pi*f*t))*np.exp(-t/d)*np.minimum(1,t/.004)
    return x
save('clear',room(tones([196,294,392],.10,.6,1.4)+sweep(60,30,1.4)*env(int(R*1.4),.002,.3)*.7,1.2,.4),.6)
save('pickup',tones([880,1318],.06,.09,.4),.45); save('objective',room(tones([392,523,659],.12,.4,1.2),.8,.3),.6); save('levelup',room(tones([392,523,659,784,1046],.09,.5,1.6),.9,.35),.65); save('click',click(0,2200,.05,.07)+click(.0,700,.05,.07),.4); save('victory',room(tones([262,330,392,523,659,784],.16,.9,2.6),1.2,.4),.7)
save('defeat',room(tones([311,294,262,196],.35,.9,2.6),1.4,.45),.7); save('medkit',band(noise(.7),900,5000)*env(int(R*.7),.02,.08)*.6+tones([523,784],.22,.25,.7)*.5,.6); save('dodge',band(noise(.35),250,1800)*np.sin(np.pi*T(.35)/.35)**2,.5)
s=1.3; save('fuel',N(band(noise(s),250,1500))*(1+.8*np.sin(2*np.pi*6.5*T(s)+2*np.sin(9*T(s))))*np.sin(np.pi*T(s)/s)**.5+sum(np.roll(sweep(180+30*i,420,.0+s)*env(int(R*s),.01,.05),int(R*.14*i))for i in range(7))*.35,.6)
save('search',sum(click(.05+i*.13,[700,1500,500,1900,900][i],.1,.8)*(.6+.1*i) for i in range(5)),.5)
save('repair',room(sum(sum(np.roll(np.sin(2*np.pi*f*T(1.1))*env(int(R*1.1),.0005,.07),int(R*k))*g for f,g in((1240,1),(2310,.6),(3590,.4),(5200,.2))) for k in(0,.28,.56)),.5,.2),.6)
s=2.4; t=T(s); e=np.minimum(1,t/.12)*np.minimum(1,(s-t)/.5); x=sum(g*np.sin(2*np.pi*f*(1+.004*np.sin(2*np.pi*5*t))*t) for f,g in((311,1),(370,.9),(466,.8),(622,.5),(740,.4),(932,.3))); save('horn',room((x+N(band(noise(s),1500,6000))*.5)*e,1.6,.5),.8)
s=2.2; t=T(s); save('brake',(N(band(noise(s),2200,5200,.08))*.5+np.sin(2*np.pi*(2750-160*t)*t)*.25+N(band(noise(s),600,7000))*np.exp(-np.maximum(0,t-.8)/.5)*.6)*np.minimum(1,t/.2)*np.minimum(1,(s-t)/.8),.5)
# loops
s=2.0; n=int(R*s); x=np.zeros(n*2)
for i in range(8):
    k=int(n*i/8); m=int(R*.35); h=N(band(noise(.35),70,1500 if i%4 else 2100))*env(m,.02,.07)*(1.2 if i%4==0 else .85); x[k:k+m]+=h
    c=N(band(noise(.06),900,3500))*env(int(R*.06),.001,.012)*.25; j=k+int(R*.12); x[j:j+len(c)]+=c
save('engine',loopfold(x,n)+.12*np.tile(N(band(noise(1),40,180)),2),.8,True)
s=8; n=int(R*s); w=band(noise(s),120,900)*(1+.6*np.sin(2*np.pi*T(s)/s)+.3*np.sin(2*np.pi*3*T(s)/s)); b=np.zeros(n)
for i in range(9):
    k=int(rng.uniform(0,s-.5)*R); f=rng.uniform(2400,4200); y=sweep(f,f*rng.uniform(.8,1.3),.12)*np.sin(np.pi*T(.12)/.12)**2; 
    for j in range(rng.integers(1,4)): q=k+int(j*.15*R); b[q:q+len(y)]+=y[:max(0,n-q)]
save('wind',N(w)+b*.05,.6,True)
# music: D minor, 84 bpm, 8 bars; calm bed and a combat layer that line up sample for sample
bt=60/84; bar=4*bt; n=int(R*bar*8); pad=n+int(R*4); f=lambda m:440*2**((m-69)/12); A=np.zeros(pad); B=np.zeros(pad)
def put(buf,at,y,g): k=int(at*R); m=min(len(y),pad-k); buf[k:k+m]+=y[:m]*g
def padn(m,s): t=T(s); x=sum(np.sin(2*np.pi*f(m)*d*h*t+p)/h**1.6 for h in(1,2,3,4,5) for d,p in((1,0),(1.004,1.3),(.9965,2.2))); return x*np.minimum(1,t/1.1)*np.minimum(1,(s-t)/1.3)
def pluck(m,d=.6): t=T(d*3); return sum(np.sin(2*np.pi*f(m)*h*(1+.0004*h*h)*t)*np.exp(-t*h/d)/h for h in range(1,7))*np.minimum(1,t/.003)
def bass(m,s): t=T(s); x=((f(m)*t)%1)*2-1; return band(x+.6*np.sign(np.sin(2*np.pi*f(m)*t)),30,620)*env(len(t),.004,s*.55)
ch=[(38,(57,62,65)),(38,(57,62,65)),(34,(58,62,65)),(34,(58,62,67)),(31,(55,58,62)),(31,(55,58,65)),(33,(57,61,64)),(33,(57,61,67))]
mel=[(0,74,0),(0,77,2.5),(1,76,0),(2,74,0),(2,70,2),(3,69,1),(4,70,0),(4,74,2),(5,77,0),(6,76,0),(6,73,2),(7,69,1)]
kick=sweep(130,38,.35,.5)*env(int(R*.35),.001,.11); tom=sweep(170,70,.4,.5)*env(int(R*.4),.001,.12)+N(band(noise(.4),200,1500))*env(int(R*.4),.001,.03)*.3; hat=N(band(noise(.08),5000,12000))*env(int(R*.08),.0005,.014); sn=N(band(noise(.25),400,5000))*env(int(R*.25),.001,.06)+sweep(230,150,.25)*env(int(R*.25),.001,.04)*.6
clank=sum(np.sin(2*np.pi*q*T(.4))*env(int(R*.4),.0005,.06) for q in(523,1187,1871))/3
for i,(r,c) in enumerate(ch):
    t0=i*bar
    for m in c: put(A,t0,padn(m,bar+1.2),.05)
    put(A,t0,padn(r,bar+1.),.14); put(A,t0+2*bt,clank,.05)
    for e in range(8): put(B,t0+e*bt/2,bass(r if e%8<6 else r+(7 if e==6 else 5),bt/2),.5); put(B,t0+e*bt/2,hat,.13 if e%2 else .07)
    for k in(0,1.5,2,3.5): put(B,t0+k*bt,kick,.75)
    for k in(1,3): put(B,t0+k*bt,sn,.4)
    for k in(.75,2.75,3.25,3.75) if i%2 else (2.5,3.75): put(B,t0+k*bt,tom,.35)
    for k in range(4): put(B,t0+k*bt,pluck(c[k%3]+12,.18),.1)
for b_,m,o in mel: put(A,b_*bar+o*bt,pluck(m,.9),.16)
A=loopfold(room(A,1.8,.35,3000),n); B=loopfold(B,n); save('music_calm',A,.75,True); save('music_combat',B,.8,True)
print(len(os.listdir(OUT)))
