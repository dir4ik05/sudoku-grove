"""Generate native launcher and splash resources from the configured master."""
import json, pathlib, subprocess, sys
P=pathlib.Path
def generate(root, source):
    if source.suffix.lower()=='.svg':
        master=root/'build/icon-master.png'
        master.parent.mkdir(exist_ok=True)
        subprocess.run(['inkscape',str(source),'-w','1024','-o',str(master)],check=True)
        source=master
    def png(path,size):
        out=root/path
        out.parent.mkdir(exist_ok=True,parents=True)
        subprocess.run(['magick',str(source),'-background','white','-alpha','remove','-resize',f'{size}x{size}','-strip','PNG24:'+str(out)],check=True)
    png(P('release/icon.png'),512)
    res=P('android/app/src/main/res')
    for density,px in zip(['mdpi','hdpi','xhdpi','xxhdpi','xxxhdpi'],[48,72,96,144,192]):
        png(res/f'mipmap-{density}/ic_launcher.png',px)
        png(res/f'drawable-{density}/launch_image.png',px*2)
    ios=P('ios/Runner/Assets.xcassets')
    icons=ios/'AppIcon.appiconset'
    for entry in json.loads((root/icons/'Contents.json').read_text())['images']:
        px=int(float(entry['size'].split('x')[0])*int(entry['scale'][0]))
        png(icons/entry['filename'],px)
    for scale in [1,2,3]:
        suffix='' if scale==1 else f'@{scale}x'
        png(ios/f'LaunchImage.imageset/LaunchImage{suffix}.png',96*scale)
if __name__=='__main__':
    generate(P.cwd(),P(sys.argv[1] if len(sys.argv)>1 else 'assets/icon.svg'))
