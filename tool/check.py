"""Local artifact and listing checks. No uploading and no remote credentials."""
import hashlib, json, os, re, shutil, struct, subprocess, sys, zipfile
from pathlib import Path as P
os.chdir(P(__file__).resolve().parents[1])
store=sys.argv[1:]==['store']
cfg=json.loads(P('game.json').read_text())
bt=P(os.environ['ANDROID_HOME'])/'build-tools'/'36.0.0'
apk=P('build/app/outputs/flutter-apk/app-release.apk')
aab=P('build/app/outputs/bundle/release/app-release.aab')
def require(cond,why):
    if not cond: raise SystemExit(why)
def call(*args):
    return subprocess.check_output(args,text=True)
sign=call(bt/'apksigner','verify','--verbose','--print-certs',apk)
print('\n'.join(x for x in sign.splitlines() if 'v2 scheme' in x or 'certificate DN:' in x))
test_key='Android Debug' in sign
if store:require(not test_key and P('android/key.properties').is_file(),'Store build needs the owner’s key')
else:require(test_key,'Unexpected signing identity for a test build')
manifest=call(bt/'aapt','dump','badging',apk)
require("package: name='"+cfg['id']+"'" in manifest,'Package mismatch')
version,code=cfg['version'].split('+')
require(f"versionName='{version}'" in manifest and f"versionCode='{code}'" in manifest,'Version mismatch')
require('android.permission.INTERNET' not in manifest,'Recheck offline policy and SDK disclosures')
for row in manifest.splitlines():
    if row.startswith(('package:','sdkVersion','targetSdk','uses-permission','native-code')):print(row)
for f in [apk,aab]:
    with zipfile.ZipFile(f) as z:
        require(z.testzip() is None,'Corrupted '+str(f))
        for abi in ('arm64-v8a','armeabi-v7a','x86_64'):
            require(any(n.endswith('lib/'+abi+'/libapp.so') for n in z.namelist()),'Missing '+abi)
require('jar verified.' in call('jarsigner','-J-Duser.language=en','-verify',aab),'AAB signature failed')
for img in [P('release/icon.png'),*P('release/screens').glob('*.png')]:
    with img.open('rb') as f:
        header=f.read(24)
        require(header[:8]==b'\x89PNG\r\n\x1a\n','Invalid PNG')
        w,h=struct.unpack('>II',header[16:24])
    require((w,h)==((512,512) if img.stem=='icon' else (1080,1920)) and img.stat().st_size<3000000,'Invalid dimensions/size')
require(3<=len(list(P('release/screens').glob('*.png')))<=10,'Check number of screenshots')
for field,limit in [('title',30),('short',80),('full',4000)]:
    value=P('release/'+field+'.txt').read_text().strip()
    require(0<len(value)<=limit,'Check listing '+field)
require(P('release/title.txt').read_text().strip()==cfg['name'],'Title mismatch')
out=P('dist')/('store' if store else 'test')
out.mkdir(exist_ok=True,parents=True)
files=[]
for f in [apk,aab]:
    path=out/('grove-'+version+'-'+out.name+f.suffix)
    shutil.copyfile(f,path)
    files.append(hashlib.file_digest(path.open('rb'),'sha256').hexdigest()+'  '+path.name)
(out/'SHA256SUMS').write_text('\n'.join(files)+'\n')
shutil.make_archive(str(out/'listing'),'zip','release')
print(out, 'Check developer info, privacy policy and physical device QA before publishing.' if store else 'Android Debug. Do not publish.')
