#!/usr/bin/env python3
"""Find things on the Mac screen by their accessibility text, so tutorial scripts can click them like a person.

    ax.py trusted                               -> prints True/False (is this process allowed to read the screen?)
    ax.py find  APP TEXT [--role R] [--index N] -> prints "cx cy x y w h" of the best match (exit 1 if none)
    ax.py near  APP TEXT ROLE                   -> the ROLE element on the same row as TEXT (e.g. a pop-up next to its label)
    ax.py val   APP TEXT ROLE                   -> AXValue (0/1 for switches) of the ROLE element on the row of TEXT
    ax.py press APP TEXT [--role R]             -> AXPress the match (no mouse; fallback only)
    ax.py press-any TEXT [TEXT...]              -> press a button with this title in ANY running app (pop-ups)
    ax.py wait-window APP SECS                  -> wait until APP shows a real window, print its x y w h
    ax.py dump  APP [FILE]                      -> every element: role | text | x,y,w,h  (to write future scripts)
APP = app name ("System Settings") or bundle id. Screen points, top-left origin (same as cliclick).
"""
import re
import sys

from AppKit import NSWorkspace
from ApplicationServices import (AXIsProcessTrusted, AXUIElementCopyAttributeValue, AXUIElementCreateApplication,
                                 AXUIElementPerformAction)

LOOSE = __import__("os").environ.get("AX_LOOSE") == "1"
TEXT_ATTRS = ("AXTitle", "AXDescription", "AXValue", "AXLabel", "AXIdentifier", "AXHelp")
CLICKABLE = ("AXButton", "AXRadioButton", "AXCheckBox", "AXPopUpButton", "AXMenuItem", "AXMenuButton", "AXCell",
             "AXRow", "AXImage", "AXSlider", "AXTextField", "AXLink", "AXStaticText")


def attr(el, name):
    try:
        err, v = AXUIElementCopyAttributeValue(el, name, None)
    except Exception:
        return None
    return v if err == 0 else None


def _nums(v):
    return [float(x) for x in re.findall(r"[xywidthegh]+:\s*(-?[\d.]+)", str(v))]


def bbox(el):
    p, s = attr(el, "AXPosition"), attr(el, "AXSize")
    if p is None or s is None:
        return None
    a, b = _nums(p), _nums(s)
    if len(a) < 2 or len(b) < 2:
        return None
    return a[0], a[1], b[0], b[1]


def norm(t):
    t = str(t).replace("’", "'").replace("‘", "'").replace("‑", "-").replace(" ", " ")
    return re.sub(r"\s+", " ", t).strip().lower()


def windows(app):
    """AXWindows can be empty for System Settings (run 4) while the window IS in AXChildren: use both."""
    ws = list(attr(app, "AXWindows") or [])
    ws += [c for c in (attr(app, "AXChildren") or []) if attr(c, "AXRole") == "AXWindow"]
    return ws


def texts(el):
    out = []
    for a in TEXT_ATTRS:
        v = attr(el, a)
        if isinstance(v, str) and v.strip():
            out.append(v)
    return out


def app_el(name):
    for a in NSWorkspace.sharedWorkspace().runningApplications():
        if name in (a.localizedName(), a.bundleIdentifier()):
            return AXUIElementCreateApplication(a.processIdentifier())
    raise SystemExit(f"app not running: {name}")


def walk(root, limit=8000):
    stack, n = [(root, 0)], 0
    while stack and n < limit:
        el, d = stack.pop()
        n += 1
        yield el, d
        if d < 60:
            kids = attr(el, "AXChildren") or []
            stack.extend((k, d + 1) for k in reversed(list(kids)))


def matches(root, text, role=None, limit=8000):
    want, out = norm(text), []
    for el, _ in walk(root, limit):
        bb = bbox(el)
        if not bb or bb[2] < 2 or bb[3] < 2:
            continue
        r = attr(el, "AXRole") or ""
        if role and r != role:
            continue
        ts = [norm(t) for t in texts(el)]
        if want in ts:
            score = 0
        elif any(t.startswith(want) for t in ts):
            score = 1
        elif LOOSE and any(want in t for t in ts):   # run 4: "Dark" hit the wallpaper "Alaskan Jellies Dark"
            score = 2
        else:
            continue
        rank = CLICKABLE.index(r) if r in CLICKABLE else len(CLICKABLE)
        out.append((score, rank, bb, el, r, ts))
    out.sort(key=lambda m: (m[0], m[1], m[2][1], m[2][0]))
    return out


