"""Fixed-camera performance study. Run with
the same pack and shader as turn.py."""
import subprocess
import sys
from multiprocessing import get_context
import numpy as np
import turn

# Keep the 132-sample export intact. Mix a
# small toss, a rest,
# a high toss and a second rest in this
# longer preview.
rig=(turn.root.parent/'source/Source/rig.js').read_text()
cycles=[.61,0,1,0]
script=rig+'\nconst cycles='+str(cycles)+''';
for(let i=0;i<528;i++){
  const drift=Math.sin(2*Math.PI*i/528)
  const matrix=idlePose(i%132/60,
    cycles[Math.floor(i/132)],drift,
    true,true,Math.floor(i/132))
  process.stdout.write(
    Buffer.from(matrix.buffer))
}
'''
turn.motion=np.frombuffer(subprocess.check_output(['node','-e',script]),'f').reshape(528,9,4,4)
turn.performance=cycles
assert np.max(np.abs(turn.motion-np.roll( \
  turn.motion,1,axis=0)))<.12
assert np.all(turn.motion[:,4:6]==np.eye(4))
def frame(i):
    return turn.render(i*2,-23,4,960) \
      .tobytes()

if __name__=='__main__':
    with get_context("fork").Pool(4) as pool:
        for data in pool.imap(frame,range( \
          264)):
            sys.stdout.buffer.write(data)
