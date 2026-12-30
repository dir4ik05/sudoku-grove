"""Apply the Sudoku build configuration to Android, iOS and Dart."""
import json, re, subprocess
from pathlib import Path
from xml.sax.saxutils import escape
from icons import generate
root=Path(__file__).resolve().parents[1]
def run(*args):
    subprocess.run(args,cwd=root,check=True)
def patch(path,pattern,value):
    before=path.read_text()
    after,n=re.subn(pattern,lambda _:value,before,flags=re.M)
    if n==0: raise ValueError(f'No match: {path} {pattern}')
    path.write_text(after)
def configure(app):
    cfg=json.loads((app/'game.json').read_text())
    name,ident=cfg['name'],cfg['id']
    assert re.fullmatch(r'[a-z][a-z0-9]*(\.[a-z][a-z0-9]*){2,}',ident)
    assert re.fullmatch('[a-z][a-z0-9_]*',cfg['slug'])
    assert re.fullmatch(r'\d+\.\d+\.\d+\+[1-9]\d*',cfg['version'])
    assert re.fullmatch(r'[a-fA-F0-9]{12}',cfg['accent']+cfg['paper'])
    assert name and len(name)<=30 and not set(name).intersection('"$\\\n')
    assert cfg['languages'] and set(cfg['languages'])<={'ru','en'}
    assert set(cfg['modules'])<={'daily','statistics','guide','settings'}
    assert cfg['font'] in ('Lora','Manrope')
    build=app/'android/app/build.gradle.kts'
    old=re.search(r'namespace = "([^"]+)"',build.read_text())[1]
    android=app/'android/app/src/main'
    kotlin=android/'kotlin'
    src=kotlin/old.replace('.','/')/'MainActivity.kt'
    target=kotlin/ident.replace('.','/')/'MainActivity.kt'
    target.parent.mkdir(parents=True,exist_ok=True)
    if src!=target:
        if target.exists(): raise FileExistsError(target)
        src.rename(target)
    for path in [build,target,app/'ios/Runner.xcodeproj/project.pbxproj']:
        patch(path,re.escape(old),ident)
    patch(android/'AndroidManifest.xml',r'android:label="[^"]+"','android:label="'+escape(name)+'"')
    patch(app/'ios/Runner/Info.plist',r'<key>CFBundleDisplayName</key>\s*<string>[^<]+</string>','<key>CFBundleDisplayName</key>\n\t<string>'+escape(name)+'</string>')
    patch(app/'ios/Runner/Info.plist',r'<key>CFBundleName</key>\s*<string>[^<]+</string>','<key>CFBundleName</key>\n\t<string>'+cfg['slug']+'</string>')
    patch(app/'pubspec.yaml','^version: .*','version: '+cfg['version'])
    variables=['// Generated from game.json by tool/configure.py.']
    for key in ('name','font','languages','modules','ads','analytics'):
        variables.append(f"const game{key.title()} = {json.dumps(cfg[key],ensure_ascii=False)};")
    for key in ('accent','paper'):
        variables.append(f"const game{key.title()} = 0xff{cfg[key]};")
    path=app/'lib/brand.dart'
    path.write_text('\n'.join(variables)+'\n')
    generate(app,app/cfg['icon'])
    run('dart','format',str(path))

if __name__ == '__main__':
    configure(root)
