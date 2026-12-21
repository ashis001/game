#!/usr/bin/env python3
"""Generate the game's music and sound effects with ElevenLabs, then make them game-ready.

    ELEVENLABS_API_KEY=... python3 tools/gen_audio.py            # everything missing
    ELEVENLABS_API_KEY=... python3 tools/gen_audio.py --only sfx  # or: music
    python3 tools/gen_audio.py --env-file ~/path/to/.env           # key from a .env file
    python3 tools/gen_audio.py --process-only                     # re-run ffmpeg on raw files

The key is read from the environment and never printed or saved. Raw downloads go to
builds/audio_raw/ (git-ignored), so re-running only pays for files that are missing; delete a
raw file to regenerate it. Processing (ffmpeg):
  sfx   -> trim leading silence, loudness-normalise, short fade-out -> assets/sfx/<kind>_<n>.wav
  music -> loudness-normalise, crossfade the last 3 s into the first 3 s so it loops
           seamlessly -> assets/music/<name>.mp3
"""
import json, os, subprocess, sys, time, urllib.request, urllib.error
import concurrent.futures as cf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "builds", "audio_raw")
SFX_OUT = os.path.join(ROOT, "assets", "sfx")
MUSIC_OUT = os.path.join(ROOT, "assets", "music")
API = "https://api.elevenlabs.io/v1"

# kind: (variants, seconds, prompt). Kinds match Sfx.VOL in scripts/sfx.gd.
SFX = {
    "swing": (2, 0.6, "fast sword swing whoosh cutting through air, short crisp swish, fantasy action game sound effect"),
    "swing_heavy": (1, 0.9, "heavy two-handed greatsword swing, deep powerful whoosh with air rumble, game sound effect"),
    "hit": (3, 0.6, "sword slash hitting a skeleton warrior, crunchy bone impact with a bright metallic ring, punchy action game hit"),
    "hit_heavy": (2, 1.0, "massive sword impact on armored undead, bone-shattering crunch, deep thud and metal clang, punchy"),
    "block": (1, 0.6, "sword striking a wooden round shield, solid knock with short metal scrape"),
    "parry": (1, 0.9, "two steel swords clashing in a perfect parry, bright ringing metal with a shimmering sparkle tail"),
    "hurt": (3, 0.6, "young male knight hurt grunt, short pained exhale with armor rattle, no words"),
    "magic": (1, 0.8, "magic bolt cast, swirling arcane whoosh with glittering sparkle, fantasy spell"),
    "nova": (1, 1.4, "arcane nova explosion, magical shockwave burst with deep boom and crystalline shimmer"),
    "pickup": (1, 0.6, "magical item pickup, soft bright chime with sparkle"),
    "coin": (2, 0.5, "single gold coin pickup, bright clean clink chime, cheerful arcade game"),
    "chest": (1, 1.8, "wooden treasure chest creaking open, then a magical golden sparkle reveal"),
    "level": (1, 2.0, "level up, short triumphant rising magical chime with harp glissando and bells"),
    "roar": (1, 2.2, "giant undead skeleton king roar, deep monstrous growl with cavernous echo"),
    "slam": (1, 1.4, "huge ground slam, earth-shaking boom with rocks and debris scattering"),
    "death": (1, 1.2, "skeleton warrior collapsing, dry bones clattering onto the ground with armor pieces"),
    "dodge": (1, 0.6, "quick combat roll on grass, cloth swoosh and light armor rattle"),
    "ui": (1, 0.5, "soft polished UI button click, gentle wooden tick, clean and short"),
    "buy": (1, 1.0, "shop purchase, handful of gold coins pouring onto a counter with a bright chime"),
    "victory": (1, 3.5, "short orchestral victory fanfare, heroic brass and bells, triumphant ending"),
    "defeat": (1, 3.0, "defeat sting, low somber orchestral hit with fading strings"),
    "power": (1, 1.2, "power-up activation, rising magical energy charge with a bright release"),
    "lightning": (1, 1.5, "lightning bolt strike, sharp electric crack followed by a close thunder boom"),
    "frost": (1, 1.2, "ice spell, crystalline freezing crackle and glassy shatter"),
    "heal": (1, 1.4, "drinking a healing potion, gulp then a warm magical shimmer"),
    "portal": (1, 2.5, "magic portal opening, swirling ethereal hum and deep whoosh"),
    "thunder_strike": (2, 2.6, "violent close lightning strike: blinding electric crack and sizzle, then an enormous earth-shaking thunder boom with debris, cinematic, very loud and deep"),
    "thunder_roll": (1, 5.0, "severe storm thunder rolling across the sky after a strike, deep long rumble with crackles fading into the distance"),
    "quake": (1, 1.8, "massive ground impact like an earthquake: deep sub-bass boom, cracking earth, rocks and gravel rumbling and settling"),
    "boss_rumble": (1, 3.5, "the ground trembling as something gigantic approaches: low earthquake rumble building up, stones rattling, heavy distant footsteps"),
    "boss_roar": (1, 3.5, "colossal undead monster roar, enormous deep guttural bellow with growl and rattle, cinematic, huge cave-like echo"),
    "wood_chop": (3, 0.7, "axe-like sword blade biting deep into a tree trunk, solid wooden thunk with splintering crack, punchy game sound"),
    "tree_fall": (2, 3.0, "a big tree cracking at the trunk, creaking as it topples, then crashing heavily onto the ground with branches and leaves rustling, cinematic"),
    "rock_break": (3, 1.1, "a boulder shattering under a powerful sword strike: sharp stone crack then heavy rubble and pebbles tumbling, punchy game sound"),
    "crystal_break": (2, 1.2, "large magic crystal shattering: bright glassy crack and tinkling shards with a soft magical shimmer"),
    "bush_cut": (2, 0.6, "sword slashing through a leafy bush, quick rustle and snapping twigs"),
    "wood_break": (2, 0.9, "wooden crate or barrel smashed apart by a sword, planks splintering and clattering on the ground"),
    "step": (3, 0.5, "single soft footstep of an armored boot on grass and dirt"),
}
# Loudness per kind group (LUFS): punchy combat sounds loud, UI and steps quiet.
LOUD = {"tree_fall": -13, "rock_break": -14, "wood_chop": -15, "crystal_break": -15, "wood_break": -15, "bush_cut": -19, "thunder_strike": -11, "thunder_roll": -15, "ui": -24, "step": -26, "coin": -20, "pickup": -20, "quake": -13, "boss_roar": -12, "boss_rumble": -15}

