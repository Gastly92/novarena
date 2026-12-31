"""Falling Star. Two-handed cast and
diagonal impact study."""
import sys,ctypes as ct
stellar=ct.CDLL(sys.argv[2]).stellar
from math import sin,cos,pi,exp
from multiprocessing import get_context
import numpy as np
from uppercut import (turn,rotate,joint, \
  pivot,unit,aim,key,ramp,pulse,g,at,
 origin,shoulder,elbow,wrist,start,cuff,free_start,sleeve,fit_sleeve)
from glide_preview import glide_leg,right \
   as left,left as right,sel,src,offset
turn.attack=sys.modules[__name__]
frames=228
opened=turn.faces.copy()
opened[src]=turn.faces[sel,::-1]-offset
def grip(i):return pulse(i,22,35,164,178)
def triangles(i):return opened if grip(i)== \
  1 else turn.faces
def spark_scale(i):return 1-ramp(i,8,16)+ \
  ramp(i,182,192)+.08*g(i,193,4)
def mood(i):return g(i,12,4)+g(i,188,4),.2, \
  -1-g(i,10,5)
def gaze(i):return 2+.76*pulse(i,93,108,147 \
  ,181)
S=np.array([.58,0,2.001])
E=np.array([1.068,-.19,1.857])
W=np.array([1.418,-.56,2.316])
def flight(i):
 phase=min(i+21,237-i)
 return phase,ramp(phase,45,95)

def pose(i):
 high=pulse(i,23,65,94,116)
 push=pulse(i,95,115,142,184)
 _,w=flight(i)
 lift=w*(.69+.045*sin((i-66)*.072))
 hip=np.array([0,0,1.12])
 move=joint(hip,rotate(y=-.04*high+.13*push),hip+[.16*push,0,lift-.09*g(i,25,10)-.035*g(i,191,6)])
 body=pivot(hip,rotate(z=1.04*pulse(i,23,64,143,184)))@move
 head=pivot([.258,0,2.39],rotate(x=-.045*high,y=.04*high,z=.26+.48*pulse(i,23,64,146,183)+.14*pulse(i,85,105,145,172)))@move
 head[3,0]-=.24*pulse(i,27,61,142,184)
 crest=pivot([.16,.23,3.14],rotate(y=-.12*high+.2*g(i,114,10),z=-.14-.19*push))@head
 legs=[np.eye(4),np.eye(4)]
 def limb(s,a,b,c):
    # Pitch both arms in vertical planes
    # pointing toward the ward.
    f=ramp(i,94,116)
    def direction(angle,side):
        return np.array([cos(angle),side, \
          sin(angle)])
    up=direction(.46+.24*s-1.0*f,.42*s-.12)
    low=direction(1.07+.16*s-.9*f-.28*max(0,s)*(1-f),.10*s-.11)
    if i<94:
        # Guide the wrist in one arc relative
        # to the moving shoulder.
        # Resolve the elbow on the circle
        # allowed by both bone lengths.
        t=ramp(i,16,67)
        u,v=np.linalg.norm(b-a),np.linalg.norm(c-b)
        end=u*unit(up)+v*unit(low)
        control=np.array([1.11,-.32,.36] if \
           s>0 else [.58,-.86,-.61])
        reach=(1-t)**2*(c-a)+2*t*(1-t)*control+t*t*end
        axis=unit(reach)
        def pole(d,el):
            n=unit(d)
            return unit(el-n*(n@el))
        guide=(1-t)**2*pole(c-a,b-a)+t*t*pole(end,up)
        guide+=2*t*(1-t)*np.array([.25,.1,- \
          1] if s>0 else [-.58,-.23,-1])
        distance=np.linalg.norm(reach)
        length=(u*u-v*v+distance**2)/(2*distance)
        up=axis*length+pole(reach,guide)*np.sqrt(u*u-length**2)
        low=reach-up
    elif i>116:
        up=key(i,[(116,up),(142,up),(166,[s*.71,-.6,-.61]),(186,b-a)])
        low=key(i,[(116,low),(142,low),(166,[.36*s,-.86,.36]),(186,c-b)])
    arm=joint(a,aim(b-a,up),at(a,body)+[.145*pulse(i,35,62,144,170),0,0])
    hand=joint(b,aim(c-b,low),at(b,arm))
    return arm,hand
 arm,hand=limb(1,S,E,W)
 other,fist=limb(-1,shoulder,elbow,wrist)
 bob=joint(origin,spark_scale(i)*rotate(y=.11*sin(i*.11)),at(origin,hand)+[0,0,.074+.04*sin(i*.14)])
 return np.array([body,head,crest,bob,*legs \
   ,fist,hand,arm,other])
