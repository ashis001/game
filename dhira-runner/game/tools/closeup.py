"""tools/closeup.py <film> <out.jpg> <columns> start:step:count ... : close pictures of Dhira out of a film, on one sheet."""
import subprocess, sys, io
from PIL import Image
film, out, cols = sys.argv[1], sys.argv[2], int(sys.argv[3])
pics = []
for part in sys.argv[4:]:
    a, step, n = part.split(":")
    for i in range(int(n)):
        r = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(float(a) + float(step) * i), "-i", film, "-vf", "crop=900:900:150:150,scale=320:320", "-frames:v", "1", "-f", "image2pipe", "-c:v", "png", "-"], stdin=subprocess.DEVNULL, capture_output=True)
        if r.stdout: pics.append(Image.open(io.BytesIO(r.stdout)).convert("RGB"))
sheet = Image.new("RGB", (cols * 320, -(-len(pics) // cols) * 320))
for i, p in enumerate(pics): sheet.paste(p, (i % cols * 320, i // cols * 320))
sheet.save(out, quality=90)