NEG = ["vocals", "singing", "lyrics", "spoken words", "EDM", "pop", "rock", "electric guitar", "dubstep"]
def plan(styles, sections, neg=None):
    return {"positive_global_styles": styles + ["instrumental only", "video game soundtrack", "seamless loop, ends where it began"],
            "negative_global_styles": NEG if neg is None else neg,
            "sections": [{"section_name": n, "positive_local_styles": st, "negative_local_styles": [], "duration_ms": ms, "lines": []} for n, st, ms in sections]}

MUSIC = {
    "menu": plan(["heroic fantasy adventure main theme", "orchestral", "warm and hopeful", "one memorable simple heroic melody"], [
        ("Intro", ["soft harp arpeggios", "Celtic flute states the main melody gently"], 18000),
        ("Rise", ["full warm strings and French horns carry the melody", "light snare and timpani", "cinematic swell"], 24000),
        ("Settle", ["melody returns quietly on flute over harp", "calm, ready to loop back"], 18000)]),
    "explore_1": plan(["whimsical fantasy forest exploration music", "sunlit meadow", "cheerful and adventurous", "medium tempo"], [
        ("Wander", ["pizzicato strings", "wooden flute melody", "harp", "light hand percussion"], 30000),
        ("Discovery", ["playful clarinet and flute duet", "bouncy strings", "glockenspiel sparkles"], 30000),
        ("Return", ["the opening flute melody again, lighter", "gentle groove"], 30000)]),
    "explore_2": plan(["warm autumn fantasy woodland music", "golden nostalgic mood", "gentle adventure", "medium tempo"], [
        ("Falling leaves", ["fingerpicked acoustic guitar", "Celtic fiddle melody", "soft frame drum"], 30000),
        ("Path", ["tin whistle joins the fiddle", "warm cello", "light bodhran groove"], 30000),
        ("Hearth", ["fiddle melody returns softly over guitar", "cosy"], 30000)]),
    "explore_3": plan(["mysterious moonlit enchanted forest music", "magical and slightly eerie but beautiful", "slow tempo"], [
        ("Moonlight", ["celesta and music box melody", "soft wordless synth choir pad", "low string drone"], 30000),
        ("Fireflies", ["harp glissandi", "pizzicato hints of danger", "glassy bells"], 30000),
        ("Veil", ["music box melody returns over warm low strings", "hushed"], 30000)]),
    "explore_4": plan(["cold misty mountain pine forest fantasy music", "serene and adventurous", "medium-slow tempo"], [
        ("Mist", ["glassy bells", "airy high strings", "soft wind-like pads"], 30000),
        ("Ridge", ["solo cello melody", "distant French horn call", "gentle timpani rolls"], 30000),
        ("Snowfall", ["bells and cello together, quieter", "peaceful"], 30000)]),
    # Adrenaline fight music (v2): hybrid electronic-orchestral fighting-game energy, original.
    "combat": plan(["adrenaline-pumping fighting game battle music", "hybrid industrial techno and epic orchestra",
                    "relentless four-on-the-floor kick at 140 BPM", "dark, aggressive, premium AAA production", "intensity keeps rising"], [
        ("Ignite", ["pounding distorted kick drum and snappy claps", "gritty pulsing synth bass ostinato", "fast rising synth arpeggio", "tension riser"], 16000),
        ("Fight", ["full drop: heavy industrial drums, driving distorted bass riff", "huge orchestral brass stabs on the off-beats", "aggressive staccato strings"], 26000),
        ("Escalate", ["key change up, faster arpeggios and snare rolls", "taiko hits layered with electronic drums", "brass and strings at full power"], 22000),
        ("Breath and slam", ["two-bar breakdown with only bass pulse and ticking hi-hats", "then everything slams back in, ready to loop"], 16000)],
        neg=["vocals", "singing", "lyrics", "spoken words", "announcer", "shouting", "pop", "soft", "calm", "lo-fi", "jazz"]),
    "boss": plan(["epic adrenaline boss fight music", "hybrid dark orchestral and industrial techno", "menacing, colossal, heart-pounding",
                  "fast heavy tempo, 145 BPM", "premium AAA fighting game finale energy", "builds higher and higher"], [
        ("Dread", ["deep sub-bass booms and war drums", "ominous low brass theme", "wordless dark choir pads", "rising shepard-tone riser"], 18000),
        ("Onslaught", ["massive drop: pounding industrial kick and snare", "snarling distorted synth bass riff", "huge brass and choir hits", "racing staccato strings"], 30000),
        ("Overdrive", ["intensity peaks: double-time drums, screaming synth lead melody", "full orchestra with taiko and timpani", "relentless"], 26000),
        ("Last stand", ["heroic brass answers the dark theme over driving beat", "everything at maximum, ready to loop"], 18000)],
        neg=["vocals", "singing", "lyrics", "spoken words", "announcer", "shouting", "pop", "soft", "calm", "lo-fi", "jazz"]),
}


