# Makes a copy of the demo that also has GMJobs, GMProcGen and GMRecast (from the repos beside this one), with one more part in its tests.
#     python tests/crossover/make.py <new folder>      -> <new folder>/GMTerrain.yyp
import os, shutil, sys

here = os.path.dirname(os.path.abspath(__file__))
root = os.path.dirname(os.path.dirname(here))
out = sys.argv[1]
demo = os.path.join(root, 'source', 'GMTerrain_gml')
shutil.copytree(demo, out, ignore=shutil.ignore_patterns('out', '_work*', '.git'))
extra = []
for name, scripts in (('GMJobs', ['GMJobs_API', 'GMJobs_Tools']), ('GMProcGen', ['GMProcGen_API', 'GMProcGen_tools']), ('GMRecast', ['GMRecast_API', 'GMRecast_Tools'])):
    src = os.path.join(os.path.dirname(root), name, 'source', name + '_gml')
    shutil.copytree(os.path.join(src, 'extensions', name), os.path.join(out, 'extensions', name), ignore=shutil.ignore_patterns('out', '_work*', 'source'))
    extra.append(f'    {{"id":{{"name":"{name}","path":"extensions/{name}/{name}.yy",}},}},')
    for s in scripts:
        shutil.copytree(os.path.join(src, 'scripts', s), os.path.join(out, 'scripts', s))
        extra.append(f'    {{"id":{{"name":"{s}","path":"scripts/{s}/{s}.yy",}},}},')
os.makedirs(os.path.join(out, 'scripts', 'scr_tr_together'))
shutil.copy(os.path.join(here, 'scr_tr_together.gml'), os.path.join(out, 'scripts', 'scr_tr_together'))
yy = open(os.path.join(demo, 'scripts', 'scr_tr_tests', 'scr_tr_tests.yy'), encoding='utf8').read().replace('scr_tr_tests', 'scr_tr_together')
open(os.path.join(out, 'scripts', 'scr_tr_together', 'scr_tr_together.yy'), 'w', encoding='utf8', newline='\n').write(yy)
extra.append('    {"id":{"name":"scr_tr_together","path":"scripts/scr_tr_together/scr_tr_together.yy",},},')

p = os.path.join(out, 'GMTerrain.yyp')
t = open(p, encoding='utf8').read()
folders = ''.join(f'    {{"$GMFolder":"","%Name":"{n}","folderPath":"folders/{n}.yy","name":"{n}","resourceType":"GMFolder","resourceVersion":"2.0",}},\n' for n in ('GMJobs', 'GMProcGen', 'GMRecast'))
t = t.replace('  "Folders":[\n', '  "Folders":[\n' + folders, 1).replace('  "resources":[\n', '  "resources":[\n' + '\n'.join(extra) + '\n', 1)
open(p, 'w', encoding='utf8', newline='\n').write(t)

p = os.path.join(out, 'scripts', 'scr_tr_tests', 'scr_tr_tests.gml')
t = open(p, encoding='utf8').read()
assert t.count('    stages = ["basics", ') == 1
t = t.replace('    stages = ["basics", ', '    static together = function() { return tr_together(self); };\n    stages = ["together", "basics", ')
open(p, 'w', encoding='utf8', newline='\n').write(t)
print('made', out)
