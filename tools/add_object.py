"""Creates GameMaker objects by copying the .yy of an existing one (format always matches the project) and registers them.

    python tools/add_object.py o_wraith=o_boss:spr_wraith o_hazard=o_effect:
The part after ":" is the sprite (empty = no sprite). The .gml events of a new object are written by hand. Idempotent.
"""
import json, sys
from gm_sprite import ROOT, read, register


def add_object(name, template, sprite):
    path = ROOT / 'objects' / name / f'{name}.yy'
    if path.exists(): return
    data = read(ROOT / f'objects/{template}/{template}.yy')
    data['%Name'] = data['name'] = name
    data['spriteId'] = {'name': sprite, 'path': f'sprites/{sprite}/{sprite}.yy'} if sprite else None
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8', newline='\n')
    register([name], 'objects'); print('added', name)


if __name__ == '__main__':
    for arg in sys.argv[1:]:
        name, rest = arg.split('='); template, sprite = rest.split(':'); add_object(name, template, sprite)
