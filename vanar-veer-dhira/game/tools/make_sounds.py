# our own reward sounds, made with numpy; the recorded ones come from cut_sounds.py (run that first, then this: it measures all files for loud.gd)
import numpy as np, wave, os
S=44100;O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','sound');rng=np.random.default_rng(3)
def T(s):return np.arange(int(S*s))/S
def bell(f,s,d=6.):t=T(s);return sum(a*np.sin(2*np.pi*f*k*t)*np.exp(-t*d*q) for k,a,q in((1,1,1),(2.01,.5,1.5),(2.76,.35,2.1),(5.4,.2,3.4)))
def noise(s,lo,hi):
    n=int(S*s);F=np.fft.rfft(rng.standard_normal(n));f=np.fft.rfftfreq(n,1/S);F*=np.exp(-(np.log(np.maximum(f,1)/np.sqrt(lo*hi))/np.log(hi/lo)*1.6)**2);x=np.fft.irfft(F,n);return x/np.abs(x).max()
def mix(n,*p):
    b=np.zeros(int(S*n))
    for x,g,at in p:i=int(at*S);x=x[:len(b)-i];b[i:i+len(x)]+=x*g
    return b
def hall(x,w=.25):
    y=x.copy()
    for d,g in((.031,.5),(.047,.4),(.071,.3),(.113,.2),(.167,.13)):k=int(d*S);y[k:]+=x[:-k]*g*w*2
    return y
def save(n,x,p=.8):
    x=x/np.abs(x).max()*p;k=int(.01*S);x[-k:]*=np.linspace(1,0,k);w=wave.open(os.path.join(O,n+'.wav'),'wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(S);w.writeframes((x*32767).astype('<i2').tobytes());w.close();print(n,round(len(x)/S,2),'rms %.3f'%np.sqrt((x**2).mean()))
save('levelup',hall(mix(2.0,*[(bell(f,1.4,3.2),.8,i*.09) for i,f in enumerate((392,494,587,784,988,1175))],(noise(1.2,3000,9000)*np.hanning(int(S*1.2)),.25,.2))))
save('treasure',hall(mix(2.2,*[(bell(f,1.2,4),.6,.25+i*.07) for i,f in enumerate((587,740,880,1175,1480,1760,2349))],*[(bell(rng.uniform(1800,3600),.3,16),.22,.3+rng.uniform(0,1.0)) for _ in range(26)],(noise(.35,120,500)*np.exp(-T(.35)*9),.8,0))))

def modes(s,fs,d):t=T(s);return sum(a*np.sin(2*np.pi*f*t+i)*np.exp(-t*d*(1+i*.35)) for i,(f,a) in enumerate(fs))
def crack(s,lo,hi,d):return noise(s,lo,hi)*np.exp(-T(s)*d)
def sweep(s,lo,hi,peak): # moving air
    n=int(S*s);t=T(s);e=np.exp(-((t/s-peak)/.22)**2);k=8;out=np.zeros(n)
    for i in range(k):c=lo*(hi/lo)**(i/(k-1));out+=noise(s,c*.7,c*1.4)*np.exp(-((t/s-peak*(.45+i/k*.9))/.20)**2)
    return out*e
t=T(1.6);save('arrive',hall(mix(2.4,(sweep(.5,200,2500,.85),.5,0),(np.sin(2*np.pi*(36+85*np.exp(-t*9))*t)*np.exp(-t*3.2),1.2,.42),(crack(.9,70,600,6),.7,.42),(sum(bell(f,1.5,2.4) for f in(293,440,587)),.16,.44)),.3),.9)
# ---- how loud each file really sounds (its loudest 0.12 s), so the game can set every sound to a chosen level
import subprocess,glob
L={}
for f in sorted(glob.glob(O+'/*.wav')+glob.glob(O+'/*.ogg')):
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','quiet','-i',f,'-t','60','-ac','1','-ar','22050','-af','highpass=f=70','-f','f32le','-'],capture_output=True).stdout,'<f4');n=2646 if len(x)<22050*8 else 22050*3;x=np.pad(x,(0,max(0,n-len(x))));e=np.sqrt(np.convolve(x**2,np.ones(n)/n,'valid')[::200]);L[os.path.basename(f)]=round(float(20*np.log10(e.max()+1e-6)),1)
open(os.path.join(O,'..','..','scripts','loud.gd'),'w').write('class_name Loud\n## Written by tools/make_sounds.py: measured loudness of each sound file in dB.\nconst DB := {'+', '.join(f'"{k}": {v}' for k,v in L.items())+'}\n')
