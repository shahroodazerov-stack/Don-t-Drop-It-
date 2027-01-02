"""List the graphics programs of the browser version in authoring/web/shaders.json.

    python authoring/shaders.py /path/to/godot

Needs the web export template, Node and Playwright. It exports the game with
tests/tour.gd on board, lets a few browsers visit a spread of jobs, and writes
down every program that Godot compiles. shaders.js prepares those during the
download. Run it again after changing shaders or materials, or updating Godot. A
stale list only brings back some of the short freezes.
"""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

import web

ROOT = Path(__file__).resolve().parents[1]
# Quality first, then jobs: every district, night, rain and the odd loads.
TOURS = [
    "1,0,9,19,30,33",
    "1,3000,3003,16,26,41,55",
    "1,1,10,28,36,42,48,52",
    "0,0,24,43",
    "2,0,12,37,47",
]


def squeeze(lists):
    """Most paragraphs are the same in every program, so a source is a list of [first one, count]."""
    parts, sources, programs = {}, {}, {}
    if len(lists) != len(TOURS) or any(not 0 < p["title"] <= len(p["pairs"]) for p in lists):
        raise ValueError("Incomplete shader tour")
    opening = lists[0]
    title = len({tuple(pair) for pair in opening["pairs"][:opening["title"]]})
    first = 0
    for pairs, tour in zip(lists, TOURS):
        for pair in pairs["pairs"]:
            programs[tuple(sources.setdefault(text, len(sources)) for text in pair)] = True
        if tour[0] == "1":
            first = len(programs)  # Standard detail. The other settings may come later.
    table = []
    for text in sources:
        runs = []
        for part in text.split("\n\n"):
            at = parts.setdefault(part, len(parts))
            if runs and runs[-1][0] + runs[-1][1] == at:
                runs[-1][1] += 1
            else:
                runs.append([at, 1])
        table.append(runs)
    return {"attributes": opening["attributes"], "title": title, "first": first,
            "parts": list(parts), "sources": table, "programs": list(programs)}


def main(godot):
    with tempfile.TemporaryDirectory() as folder:
        game, site = Path(folder) / "game", Path(folder) / "site"
        shutil.copytree(ROOT / "game", game)
        site.mkdir()
        with (game / "project.godot").open("a") as settings:
            settings.write('\n[autoload]\n\nTour="*res://tests/tour.gd"\n')
        presets = game / "export_presets.cfg"
        presets.write_text(presets.read_text().replace(",tests/*", ""))
        subprocess.run([godot, "--headless", "--path", game, "--export-release", "Web", site / "index.html"], check=True, stdout=subprocess.DEVNULL)
        web.build(site)
        (site / "shaders.json").unlink()
        # Each browser holds the whole art pack in memory. Close it before
        # starting the next trip to keep this practical on a small machine.
        results = []
        for tour in TOURS:
            seen = subprocess.run(
                ["node", ROOT / "authoring/web/tour.cjs", site, os.environ.get("CHROMIUM", ""), tour],
                check=True, stdout=subprocess.PIPE,
            )
            results.extend(json.loads(seen.stdout))
    result = squeeze(results)
    (ROOT / "authoring/web/shaders.json").write_text(json.dumps(result, separators=(",", ":")) + "\n")
    print(result["title"], "at the title,", result["first"], "at standard detail,", len(result["programs"]), "total programs")


if __name__ == "__main__":
    main(sys.argv[1])
