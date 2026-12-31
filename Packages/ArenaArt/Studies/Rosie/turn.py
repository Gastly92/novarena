import numpy as np,ctypes as ct,sys
from math import *
from pathlib import Path
root=Path(sys.argv[1])/'pack'
raw=(root/'oak.bin').read_bytes()
count=int.from_bytes(raw[:4],'little')
v=np.frombuffer(raw,'3i2,3i1,4u1,u1,2u2',count,4)
faces=np.frombuffer(raw,np.uint16,offset=4+count*18).reshape(-1,3)
motion=np.fromfile(root/'motion.bin','f',offset=16).reshape(-1,516)[:,:128].reshape(-1,8,4,4)
xyz=v['f0']/6000
normal=v['f1']/127
rgb=v['f2'][:,:3]*1.
ids=v['f3']
import json
keys=json.loads((root.parent/'source/features.json').read_text())
idx=np.arange(count)
def part(a,b):
 return slice(keys[a],keys[b])
flame=idx>=keys['hair']
face=part('face','hair')
brass=(rgb[:,0]>182)&(rgb[:,1]>103)&(ids!=3)&(idx<keys['face'])
cloth=(rgb[:,1]>rgb[:,0])&(idx<keys['face'])
metal=((rgb==[48,83,105]).all(axis=1)|(rgb==[86,134,153]).all(axis=1))
quilt=cloth&~metal
skin=np.zeros(count,dtype=bool)
skin[keys["skin"]]=True
heat=flame*.74+(ids==3)*1.05
atlas=np.fromfile(root/'paint.rgba',np.uint8)
uv=v['f4']/65535
alpha=v['f2'][:,3]/255

performance=None
attack=None
def expression(t):
 points=xyz.copy()
 blink=exp(-((t-4.74)/.229)**4)
 follow=max(0,1-((t-2.90)/1.58)**2)
 # Ripples move from the root to the free
 # ends of the flame.
 locks=points[part("tendrils","fringe")]
 weight=np.clip((2.79-locks[:,2])/.575,0,1)**2
 locks[:,0]+=.03*weight*np.sin(2*t+locks[:,0]*2.8)
 locks[:,1]+=.048*weight*np.sin(t+.7)
 locks[:,2]+=.042*weight*np.cos(2*t+locks[:,0]*2)
 crest=part('crest','embers')
 x,y,z=points[crest].T
 f=np.clip(-x/1.92,0,1)
 z+=f*(.068*np.sin(2*t+4*x-1.8)+.026*np.cos(3*t+6*x+2*y))
 y+=.052*f*np.sin(2*t+3*x)
 x+=.046*f*np.cos(2*t+3*z)
 for j,start in enumerate(range(keys[ \
   'embers'],keys['spark'],84)):
    spark=points[start:start+84]
    phase=(t/(2*pi)+j*.371)%1
    center=spark.mean(0)
    spark[:]=center+(spark-center)*sin(pi*phase)**.65
    spark[:,2]+=.429*(phase-.5)
    spark[:,0]+=.105*sin(t+j)
 return points,follow,blink

