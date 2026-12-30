"""Bake studies for the Metal player.
Run after build.py with the same pack and
the combined shader. Each worker imports
one study because they patch turn.motion.
"""
import importlib
import json
import subprocess
import sys
from pathlib import Path
import numpy as np
import turn as art

folder = art.root
clips = ('idle_preview', 'glide_preview',
         'uppercut', 'hit', 'bob_attack',
         'falling_star', 'downed')
keys = art.keys
# The fitted mesh has one group per
# flexible ring, plus rigid accessories.
groups = art.ids.copy()
cursor = 8
rings = []
def assign(start, count, width):
    global cursor
    end = start + count * width
    groups[start:end] = np.repeat(
        np.arange(cursor, cursor+count),
        width)
    cursor += count

for side in (0,3780):
    assign(side,16,22)
    assign(side+352,16,20)
    assign(side+672,1,500)
    assign(side+1172,1,1912)
    assign(side+3084,1,696)
for palm in ('rightPalm','leftPalm'):
    start = keys[palm]-1474
    rings.extend(range(cursor,cursor+9))
    assign(start,9,18)
    assign(start+162,1,880)
    assign(start+1042,1,432)
assert cursor == 100
# Two additional groups for mirrored fists
# and palms, plus expression controls.
width = 104
indices = [np.where(groups==j)[0]
           for j in range(cursor)]
hands = [indices[6],indices[7]]

def sample(clip,n):
    if clip in (3,6):
        return 132+min(n,115 if clip==6 \
           else 131)
    if clip==1:
        return round(np.interp(n,
            [0,25,94,119],[29,96,504,571]))
    if clip in (2,4,5):
        hit,end = {2:(90,195),4:(77,197),
                   5:(148,227)}[clip]
        return round(np.interp(n,
            [0,61,131],[0,hit,end]))
    return n

def bake(clip):
    study = importlib.import_module(clips[ \
      clip])
    frames = []
    for n in range(132):
        i = sample(clip,n)
        t = i%132 * np.pi/66
        p,follow,blink = art.expression(t)
        look = 0
        if clip==1:
            p,m,blink,follow,look = study \
              .pose(i,p,t)
        else:
            pose = art.motion[i]
            m = pose[art.ids].copy()
            a = keys['leftSleeve']
            m[a:keys['leftBracer']] = pose[8]
            for j,w in enumerate((.12,.45, \
              .83,1,1),4):
                s = a+18*j
                m[s:s+18] = (1-w)*pose[8]+w \
                  *pose[7]
            if clip:
                blink,follow,look,_ = study \
                  .act(i,p,m)
                look = study.gaze(i)
        row = np.zeros((width,4,4))
        for j,idx in enumerate(indices):
            if not len(idx):
                continue
            joint = m[idx[0]].copy()
            if j in rings or j in (6,7):
                # Fit a rigid ring around its
                # posed centre, even where
                # the
                # study rebuilt sleeve
                # points.
                x = art.xyz[idx]
                y = np.einsum('ij,ijk->ik',
                    p[idx],m[idx,:3,:3])+m[idx,3,:3]
                u,_,v = np.linalg.svd(
                    (x-x.mean(0)).T@(y-y.mean(0)))
                if np.linalg.det(u@v)<0:
                    u[:,-1]*=-1
                joint[:3,:3] = u@v
                joint[3,:3] = y.mean(0)-x \
                  .mean(0)@(u@v)
            row[j] = joint
        if hasattr(study,'triangles') and \
           study.triangles(i) is not art \
          .faces:
            side = int(clip!=5)
            row[100+side] = m[hands[side][0]]
            row[6+side] = 0
        if clip==1 and study.spark_scale(i) \
          ==0:
            row[3] = 0
        # The arena handles the long flight
        # outside the model's render target.
        if clip==4 and 63<=i<125:
            row[3] = 0
        row[102,0] = [blink>.38,follow,look \
          ,clip]
        if hasattr(study,'mood'):
            row[102,1,:3] = study.mood(i)
        frames.append(row)
    data = np.array(frames,dtype='<f2')
    assert np.isfinite(data).all()
    if clip==6:
        assert not data[-1,3,:3].any()
    data.tofile(folder/f'pose{clip}.bin')

def install():
    from concurrent.futures import \
       ThreadPoolExecutor
    def worker(k):
        subprocess.run([sys.executable,'-B',
            __file__,*sys.argv[1:3],str(k)],
            check=True)
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(worker,range(7)))
    info = folder/'manifest.json'
    spec = json.loads(info.read_text())
    assert spec['vertices']==57374
    # Same vertex order for all frames.
    # Collapse the unused copy of each hand.
    verts = [art.v]
    faces = [art.faces]
    ids = [groups]
    count = art.count
    for j,idx in enumerate(hands[::-1]):
        verts.append(art.v[idx])
        sel = np.isin(art.faces[:,0],idx)
        triangles = art.faces[sel,::-1] \
          .astype(int)
        assert np.isin(triangles,idx).all()
        faces.append(triangles-idx[0]+count)
        ids.append(np.full(len(idx),100+j))
        count += len(idx)
    tri = np.vstack(faces)
    assert tri.max()<count<=65536
    with (folder/'oak.bin').open('wb') as f:
        f.write(int(count).to_bytes(4,'little'))
        for block in verts:
            f.write(block.tobytes())
        tri.astype('<u2').tofile(f)
    np.concatenate(ids).astype('u1').tofile(folder/'groups.bin')
    spec.update(vertices=int(count),
        triangles=len(tri),spirit=True,
        skills={'ashka.hellclaw':'swing',
        'ashka.brimstone-comet':'hilt',
        'ashka.fire-bob':'thrust'})
    info.write_text(json.dumps(spec,indent=2)+'\n')

if __name__=='__main__':
    if len(sys.argv)==4:
        bake(int(sys.argv[3]))
    else:
        install()
