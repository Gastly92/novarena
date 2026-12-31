"""Tracking camera study. Run with the pack
and shader used by turn.py."""
from math import sin,cos,pi,sqrt
import sys
import numpy as np
import turn as art
from multiprocessing import get_context

span=5.62
stride=3.6
steps=36 # samples per full gait at 60 Hz
def rotate(x=0,y=0,z=0):
    a,b,c=cos(x),cos(y),cos(z)
    d,e,f=sin(x),sin(y),sin(z)
    return np.array([[b*c,b*f,-e],[d*e*c-a* \
      f,d*e*f+a*c,d*b],[a*e*c+d*f,a*e*f-d*c,a*b]])

def joint(origin,rot,target):
    m=np.eye(4)
    m[:3,:3]=rot
    m[3,:3]=target-np.array(origin)@rot
    return m

def pivot(origin,rot):
    return joint(origin,rot,origin)

def aim(v):
    # Rotate vertical into the hip or knee
    # direction.
    x,y,z=v/np.linalg.norm(v)
    return rotate(-np.arcsin(y),np.arctan2( \
      x,z))

def footpath(u):
    # The planted boot moves at exactly the
    # ground velocity.
    phase=(u+.15)%1
    if phase<=.30:
        return stride*(phase-.15),0.,0.
    q=(phase-.30)/.7
    y=stride*(phase-.15-q*q*(3-2*q))
    z=sin(pi*q)**2*(.505+.178*sin(2*pi*q))
    pitch=sin(pi*q)**2*(.44+.8*sin(2*pi*q))
    return y,z,pitch

def leg(m,side,u,body,hang=None):
    start=0 if side<0 else 3780
    local=m[start:start+3780]
    verts=art.xyz[start:start+3780]
    hip=(np.array([side*.246,0,1.24,1])@body)[:3]
    if hang is not None:
        knee,ankle,pitch=hang
    else:
        y,z,pitch=footpath(u)
        ankle=np.array([side*.38,y,.23+z])
    heel=[side*.958,-side*.019,.23]
    base=rotate(z=.28-side*.54)@rotate(x=pitch)
    boot=joint(heel,base,ankle)
    if hang is None:
        correction=min(0.,(verts[1172:1484]@base[:,2]+boot[3,2]).min())
        ankle[2]-=correction
        boot[3,2]-=correction
    local[1172:]=boot
    line=hip-ankle
    length=np.linalg.norm(line)
    if hang is None:
        axis=line/length
        pole=np.array([side*.14,-1.,0])
        pole-=axis*(axis@pole)
        reach=max(1.23,length+.002)
        knee=(ankle+hip)*.5+pole*(.5*sqrt(reach**2-length**2)/np.linalg.norm(pole))
    rest=np.array([.731*side,.027*side,.772])
    shin=aim(knee-ankle)
    thigh=aim(hip-knee)
    local[3084:]=joint(heel,rotate(y=side*.21)@shin,ankle)
    # Attach the armor to the knee. Transport
    # each tube ring along
    # the two segments so the painted leg
    # stays continuous.
    guard=rotate(y=side*.53)@rotate(x=np.arctan2((hip-ankle)[1]*-1,length)*.45)
    local[672:1172]=joint(rest,guard,knee)
    for first,n,mid,end in [(0,22,7,15),( \
      352,20,9,15)]:
        for j in range(end+1):
            sl=slice(first+j*n,first+(j+1)*n)
            origin=verts[sl].mean(0)
            if j<=mid:
                f=j/mid if first==0 else \
                   .46+.54*j/mid
                dest=ankle+(knee-ankle)*f
                rot=rotate(y=side*.55)@shin
            else:
                f=(j-mid)/(end-mid)
                if first: f*=.41
                dest=knee+(hip-knee)*f
                rot=rotate(y=side*.91)@thigh
            local[sl]=joint(origin,rot,dest)
    return ankle