draw=ct.CDLL(sys.argv[2]).draw
def render(i,angle,elev,W=960,run=None,shot \
  =None):
 a=radians(angle);e=radians(elev)
 R=np.array([[cos(a),sin(a),0],[sin(a)*sin(e),-cos(a)*sin(e),-cos(e)],[sin(a)*cos(e),-cos(a)*cos(e),sin(e)]]).T
 t=i%132*2*pi/132
 points,follow,blink=expression(t)
 glance=0.
 if performance:
    cycle=i//132
    follow*=performance[cycle]
    # The eyes lead the turn. Blink as the
    # gaze returns to the spark.
    glance=exp(-((i-185)/33)**4)
    blink=float(abs(i-222)<4 or abs(i-361)<4)
    # A travelling flicker follows each
    # catch, strongest at the loose tips.
    tips=points[part('crest','embers')]
    weight=np.clip(-tips[:,0]/1.85,0,1)**1.6
    lag=i-12*weight
    flare=.66*np.exp(-((lag-87)/11)**2)+np.exp(-((lag-354)/13)**2)
    tips[:,2]+=weight*(.114*flare+.029*np.sin(i*2*pi*13/528+tips[:,0]*5))
    tips[:,0]-=.055*weight*flare
    # Let the tail curl independently of the
    # core and the palm.
    tail=points[keys['spark']:keys.get('bobSparks',count)]
    strength=np.clip((tail[:,2]-2.745)/.22+np.maximum(0,tail[:,0]-1.63)*1.8,0,1)**2
    tail[:,0]+=.022*strength*sin(3*t)
    tail[:,2]+=.037*strength*cos(3*t+.4)
 m=None if run else motion[i][ids]
 if performance and motion.shape[1]>=9:
    # Keep hard armor rigid. Blend only the
    # sleeve through the elbow.
    upper=motion[i,8]
    start=keys['leftSleeve']
    m[start:keys['leftBracer']]=upper
    for ring,weight in ((4,.12),(5,.45),(6, \
      .83),(7,1.),(8,1.)):
        offset=start+18*ring
        m[offset:offset+18]=upper+weight*(motion[i,7]-upper)
 if run:
    points,m,blink,follow,glance=run.pose(i,points,t)
 if attack:
    blink,follow,glance,sleeve_normals=attack.act(i,points,m)
 p=(np.einsum('ij,ijk->ik',points,m[:,:3,:3])+m[:,3,:3]-[0,0,getattr(run,'height',2.10)])@R
 mesh=faces
 normals=normal
 if attack:
    normals=normal.copy()
    normals[attack.sleeve]=sleeve_normals
 hands=attack if attack else run
 if hasattr(hands,'triangles'):
    mesh=hands.triangles(i)
    if mesh is not faces:
        if not attack: normals=normal.copy()
        normals[hands.left]=normal[hands.right]
 n=np.einsum('ij,ijk->ik',normals,m[:,:3,:3])@R
 light=(n@[-.45,-.66,.59]).clip(0,1)
 shade=.67+.46*light
 rim=(1-n[:,2].clip(0,1))**3
 color=rgb*shade[:,None]+rim[:,None]*[52,25,12]
 color+=((n@[-.24,-.33,.913]).clip(0,1)**16)[:,None]*[19,13,9]
 color[brass]*=[.938,.875,.79]
 color[brass]+=((n[brass]@[-.16,-.4,.9]).clip(0,1)**12)[:,None]*[116,105,65]
 color[cloth]=rgb[cloth]*(.69+.38*light[cloth,None])+rim[cloth,None]*[33,23,8]
 # Cool enamel with a warm glint along the
 # curved plates.
 color[metal]+=((n[metal]@[-.36,-.55,.753]).clip(0,1)**20)[:,None]*[113,128,126]
 color[(ids==4)|(ids==5)]*=[.91,.87,.86]
 # A shared diffuse response for the exposed
 # limbs, jaw and temples.
 key=(n[skin]@[-.52,-.56,.64]).clip(-1,1)
 diffuse=.79+.288*key
 color[skin]=rgb[skin]*diffuse[:,None]+rim[skin,None]*[48,18,4]
 if mesh is not faces:
    color[hands.left]=rgb[hands.right]*(.79+.288*(n[hands.left]@[-.52,-.56,.64]).clip(-1,1))[:,None]+rim[hands.left,None]*[48,18,4]
 color[flame]=rgb[flame]*[1.058,.98,1.04]
 X,Y,Z=xyz[flame].T
 waves=16*np.sin(X*6+Z*8-2*t)+8*np.sin(X*14+Z*19-3*t)
 color[flame,1]+=waves
 color[flame,2]+=np.maximum(0,color[flame,1]-139)*.42
 color[flame,0]-=np.maximum(0,116-color[flame,1])*.53
 color[flame,1]-=np.maximum(0,132-color[flame,1])*.36
 warm=np.exp(-3.05*np.linalg.norm(p-p[ids==3].mean(axis=0),axis=1))
 if hasattr(attack,"spark_scale"):
    warm*=attack.spark_scale(i)
 if hasattr(run,"spark_scale"):
    warm*=run.spark_scale(i)
 warm[skin]*=.5
 color+=warm[:,None]*[241,118,29]
 color+=(np.maximum(0,-n[:,1])*np.exp(-4*abs(xyz[:,2]-2.75))*(~flame))[:,None]*[66,18,2]
 span=run.span if run else 5.12
 if shot:
    center,span=shot
    p-=(np.array(center)-[0,0,2.10])@R
 p[:,:2]=p[:,:2]*W/span+W*.5
 paint=uv.copy()
 # Shift only the painted iris regions,
 # leaving lashes and smile anchored.
 u,w=paint[face].T
 eye=np.exp(-((np.minimum(abs(u-.136),abs(u-.35))/.045)**2+((w-.466)/.078)**2)**2)
 if blink>.38:
    u+=.5
 else:
    w+=.026*follow*eye
    u+=(.012*glance-.008*follow)*eye
    brow=np.exp(-((u-.132)/.071)**4-((w-.318)/.047)**2)
    w+=.015*glance*brow
 edge=np.clip(abs(n[:,2])/.31,0,1)
 edge=.76+.24*(edge*edge*(3-2*edge))
 # Reserve the comet's unused paint channels
 # for the face controls.
 bob=ids==3
 material=quilt.astype(float)
 tick=i if performance else i%132
 # Bob realizes he is airborne a beat after
 # leaving the hand.
 tosses=(69,332) if performance else (69,)
 surprise=max(exp(-((tick-k)/19)**4) for k \
    in tosses)
 material[bob]=-1-surprise
 closures=(96,232,371,468) if performance \
    else (92,)
 paint[bob,0]=max(exp(-((tick-k)/4.3)**4) \
    for k in closures)
 paint[bob,1]=sum(exp(-((tick-k)/34)**4) \
    for k in (141,407))
 if attack:
    paint[bob,0],paint[bob,1],material[bob]=attack.mood(i)
    material[face]=attack.gaze(i)
 buf=np.ascontiguousarray(np.column_stack([p,color,xyz,heat,paint,alpha,edge,material]),np.float32)
 y,x=np.ogrid[-.5:.5:W*1j,-.5:.5:W*1j]
 bg=(1-(x*x+y*y)*1.9).clip(0,1)
 dy=y-2.10*cos(e)/5.12
 r=(x*x+(dy/sin(e))**2)**.5
 img=(np.array([13,17,35])+bg[:,:,None]*[34,34,48]+(r<.33)[:,:,None]*[14,17,23]+(abs(r-.312)<.0018)[:,:,None]*[33,32,35]-np.exp(-50*r*r)[:,:,None]*[29,30,37]).astype('uint8')
 if shot:
    img=(np.array([17,19,39])+bg[:,:,None]*[27,28,46]).astype('uint8')
 if run:
    img=run.floor(i,W,a,e,x,y,bg)
 if attack:
    buf,mesh=attack.stage(i,buf,mesh,R,W,center,span)
 draw(W,W,len(mesh),*[ct.c_void_p(b.ctypes \
   .data) for b in (buf,mesh,img,atlas)])
 return img
if __name__=='__main__':
 if len(sys.argv)==3:
    sys.stdout.buffer.write(np.hstack([ \
      render(i,a,e,520) for i,a,e in [(0,- \
      23,4),(66,-56,10),(60,135,26)]]).tobytes())
 else:
    def frame(i):
        t=i/66
        a=-23 if t<1 else (-23-360*(.5-.5* \
          cos(pi*min(1,(t-1)/3))))
        e=3+24*min(1,max(0,t-1),max(0,4-t))
        return render(i*2%132,a,e).tobytes()
    from multiprocessing import get_context
    with get_context("fork").Pool(4) as pool:
        for data in pool.imap(frame,range( \
          330)):
            sys.stdout.buffer.write(data)