def in_window(root, bb):
    wins = windows(root)
    cx, cy = bb[0] + bb[2] / 2, bb[1] + bb[3] / 2
    for w in wins:
        wb = bbox(w)
        if wb and wb[0] <= cx <= wb[0] + wb[2] and wb[1] + 40 <= cy <= wb[1] + wb[3] - 10:
            return True
    return not wins


def bring_into_view(root, m):
    """Off-screen sidebar rows etc.: ask the element (or its row) to scroll itself into view, then re-measure."""
    if in_window(root, m[2]):
        return m
    el = m[3]
    for _ in range(4):
        try:
            AXUIElementPerformAction(el, "AXScrollToVisible")
        except Exception:
            pass
        el = attr(el, "AXParent")
        if el is None:
            break
    bb = bbox(m[3]) or m[2]
    print(f"scrolled into view: {m[2]} -> {bb}", file=sys.stderr)
    return (m[0], m[1], bb) + tuple(m[3:])


def show(m):
    x, y, w, h = m[2]
    print(f"{int(x + w / 2)} {int(y + h / 2)} {int(x)} {int(y)} {int(w)} {int(h)}")
    print(f"match: {m[4]} {m[5]}", file=sys.stderr)


def opt(args, flag, default=None):
    if flag in args:
        i = args.index(flag)
        v = args[i + 1]
        del args[i:i + 2]
        return v
    return default


def main():
    args = sys.argv[1:]
    if not args:
        raise SystemExit(__doc__)
    cmd = args.pop(0)
    if cmd == "trusted":
        print(bool(AXIsProcessTrusted()))
        return
    if cmd == "press-any":
        hit = 0
        for a in NSWorkspace.sharedWorkspace().runningApplications():
            app = AXUIElementCreateApplication(a.processIdentifier())
            wins = windows(app)   # only apps showing a window; small walk per window (test 2: full walks took minutes)
            for w in wins:
              for t in args:
                for m in matches(w, t, "AXButton", limit=400)[:1]:
                    if m[0] == 0:
                        AXUIElementPerformAction(m[3], "AXPress")
                        print(f"pressed '{t}' in {a.localizedName()}")
                        hit += 1
        sys.exit(0 if hit else 1)
    if cmd == "wait-window":
        import time
        end = time.time() + float(args[1])
        while time.time() < end:
            try:
                for w in windows(app_el(args[0])):
                    bb = bbox(w)
                    if bb and bb[2] > 200 and bb[3] > 200:
                        print(" ".join(str(int(v)) for v in bb))
                        return
            except SystemExit:
                pass
            time.sleep(0.5)
        sys.exit(1)
    role = opt(args, "--role")
    index = int(opt(args, "--index", "0"))
    root = app_el(args[0])
    if cmd == "dump":
        lines = []
        for el, d in walk(root):
            bb = bbox(el)
            lines.append(f"{'  ' * min(d, 30)}{attr(el, 'AXRole')} | {' / '.join(texts(el))[:120]} | "
                         + (",".join(str(int(v)) for v in bb) if bb else "-"))
        txt = "\n".join(lines)
        if len(args) > 1:
            open(args[1], "w").write(txt)
        else:
            print(txt)
        return
    if cmd in ("near", "val"):
        label = matches(root, args[1])
        if not label:
            sys.exit(1)
        lx, ly, lw, lh = label[0][2]
        cy = ly + lh / 2
        best = None
        for el, _ in walk(root):
            if attr(el, "AXRole") != args[2]:
                continue
            bb = bbox(el)
            if not bb or bb[2] < 2:
                continue
            dy = abs((bb[1] + bb[3] / 2) - cy)
            if dy < 20 and bb[0] > lx and (best is None or dy < best[0]):
                best = (dy, bb, el)
        if not best:
            sys.exit(1)
        if cmd == "val":
            v = attr(best[2], "AXValue")
            print(v if v is not None else "")
            return
        show((0, 0, best[1], best[2], args[2], ["near " + args[1]]))
        return
    ms = matches(root, args[1], role)
    if len(ms) <= index:
        print(f"not found: {args[1]} role={role}", file=sys.stderr)
        sys.exit(1)
    if cmd == "find":
        show(bring_into_view(root, ms[index]))
    elif cmd == "press":
        AXUIElementPerformAction(ms[index][3], "AXPress")
        show(ms[index])


if __name__ == "__main__":
    main()
