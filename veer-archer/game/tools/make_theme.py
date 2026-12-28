"""theme.wav: our own melody for the archer (bansuri, tanpura, santoor, tabla, small cymbals), composed and played by this code. Nobody else has rights in it.
python3 tools/make_theme.py   -> assets/sound/theme.wav, loops without a seam"""
import numpy as np,os
from scipy.signal import lfilter,butter,sosfilt,fftconvolve
from scipy.io import wavfile
SR=44100;BPM=74.;B=60/BPM;BEATS=112;N=int(BEATS*B*SR);R=np.random.default_rng(5);SA=146.83 # D
mix=np.zeros((N,2));wet=np.zeros((N,2))
def put(x,t,vol,pan=0.,send=.3): # wraps round, so the end flows into the beginning
    i=(int(t*SR)+np.arange(len(x)))%N;l=np.cos((pan+1)*np.pi/4);r=np.sin((pan+1)*np.pi/4)
    for c,g in((0,l),(1,r)): np.add.at(mix[:,c],i,x*vol*g);np.add.at(wet[:,c],i,x*vol*g*send)
bp=lambda x,lo,hi:sosfilt(butter(2,[lo,hi],'bandpass',fs=SR,output='sos'),x)
hz=lambda s,o=0:SA*2**(s/12+o)
def pluck(f,dur,bright=.5,damp=.996): # a string
    p=SR/f-.5;L=int(p);fr=p-L;n=int(dur*SR);e=np.zeros(n);x=R.uniform(-1,1,L);x=lfilter([bright],[1,bright-1],x);x-=x.mean();e[:L]=x
    a=np.zeros(L+3);a[0]=1;a[L]=-damp*(1-fr)*.5;a[L+1]=-damp*.5;a[L+2]=-damp*fr*.5
    y=lfilter([1.],a,e);return y/np.abs(y).max()*np.minimum(1,np.arange(n)[::-1]/(.05*SR))
# ---- tanpura: Pa Sa Sa low Sa, with the buzzing overtones that bloom after the pluck
def tan(f,dur=6.5):
    t=np.arange(int(dur*SR))/SR;y=np.zeros_like(t)
    for h in range(1,26):
        if f*h>7000: break
        bloom=np.exp(-((t-.10-.035*h)**2)/(2*(.22+.03*h)**2));y+=np.sin(2*np.pi*f*h*(1+.00004*h*h)*t+R.uniform(0,6))*(np.exp(-t*(.55+.05*h))*(1/h**1.1)*.7+bloom*.30/h**.55*np.exp(-t*.45))
    return y*np.minimum(1,t/.012)*np.minimum(1,(dur-t)/.4)/3
