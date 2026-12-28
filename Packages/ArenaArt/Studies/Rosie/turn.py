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
flame=((rgb[:,0]>=210)&(rgb[:,1]<224)&(rgb[:,2]<95)&(ids==2))|((ids==1)&(rgb[:,0]>210)&(xyz[:,2]>2.90))|((ids==1)&(xyz[:,2]>2.087)&(rgb[:,0]>209)&(rgb[:,1]<175)&(abs(xyz[:,0])>.68))|(ids==3)
brass=(rgb[:,0]>182)&(rgb[:,1]>103)&(xyz[:,2]<2)&(ids!=3)
heat=flame*1.+(ids==3)*1.55
heat[(ids==1)&(rgb[:,0]==255)&(xyz[:,2]<2.31)]=1.6
draw=ct.CDLL(sys.argv[2]).draw
def render(i,angle,elev,W=960):
 a=radians(angle);e=radians(elev)
 R=np.array([[cos(a),sin(a),0],[sin(a)*sin(e),-cos(a)*sin(e),-cos(e)],[sin(a)*cos(e),-cos(a)*cos(e),sin(e)]]).T
 m=motion[i][ids]
 p=(np.einsum('ij,ijk->ik',xyz,m[:,:3,:3])+m[:,3,:3]-[0,0,2.19])@R
 n=np.einsum('ij,ijk->ik',normal,m[:,:3,:3])@R
 light=(n@[-.45,-.66,.59]).clip(0,1)
 shade=.62+.55*light
 rim=(1-n[:,2].clip(0,1))**3
 color=rgb*shade[:,None]+rim[:,None]*[52,25,12]
 color+=((n@[-.24,-.33,.913]).clip(0,1)**16)[:,None]*[19,13,9]
 color[brass]+=((n[brass]@[-.16,-.4,.9]).clip(0,1)**12)[:,None]*[130,120,74]
 color[flame]=rgb[flame]*[1.07,1.015,1.1]
 color[flame,1]+=18*np.sin(xyz[flame,0]*7+xyz[flame,2]*8-i*2*pi/66)
 warm=np.exp(-3.5*np.linalg.norm(p-p[ids==3].mean(axis=0),axis=1))
 color+=warm[:,None]*[227,96,15]
 color+=(np.maximum(0,-n[:,1])*np.exp(-4*abs(xyz[:,2]-2.66))*(~flame))[:,None]*[83,27,6]
 eyes=(ids==1)&(xyz[:,2]>2.17)&(xyz[:,2]<2.765)&(xyz[:,1]<-.39)&(rgb[:,0]>190)&(np.abs(xyz[:,0])<.682)
 color[eyes]=rgb[eyes]*[1.15,1.14,1.12]
 p[:,:2]=p[:,:2]*W/5.23+W*.5
 buf=np.ascontiguousarray(np.column_stack([p,color,xyz,heat]),np.float32)
 y,x=np.ogrid[-.5:.5:W*1j,-.5:.5:W*1j]
 bg=(1-(x*x+y*y)*1.9).clip(0,1)
 dy=y-2.19*cos(e)/5.23
 r=(x*x+(dy/sin(e))**2)**.5
 img=(np.array([13,17,35])+bg[:,:,None]*[34,34,48]+(r<.33)[:,:,None]*[14,17,23]+(abs(r-.312)<.0018)[:,:,None]*[33,32,35]-np.exp(-50*r*r)[:,:,None]*[29,30,37]).astype('uint8')
 draw(W,W,len(faces),*[ct.c_void_p(b.ctypes.data) for b in (buf,faces,img)])
 return img
if __name__=='__main__':
 if len(sys.argv)==3:
    sys.stdout.buffer.write(np.hstack([render(i,a,e,520) for i,a,e in [(0,-24,4),(66,-56,10),(60,135,26)]]).tobytes())
 else:
    def frame(i):
        t=i/66
        a=-24 if t<1 else (-24-360*(.5-.5*cos(pi*min(1,(t-1)/3))))
        e=6+21*min(1,max(0,t-1),max(0,4-t))
        return render(i*2%132,a,e).tobytes()
    from multiprocessing import get_context
    with get_context("fork").Pool(4) as pool:
        for data in pool.imap(frame,range(330)):
            sys.stdout.buffer.write(data)
