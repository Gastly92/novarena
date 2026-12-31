"""Rosie hovering above a moving arena
grid. Same pack and shader as idle."""
import sys
from math import sin,cos,pi
from multiprocessing import get_context
import numpy as np
import turn as art
from run_preview import joint,pivot,rotate, \
  leg,camera

span=5.82
height=2.25
speed=4.5

def ease(x):
    x=min(1,max(0,x))
    return x*x*(3-2*x)

def travel(i):
    return ease((min(i,600-i)-45)/50)

def spark_scale(i):
    return 1-ease((min(i,600-i)-29)/18)

def distance(i):
    # Integral of the eased speed. No ground
    # drift in idle.
    x=min(i,600-i)-45
    t=min(1,max(0,x/50))
    d=50*(t**3-.5*t**4)+max(0,x-50)
    return speed*(d if i<300 else 460-d)/60

def arms(m,body,s,w,a):
    # Rotate each forearm about the posed
    # elbow and ease the cloth
    # between the two rigid pieces, keeping
    # the bracer circular.
    j=6+(s>0)
    start=np.flatnonzero(art.ids==j)[0]
    cuff=start+art.keys['leftBracer']-art.keys['leftSleeve']
    shoulder=np.array([.58,0,2.001]) if s>0 \
       else np.array([-.32,0,2.047])
    elbow=np.array([1.068,-.19,1.827]) if s \
      >0 else np.array([-.902,-.089,1.87])
    # Use one elbow hinge through the whole
    # sweep. Start in the
    # sculpted bend plane and lead with the
    # upper arm on departure.
    wrist=np.array([1.418,-.56,2.316]) if s \
      >0 else np.array([-.667,-.51,1.54])
    def unit(v):
        return v/np.linalg.norm(v)
    def basis(axis,guide):
        hinge=unit(np.cross(axis,guide))
        return np.array([axis,np.cross( \
          hinge,axis),hinge])
    humerus=elbow-shoulder
    rest=unit(humerus)
    forearm=unit(wrist-elbow)
    initial=basis(rest,forearm)
    flex=np.arccos(rest@forearm)
    # Elbows stay outside the tunic and point
    # behind the wrists.
    target=unit(np.array([s*.39,.64+.033*sin(a-.9),-.76]))
    axis=unit((1-w)*rest+w*target)
    guide=(1-w)*initial[1]+w*np.array([-s*.26,-1.,0.])
    if s>0:
        # Draw the fist toward the ribs
        # before sweeping both arms back.
        tuck=smooth(w/.68)
        r=unit(np.array([.582,-.089,-.177]))
        inward=unit(np.array([-.235,-.421,-.33]))
        mirror=unit((1-w)*r+w*target)
        axis=unit((1-tuck)*axis+tuck*mirror)
        front=(1-w)*basis(r,inward)[1]+w*np.array([-.26,-1.,0.])
        guide=(1-tuck)*guide+tuck*front
        flex+=tuck*(np.arccos(r@inward)-flex)
    posed=basis(axis,guide)
    angle=flex+(.59-flex)*w
    direction=cos(angle)*axis+sin(angle)*posed[1]
    # Fit both segments to the fist arm as
    # the hands come in.
    fit=smooth(w/.68) if s>0 else 0.
    up_len=np.linalg.norm(humerus)
    fore_len=np.linalg.norm(wrist-elbow)
    scale=1+fit*(.6147959/up_len-1)
    upper=pivot(shoulder,initial.T@np.diag([scale,1,1])@posed)
    end=shoulder+up_len*scale*axis
    rot=basis(forearm,-rest).T@basis(direction,-axis)
    stretch=1+fit*(.58426535/fore_len-1)
    rot=(np.eye(3)+(stretch-1)*np.outer(forearm,forearm))@rot
    lower=joint(elbow,rot,end)@body
    m[start:cuff]=upper@body
    m[cuff:art.keys['leftEnd' if s>0 else \
       'rightEnd']]=lower
    for ring,f in ((4,.09),(5,.46),(6,.89), \
      (7,1.),(8,1.)):
        k=start+18*ring
        m[k:k+18]=(1-f)*(upper@body)+f*lower

# The two hands have different surface
# topology. Curl the painted
# open hand first, then switch to the
# reflected fist at the cuff.
left=art.part('leftPalm','leftEnd')
right=art.part('rightPalm','rightEnd')
offset=left.start-right.start
fist_faces=art.faces.copy()
sel=(art.faces[:,0]>=left.start)&(art.faces[:,0]<left.stop)
src=(art.faces[:,0]>=right.start)&(art.faces[:,0]<right.stop)
fist_faces[sel]=art.faces[src,::-1]+offset

