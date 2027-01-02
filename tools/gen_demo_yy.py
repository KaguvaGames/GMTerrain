"""Writes the demo's .yy files and GMTerrain.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMTerrain_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_tr_app')
write(os.path.join(d, 'obj_tr_app.yy'), object_yy('obj_tr_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_tr_demo", "scr_tr_island", "scr_tr_show", "scr_tr_stage", "scr_tr_models", "scr_tr_canyon", "scr_tr_meteor", "scr_tr_valley", "scr_tr_levels", "scr_tr_sculpt", "scr_tr_tests", "scr_tr_bench", "scr_tr_autotest"]
SHADERS = {"shd_terrain": "GMTerrain", "shd_terrain_lite": "GMTerrain", "shd_tr_height": "Demo/Shaders", "shd_tr_props": "Demo/Shaders", "shd_tr_sky": "Demo/Shaders", "shd_tr_water": "Demo/Shaders",
           "shd_tr_show": "Demo/Shaders", "shd_tr_show_props": "Demo/Shaders", "shd_tr_show_sky": "Demo/Shaders", "shd_tr_show_sea": "Demo/Shaders"}
for s in ["", "_android", "_props", "_sky", "_sea", "_puff", "_tall", "_copy", "_shade", "_make", "_glow"]: SHADERS["shd_tr_rich" + s] = "Demo/Shaders" # made by make_rich_shaders.py
SPRITES = ["spr_tr_grass", "spr_tr_rock", "spr_tr_sand", "spr_tr_snow"]
for s, folder in SHADERS.items():
    write(os.path.join(G, 'shaders', s, s + '.yy'), shader_yy(s, folder))
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_tr_demo', 'rm_tr_demo.yy'), room_yy('rm_tr_demo', ['obj_tr_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMTerrain", "extensions/GMTerrain/GMTerrain.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMTerrain_API", "GMTerrain_Tools"] + SCRIPTS]
res += [(s, f"shaders/{s}/{s}.yy") for s in SHADERS] + [(s, f"sprites/{s}/{s}.yy") for s in SPRITES]
res += [("obj_tr_app", "objects/obj_tr_app/obj_tr_app.yy"), ("rm_tr_demo", "rooms/rm_tr_demo/rm_tr_demo.yy")]
write(os.path.join(G, 'GMTerrain.yyp'), project_yy('GMTerrain', res, ['rm_tr_demo'], ['island.gmterrain']))
print('ok', len(res), 'resources')
