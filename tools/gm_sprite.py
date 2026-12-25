"""Shared writer of native GameMaker sprites (one layer, any number of frames) used by the art tools.

Frame, layer and keyframe IDs are derived from the sprite name, so re-running a tool gives identical files.
"""
from pathlib import Path
import copy, json, re, uuid

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return json.loads(re.sub(r',\s*([}\]])', r'\1', Path(path).read_text(encoding='utf-8-sig')))


def uid(name, what):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f'wallprotocol/{name}/{what}'))


def write_sprite(name, frames, origin=None, speed=5):
    """frames: list of equally sized RGBA images; origin: (x, y), default the centre."""
    data = copy.deepcopy(read(ROOT / 'sprites/spr_button/spr_button.yy'))
    w, h = frames[0].size
    assert all(f.size == (w, h) and f.mode == 'RGBA' for f in frames), name
    data['%Name'] = data['name'] = name
    data.update(width=w, height=h, bbox_left=0, bbox_right=w - 1, bbox_top=0, bbox_bottom=h - 1, origin=4 if origin is None else 9)
    layer = uid(name, 'layer'); data['layers'][0].update({'%Name': layer, 'name': layer})
    seq = data['sequence']; seq['%Name'] = seq['name'] = name; seq['length'] = float(len(frames)); seq['playbackSpeed'] = speed
    seq['xorigin'], seq['yorigin'] = origin or (w // 2, h // 2)
    directory = ROOT / 'sprites' / name
    for old in directory.rglob('*.png') if directory.exists() else []: old.unlink()
    for old in sorted((directory / 'layers').glob('*')) if (directory / 'layers').exists() else []:
        if old.is_dir() and not any(old.iterdir()): old.rmdir()
    data['frames'] = []; keys = []
    for i, im in enumerate(frames):
        frame = uid(name, 'frame' if i == 0 else f'frame{i}')
        data['frames'].append({'$GMSpriteFrame': 'v1', '%Name': frame, 'name': frame, 'resourceType': 'GMSpriteFrame', 'resourceVersion': '2.0'})
        (directory / 'layers' / frame).mkdir(parents=True, exist_ok=True)
        im.save(directory / f'{frame}.png'); im.save(directory / 'layers' / frame / f'{layer}.png')
        keys.append({'$Keyframe<SpriteFrameKeyframe>': '', 'Channels': {'0': {'$SpriteFrameKeyframe': '', 'Id': {'name': frame, 'path': f'sprites/{name}/{name}.yy'}, 'resourceType': 'SpriteFrameKeyframe', 'resourceVersion': '2.0'}}, 'Disabled': False, 'id': uid(name, 'key' if i == 0 else f'key{i}'), 'IsCreationKey': False, 'Key': float(i), 'Length': 1.0, 'resourceType': 'Keyframe<SpriteFrameKeyframe>', 'resourceVersion': '2.0', 'Stretch': False})
    seq['tracks'][0]['keyframes']['Keyframes'] = keys
    data['parent'] = {'name': 'Art', 'path': 'folders/Art.yy'}
    (directory / f'{name}.yy').write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8', newline='\n')


def register(names, kind='sprites'):
    """Adds missing resources to the .yyp in alphabetical order."""
    path = ROOT / 'Wall Protocol.yyp'; text = path.read_text(encoding='utf-8')
    for name in names:
        if f'"name":"{name}"' in text: continue
        prefix = name.split('_')[0]
        line = f'    {{"id":{{"name":"{name}","path":"{kind}/{name}/{name}.yy",}},}},\n'
        existing = sorted(re.findall(rf'^    \{{"id":\{{"name":"({prefix}_\w+)"', text, re.M)); later = [s for s in existing if s > name]
        if later: anchor = f'    {{"id":{{"name":"{later[0]}"'; text = text.replace(anchor, line + anchor, 1)
        else:
            m = re.search(rf'^    \{{"id":\{{"name":"{existing[-1]}".*\n', text, re.M); text = text[:m.end()] + line + text[m.end():]
    path.write_text(text, encoding='utf-8', newline='\n')