KEY_FILE = "/Users/nitishpradhan/Documents/movexa/out/eleven/.elevenlabs_key"
def _key():
    k = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    if not k and os.path.exists(KEY_FILE):
        with open(KEY_FILE) as f:
            k = f.read().strip()
    if not k:
        sys.exit("No ElevenLabs key found.")
    return k

def post(path, body, out):
    key = _key()
    req = urllib.request.Request(API + path, data=json.dumps(body).encode(), method="POST",
                                 headers={"xi-api-key": key, "Content-Type": "application/json"})
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req, timeout=600) as r:
                data = r.read()
            with open(out, "wb") as f:
                f.write(data)
            return True
        except urllib.error.HTTPError as e:
            msg = e.read().decode(errors="replace")[:300]
            print(f"  HTTP {e.code}: {msg}")
            if e.code in (401, 402, 403):
                sys.exit("ElevenLabs refused the request (key, plan or credits). Stopping.")
            time.sleep(4 * (attempt + 1))
        except Exception as e:  # network hiccup
            print(f"  error: {e}")
            time.sleep(4 * (attempt + 1))
    return False


def ff(*args):
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *args], check=True)


def duration(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path],
                         capture_output=True, text=True).stdout.strip()
    return float(out or 0)


def process_sfx(raw, kind, out):
    lufs = LOUD.get(kind, -16)
    ff("-i", raw, "-af",
       f"silenceremove=start_periods=1:start_threshold=-50dB,loudnorm=I={lufs}:TP=-1.0:LRA=11,"
       "areverse,silenceremove=start_periods=1:start_threshold=-60dB,afade=t=in:d=0.03,areverse",
       "-ar", "44100", "-ac", "1", "-c:a", "pcm_s16le", out)


