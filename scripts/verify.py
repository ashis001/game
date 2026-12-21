#!/usr/bin/env python3
"""
Automated verification script for the 40-Game HTML5 Arcade Factory.
Checks manifest integrity, JS syntax (via node --check), HTML validity,
required files for built games, and headless Playwright rendering over local HTTP.
"""

import functools
import http.server
import json
import socketserver
import subprocess
import sys
import threading
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST_PATH = ROOT / "games" / "manifest.json"


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format, *args):
        pass


class SimpleHTMLValidator(HTMLParser):
    VOID_TAGS = {
        "area", "base", "br", "col", "embed", "hr", "img", "input",
        "link", "meta", "param", "source", "track", "wbr",
    }

    def __init__(self):
        super().__init__()
        self.stack = []
        self.has_doctype = False
        self.errors = []

    def handle_decl(self, decl):
        if "doctype html" in decl.lower():
            self.has_doctype = True

    def handle_starttag(self, tag, attrs):
        if tag.lower() not in self.VOID_TAGS:
            self.stack.append(tag.lower())

    def handle_endtag(self, tag):
        t = tag.lower()
        if t in self.VOID_TAGS:
            return
        if t in self.stack:
            while self.stack and self.stack[-1] != t:
                self.stack.pop()
            if self.stack:
                self.stack.pop()
        else:
            self.errors.append(f"Unexpected closing tag </{t}>")


def check_js_syntax(js_path: Path) -> tuple[bool, str]:
    res = subprocess.run(
        ["node", "--check", str(js_path)],
        capture_output=True,
        text=True,
    )
    if res.returncode != 0:
        return False, (res.stderr or res.stdout).strip()
    return True, "ok"


def check_html_file(html_path: Path) -> tuple[bool, str]:
    text = html_path.read_text(encoding="utf-8")
    parser = SimpleHTMLValidator()
    parser.feed(text)
    if not parser.has_doctype:
        return False, "Missing <!DOCTYPE html>"
    if parser.errors:
        return False, "; ".join(parser.errors)
    return True, "ok"


def validate_manifest() -> tuple[list[dict], list[str]]:
    errors = []
    if not MANIFEST_PATH.exists():
        return [], [f"Missing {MANIFEST_PATH}"]

    data = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    games = data.get("games", [])
    if len(games) != 40:
        errors.append(f"Expected 40 games in manifest.json, found {len(games)}")

    seen_ids = set()
    seen_slugs = set()
    required_keys = {"id", "slug", "title", "category", "inspiration", "innovativeTwist", "path", "status"}
    for idx, g in enumerate(games, start=1):
        missing = required_keys - set(g.keys())
        if missing:
            errors.append(f"Game #{idx} missing keys: {sorted(missing)}")
        gid = g.get("id")
        slug = g.get("slug")
        if gid in seen_ids:
            errors.append(f"Duplicate game id: {gid}")
        seen_ids.add(gid)
        if slug in seen_slugs:
            errors.append(f"Duplicate slug: {slug}")
        seen_slugs.add(slug)

    return games, errors


def discover_built_games(games: list[dict]) -> list[Path]:
    built_dirs = set()
    games_dir = ROOT / "games"
    if games_dir.exists():
        for entry in sorted(games_dir.iterdir()):
            if entry.is_dir() and (entry / "index.html").exists():
                built_dirs.add(entry)
    for g in games:
        if g.get("status") in ("built", "playable", "ready"):
            p = (ROOT / g["path"]).parent
            built_dirs.add(p)
    return sorted(built_dirs)


