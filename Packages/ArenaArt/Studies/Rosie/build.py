"""Build the idle study in a fresh folder
outside app assets."""
from pathlib import Path
import sys
import subprocess
import struct


here=Path(__file__).resolve().parent
tools=here.parents[1]/'Tools'
sys.path.insert(0,str(tools))
import unit

def build(target):
    unit.safe(target)
    target.mkdir()
    src=target/'source'
    src.mkdir()
    scripts=src/'Source'
    scripts.mkdir()
    base=(tools/'Source/rig.js').read_text( \
      ).split('const stride=')[0]
    assert 'function pose' not in base
    (scripts/'rig.js').write_text(base+(here/'idle.js').read_text())
    for name in ('swing','reaction', \
      'finish'):
        (scripts/(name+'.js')).touch()
    (src/'unit.json').write_text(
        '{"unit":"ashka","rig":1,"skills":{"ashka.hellclaw":"token",'
        '"ashka.brimstone-comet":"token"},"passives":{"stokes":"shared"}}')
    # Color the texture once at export,
    # before the Metal blend.
    raw=subprocess.check_output([
        'ffmpeg','-loglevel','error','-i',here/'paint.png',
        '-f','rawvideo','-pix_fmt','rgba','-'])
    painted=subprocess.check_output(['node',here/'skin.cjs'],input=raw)
    subprocess.run(['ffmpeg','-loglevel','error','-f','rawvideo',
                    '-pix_fmt','rgba','-s','768x384','-i','-',
                    '-frames:v','1',src/'paint.png'],input=painted,check=True)
    subprocess.run(['blender','-b','--factory-startup','-t','2',
                    '--python-exit-code','1','-P',here/'sculpt.py',
                    '--',src/'source.blend'],check=True)
    unit.export(src,target/'pack')
    check_idle(target/"pack")
    unit.blender('preview',target/'pack/oak.bin','idle',target/'idle.blend')


def check_idle(pack):
    raw=(pack/'motion.bin').read_bytes()
    frames=list(struct.iter_unpack('<516f',raw[16:]))
    assert len(frames)==132
    identity=(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1)
    heights=[]
    for i,row in enumerate(frames):
        assert row[64:96]==identity*2
        # Compare the comet and palm in world
        # space.
        def height(bone,x,y,z):
            a,b,c,d=row[16*bone+2:16*bone+16:4]
            return a*x+b*y+c*z+d
        heights.append(height(3,1.48454,-.6,2.658)-height(7,1.42,-.56,2.316))
        # Check every frame transition,
        # including the loop seam.
        assert max(abs(a-b) for a,b in zip( \
          row[:128],frames[i-1][:128]))<.12
    assert min(heights)>.24 and max(heights \
      )>.94
    print( \
      'Idle, boots and comet passed')


if __name__=='__main__':
    build(Path(sys.argv[1]).resolve())
