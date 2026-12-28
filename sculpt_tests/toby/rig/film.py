# film.py page.html out.mp4|out.png W H : frames come from the page itself
import sys,subprocess,json,re,base64,os,shutil
pg,out,W,H=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]);fr=json.load(sys.stdin);C="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";t=open(pg).read();shutil.rmtree('fr',ignore_errors=True);os.makedirs('fr')
n=60
def run(k):
    js="<script>const F=%s;const w=setInterval(()=>{if(!window.TOBY)return;clearInterval(w);const o=F.map(f=>TOBY.frame(...f));document.body.innerHTML='';for(const s of o){const p=document.createElement('p');p.textContent=s;document.body.append(p)}},50)</script>"%json.dumps(fr[k:k+n]);f=f'film_{k}.html';open(f,'w').write(t+js)
    d=subprocess.run([C,'--headless=new',f'--user-data-dir={os.getcwd()}/browser{k%240}','--no-first-run',f'--window-size={W},{H+87}','--virtual-time-budget=60000','--dump-dom','file://'+os.path.abspath(f)],capture_output=True,text=True).stdout;os.remove(f)
    g=re.findall(r'data:image/jpeg;base64,([A-Za-z0-9+/=]{2000,})</p>',d);assert len(g)==len(fr[k:k+n]),(k,len(g))
    for i,s in enumerate(g):open(f'fr/{k+i:04d}.jpg','wb').write(base64.b64decode(s))
from concurrent.futures import ThreadPoolExecutor
list(ThreadPoolExecutor(3).map(run,range(0,len(fr),n)))
if out.endswith('mp4'):subprocess.run(['ffmpeg','-v','error','-y','-framerate','30','-i','fr/%04d.jpg','-c:v','libx264','-crf','18','-pix_fmt','yuv420p','-vf','scale=trunc(iw/2)*2:trunc(ih/2)*2','-movflags','+faststart',out],check=True)
