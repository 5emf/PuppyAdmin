"""Pupdates' two looks and how its sections are grouped.

- "Sword Art Online" (the original look): white card, round icons, orange accent.
- "Kingdom Hearts": the same menu look as Puppy Admin's and Puppy Companion's Kingdom Hearts style
  (owner's request; original, shapes only): dark navy window, MENU capsule, the sections as a menu
  list of dark slabs grouped under captions (the chosen one red, the glove pointing at it),
  framed panels, KH Menu / KH Gummi fonts (owner-supplied, in pupdates/khfonts).

Both looks show the sections in the same groups (GROUPS), so the apps are organised the same way.
Pure data + helpers; the window is built in app.py.
"""
import os
import sys

STYLES = ("Sword Art Online", "Kingdom Hearts")
DEFAULT_STYLE = STYLES[0]

# the section groups, in menu order (Android adds games and pet under "Play")
GROUPS = (
    ("Post", ("compose", "updates")),
    ("Discord", ("bot", "status", "moderation", "whitelist")),
    ("Puppy Admin", ("tags",)),
    ("Play", ("games", "pet")),
    ("App", ("settings",)),
)


def grouped(available):
    """[(group, [sections])] for the sections this app has, empty groups left out."""
    out = []
    for name, sections in GROUPS:
        here = [s for s in sections if s in available]
        if here:
            out.append((name, here))
    return out


def ordered(available):
    """The sections in menu order; any section not in GROUPS goes last."""
    seen = [s for _, here in grouped(available) for s in here]
    return seen + [s for s in available if s not in seen]


def group_of(section):
    for name, sections in GROUPS:
        if section in sections:
            return name
    return ""


# app.py's colour names -> colours, per look
SAO = {"CARD": "#fbfbfb", "FIELD": "#ffffff", "LINE": "#c8ccd4", "STRIP": "#e6e7ea", "INK": "#464646", "DIM": "#8a8d96",
       "ORANGE": "#f59b28", "GOOD": "#3f9b56", "BAD": "#d0453a", "BG": "#1b1c22"}
# Puppy Admin's "Kingdom Hearts" theme preset (bg 6,10,40 / surface 12,24,96 / accent 60,130,255 / border 40,90,240);
# ORANGE (selections, ticks) is the style's red, the menu's chosen colour
KH = {"CARD": "#0c1860", "FIELD": "#060a28", "LINE": "#2858f0", "STRIP": "#0a1450", "INK": "#ffffff", "DIM": "#aabef0",
      "ORANGE": "#b4202c", "GOOD": "#5ae05a", "BAD": "#ff6b6b", "BG": "#060a28"}
KH_ACCENT = "#3c82ff"
KH_TITLE = "#ff8c28"        # the orange of the place name / underline
KH_GOLD = "#ffc828"
KH_CYAN = "#5ac8ff"
KH_DESC = "#82c8ff"


def palette(style):
    return KH if style == "Kingdom Hearts" else SAO


# ------------------------------------------------------------------ the KH fonts (owner-supplied)
FONT_FILES = {"KHMenu": ("KHMenu.ttf", "KHMenuBold.ttf"), "KHGummi": ("KHGummi.ttf",)}
_loaded = set()


def font_dir():
    here = os.path.dirname(os.path.abspath(__file__))
    for d in (os.path.join(getattr(sys, "_MEIPASS", ""), "khfonts"), os.path.join(os.path.dirname(here), "khfonts")):
        if os.path.isdir(d):
            return d
    return ""


def load_fonts(adder=None):
    """Loads the KH fonts for this process only (Windows: AddFontResourceExW FR_PRIVATE). Returns the
    families loaded; elsewhere a family is used only if the system already has it."""
    if adder is None:
        if sys.platform != "win32":
            return []
        import ctypes
        adder = ctypes.windll.gdi32.AddFontResourceExW
    out = []
    d = font_dir()
    for family, files in FONT_FILES.items():
        ok = False
        for f in files:
            path = os.path.join(d, f)
            if path in _loaded:
                ok = True
                continue
            try:
                if os.path.isfile(path) and adder(path, 0x10, 0):
                    _loaded.add(path)
                    ok = True
            except OSError:
                pass
        if ok:
            out.append(family)
    return out


def families(available, fallback):
    """(menu family, title family): the KH fonts when Tk can use them, else the fallback."""
    have = set(available or ())
    return ("KHMenu" if "KHMenu" in have else fallback), ("KHGummi" if "KHGummi" in have else fallback)


def uptime_text(seconds):
    """h:mm like the KH clock."""
    m = max(0, int(seconds)) // 60
    return "%d:%02d" % (m // 60, m % 60)
