"""Point every model's materials at the shared cukil materials.

Reads the material names inside each .gltf/.glb in '3D Asset' and writes them into the matching
.import file (Godot's own "use external material" setting), then switches off the mesh options
that fight flat-shaded models. Run it after exporting from Blender, then let Godot re-import.

    python art_src/pasang_impor.py [project folder]
"""
import glob
import json
import os
import re
import struct
import sys

root = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
BAHAN = {
    'Cukil': 'cukil.tres', 'CukilDaun': 'cukil_daun.tres', 'CukilNyala': 'cukil_nyala.tres', 'CukilBuah': 'cukil_buah.tres',
    'CukilMentah': 'cukil_mentah.tres', 'CukilTangan': 'cukil_tangan.tres', 'CukilMata': 'cukil_mata.tres',
    'CukilCat': 'cukil_cat.tres',
}
LINGKAR = ('Jalan', 'Lari', 'Diam', 'Idle', 'Chase', 'RunAway', 'Celingak', 'Duduk', 'Mengetik', 'Makan', 'Memasak', 'Tidur', 'Mandi', 'Panen',
           'Paku', 'Pintu_Besi', 'Duduk_Tangga')              # animations that repeat
TEMPLATE = '''[remap]

importer="scene"
importer_version=1
type="PackedScene"

[deps]

source_file="res://%s"

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=false
meshes/generate_lods=false
meshes/create_shadow_meshes=true
meshes/light_baking=0
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
'''


def gltf_json(path):
    raw = open(path, 'rb').read()
    if raw[:4] == b'glTF':
        n = struct.unpack('<I', raw[12:16])[0]
        return json.loads(raw[20:20 + n])
    return json.loads(raw)


def loop_animations(names):
    return ''.join('"%s": {\n"settings/loop_mode": 1\n},\n' % n for n in names if n in LINGKAR)


done = 0
for path in sorted(glob.glob(os.path.join(root, '3D Asset', '**', '*.gl*'), recursive=True)):
    if not path.endswith(('.gltf', '.glb')):
        continue
    j = gltf_json(path)
    names = [m.get('name', '') for m in j.get('materials', [])]
    if not any(n in BAHAN for n in names):
        continue                                   # not one of ours
    rel = os.path.relpath(path, root).replace(os.sep, '/')
    imp = path + '.import'
    text = open(imp, encoding='utf8').read() if os.path.exists(imp) else TEMPLATE % rel
    mats = ''.join('"%s": {\n"use_external/enabled": true,\n"use_external/path": "res://Art/bahan/%s"\n},\n' % (n, BAHAN[n])
                   for n in names if n in BAHAN).rstrip(',\n') + '\n'
    sub = '_subresources={\n'
    anims = loop_animations([a.get('name', '') for a in j.get('animations', [])]).rstrip(',\n')
    if anims:
        sub += '"animations": {\n' + anims + '\n},\n'
    sub += '"materials": {\n' + mats + '}\n}\n'
    text = re.sub(r'_subresources=\{.*?\n?\}\n(?=gltf/|\Z)', lambda m: sub, text, flags=re.S)
    text = re.sub(r'meshes/generate_lods=\w+', 'meshes/generate_lods=false', text)
    text = re.sub(r'meshes/ensure_tangents=\w+', 'meshes/ensure_tangents=false', text)
    open(imp, 'w', encoding='utf8', newline='\n').write(text)
    done += 1
print('import settings written for', done, 'models')
