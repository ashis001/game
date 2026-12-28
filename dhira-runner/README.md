# Dhira Runner
Endless runner, separate from Vanar Veer Dhira. Dhira (the finished 3D model, unchanged copy) takes a honeycomb and the bees chase. No demons, no fighting. Everything around Dhira is drawn SVG art standing in layers at real depths in a 3D space.

- `game/` Godot 4.7.2 project (Mobile renderer). Open it, or: `/Applications/Godot.app/Contents/MacOS/Godot --path game`
- `art/draw/` Python that draws the world: `trees.py`, `nature.py`, `back.py`, `bits.py`, `title.py` (run one after another, they share `meta.json`)
- `art/animals/make.py` Blender script for boar, porcupine, elephant, hornbill, bee
- `art/sound/make.py` all sounds and the music, made from waves (nothing recorded)
- After changing art or sound: `Godot --headless --path game --import`

Controls: tap or swipe up = jump (twice = flip), swipe down = slide, swipe right = staff. Keys: space, down, right, P.

Scripts: `main.gd` run and rules, `course.gd` what comes next, `world.gd` ground and drawn layers, `places.gd` the five places and their colours, `hero.gd` Dhira's poses, `beast.gd` animals, `bees.gd` swarm, `hud.gd` screens.

Tests: `tools/see.sh 60 3 bot shots=5,8,11` (pictures), `tools/touch_test.gd` (fingers), `Godot --headless --fixed-fps 60 --path game -- bot seed=4 till=170` (long run). Film: `tools/film.sh shots/film.avi -- bot long=125 dull=70 till=79 seed=3`; `long` shortens the places so that one film shows all five (normal: 330 m each).

## Web and Android (2026-12-25)
- Name chosen by the user: **Dhira Runner**. Browser and Android both use the Compatibility renderer (the Mobile one loses the ground on some Vulkan drivers); `shaders/same.gdshaderinc` keeps the colours equal.
- `game/tools/web.sh` builds `game/builds/web` (copy it to `store/upload_this_folder`); `game/tools/chrome.mjs` plays and measures it in a separate Chrome (needs a server on port 8792); `game/tools/apk.sh` builds the Android app.
- `scripts/web.gd` = saving, picture size, CrazyGames connection (`shell.html` holds the JavaScript side). `store/` = covers, videos, page text.
- 2026-12-26: web build cut from 53 to 19.9 MB (CrazyGames wants under 20 MB for its phone homepage). The engine is sent packed as `index.bin` and unpacked in `shell.html`; `tools/slim.py` drops unused moves from Dhira's file; animals have fewer triangles. Keep every upload under 20 MB in total.