motion=turn.motion=np.array([pose(i) for i \
   in range(frames)])
def basis(f,n):
 f=unit(np.array(f))
 side=unit(np.cross(n,f))
 return np.array([f,side,np.cross(f,side)])
rest=basis([.785,-.451,.244],[-.21,-.08,1])
def present(i,p,m,sl,bracer,s):
 # Turn the palm out while the elbow extends.
 # Both hands use the
 # open hand mesh, with the thumb mirrored on
 # the near side.
 w=pulse(i,36,67,144,163)
 if not w:return
 h=m[sl.start].copy()
 anchor=np.array([1.367,-.506,2.264])
 dest=at(anchor,h)
 # Uncurl the four fingers beyond the
 # knuckles. Preserve the thumb
 # and the wrist contact while the hand
 # rotates upright.
 d,side,_=((p[sl]-anchor)@rest.T).T
 bend=np.clip((d-.17)/.28,0,1)
 weight=np.clip((.214-abs(side))/.055,0,1)
 p[sl]-=(.113*w*weight*bend*bend*(2-bend))[:,None]*rest[2]
 target=basis([-.105,0,1],[1,-.12,0])
 target[1]*=s
 r=rest.T@target
 delta=h[:3,:3].T@r
 axis=np.array([delta[1,2]-delta[2,1],delta[2,0]-delta[0,2],delta[0,1]-delta[1,0]])
 x,y,z=unit(axis)
 k=np.array([[0,z,-y],[-z,0,x],[y,-x,0]])
 theta=np.arccos(np.clip((np.trace(delta)-1)/2,-1,1))
 # Keep the same rotation direction through
 # the half-turn.
 if s==1 and x<0:theta-=2*pi
 theta*=w
 rot=h[:3,:3]@(np.eye(3)+sin(theta)*k+(1-cos(theta))*k@k)
 shaft=unit((W-E)@h[:3,:3])
 m[sl]=joint(anchor,rot,dest+.05*w*shaft)
 m[bracer,3,:3]-=(.066+.049*ramp(i,93,115))*w*shaft
def act(i,p,m):
 body,_,_,_,_,_,fist,hand,arm,other=motion[i]
 phase,air=flight(i)
 for s in (-1,1):
    glide_leg(m,s,body,phase,air,2*pi*i/120)
 m[start:cuff]=other
 m[free_start:turn.keys['leftBracer']]=arm
 a,b,c=at(shoulder,other),at(elbow,other),at(wrist,fist)
 normals=fit_sleeve(a,b,c,p,m,start)
 free=fit_sleeve(at(S,arm),at(E,arm),at(W,hand),p,m,free_start)
 # Mirror the open palm in the forearm frame,
 # with the wrist anchored.
 flip=np.diag([-1.,1.,1.])
 mirror=joint(W,flip@aim((W-E)@flip,c-b),c)
 w=grip(i)
 if w==1:
    p[left]=p[right]
    m[left]=mirror
 elif w:
    local=mirror@np.linalg.inv(fist)
    p[left]=(1-w)*p[left]+w*(p[right]@local[:3,:3]+local[3,:3])
 present(i,p,m,right,turn.part("leftBracer","leftPalm"),1)
 present(i,p,m,left,slice(cuff,left.start),-1)
 return float(36<=i<=96 or 177<=i<=181),0,0 \
   ,np.vstack([normals,free])
