# soft wooden "plop" for a mango in the bag, as loud as the coin it replaces
import wave,numpy as np
for i,f in enumerate((430,500,580),1):
    p=f'assets/sound/coin{i}.wav'; w=wave.open(p); sr,ch,sw=w.getframerate(),w.getnchannels(),w.getsampwidth(); a=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float); w.close(); rms=np.sqrt((a[:int(sr*.2)*ch]**2).mean())
    t=np.arange(int(sr*.20))/sr; ph=2*np.pi*np.cumsum(f*(1+.55*(1-np.exp(-t*38))))/sr; s=np.sin(ph)*np.exp(-t*30)+.35*np.sin(ph*2.01)*np.exp(-t*55); s+=np.convolve(np.random.default_rng(i).normal(size=len(t)),np.ones(9)/9,'same')*np.exp(-t*160)*.5; s*=np.minimum(t*900,1)*np.minimum((t[-1]-t)*200,1)
    s*=rms/np.sqrt((s**2).mean()); s=np.clip(s,-26000,26000); o=wave.open(p,'w'); o.setnchannels(ch); o.setsampwidth(2); o.setframerate(sr); o.writeframes(np.repeat(s.astype(np.int16),ch).tobytes()); o.close(); print(p,sr,ch,sw,round(rms))