T4=[tan(hz(7,-1)),tan(hz(0)),tan(hz(0)*1.0012),tan(hz(0,-1))]
for bar in range(BEATS//4):
    for k in range(4): put(T4[k],(bar*4+k)*B+R.normal(0,.008),.21 if k<3 else .24,[-.35,.15,-.1,.3][k],.35)
# ---- melody, half tones above Sa and beats. A calm call, a climb, a brave high part, and home again.
A1=[(7,1.5),(9,.5),(12,2),(9,1),(7,1),(4,2),(4,1),(5,.5),(7,.5),(9,1),(7,1),(2,1.5),(4,.5),(0,2)]
A2=[(7,1.5),(9,.5),(12,2),(14,1),(12,1),(9,2),(7,.5),(9,.5),(7,1),(4,1),(2,1),(4,.5),(2,.5),(0,3)]
B1=[(0,1),(4,1),(7,2),(9,.5),(12,.5),(14,1),(12,2),(16,1.5),(14,.5),(12,1),(9,1),(7,1),(9,1),(7,2)]
C1=[(12,1),(14,1),(16,2),(19,1.5),(16,.5),(14,2),(12,1),(9,1),(14,1),(12,1),(7,3),(None,1)]
D1=[(4,1),(7,1),(9,1),(12,1),(9,1),(7,1),(2,1),(4,1),(5,1),(4,1),(2,2),(0,3),(None,1)]
def flute(notes,t0,octv=1,vol=.155):
    n=int(sum(d for _,d in notes)*B*SR);p=np.zeros(n);amp=np.zeros(n);vib=np.zeros(n);i=0;last=notes[0][0]
    for q,(s,d) in enumerate(notes):
        k=int(d*B*SR);e=min(i+k,n);t=np.arange(e-i)/SR;D=d*B
        if s is None: p[i:e]=last;i=e;continue
        p[i:e]=s;gl=np.exp(-t/.045)
        if q and d>=1 and s>last: p[i:e]-=1.6*gl                        # slides up into the note
        if d>=1.5: p[i:e]+=1.0*np.exp(-((t-.13)/.030)**2)               # a quick touch of the note above
        breath=D-.09 if (q%5==4 or d>=2) else D+.02
        env=np.clip(t/.07,0,1)*np.clip((breath-t)/.09,0,1)*(.80+.20*np.sin(np.pi*np.clip(t/D,0,1)));amp[i:e]=np.maximum(env,0 if breath<D else .55)
        vib[i:e]=np.clip((t-.32)/.5,0,1)*(.22 if d>=1.5 else .10);last=s;i=e
    w=int(.050*SR);ker=np.hanning(w);ker/=ker.sum();p=np.convolve(np.pad(p,w,'edge'),ker,'same')[w:-w];w2=int(.03*SR);k2=np.hanning(w2);amp=np.convolve(amp,k2/k2.sum(),'same')
    t=np.arange(n)/SR;f=hz(p,octv)*2**((vib*np.sin(2*np.pi*5.1*t)+.03*np.interp(t,np.arange(0,t[-1]+1,.15),R.normal(0,1,len(np.arange(0,t[-1]+1,.15)))))/12);ph=2*np.pi*np.cumsum(f)/SR
    y=sum(g*amp**(1+.35*h)*np.sin((h+1)*ph+h) for h,g in enumerate([1,.42,.20,.07,.035,.015]));nz=bp(R.normal(0,1,n),500,5200);air=nz*(.045+.05*np.abs(np.sin(ph/2)))*amp**.8
    y=y*(1+.07*np.sin(2*np.pi*5.1*t+1)*vib*4)+air
    i=0
    for s,d in notes:                                                    # the little puff at the start of a breath
        k=int(.05*SR)
        if s is not None and d>=1 and i+k<n: y[i:i+k]+=nz[i:i+k]*np.hanning(k)*.16
        i+=int(d*B*SR)
    put(y,t0*B,vol,.05,.55)
flute(A1,8);flute(A2,24);flute(B1,40);flute(C1,56);flute(A2,72);flute(D1,88)
# ---- santoor: rippling broken chords, and it answers alone before the flute returns
roots=[[0,7,12,16],[0,7,12,16],[5,9,12,17],[0,7,12,16],[-3,4,9,12],[7,11,14,19],[5,9,12,17],[0,7,12,16]]
def san(s,t,v,pan): put(pluck(hz(s,1),2.2,.75,.9955),t,v,pan,.45);put(pluck(hz(s,1)*1.003,2.0,.6,.995),t+.004,v*.6,pan,.45)
for bar in range(BEATS//4):
    c=roots[bar%8]
    for k,o in enumerate([0,1,2,3,2,1,2,1]):
        if bar<2 and k%2: continue
        san(c[o],(bar*4+k*.5)*B+R.normal(0,.006),(.066 if 2<=bar<26 else .11)*R.uniform(.75,1.1),.45 if k%2 else -.25)
for i,(s,b) in enumerate([(12,0),(14,.5),(16,1),(19,2),(16,3),(14,3.5),(12,4),(9,5),(7,6),(12,7)]): san(s,(104+b*.8)*B,.17,.1)
# ---- tabla (keherwa, eight beats), small cymbals, low strings
def na(): t=np.arange(int(.45*SR))/SR;return sum(g*np.sin(2*np.pi*f*t)*np.exp(-t*d) for f,g,d in((294,.5,16),(588,1,11),(882,.5,15),(1176,.25,22)))*np.minimum(1,t/.001)+R.normal(0,1,len(t))*np.exp(-t*260)*.5
def ge(up=1.): t=np.arange(int(.8*SR))/SR;f=82+38*up*(1-np.exp(-t*9))*np.exp(-t*3)+45*np.exp(-t*70);return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*5.2)*np.minimum(1,t/.002)*1.2
def ti(): t=np.arange(int(.12*SR))/SR;return bp(R.normal(0,1,len(t)),700,3400)*np.exp(-t*60)*1.6
def cym(): t=np.arange(int(1.6*SR))/SR;return sum(np.sin(2*np.pi*f*t+R.uniform(0,6))*np.exp(-t*d) for f,d in((2917,3.2),(2931,3.0),(5480,5),(7813,8),(9120,12)))/3
for cyc in range(2,BEATS//8):
    full=cyc not in (12,13)
    for b,w,v in [(0,'g',1),(0,'n',.8),(1,'n',.7),(1.5,'t',.5),(2,'n',.8),(3,'t',.6),(3.5,'t',.45),(4,'n',.8),(5,'t',.5),(5.5,'g',.6),(6,'g',.85),(6,'n',.7),(7,'n',.7),(7.5,'t',.45)]:
        if not full and w!='g': continue
        t=(cyc*8+b)*B+R.normal(0,.005);put({'g':ge,'n':na,'t':ti}[w](),t,{'g':.13,'n':.055,'t':.07}[w]*v*R.uniform(.85,1.1),{'g':-.15,'n':.2,'t':.25}[w],.18)
for b in range(16,BEATS-8,4): put(cym(),(b+2)*B,.020,-.5,.5)
for bar in range(10,26): # warm low strings under the climb and the high part
    c=roots[bar%8];n=int(4*B*SR*1.25);t=np.arange(n)/SR;e=np.clip(t/1.0,0,1)*np.clip((n/SR-t)/1.0,0,1);sw=.6+.4*np.sin(np.pi*np.clip((bar-10)/16,0,1))
    for s in (c[0],c[1],c[2]):
        for dt in (.997,1.,1.0035): f=hz(s)*dt;ph=2*np.pi*f*t+.02*np.sin(2*np.pi*4.6*t)*f/20;put(sum(np.sin(h*ph)/h**1.5 for h in range(1,9))*e,bar*4*B,.016*sw,(dt-1)*150,.6)
# ---- the room: a stone temple courtyard
L=int(2.8*SR);t=np.arange(L)/SR;pad=np.vstack([wet[-L:],wet]);out=np.zeros_like(mix)
for c in(0,1):
    ir=bp(R.normal(0,1,L),220,5200)*np.exp(-t*2.6)*np.clip(t/.02,0,1);ir/=np.sqrt((ir**2).sum());out[:,c]=mix[:,c]+.55*fftconvolve(pad[:,c],ir)[L:L+N]
out=sosfilt(butter(2,45,'highpass',fs=SR,output='sos'),np.vstack([out[-SR:],out]),axis=0)[SR:];out=np.tanh(out/np.abs(out).max()*1.25);out*=.80/np.abs(out).max()
p=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/sound/theme.wav');wavfile.write(p,SR,(out*32767).astype('int16'))
rms=lambda x:20*np.log10(np.sqrt((x**2).mean())+1e-9)
print('seconds %.1f'%(N/SR),'rms %.1f dB'%rms(out),'seam step',np.abs(out[0]-out[-1]).round(4),'by 8 beats',[round(rms(out[int(i*8*B*SR):int((i+1)*8*B*SR)]),1) for i in range(14)])
