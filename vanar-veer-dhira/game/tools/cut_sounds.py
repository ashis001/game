# Cuts and layers the recorded CC0 sounds (see SOUNDS.md) from ../art/sound_sources into assets/sound. Run it, then make_sounds.py, which writes loud.gd.
# A layer is (file, start s, end s or 0, speed, gain, begins at s[, low cut Hz, high cut Hz]). Speed under 1 is deeper and longer.
import numpy as np, subprocess, os, wave, sys, glob
from scipy.signal import butter, sosfilt, resample
S=44100;H=os.path.dirname(os.path.abspath(__file__));O=H+'/../assets/sound/';R=sys.argv[1] if len(sys.argv)>1 else H+'/../../art/sound_sources/';used=set();C={}
def rd(f):
    if f not in C:
        g=[q for q in glob.glob(R+f.split('/')[0]+'/**/'+f.split('/',1)[1],recursive=True) if '__MACOSX' not in q]
        if not g:sys.exit('missing '+f)
        used.add(os.path.relpath(g[0],R));C[f]=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',g[0],'-ac','1','-ar',str(S),'-f','f32le','-'],capture_output=True,check=True).stdout,'<f4').astype(float)
    return C[f]
def cut(f,a,b,v,lo=0,hi=0):
    x=rd(f)[int(a*S):int(b*S) if b else None].copy()
    if not b: # trim silence at both ends
        e=np.convolve(np.abs(x),np.ones(220)/220,'same');i=np.flatnonzero(e>e.max()*.02);x=x[max(i[0]-150,0):i[-1]+1500]
    if v!=1:x=resample(x,int(len(x)/v))
    if lo:x=sosfilt(butter(2,lo,'high',fs=S,output='sos'),x)
    if hi:x=sosfilt(butter(2,hi,'low',fs=S,output='sos'),x)
    k=min(int(.004*S),len(x)//4);x[:k]*=np.linspace(0,1,k);k=min(int(.05*S),len(x)//3);x[-k:]*=np.linspace(1,0,k)**1.5;return x/(np.abs(x).max()+1e-9)
def make(n,*L,room=0.0,drive=1.15,end=0):
    P=[(cut(*l[:4],*(l[6:] or ())),l[4],int(l[5]*S)) for l in L];b=np.zeros(max(len(x)+a for x,_,a in P)+int(room*S*2.2))
    for x,g,a in P:b[a:a+len(x)]+=x*g
    if room:
        t=np.arange(int(.45*S))/S;r=np.random.default_rng(5).standard_normal(len(t))*np.exp(-t*11);r=sosfilt(butter(2,[180,3800],'band',fs=S,output='sos'),r);w=np.convolve(b,r)[:len(b)];b+=w/np.abs(w).max()*np.abs(b).max()*room
    if end:b=b[:int(end*S)]
    b=np.tanh(b/np.abs(b).max()*drive);b=b/np.abs(b).max()*.88;k=min(int(.03*S),len(b)//4);b[-k:]*=np.linspace(1,0,k)
    w=wave.open(O+n+'.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(S);w.writeframes((b*32767).astype('<i2').tobytes());w.close();print(f'{n} {len(b)/S:.2f}',end='  ')
c1,c2,rpg='80-CC0-creature-SFX_0/','80-CC0-creature-sfx-2/','80-CC0-RPG-SFX_0/'
tr,ti,ts='troll-roars_0/troll-roars_0.ogg','troll-idle-noises_0/troll-idle-noises_0.ogg','scrapped-troll-sounds/scrapped-troll-sounds.ogg'
m1,m2,m3,m5,ma='monster-snarls_0/monster-snarls_0.ogg','monster-snarls-2_0/monster-snarls-2_0.ogg','monsters-snarls-3_0/monsters-snarls-3_0.ogg','monster-snarl-5/monster-snarl-5.ogg','monster-snarl-attack/monster-snarl-attack.ogg'
mp,gob,dog,dg='monster_sfx_pack_2/monster-','goblins_0/goblin-','dog/Dog Bark.wav','dog_0/dog-'
wd,cr,bf,v2,fs='100-CC0-wood-metal-SFX/wood_','independent_nu_ljudbank-wood_crack_hit_destruction/','sfx_breaking_and_falling/bfh1_','sfx_100_v2/sfx100v2_','legit_audio_fire_staff_-_free_0/LEGIT_FIR_Fire_Staff '
pu,sw,boom,roar='qubodupPunch/qubodupPunch','swoshes/swosh-','Chunky_Explosion/Chunky_Explosion.mp3','monster_roar/monster_roar.wav'
raw='dog/Raw/Dog Bark.wav'
ye,dp,di,st,oc='yelling_sounds/','death_pain_grunts/death_pain_grunts.wav','small_dino_raspy_calls/small_dino_raspy_calls.mp3','steam_hisses/steam hisses - Marker #','all_orc_commander_audio_files_0/ORC '
# ---- voices: the demon dog
make('hound_show',(m2,4.91,6.69,1,1,0),(dg+'growl.flac',0,0,.85,.6,.1),room=.1)
for i,(a,b) in enumerate(((.31,.60),(.91,1.19),(2.65,2.93))): make(f'hound_bark{i+1}',(raw,a,b,.85,1,0),room=.15) # real barks, a little deeper
make('hound_attack1',(dg+'snarl.flac',0,0,.92,1,0),room=.06)
make('hound_attack2',(dg+'grumble.flac',0,0,.92,1,0),room=.06)
make('hound_attack3',(dg+'growl.flac',0,0,.92,1,0),(raw,2.65,2.93,.88,.8,.5),room=.06)
make('hound_hurt1',('dog/Sad Dog.wav',3.17,3.75,1,1,0),room=.06);make('hound_hurt2',(raw,9.41,9.63,1.05,1,0),room=.06)
make('hound_die1',('dog/Sad Dog.wav',.13,1.56,.9,1,0),room=.25)
# ---- Only the dog may sound like an animal with a muzzle. foot soldier: human warriors shouting
for i,(n,v) in enumerate((('1yell6',.88),('1yell7',.88),('2yell9',.92),('3yell5',.88))): make(f'soldier_attack{i+1}',(ye+n+'.wav',0,0,v,1,0),room=.08,drive=1.1)
for i,(n,v) in enumerate((('3grunt1',.9),('3grunt2',.9),('3grunt5',.9))): make(f'soldier_hurt{i+1}',(ye+n+'.wav',.45 if n=='3grunt2' else 0,.95 if n=='3grunt2' else 0,v,1,0),room=.06,drive=1.1)
make('soldier_show',(ye+'3yell3.wav',0,0,.86,1,0),(ye+'2yell8.wav',0,0,.86,.5,.04),room=.2,drive=1.1)
make('soldier_die1',(dp,10.32,11.92,.9,1,0),room=.2,drive=1.1);make('soldier_die2',(dp,.52,1.77,.9,1,0),room=.2,drive=1.1)
# ---- lizard: hiss and a small dinosaur's rasp, high and thin
make('lizard_show',(di,.06,.90,.8,1,0),(st+'2.wav',0,0,.55,.8,.25),(di,1.10,1.55,.8,.8,1.05),room=.12,drive=1.1)
make('lizard_attack1',(st+'4.wav',0,0,.85,1,0),(di,1.10,1.55,1,.7,.03),drive=1.1);make('lizard_attack2',(st+'5.wav',0,0,.8,1,0),(di,.06,.60,1.1,.7,.03),drive=1.1)
make('lizard_hurt1',('alien_chirp_02_0/alien_chirp_02_0.mp3',0,0,.6,1,0),drive=1.1);make('lizard_hurt2',('alien_hiss/alien_hiss.mp3',0,0,.6,1,0),(di,1.10,1.40,1.3,.6,0),drive=1.1)
make('lizard_die1',(di,.06,.90,.65,.8,0),(st+'1.wav',0,0,.42,1,.2),room=.2,drive=1.1)
# ---- shaman: a cackling sorcerer
make('shaman_show',('evil_cackle_laugh_2/evil_cackle_laugh_2.ogg',.14,2.46,1,1,0),room=.4,drive=1.1)
make('shaman_attack1',('witch_cackle-1_0/witch_cackle-1_0.ogg',.22,1.16,.95,1,0),room=.3,drive=1.1);make('shaman_attack2',(gob+'9.wav',0,0,1,1,0),room=.3,drive=1.1)
make('shaman_hurt1',(gob+'2.wav',0,0,1,1,0),room=.1,drive=1.1);make('shaman_hurt2',(gob+'6.wav',0,0,1,1,0),room=.1,drive=1.1)
make('shaman_die1',(gob+'3.wav',0,0,.95,1,0),room=.5,drive=1.1)
# ---- cave troll: a giant's throat, slow and wide
make('troll_show',(oc+'GROWL 2.wav',0,0,.72,1,0),(roar,.3,3.0,1.0,.45,0,0,500),room=.35,drive=1.15)
for i,(n,v) in enumerate((('3yell2',.65),('3yell15',.66),('3yell4',.62))): make(f'troll_attack{i+1}',(ye+n+'.wav',0,0,v,1,0),room=.2,drive=1.15,end=1.4)
make('troll_hurt1',(ye+'3grunt2.wav',.47,.95,.65,1,0),room=.12,drive=1.1);make('troll_hurt2',(ye+'3grunt3.wav',0,0,.65,1,0),room=.12,drive=1.1)
make('troll_die1',(dp,14.47,15.98,.62,1,0),(bf+'rock_falling_03.ogg',0,0,.6,.3,2.0),room=.35,drive=1.15)
# ---- stone gargoyle (level 2): thin screeches with grinding stone, and big wings
sc1,sc2,rk='80-CC0-creature-SFX_0/scream_01.ogg','80-CC0-creature-SFX_0/scream_02.ogg','sfx_breaking_and_falling/bfh1_'
make('gargoyle_show',(rk+'rock_breaking_01.ogg',0,0,.7,.7,0),(sc1,0,0,.62,1,.12),(rk+'rock_falling_01.ogg',0,0,.8,.4,.1),room=.3,drive=1.1)
make('gargoyle_attack1',(sc2,0,0,.85,1,0),(rk+'rock_breaking_03.ogg',0,0,1.1,.35,0),room=.12,drive=1.1);make('gargoyle_attack2',(sc1,0,0,.8,1,0),room=.15,drive=1.1)
make('gargoyle_hurt1',(sc2,0,.45,1.1,.8,0),(rk+'rock_breaking_03.ogg',0,0,1.2,1,0),drive=1.1);make('gargoyle_hurt2',(sc1,.1,.5,1.05,.7,0),(rk+'rock_breaking_01.ogg',0,0,1.3,1,0),drive=1.1)
make('gargoyle_die1',(sc1,0,0,.55,.8,0),(rk+'rock_falling_03.ogg',0,0,.8,1,.35),(rk+'rock_breaking_01.ogg',0,0,.7,.8,.3),room=.25,drive=1.1)
make('wings',('wings_flap_large/wings_flap_large.flac',0,.48,1,1,0,60),drive=1.15)
# ---- horned brute (level 2): short bellows from a huge chest
mi='mino1/mino1.wav'
make('minotaur_show',(c2+'roar_06.ogg',0,0,.55,1,0),(mi,.65,1.5,.8,.8,.05,90),(c2+'roar_04.ogg',0,0,.6,.5,.5),room=.4,drive=1.15)
make('minotaur_attack1',(c2+'roar_06.ogg',0,0,.8,1,0),room=.18,drive=1.1);make('minotaur_attack2',(c2+'roar_04.ogg',0,0,.75,1,0),room=.18,drive=1.1)
make('minotaur_hurt1',(mi,2.0,2.4,.95,1,0,90),(c2+'roar_04.ogg',0,.5,.95,.5,0),room=.1,drive=1.1);make('minotaur_hurt2',(c2+'roar_06.ogg',0,.5,.95,1,0),room=.1,drive=1.1)
make('minotaur_die1',(c2+'roar_05.ogg',0,0,.55,1,0),(mi,3.8,4.4,.7,.7,.3,80),room=.4,drive=1.1)
# ---- jungle air: recorded birds near and far over a soft carpet of cicadas; the end runs into the beginning
def jungle():
    n=26*S;f=3*S;bi=rd('birds-isaiah658_0/birds-isaiah658_0.ogg');ci=rd('082526-cicadasounds_0/082526-cicadasounds_0.ogg');z=lambda x:x/(np.abs(x).max()+1e-9)
    def loop(x):x=np.resize(x,n+f).copy();w=np.linspace(0,1,f);x[:f]=x[:f]*np.sqrt(w)+x[n:]*np.sqrt(1-w);return x[:n]
    a=z(sosfilt(butter(2,900,'high',fs=S,output='sos'),bi[int(.6*S):int(29.8*S)]));b=z(sosfilt(butter(2,[1500,6500],'band',fs=S,output='sos'),ci[int(1*S):int(24*S)]));far=z(sosfilt(butter(2,2600,'low',fs=S,output='sos'),resample(bi,int(len(bi)/.72))))
    x=loop(a)*.75+np.roll(loop(far),7*S)*.55+loop(b)*.16;x=z(x)*.8;w=wave.open(O+'jungle.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(S);w.writeframes((x*32767).astype('<i2').tobytes());w.close();print('jungle')
jungle()
# ---- the staff
for i,(a,b,c) in enumerate((('hit_05','03',.95),('hit_07','04',.9),('hammer_02','02',1.0),('hit_08','05',.95))): make(f'hit{i+1}',(wd+a+'.ogg',0,0,c,.8,0),(pu+b+'.flac',0,0,.95,1,0),(cr+'crack09.mp3.flac',.05,.4,1.2,.22,0,900),drive=1.15,end=.4)
make('heavy1',(cr+'impactwood14.mp3.flac',0,0,.85,1,0),(pu+'03.flac',0,0,.72,1.1,0),(wd+'slam_04.ogg',0,0,.8,.7,.01),room=.2,drive=1.15,end=.75);make('heavy2',(cr+'impactwood11.mp3.flac',0,0,.9,.8,0),(pu+'04.flac',0,0,.7,1.1,0),(wd+'close_01.ogg',0,0,.75,.8,.01),room=.2,drive=1.15,end=.75)
for i,n in enumerate(('11','16','17','13','20')): make(f'swing{i+1}',(sw+n+'.flac',0,0,.9,1,0,110),drive=1.15)
make('twirl',(sw+'29.flac',.25,0,1.15,1,0,120),(sw+'38.flac',.33,0,1.2,.9,.20,120),drive=1.15)
make('clack',(wd+'hit_03.ogg',0,0,1,1,0),(wd+'hit_05.ogg',0,0,1.1,.8,.005),room=.1)
make('plant',(wd+'close_02.ogg',0,0,.8,1,0),(pu+'02.flac',0,0,.7,.9,0),(v2+'stones_01.ogg',0,0,.8,.25,.02),room=.12)
make('vault',(sw+'41.flac',.38,0,.95,1,0,90),(wd+'squeak_02.ogg',0,0,.6,.16,0),drive=1.15)
make('land',(pu+'02.flac',0,0,.62,1,0),(rpg+'stones_01.ogg',0,0,.75,.3,.01),(v2+'footstep_01.ogg',0,0,.7,.5,.02),drive=1.15)
make('thud',(c2+'stomp_01.ogg',0,0,.9,1,0),(pu+'04.flac',0,0,.7,.6,0));make('crit',(cr+'impactwood11.mp3.flac',0,0,1,1,0),(pu+'01.flac',0,0,.9,.8,0),room=.2,end=1.0)
# ---- the world
make('slam1',(boom,0,2.0,.8,.8,0,0,2500),(pu+'03.flac',0,0,.5,1.1,0),(bf+'rock_falling_01.ogg',0,0,.7,.5,.08),(bf+'rock_breaking_01.ogg',0,0,.7,.45,0),room=.2,drive=1.15,end=1.3)
make('boom1',(boom,0,2.0,1,1,0),(bf+'rock_falling_03.ogg',0,0,.8,.25,.25),drive=1.15);make('blast',(boom,0,1.4,1.25,1,0),(fs+'16-Audio.wav',0,1.2,1,.6,0),drive=1.15)
make('fwoosh1',(fs+'16-Audio.wav',0,1.25,.95,1,0),(rpg+'spell_fire_06.ogg',0,0,.8,.4,.05));make('fwoosh2',(fs+'13-Audio.wav',0,1.62,1,1,0),(rpg+'spell_fire_04.ogg',0,0,.9,.35,.05))
make('rumble',(boom,.2,4.5,.6,1,0,0,420),(bf+'rock_falling_02.ogg',0,0,.7,.4,.1),(bf+'rock_falling_09.ogg',0,0,.7,.3,.5),(bf+'rock_falling_03.ogg',0,0,.75,.35,.9),drive=1.15,end=2.2)
make('thunder',(v2+'thunder_01.ogg',.17,3.2,1,1,0),(cr+'crack03.mp3.flac',0,.5,.9,.55,0),drive=1.15)
for i,(n,v) in enumerate((('footstep_01',.95),('footstep_02',1),('footstep_01',1.05),('footstep_02',.92))): make(f'step{i+1}',(v2+n+'.ogg',0,0,v,1,0))
make('pot1',(bf+'glass_breaking_01.ogg',0,0,.85,.7,0,0,6000),(bf+'rock_breaking_03.ogg',0,0,1,.8,0));make('pot2',(bf+'breaking_02.ogg',0,0,1,.8,0),(bf+'rock_breaking_03.ogg',0,0,.9,.7,0))
for i,n in enumerate(('01','02','03')): make(f'coin{i+1}',(rpg+f'item_coins_{n}.ogg',0,0,1,1,0),(rpg+'item_gem_01.ogg',0,0,1.15,.3,.01),drive=1.1)
make('chest',(wd+'misc_09.ogg',0,0,.8,.9,0),(v2+'lock_open_01.ogg',0,0,.9,.6,0),('accessory/coins-shake-05.wav',0,0,1,.55,.45),(rpg+'item_coins_04.ogg',0,0,.95,.8,.7),room=.12)
make('poof',(sw+'26.flac',0,0,.8,1,0),(rpg+'spell_fire_07.ogg',0,0,.8,.7,0));make('dissolve1',(rpg+'spell_fire_03.ogg',0,0,.85,1,0),(rpg+'spell_fire_05.ogg',0,0,1,.5,.2),room=.3,end=1.7)
make('choose',(wd+'hit_05.ogg',0,0,1.25,.8,0),(rpg+'item_gem_03.ogg',0,0,1,.5,.01),drive=1.1)
print()
if len(sys.argv)>2:open(sys.argv[2],'w').write('\n'.join(sorted(used)))