def process_music(raw, out):
    L = duration(raw)
    x = 3.0
    ff("-i", raw, "-filter_complex",
       f"[0]loudnorm=I=-18:TP=-1.5:LRA=11,aresample=44100,asplit=3[a][b][c];"
       f"[a]atrim=0:{x},asetpts=PTS-STARTPTS,afade=t=in:d={x}[h];"
       f"[b]atrim={L - x}:{L},asetpts=PTS-STARTPTS,afade=t=out:d={x}[t];"
       f"[h][t]amix=inputs=2:normalize=0[m];"
       f"[c]atrim={x}:{L - x},asetpts=PTS-STARTPTS[body];"
       f"[m][body]concat=n=2:v=0:a=1[out]",
       "-map", "[out]", "-c:a", "libmp3lame", "-b:a", "160k", out)


def load_env_file(path):
    """Read ELEVENLABS_API_KEY (or XI_API_KEY) from a .env-style file without printing it."""
    with open(os.path.expanduser(path)) as f:
        for line in f:
            line = line.strip()
            if line.startswith("export "):
                line = line[7:]
            k, _, v = line.partition("=")
            if k.strip() in ("ELEVENLABS_API_KEY", "XI_API_KEY", "ELEVEN_API_KEY") and v.strip():
                os.environ["ELEVENLABS_API_KEY"] = v.strip().strip('"').strip("'")
                return True
    return False


def main():
    if "--env-file" in sys.argv:
        if not load_env_file(sys.argv[sys.argv.index("--env-file") + 1]):
            sys.exit("No ElevenLabs key found in that file.")
    only = sys.argv[sys.argv.index("--only") + 1] if "--only" in sys.argv else ""
    process_only = "--process-only" in sys.argv
    for d in (RAW, SFX_OUT, MUSIC_OUT):
        os.makedirs(d, exist_ok=True)
    if only in ("", "sfx"):
        kinds = sys.argv[sys.argv.index("--kinds") + 1].split(",") if "--kinds" in sys.argv else list(SFX)
        jobs = [(kind, i, sec, prompt) for kind, (n, sec, prompt) in SFX.items() if kind in kinds for i in range(1, n + 1)]
        def one(job):
            kind, i, sec, prompt = job
            raw = os.path.join(RAW, f"sfx_{kind}_{i}.mp3")
            if not os.path.exists(raw) and not process_only:
                if not post("/sound-generation", {"text": prompt, "duration_seconds": max(0.5, sec), "prompt_influence": 0.55}, raw):
                    return f"{kind}_{i} FAILED"
            if os.path.exists(raw):
                process_sfx(raw, kind, os.path.join(SFX_OUT, f"{kind}_{i}.wav"))
                return f"{kind}_{i} ok"
            return f"{kind}_{i} missing"
        with cf.ThreadPoolExecutor(4) as ex:
            for r in ex.map(one, jobs):
                print(r, flush=True)
    names = sys.argv[sys.argv.index("--names") + 1].split(",") if "--names" in sys.argv else list(MUSIC)
    tag = sys.argv[sys.argv.index("--tag") + 1] if "--tag" in sys.argv else ""
    if only in ("", "music"):
        for name, comp in MUSIC.items():
            if name not in names:
                continue
            raw = os.path.join(RAW, f"music_{name}{tag}.mp3")
            if not os.path.exists(raw) and not process_only:
                print(f"music {name} ...", flush=True)
                if not post("/music", {"composition_plan": comp, "model_id": "music_v1"}, raw):
                    continue
            if os.path.exists(raw):
                process_music(raw, os.path.join(MUSIC_OUT, f"{name}.mp3"))
    print("done")


if __name__ == "__main__":
    main()