def run_browser_checks(built_dirs: list[Path]) -> list[str]:
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        return ["Playwright not installed; skipping headless browser checks."]

    errors = []
    handler = functools.partial(QuietHandler, directory=str(ROOT))
    httpd = socketserver.TCPServer(("127.0.0.1", 0), handler)
    port = httpd.server_address[1]
    thread = threading.Thread(target=httpd.serve_forever, daemon=True)
    thread.start()

    base_url = f"http://127.0.0.1:{port}"
    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(headless=True)
            context = browser.new_context(viewport={"width": 1280, "height": 800})

            # 1. Verify Arcade Hub
            page = context.new_page()
            console_errors = []
            page_errors = []
            page.on("console", lambda msg: console_errors.append(msg.text) if msg.type == "error" else None)
            page.on("pageerror", lambda err: page_errors.append(str(err)))

            page.goto(f"{base_url}/index.html", wait_until="networkidle")
            page.wait_for_selector(".game-card", timeout=5000)
            card_count = page.locator(".game-card").count()
            if card_count != 40:
                errors.append(f"Hub rendered {card_count} game cards, expected 40")
            if console_errors:
                errors.append(f"Hub console.error: {console_errors}")
            if page_errors:
                errors.append(f"Hub pageerror: {page_errors}")
            page.close()

            # 2. Verify every built game
            for gdir in built_dirs:
                rel = gdir.relative_to(ROOT).as_posix()
                gpage = context.new_page()
                g_console = []
                g_pageerr = []
                gpage.on("console", lambda msg: g_console.append(msg.text) if msg.type == "error" else None)
                gpage.on("pageerror", lambda err: g_pageerr.append(str(err)))

                gpage.goto(f"{base_url}/{rel}/index.html", wait_until="networkidle")
                gpage.wait_for_timeout(300)

                has_canvas = gpage.locator("canvas").count() > 0
                if has_canvas:
                    dims = gpage.evaluate("""() => {
                        const c = document.querySelector('canvas');
                        const r = c.getBoundingClientRect();
                        return { w: c.width, h: c.height, rw: r.width, rh: r.height };
                    }""")
                    if dims["w"] <= 0 or dims["h"] <= 0 or dims["rw"] <= 0 or dims["rh"] <= 0:
                        errors.append(f"{rel}: canvas has zero dimensions {dims}")
                else:
                    body_len = gpage.evaluate("() => document.body.innerText.trim().length")
                    if body_len == 0:
                        errors.append(f"{rel}: blank DOM and no canvas")

                if g_console:
                    errors.append(f"{rel} console.error: {g_console}")
                if g_pageerr:
                    errors.append(f"{rel} pageerror: {g_pageerr}")
                gpage.close()

            browser.close()
    finally:
        httpd.shutdown()
        httpd.server_close()

    return errors


def main() -> int:
    failures = []

    print("[1/4] Validating games/manifest.json...")
    games, manifest_errors = validate_manifest()
    failures.extend(manifest_errors)

    print("[2/4] Validating shared/sdk.js, arcade.js, and index.html...")
    for js_file in [ROOT / "shared" / "sdk.js", ROOT / "arcade.js"]:
        if not js_file.exists():
            failures.append(f"Missing {js_file}")
        else:
            ok, msg = check_js_syntax(js_file)
            if not ok:
                failures.append(f"JS syntax error in {js_file.relative_to(ROOT)}: {msg}")

    hub_html = ROOT / "index.html"
    if not hub_html.exists():
        failures.append("Missing index.html")
    else:
        ok, msg = check_html_file(hub_html)
        if not ok:
            failures.append(f"HTML error in index.html: {msg}")

    print("[3/4] Checking built games...")
    built_dirs = discover_built_games(games)
    print(f"      Found {len(built_dirs)} built game(s).")
    for gdir in built_dirs:
        rel = gdir.relative_to(ROOT)
        idx = gdir / "index.html"
        gjs = gdir / "game.js"
        if not idx.exists():
            failures.append(f"{rel}: missing index.html")
        else:
            ok, msg = check_html_file(idx)
            if not ok:
                failures.append(f"{rel}/index.html: {msg}")
        if not gjs.exists():
            failures.append(f"{rel}: missing game.js")
        for js in gdir.glob("*.js"):
            ok, msg = check_js_syntax(js)
            if not ok:
                failures.append(f"{rel}/{js.name}: {msg}")

    print("[4/4] Running headless Playwright checks over local HTTP...")
    browser_errors = run_browser_checks(built_dirs)
    failures.extend(browser_errors)

    if failures:
        print("\nVERIFICATION FAILED:")
        for err in failures:
            print(f"  - {err}")
        return 1

    print(f"\nVERIFICATION PASSED: manifest (40 games), hub, shared SDK, and {len(built_dirs)} built game(s) verified with 0 errors.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