def stage(n,buf,mesh,R,W,center,span):
 i=n
 # Faceted floating ward, brass setting and
 # hot fragments.
 verts=[];tris=[]
 def band(c,rings,n=8):
    base=len(verts)+len(buf)
    for j,(r,y,col,heat) in enumerate(rings):
        for k in range(n):
            a=2*pi*k/n
            pos=np.asarray(c)+[r*cos(a),y,r*sin(a)]
            verts.append([*pos,*col,*pos,heat,0,0,0,1,0])
            if j:
                b=base+j*n+k
                d=base+j*n+(k+1)%n
                tris.extend([(b-n,d-n,b),(b,d-n,d)])
 t=max(0,i-148)
 kick=t/8*exp(1-t/8)
 c=np.array([5.1+.12*kick,-.44,1.69+.05*sin(i*.09)-.48*kick])
 flash=exp(-t/7) if i>=148 else 0
 gold=[230,158,64];navy=[29,42,70];aqua=[78,226,255]
 band(c,[(0,-.43,[255,255,219],1),(.19,-.32,aqua,.6),(.22,-.3,gold,0),(.26,-.28,navy,0),(.45,-.14,[64,100,137],0),(.46,-.15,gold,0),(.515,-.10,[151,75,36],0),(.52,.04,navy,0)],4)
 band(c,[(.56,0,navy,0),(.59,-.04,gold,0),(.63,-.05,[255,211,121],0),(.68,.02,navy,0)],16)
 band(c,[(.72,0,aqua,.32),(.728,0,aqua,.3)],32)
 if flash:
    for v in verts:
        v[3:6]=np.array(v[3:6])*(1-flash)+np.array([255,193,72])*flash
        v[9]+=flash*2
 hot=[255,230,115];fire=[255,99,14]
 def spark(p,r):
    band(p,[(0,-r,hot,2),(r,0,fire,.9)],4)
 # Each puff stays at the release point as
 # the hand moves away.
 for onset,anchor in ((7,11),(176,187)):
    age=(i-onset)/21
    if 0<age<1:
        center_puff=at(origin,motion[anchor,3])
        spread=1-(1-age)**2
        for j in range(9):
            a=j*2*pi/9
            d=(.21+.05*sin(4*j))*spread
            center_lobe=center_puff+[d*cos(a),.17+.04*cos(3*a),d*sin(a)+.17*age]
            r=(.155+.025*sin(j*8))*sin(pi*age)**.78
            tint=np.array([255,195,85])*(1-age)+np.array([144,63,72])*age
            band(center_lobe,[(0,-r,tint+[36,28,15],1-age),(r*.84,-.54*r,tint,.75-age*.68),(r,0,tint*.79,.4*(1-age))],12)
            spark(center_puff+[.43*spread*cos(a),-.09,.43*spread*sin(a)+.18*age],.031*sin(pi*age))
        if age<.55:
            band(center_puff+ [0,-.14,0],[( \
              0,-.06,[255,250,180],2),(.18*sin(pi*age/.55),0,hot,1)],18)
 def star(p,r,k,ratio,angle=0):
    base=len(buf)+len(verts)
    for j in range(2*k+1):
        a=pi/2+j*pi/k+angle
        radius=0 if j==0 else r*(1 if j%2== \
          0 else ratio)
        pos=p+[radius*cos(a),-.14*r if j==0 \
           else 0,radius*sin(a)]
        col=[255,255,230] if not j else ( \
          hot if j%2 else [255,162,32])
        verts.append([*pos,*col,*pos,3 if \
           not j else 1.3,0,0,0,1,0])
        if j:tris.append([base,base+j,base+ \
          1+j%(2*k)])
 def plume(q,delta,width,phase):
    # Continuous tapered flame with a white
    # core and curling tip.
    axis=np.array(delta)
    side=unit(np.array([axis[2],0,-axis[0]]))
    for k in range(14):
        u=k/13
        base=len(buf)+len(verts)
        mid=q+axis*u+side*width*(.42*sin(6*u+phase)*u+.4*sin(10*u+phase)*u*u)
        rad=width*(1-u)**.68*(.84+.16*sin(8*u+phase))
        for j in range(5):
            v=(j-2)/2
            pos=mid+side*rad*v+[0,.14*abs(v),0]
            h=min(1,.64*abs(v)+.74*u)
            col=[255-38*h**4,243-205*h,139*(1-h)**3+9]
            verts.append([*pos,*col,*pos,1.65-h,0,0,0,1,0])
            if k and j:
                b=base+j
                tris.extend([(b-6,b-1,b),(b-6,b,b-5)])
 # A small summoning light collapses above
 # the palms.
 if 47<i<109:
    p=np.array([1.16+.59*ramp(i,96,109),-1.18,5.07+.18*ramp(i,52,93)-.34*ramp(i,96,109)])
    r=(.37*ramp(i,47,93)+.18*g(i,96,4))*(1-ramp(i,97,109))
    for j in range(17):
        f=((i-47)/27+j*.382)%1
        a=2.4*j+f*1.8
        spark(p+[(1-f)*cos(a)*1.07,0,(1-f)*sin(a)*.6],.034*sin(pi*f)*pulse(i,47,61,90,101))
    star(p,r,4,.17,.14*sin(i*.31))
    star(p+[0,-.06,0],r*.63,4,.12,pi/4)
 # Mark the ward independently, with no
 # projectile between them.
 if 109<i<148:
    mark=pulse(i,109,118,128,148)
    star(c+[0,-.58,0],.45*mark,4,.16)
    r=1.1-.35*ramp(i,109,134)
    band(c,[(r,-.5,hot,1),(r+.026*mark,-.5,fire,1)],48)
 # A much larger, five-pointed star enters
 # from beyond the top edge.
 if 119<i<148:
    u=(i-119)/29
    p=np.array([5.1-5.24*(1-.64*u-.36*u*u),-.78,8.2-6.51*(.64*u+.36*u*u)])
    for j in range(28):
        f=(.381*j+i*.043)%1
        spark(p+[-2.1*f+.57*sin(31*j),.11,2.64*f],.043*(1-f))
 if 148<=i<214:
    # Ballistic gold streaks lead the
    # advancing fire front.
    for j in range(16):
        u=t/(13+j%12)
        if u>=1:continue
        a=2.4*j
        d=(1-(1-u)**2)*(2.2+.76*sin(j*31))
        q=np.array([5.1+d*cos(a),-1.1,1.7+d*sin(a)+u*.41])
        r=(1-u)*(.51+.19*cos(j))
        plume(q,[-r*cos(a),0,-r*sin(a)],.048*(1-u),j)
        spark(q,.042*(1-u))
    # Little four-point glints travel beyond
    # the edge of the burst.
    for j in range(7):
        u=(t-5-j%4)/(21+5*cos(4*j))
        if not 0<u<1:continue
        a=.22+j*.88
        d=1.21+(1-(1-u)**2)*(1.13+.25*sin(j*4))
        q=np.array([5.1+d*cos(a),-1.23,1.69+d*sin(a)+.62*u])
        star(q,(.105+.09*(j%2))*sin(pi*u),4,.26,.35*sin(j+u*4))
    # Lift individual embers through the
    # dissipating cloud.
    for j in range(39):
        f=(t-8-j%16)/(23+j%23)
        if not 0<f<1:continue
        x=1.42*sin(j*7.7)*(1-.38*f)+.21*sin(5*f+j)
        q=np.array([5.1+x,-1.16,1.05+.56*cos(17*j)+f*(1.78+.64*sin(j))])
        spark(q,(.032+.018*cos(j*5))*sin(pi*f)**.8)
    for j in range(30):
        f=t/(26+j%31)
        if f>=1:continue
        a=2.4*j
        d=f*(1.7+1.22*sin(44*j))
        q=np.array([5.1+d*cos(a),-1.55,1.64+d*sin(a)+4*f-4.3*f*f])
        spark(q,(.03+.027*sin(7*j))*(1-f)**.54)
    if t<6:star(np.array([5.1,-1.65,1.7]), \
      1.55*(1-t/6),8,.3)
 if 119<i<214:
    source=p if i<148 else np.array([5.1,- \
      .78,1.69])
    xy=((source-center)@R)[:2]*W/span+W/2
    stellar.origin=xy
    # Warm reflected flash on the casting
    # side of Rosie.
    f=g(i,149,5)+.28*g(i,157,12)
    buf[:turn.count,3:6]+=f*np.clip(turn.normal[:,0:1]+.12,0,1)*[106,48,10]
 v=np.array(verts)
 v[:,:3]=(v[:,:3]-center)@R
 v[:,:2]=v[:,:2]*W/span+W/2
 return np.vstack([buf,v.astype('f')]),np \
   .vstack([mesh,np.array(tris,np.uint16)])
def frame(n,W=1080):
 close=n>=frames//2
 i=n-frames//2 if close else 2*n
 focus=1-pulse(i,56,94,174,214) if close \
    else 0
 center=np.array([2.54-2.23*focus,-.3,2.98+.08*focus+.1*pulse(i,25,67,111,147)])
 span=10.77-.26*focus
 img=turn.render(i,-10,6,W,shot=(center,span))
 if 119<i<214:
    stellar(W,ct.c_void_p(img.ctypes.data), \
      *[ct.c_float(v) for v in (*stellar \
      .origin,W/span)],i-148)
 return img[W//5:W-W//5].tobytes()
if __name__=='__main__':
 with get_context('fork').Pool(6) as pool:
    for data in pool.imap(frame,range( \
      frames*3//2)):
        sys.stdout.buffer.write(data)
