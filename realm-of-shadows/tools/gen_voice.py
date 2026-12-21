#!/usr/bin/env python3
"""Boss intro voice lines (ElevenLabs TTS, one take each), made monstrous afterwards:
pitched down with asetrate (which also slows it, no atempo), low end boosted, cave echo.
Key is read inside the script only. Output: assets/voice/boss_<id>.mp3"""
import json, os, subprocess, sys, urllib.request
KEY_FILE = "/Users/nitishpradhan/Documents/movexa/out/eleven/.elevenlabs_key"
VOICE = "bIHbv24MWmeRgasZH58o"   # the deep voice already used for narration
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "builds", "audio_raw")
OUT = os.path.join(ROOT, "assets", "voice")
LINES = {
    "colossus": "[deep, menacing, slow] Little knight... you walk on the bones of a thousand warriors. Yours will join them.",
    "lich": "[cold, whispering, menacing] The Ember Wood burns for me. Come closer... and burn with it.",
    "varkhul": "[booming, furious, slow] I am Varkhul, the Hollow King. Kneel... or be broken!",
    "stalker": "[low, hissing, menacing] I have watched you since the first tree. Now... the hunt ends.",
    "tyrant": "[deep, icy, slow] The cold takes everything. Your strength. Your breath. Your name.",
}
PITCH = {"colossus": 0.74, "lich": 0.86, "varkhul": 0.76, "stalker": 0.84, "tyrant": 0.74}

def tts(text, out):
    key = os.environ.get("ELEVENLABS_API_KEY") or open(KEY_FILE).read().strip()
    body = dict(text=text, model_id="eleven_v4", voice_settings=dict(stability=0.45, similarity_boost=0.8, style=0.45, speed=1.0))
    req = urllib.request.Request(f"https://api.elevenlabs.io/v1/text-to-speech/{VOICE}?output_format=mp3_44100_128",
        data=json.dumps(body).encode(), headers={"xi-api-key": key, "Content-Type": "application/json", "Accept": "audio/mpeg"})
    with urllib.request.urlopen(req, timeout=240) as r:
        open(out, "wb").write(r.read())

for bid, text in LINES.items():
    if len(sys.argv) > 1 and bid not in sys.argv[1:]:
        continue
    raw = os.path.join(RAW, f"voice_{bid}.mp3")
    if not os.path.exists(raw):
        tts(text, raw)
    k = PITCH[bid]
    af = (f"asetrate={int(44100*k)},aresample=44100,bass=g=6:f=110,"
          "aecho=0.8:0.6:60|140:0.35|0.22,loudnorm=I=-14:TP=-1.5,afade=t=out:st=0:d=0.01:curve=nofade")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", raw, "-af", af.replace(",afade=t=out:st=0:d=0.01:curve=nofade", ""),
                    "-ac", "1", "-c:a", "libmp3lame", "-b:a", "128k", os.path.join(OUT, f"boss_{bid}.mp3")], check=True)
    print(bid, "ok")
