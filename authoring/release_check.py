"""Smoke-test a Linux export with ordinary X11 input and a disposable save.

Install python-xlib and Pillow. Run inside a private display, for example
xvfb-run -a -s "-screen 0 1280x800x24" python authoring/release_check.py
No game test mode or test scripts are required in the export.
"""

import argparse
import os
from pathlib import Path
import subprocess
import tempfile
import time

from PIL import Image
from Xlib import X, XK, display, protocol
from Xlib.ext import xtest


def count_color(image, box, target, tolerance=6):
    """Allow for small renderer rounding differences in the HUD."""
    return sum(n for n, rgb in image.crop(box).getcolors(65536)
               if all(abs(i - j) <= tolerance for i, j in zip(rgb, target)))


INK = (23, 38, 54)
YELLOW = (255, 197, 58)
SIGN = (255, 205, 64)
DASH = (24, 52, 67)
PAPER = (246, 236, 213)


def title(frame):
    return (count_color(frame, (100, 344, 390, 413), SIGN) > 3500
            and count_color(frame, (888, 12, 945, 71), PAPER, 12) > 550)


def pickup(frame):
    # Skip is a short button. The garage ticket in this corner is taller.
    box = (837, 480, 943, 525)
    return (count_color(frame, box, PAPER, 12) > 1700
            and count_color(frame, box, INK, 22) > 160
            and count_color(frame, (850, 460, 931, 477), PAPER, 12) < 400)


def driver(frame):
    # The three-piece load and the route gauge should be visible together.
    return (count_color(frame, (14, 16, 240, 62), DASH) > 4000
            and count_color(frame, (278, 12, 672, 59), DASH) > 7000)


def paused(frame):
    return (count_color(frame, (326, 197, 636, 242), YELLOW, 36) > 4800
            and count_color(frame, (293, 125, 627, 202), PAPER, 12) > 11000)


def leaving(frame):
    return (count_color(frame, (495, 299, 651, 341), YELLOW, 36) > 2200
            and count_color(frame, (276, 185, 683, 291), PAPER, 12) > 19000)


def garage(frame):
    # The coin/star counter and hanging Drive now sign are both in view.
    return (count_color(frame, (15, 11, 232, 65), INK) > 2900
            and count_color(frame, (332, 58, 657, 181), SIGN) > 4600)


def run(executable, output):
    d = display.Display()
    root = d.screen().root
    # Xvfb has no WM to register the usual atoms before Godot looks them up.
    atoms = {k: d.intern_atom(k) for k in (
        "WM_PROTOCOLS", "WM_DELETE_WINDOW", "WM_TAKE_FOCUS", "_NET_WM_PING")}
    d.sync()
    start = time.monotonic()
    env = os.environ.copy()
    profile = Path(tempfile.mkdtemp(prefix="player-", dir=output))
    for key in ("XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"):
        env[key] = str(profile)
    command = [str(executable), "--audio-driver", "Dummy", "--resolution", "960x540"]
    log = output / "release.log"
    with log.open("wb") as fp:
        game = subprocess.Popen(command, cwd=executable.parent, env=env, stdout=fp, stderr=fp)

    def active():
        if game.poll() is not None:
            raise RuntimeError(f"Game exited early with {game.returncode}, see {log}")

    def key(name, on):
        code = d.keysym_to_keycode(XK.string_to_keysym(name))
        xtest.fake_input(d, X.KeyPress if on else X.KeyRelease, code)
        d.sync()

    def tap(name):
        key(name, True)
        time.sleep(.12)
        key(name, False)

    def click(x, y):
        point = root.translate_coords(window, x, y)
        xtest.fake_input(d, X.MotionNotify, root=root, x=point.x, y=point.y)
        xtest.fake_input(d, X.ButtonPress, 1)
        xtest.fake_input(d, X.ButtonRelease, 1)
        d.sync()

    def capture():
        active()
        raw = window.get_image(0, 0, 960, 540, X.ZPixmap, 0xffffffff)
        return Image.frombytes("RGB", (960, 540), raw.data, "raw", "BGRX")

    def until(name, condition, limit=600):
        ends = time.monotonic() + limit
        while True:
            frame = capture()
            if condition(frame):
                print(f"{time.monotonic()-start:5.1f}s   {name}", flush=True)
                frame.save(output / f"{name}.png")
                return frame
            if time.monotonic() > ends:
                frame.save(output / f"missed-{name}.png")
                raise RuntimeError(f"Did not reach {name}. See {output}.")
            time.sleep(.24)

    try:
        window = None
        for _ in range(400):
            active()
            for item in root.query_tree().children:
                if item.get_attributes().map_state != X.IsViewable:
                    continue
                geometry = item.get_geometry()
                if (geometry.width, geometry.height) == (960, 540):
                    window = item
            if window is not None:
                break
            time.sleep(.1)
        if window is None:
            raise RuntimeError("Export did not open its window")
        window.set_input_focus(X.RevertToParent, X.CurrentTime)
        d.sync()
        until("title", title)
        # New drivers get the cake. Wait for a skippable pickup or the road
        # before the second press, including on a slow software renderer.
        tap("Return")
        scene = until("pickup", lambda f: pickup(f) or driver(f))
        if not driver(scene):
            tap("Return")
        idle = until("driver", driver)
        dial = (716, 17, 825, 58)
        initial = idle.crop(dial).tobytes()

        def accelerating(frame):
            # Watch both the distance stripe and the change from zero speed.
            travelled = count_color(frame, (332, 22, 485, 48), YELLOW)
            changed = sum(abs(i - j) > 48
                          for i, j in zip(frame.crop(dial).tobytes(), initial))
            return driver(frame) and travelled > 45 and changed > 200

        key("w", True)
        try:
            until("road", accelerating)
        finally:
            key("w", False)
        tap("Escape")
        until("pause", paused)
        click(480, 445)  # Leave for the garage
        until("leave", leaving)
        click(575, 319)  # Confirm
        until("garage", garage)
        if atoms["WM_DELETE_WINDOW"] not in window.get_wm_protocols():
            raise RuntimeError("No close handler registered")
        event = protocol.event.ClientMessage(
            window=window, client_type=atoms["WM_PROTOCOLS"],
            data=(32, [atoms["WM_DELETE_WINDOW"], X.CurrentTime, 0, 0, 0]))
        window.send_event(event, event_mask=X.NoEventMask)
        d.sync()
        game.wait(timeout=45)
        if game.returncode != 0:
            raise RuntimeError(f"Exit code {game.returncode}. See {log}.")
        if not any(f.stat().st_size > 0 for f in profile.rglob("bluebell.cfg")):
            raise RuntimeError("Missing profile on shutdown")
        lines = log.read_text(errors="replace").splitlines()
        if any("ERROR:" in text or "FATAL" in text for text in lines):
            raise RuntimeError(f"Export logged an error. See {log}.")
        print("Window closed cleanly and profile was saved.", flush=True)
    finally:
        if game.poll() is None:
            game.terminate()
            game.wait(timeout=20)
        d.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("executable", type=Path, nargs="?",
                        default=Path("build/Linux/DontDropIt.x86_64"))
    parser.add_argument("--out", type=Path, default=Path("build/input-check"))
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    run(args.executable.resolve(), args.out.resolve())