def grip(i):
    return smooth((min(i,600-i)-40)/24)

def triangles(i):
    return fist_faces if grip(i)>=1 else \
       art.faces

def close_hand(i,points,m,body,f=None, \
  closed=None):
    if f is None: f=grip(i)
    if f==0:
        return
    def fist_pose():
        # Reflect the fist relative to its
        # own elbow, so the hand
        # stays seated in the cuff throughout
        # the shoulder sweep.
        rt=m[right.start]@np.linalg.inv(body)
        flip=np.diag([-1.,1.,1.,1.])
        elbow=np.r_[1.068,-.19,1.827,1]
        dst=elbow@m[left.start]
        wrist=np.array([-.667,-.51,1.54])
        origin=np.array([-.902,-.089,1.87])
        axis=(wrist-origin)@rt[:3,:3]@flip[:3,:3]
        axis/=np.linalg.norm(axis)
        target=(np.array([1.418,-.56,2.316])-elbow[:3])@m[left.start,:3,:3]@body[:3,:3].T
        target/=np.linalg.norm(target)
        x,y,z=np.cross(axis,target)
        skew=np.array([[0,-z,y],[z,0,-x],[-y,x,0]])
        align=np.eye(3)-skew+skew@skew/(1+axis@target)
        rot=rt[:3,:3]@flip[:3,:3]@align@body[:3,:3]
        return joint(origin,rot,dst[:3])
    if closed is None: closed=fist_pose()
    if f==1:
        m[left]=closed
        points[left]=points[right]
        return
    forward=np.array([.858,-.451,.244])
    forward/=np.linalg.norm(forward)
    radial=np.cross([-.21,-.08,1],forward)
    radial/=np.linalg.norm(radial)
    basis=np.array([forward,radial,np.cross(forward,radial)])
    base=np.array([1.367,-.506,2.264])
    q=(points[left]-base)@[ [1/.915,0,0],[0 \
      ,1,0],[0,0,1] ]@basis.T
    d,r,h=q.T
    arc=np.maximum(0,d-.19)
    turn=10*f*arc
    radius=1/(10*f)
    rolled=.19+(radius-h)*np.sin(turn)
    h[:]=np.where(d>.19,radius-(radius-h)*np.cos(turn),h)
    d[:]=np.where(d>.19,rolled,d)
    thumb=np.clip((r-.122)/.08,0,1)*np.clip((.28-d)/.10,0,1)
    r[:]-=.108*f*thumb
    h[:]+=.049*f*thumb
    curled=base+(q@basis)*[.915,1,1]
    # Seat the curled knuckles at the closed-
    # hand center before
    # changing topology. Do not displace the
    # wrist inside the cuff.
    target=(np.r_[points[right].mean(0),1]@closed@np.linalg.inv(m[left.start]))[:3]
    weight=np.clip((d+.10)/.17,0,1)[:,None]
    points[left]=curled+weight*smooth(f)*(target-curled.mean(0))/weight.mean()

def smooth(x):
    x=min(1,max(0,x))
    return x**3*(10+x*(-15+6*x))

def set_down(m,side,amount,lift):
    # Open the stance while still clear of
    # the ground. Rotate the
    # boot around its ankle so the sole keeps
    # its shape as it levels.
    start=0 if side<0 else 3780
    local=m[start:start+3780]
    heel=np.array([side*.958,-side*.019,.23])
    ankle=(np.r_[heel,1]@local[1172])[:3]
    dest=heel+amount*(ankle-heel)
    dest[2]=heel[2]+lift*(ankle[2]-heel[2])
    rotation=local[1172,:3,:3]
    pitch=np.arctan2(-rotation[2,1],rotation[2,2])
    yaw=np.arctan2(-rotation[1,0],rotation[0,0])
    local[:]=np.eye(4)*(1-amount)+amount*local
    local[1172:3084]=joint(heel,rotate(z=yaw*amount)@rotate(x=pitch*amount),dest)
    local[3084:,3,2]+=dest[2]-heel[2]-amount*(ankle[2]-heel[2])

