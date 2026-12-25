"""One-time migration of the authored buttons for version 1.5 (battle panel with four tower cards, seven options).

Only buttons that still sit at their 1.0-1.4 default position are moved; layouts you edited yourself are left alone.
New buttons are not written into the rooms: scr_layout adds them. Idempotent.
"""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
# (page, action): (old x, old y, new x, new y, new width, new height)
GAME = {
    'wave': (1084, 168, 1084, 118, 258, 48), 'speed': (1084, 227, 1084, 172, 124, 44), 'pause': (1218, 227, 1218, 172, 124, 44),
    'build0': (1084, 398, 1084, 334, 124, 62), 'build1': (1084, 458, 1218, 334, 124, 62), 'build2': (1084, 518, 1084, 402, 124, 62),
    'upgrade': (1084, 584, 1084, 418, 258, 46), 'sell': (1084, 641, 1084, 520, 258, 44),
    **{f'lab_spawn{i}': (24 + 204 * i, 544, 24 + 204 * i, 532, 192, 34) for i in range(4)}, 'lab_swarm': (840, 544, 840, 532, 192, 34),
    **{a: (24 + 204 * i, 590, 24 + 204 * i, 608, 192, 34) for i, a in enumerate(('lab_clear', 'lab_gold', 'lab_heal', 'lab_god', 'lab_cycle'))},
    **{a: (24 + 204 * i, 636, 24 + 204 * i, 646, 192, 34) for i, a in enumerate(('lab_victory', 'lab_defeat', 'lab_reset', 'lab_menu'))},
}
OPTIONS = {a: (503, 300 + 60 * i, 503, 292 + 50 * i, 360, 44) for i, a in enumerate(('music', 'sfx', 'fullscreen', 'language', 'effects'))}
MOVES = {**{('game', a): v for a, v in GAME.items()}, **{('options', a): v for a, v in OPTIONS.items()}}


def prop(block, name):
    m = re.search(r'"propertyId":\{"name":"%s",[^}]*\},"resourceType":"GMOverriddenProperty","resourceVersion":"2.0","value":"((?:\\"|[^"])*)"' % name, block)
    return m and m.group(1).replace('\\"', '')


def set_prop(block, name, value):
    pat = re.compile(r'("propertyId":\{"name":"%s",[^}]*\},"resourceType":"GMOverriddenProperty","resourceVersion":"2.0","value":")([^"]*)(")' % name)
    if pat.search(block): return pat.sub(lambda m: f'{m.group(1)}{value}{m.group(3)}', block, count=1)
    # Not overridden yet: copy the line of button_w.
    line = re.search(r'^.*"propertyId":\{"name":"button_w".*\n', block, re.M).group(0)
    new = re.sub(r'"value":"[^"]*"', f'"value":"{value}"', line.replace('"name":"button_w"', f'"name":"{name}"'))
    return block.replace(line, line + new, 1)


def migrate(path):
    changed = 0

    def fix(m):
        nonlocal changed
        block = m.group(0)
        if '"o_button"' not in block: return block
        key = (prop(block, 'page'), prop(block, 'action'))
        if key not in MOVES: return block
        ox, oy, nx, ny, w, h = MOVES[key]
        x, y = (float(re.search(rf'"{c}":([\d.]+),', block).group(1)) for c in 'xy')
        if (x, y) != (ox, oy):
            if (x, y) != (nx, ny): print('skipped (edited by hand):', path.stem, *key, x, y)
            return block
        block = re.sub(r'"x":[\d.]+,', f'"x":{nx}.0,', block, count=1); block = re.sub(r'"y":[\d.]+,', f'"y":{ny}.0,', block, count=1)
        changed += 1
        return set_prop(set_prop(block, 'button_w', w), 'button_h', h)

    text = path.read_text(encoding='utf-8')
    new = re.sub(r'\{"\$GMRInstance":"v4".*?"y":[\d.]+,\},', fix, text, flags=re.S)
    if new != text: path.write_text(new, encoding='utf-8', newline='\n')
    print(path.stem, 'buttons updated:', changed)


if __name__ == '__main__':
    for room in ('r_menu', 'r_game', 'r_experiments', 'r_test'): migrate(ROOT / 'rooms' / room / f'{room}.yy')
