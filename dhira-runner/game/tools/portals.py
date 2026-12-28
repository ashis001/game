"""python3 tools/portals.py : after tools/web.sh, turns builds/web into one folder and one zip per website (../store/<website>, ../store/dhira-runner-<website>.zip).
GameDistribution needs its game id in tools/portals/ids.json first."""
import json, os, re, shutil, zipfile
os.chdir(os.path.dirname(os.path.abspath(__file__)) + "/.."); web = "builds/web"; P = "tools/portals/"
ids = json.load(open(P + "ids.json")); common = open(P + "common.js").read()
for name in ("gamedistribution", "playgama"):
    if not all(ids[name].values()): print("WARNING: no game id for", name, "yet, adverts will not work")
    out = "../store/" + name; os.makedirs(out, exist_ok=True)
    for f in os.listdir(web): shutil.copy(f"{web}/{f}", out)
    t = open(web + "/index.html").read()
    code = common.replace("/*IDS*/{}", json.dumps(ids[name])) + open(f"{P}{name}.js").read()
    t, n = re.subn(r"//<portal>.*?//</portal>", lambda m: code, t, flags=re.S); assert n == 1
    t, n = re.subn(r"<!--sdk-->.*?<!--/sdk-->\n?", "", t, flags=re.S); assert n == 1
    if name == "playgama":
        t = t.replace("<head>", '<head><script src="https://bridge.playgama.com/v2/stable/playgama-bridge.js"></script><style>body.waiting>*{visibility:hidden!important}</style>', 1).replace("<body>", '<body class="waiting">', 1).replace("new Engine(cfg)", "new Engine(Object.assign(cfg,{persistentPaths:[]}))")
        json.dump({"platforms": {}, "advertisement": {"interstitial": {"placements": [{"id": "run_over"}]}}}, open(out + "/playgama-bridge-config.json", "w"), indent=2)
    assert "crazygames" not in t.lower().replace("where crazygames is", "")
    open(out + "/index.html", "w").write(t); z = f"../store/dhira-runner-{name}.zip"
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED) as a: [a.write(f"{out}/{f}", f) for f in sorted(os.listdir(out))]
    print(name, round(os.path.getsize(z) / 1e6, 1), "MB")