def glide_leg(m,s,body,phase,w,a):
    # Keep the legs in a shallow swept pose.
    # Bring them under
    # the hips ahead of touchdown, with no
    # alternating leg swing.
    sweep=smooth((phase-63)/36)
    hip=(np.array([s*.246,0,1.24,1])@body)[:3]
    hip[2]+=.478*(1-w)
    thigh=-.078+sweep*(.199-.018*s+.012*sin(a-.5))
    shin=.087+sweep*(.278-.026*s+.021*sin(a-.81))
    toe=.61+sweep*(.195-.038*s+.023*sin(a-1.1))
    knee=hip+[s*.009,.524*sin(thigh),-.524*cos(thigh)]
    ankle=knee+[s*.073,.54*sin(shin),-.54*cos(shin)]
    leg(m,s,0,body,hang=(knee,ankle,toe))
    if phase<95:
        set_down(m,s,smooth((phase-53)/42),w)

def pose(i,points,t):
    a=2*pi*i/120
    b=2*pi*i/150
    w=travel(i)
    hold=1-ease((min(i,600-i)-48)/46)
    body=joint([0,0,1.17],rotate(w*(.13+.014*sin(a)),.021*w*cos(b),-.052*w),
               [.03*w*cos(b),-.07*w,1.17+.478*w+(.021+.032*w)*sin(a)])
    head=pivot([.258,0,2.39],rotate(-.018-.087*w+.012*sin(a-1),-.018*cos(b-.34),.266-w*(.107+.032*sin(b))))@body
    crest=pivot([.16,.23,3.14],rotate(.027*sin(2*a-.7),.031*sin(a-.4),-.14-.67*w+.025*cos(b)))@head
    core=np.array([1.48454,-.60,2.658])
    size=spark_scale(i)
    points[art.ids==3]=core+(points[art.ids==3]-core)*size
    spark=pivot(core,rotate(.05,-.14*sin(2*a),.13*cos(b)))@body
    spark[3,2]+=.046+.021*sin(2*a)-.214*(1-size)
    m=np.array([body,head,crest,spark,np.eye(4),np.eye(4),body,body])[art.ids]
    for s in (-1,1):
        arms(m,body,s,1-hold,a)
        glide_leg(m,s,body,min(i,600-i),w,a)
    close_hand(i,points,m,body)
    tips=points[art.part('crest','embers')]
    f=np.clip(-tips[:,0]/1.88,0,1)*w
    tips[:,0]-=.36*f
    tips[:,2]+=f*(.107*np.sin(2*a+3*tips[:,0])-.235)
    embers=points[art.part('embers','spark')]
    for j in range(len(embers)//84):
        group=embers[j*84:(j+1)*84]
        group[:,0]-=.72*w*((i/66+.371*j)%1)
    return points,m,float(abs(i%230-110)<4) \
      ,0.,.83*w

def floor(i,W,a,e,x,y,bg):
    depth=(y*span-height*cos(e))/sin(e)
    X=x*span*cos(a)+depth*sin(a)
    Y=x*span*sin(a)-depth*cos(a)
    track=Y-distance(i)
    fade=np.exp(-.085*depth**2)
    line=np.minimum(abs((X+.9)%1.8-.9),abs((track+.9)%1.8-.9))
    glow=fade*(.40+.68*np.exp(-((line/.024)**2)))
    shadow=np.exp(-1.9*(X**2+.52*(Y-.17)**2))
    base=np.array([13,17,35])+bg[:,:,None]*[34,34,48]
    return np.clip(base+glow[:,:,None]*[24, \
      28,38]-shadow[:,:,None]*[32,36,52],0,255).astype('uint8')

def render(i,a,e,W):
    return art.render(i,a,e,W,sys.modules[ \
      __name__])

def frame(n):
    i=n*2
    angle,e=camera(i-64)
    angle+=27*ease((i-32)/72)*(1-ease((i-122)/80))
    end=ease((i-462)/86)
    return render(i,angle+13*end,e-20*end, \
      864).tobytes()

def check():
    # Sample the full 60 Hz motion including
    # lift-off and landing.
    for i in range(600):
        p,m,*_=pose(i,art.xyz.copy(),0)
        z=np.einsum('ij,ij->i',p[:7560],m[:7560,:3,2])+m[:7560,3,2]
        assert z.min()>0, (i,z.min())
        if travel(i)==1:
            assert z.min()>.06 and \
               spark_scale(i)==0

if __name__=='__main__':
    check()
    with get_context('fork').Pool(4) as pool:
        for data in pool.imap(frame,range( \
          300)):
            sys.stdout.buffer.write(data)