def pose(i,points,t):
    u=i/steps
    a=2*pi*u
    swing=sin(a)
    bounce=.099-.096*cos(2*a-.27)
    body=joint([0,0,1.17],rotate(.158,.033*cos(a),-.135*swing),
               [.055*cos(a),-.08,1.123+bounce])
    head=pivot([.258,0,2.39],rotate(-.105+.021*sin(2*a),-.029*cos(a),.074+.105*swing))@body
    crest=pivot([.16,.23,3.14],rotate(.048*sin(2*a-.7),.03*sin(2*a),-.84+.047*cos(a)))@head
    fist=pivot([-.34,0,2.061],rotate(-.55*swing,.08,.35*swing))@body
    hand=pivot([.64,0,2.006],rotate(.17*swing,-.047+.042*cos(2*a),-.28-.08*swing))@body
    core=np.array([1.48454,-.60,2.658])
    goal=(np.r_[core,1]@hand)[:3]+[.026,-.094,.084+.045*sin(2*a-1)]
    spark=joint(core,rotate(.08,-.19*sin(2*a),.7),goal)
    m=np.array([body,head,crest,spark,np.eye(4),np.eye(4),fist,hand])[art.ids]
    for side in (-1,1):
        leg(m,side,u+(side>0)*.5,body)
    tips=points[art.part('crest','embers')]
    f=np.clip(-tips[:,0]/1.88,0,1)
    tips[:,0]-=.4*f
    tips[:,2]+=.12*f*np.sin(2*a+3*tips[:,0])-.22*f
    embers=points[art.part('embers','spark')]
    for j in range(len(embers)//84):
        group=embers[j*84:(j+1)*84]
        group[:,0]-=.6*((i/66+.371*j)%1)
    return points,m,float(abs(i%180-98)<4), \
      0.,.85

def floor(i,W,a,e,x,y,bg):
    # Orthographic ground plane in world
    # space, fixed under planted feet.
    depth=(y*span-2.10*cos(e))/sin(e)
    across=x*span
    X=across*cos(a)+depth*sin(a)
    Y=across*sin(a)-depth*cos(a)-stride*i/steps
    fade=np.exp(-.09*depth**2)
    line=np.minimum(abs((X+.9)%1.8-.9),abs((Y+.9)%1.8-.9))
    glow=fade*(.43+.56*np.exp(-((line/.014)**2)))
    shadow=np.exp(-1.35*(X**2+.59*(Y+stride*i/steps)**2))
    base=np.array([13,17,35])+bg[:,:,None]*[34,34,48]
    return np.clip(base+glow[:,:,None]*[24, \
      28,38]-shadow[:,:,None]*[27,30,42],0,255).astype('uint8')

def render(i,a,e,W):
    return art.render(i,a,e,W,sys.modules[ \
      __name__])

def camera(i):
    # Two seconds on each view, with eased
    # moves between.
    def ease(t):
        t=min(1,max(0,t))
        return t*t*(3-2*t)
    side=ease((i-102)/62)
    battle=ease((i-266)/93)
    return -37-37*side+29*battle,10-3*side+ \
      23*battle

def frame(n):
    return render(n*2,*camera(n*2),864) \
      .tobytes()

def check():
    for s in (-1,1):
        last=None
        for i in range(steps*2):
            u=i/steps
            m=np.empty((7560,4,4))
            leg(m,s,u,np.eye(4))
            j=(s>0)*3780
            sole=art.xyz[j+1172:j+1484]@m[j+1172,:3,:3]+m[j+1172,3,:3]
            assert sole[:,2].min()>-.0001
            if (u+.15)%1<=.30:
                sole[:,1]-=u*stride
                if last is not None:
                    assert np.max(abs(last- \
                      sole))<1e-6
                last=sole
            else:
                last=None

if __name__=='__main__':
    check()
    with get_context('fork').Pool(4) as pool:
        for data in pool.imap(frame,range( \
          234)):
            sys.stdout.buffer.write(data)
