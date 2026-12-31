"""Fire Bob attack study."""
from idle_preview import turn, np, rig, \
   subprocess, get_context, sys
from math import sin,cos,pi,exp
from pathlib import Path
cast=Path(__file__).with_name("cast.js")
script=rig+"\n"+cast.read_text()
motion=np.frombuffer(subprocess.check_output(['node','-e',script]),'f').reshape(-1,9,4,4).copy()
turn.motion=motion
turn.attack=sys.modules[__name__]
origin=np.array([1.48454,-.60,2.658])
def smooth(x):
 x=max(0,min(1,x))
 return x*x*(3-2*x)
def g(i,k,w):return exp(-((i-k)/w)**2)
def pose(i):
 return smooth((i-10)/32)*(1-smooth((i-85)/ \
   32))
def gaze(i):
 return smooth((i-2)/10)*(1-smooth((i-166)/ \
   15))
def meet(i):
 return smooth((i-5)/11)*(1-smooth((i-168)/ \
   16))
def charge(i):
 return smooth((i-36)/26)*(1-smooth((i-62)/ \
   7))
wrist=np.array([1.367,-.506,2.264])
def joint(i):
 return (np.r_[wrist,1]@motion[i,7])[:3]
def flight(i):
 palm=(np.r_[origin,1]@motion[i,0])[:3]
 palm[2]+=.045+.025*sin(i*.14)-.17*g(i,131,7)
 palm+=(joint(i)+[.53-.057*charge(i),-.26,.25]-palm)*pose(i)
 palm[2]+=.20*sin(pi*pose(i))
 u=min(1,max(0,(i-62)/15))**1.45
 v=smooth((i-81)/45)
 dest=np.array([4.90,-.6,2.45])
 c=palm+(dest-palm)*u*(1-v)
 c[2]+=0.035*sin(pi*u)+1.08*sin(pi*v)+.14*g(i,144,10)
 c[0]+=.21*g(i,81,4)
 c[1]-=.66*smooth((i-62)/15)*(1-smooth((i-82)/20))
 return c
positions=np.array([flight(i) for i in \
   range(198)])
for i,c in enumerate(positions):
 # Keep the two sight lines paired as Bob
 # rises above Rosie.
 eye=(np.r_[.245,-.48,2.66,1]@motion[i,1])[:3]
 delta=c-eye
 elevation=np.arctan2(delta[2],np.linalg.norm(delta[:2]))
 def pitch(x):
    return np.array([[1,0,0],[0,cos(x),sin( \
      x)],[0,-sin(x),cos(x)]])
 for bone in (1,2):
    head=motion[i,bone]
    tilt=pitch(-.80*elevation*gaze(i))
    head[:3,:3]=head[:3,:3]@tilt
    head[3,:3]=eye+(head[3,:3]-eye)@tilt
 a=-(.245+.035*smooth((delta[0]-1.5)/2))*meet(i)
 pinch=1-.32*g(i,79,3)+.17*g(i,67,6)-.13*g(i,130,5)
 mat=motion[i,3]
 mat[:3,:3]=(1-.13*charge(i)+.1*g(i,67,3))*np.diag([pinch,1,1/pinch])@np.array([[cos(a),sin(a),0],[-sin(a),cos(a),0],[0,0,1]])
 mat[:3,:3]=mat[:3,:3]@pitch((.018+.78*elevation)*meet(i))
 mat[3,:3]=c-origin@mat[:3,:3]
# Turn the palm out about the wrist while the
# elbow straightens.
def basis(forward,normal):
 f=np.array(forward)/np.linalg.norm(forward)
 r=np.cross(normal,f);r/=np.linalg.norm(r)
 return np.array([f,r,np.cross(f,r)])
rest=basis([.785,-.451,.244],[-.21,-.08,1])
# Leave the wrist free to turn beyond the
# rolled rim.
cuff=turn.part('leftBracer','leftPalm')
rings=turn.xyz[cuff].reshape(-1,24,3).mean(1)
shaft=rings[5]-rings[0]
shaft/=np.linalg.norm(shaft)
def rotate(axis,angle):
 x,y,z=axis
 k=np.array([[0,z,-y],[-z,0,x],[y,-x,0]])
 return np.eye(3)+np.sin(angle)*k+(1-np.cos \
   (angle))*(k@k)
# Sweep round sections between the armor
# pieces in posed space. A blended
# transform on the bent rest sleeve leaves a
# second elbow when extended.
start=turn.keys['leftSleeve']
sleeve=slice(start,start+9*18)
angles=np.arange(18)*2*pi/18
radius=np.array([.204,.199,.194,.188,.182,.176,.171,.164,.158])
def fit_sleeve(i,p,m):
 upper=motion[i,8]
 shoulder=(np.r_[.58,0,2.001,1]@upper)[:3]
 elbow=(np.r_[1.068,-.19,1.857,1]@upper)[:3]
 u=elbow-shoulder
 v=joint(i)-elbow
 # Quadratic fillet tangent to both bones,
 # ending inside the cuff.
 t=np.linspace(0,1,7)[:,None]
 bend=elbow-.47*(1-t)**2*u+.43*t*t*v
 center=np.vstack([shoulder,shoulder+.28*u,bend])
 tangent=np.vstack([u,u,.47*(1-t)*u+.43*t*v])
 tangent/=np.linalg.norm(tangent,axis=1,keepdims=True)
 up=np.cross(tangent,[0,1,0])
 up/=np.linalg.norm(up,axis=1,keepdims=True)
 side=np.cross(up,tangent)
 radial=side[:,None,:]*np.cos(angles)[None,:,None]+up[:,None,:]*np.sin(angles)[None,:,None]
 p[sleeve]=(center[:,None,:]+radius[:,None,None]*radial).reshape(-1,3)
 m[sleeve]=np.eye(4)
 return radial.reshape(-1,3)

def act(i,p,m):
 p[cuff]-=(.10+.14*((p[cuff]-rings[0])@shaft))[:,None]*shaft
 sleeve_normals=fit_sleeve(i,p,m)
 arm=motion[i,7]
 sl=turn.part('leftPalm','leftEnd')
 xyz=turn.xyz[sl]-wrist
 # Roll the forearm along its length. Only
 # bend at the wrist.
 h=pose(i)
 roll=rotate(shaft,2.80*smooth((i-5)/39)*(1-smooth((i-85)/40)))
 w=np.clip((xyz@shaft+.125)/.23,0,1)
 w=w*w*(3-2*w)
 flex=rotate(rest[1],.49*h*w[:,None,None])
 r=rotate(rest[2],.28*h*w[:,None,None])@flex@roll@arm[:3,:3]
 m[cuff,:3,:3]=roll@arm[:3,:3]
 m[cuff,3,:3]=joint(i)-wrist@m[cuff.start,:3,:3]
 m[sl,:3,:3]=r
 m[sl,3,:3]=joint(i)-wrist@r
 tail=p[turn.part('spark','bobSparks')]
 h=np.clip((tail[:,2]-2.77)/.18,0,1)
 tail[:,0]-=.42*h*h*(3-2*h)*smooth((i-57)/11)*(1-smooth((i-76)/12))
 return g(i,170,4),0.,0.,sleeve_normals
def mood(i):
 return g(i,172,5),meet(i),-1-g(i,103,10)
def stage(i,buf,mesh,R,W,center,span):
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
 t=max(0,i-77)
 kick=t/5*exp(1-t/5)
 c=np.array([5.42+.36*kick,-.54,2.45+.06*sin(i*.09)+.19*kick])
 flash=exp(-t/7) if i>=77 else 0
 gold=[230,158,64];navy=[29,42,70];aqua=[78,226,255]
 band(c,[(0,-.43,[255,255,219],1),(.19,-.32,aqua,.6),(.22,-.3,gold,0),(.26,-.28,navy,0),(.45,-.14,[64,100,137],0),(.46,-.15,gold,0),(.515,-.10,[151,75,36],0),(.52,.04,navy,0)],4)
 band(c,[(.56,0,navy,0),(.59,-.04,gold,0),(.63,-.05,[255,211,121],0),(.68,.02,navy,0)],16)
 band(c,[(.72,0,aqua,.32),(.728,0,aqua,.3)],32)
 if flash:
    for v in verts:
        v[3:6]=np.array(v[3:6])*(1-flash)+np.array([255,193,72])*flash
        v[9]+=flash*2
 hot=[255,230,115];fire=[255,99,14]
 if 0<t<21:
    r=.13+1.15*(1-(1-t/21)**2)
    band(c+[0,-.6,0],[(r,-.01,fire,1),(r+.1*(1-t/21),0,hot,2)],48)
 def spark(p,r):
    band(p,[(0,-r,hot,2),(r,0,fire,.9)],4)
 for j in range(32):
    life=16+j%17
    if 0<t<life:
        a=j*2.4
        s=(.68+j%7*.19)*(1-(1-t/life)**2)
        spark([5.1+s*cos(a),-.87,2.45+s*sin(a)-.0013*t*t],(.025+.017*(j%3))*(1-t/life))
 # Pull a few embers inward before ignition.
 head=positions[i]
 q=charge(i)
 if q>0:
    for j in range(7):
        u=((i-35)/17+j*.37)%1
        a=j*2.4+u*.7
        d=.40-.26*u
        spark(head+[d*cos(a),.04,d*sin(a)],.024*q*sin(pi*u))
    buf[turn.ids==3,9]+=q
    buf[turn.ids==7,3:6]+=q*np.array([73,33,6])
 # Taper three luminous ribbons from the
 # moving core to the release point.
 if 62<i<88:
    fade=1-smooth((i-77)/11)
    length=min(2.33,head[0]-positions[62,0])*fade
    for layer,(radius,col) in enumerate([( \
      .118,fire),(.078,[255,178,26]),(.040,[255,250,185])]):
        base=len(buf)+len(verts)
        for j in range(25):
            u=j/24
            for sign in (-1,1):
                pos=head+[-length*u,.232-.032*layer,.07*u+sign*radius*(1-u)**.84*fade]
                verts.append([*pos,*col,*pos,fade*(2.4-1.7*u),0,0,0,1,0])
            b=base+j*2
            if j:tris.extend([(b-2,b-1,b),( \
              b-1,b,b+1)])
    for j in range(12):
        u=(j*.39+i*.045)%1
        spark(head+[-length*u,.08,.07*u+(.14+.08*sin(j*7))*(-1)**j],.025*fade*(1-u))
 for j in range(1,14):
    k=i-j
    if 84<k<122:
        spark(positions[k]+[.03*sin(j),.18,.078*sin(j*3.7+k)],.04*(1-j/14))
 v=np.array(verts)
 v[:,:3]=(v[:,:3]-center)@R
 v[:,:2]=v[:,:2]*W/span+W/2
 return np.vstack([buf,v.astype('f')]),np \
   .vstack([mesh,np.array(tris,np.uint16)])
def frame(n,W=1080):
 close=n>=99
 i=(n-99) if close else n*2
 focus=positions[i]
 center=np.array([2.16,0,2.12])
 span=9.25
 if close:
    # Frame both faces during the flight and
    # the catch.
    spread=smooth((i-52)/25)*(1-smooth((i-88)/38))
    center=np.array([.22+.52*focus[0],-.37,1.42+.48*focus[2]])
    span=3.38+3.12*spread
 center[0]+=.084*g(i,81,5)*sin(2*i)
 img=turn.render(i,-7,6,W,shot=(center,span))
 return img[W//5:W-W//5].tobytes()
if __name__=='__main__':
 with get_context('fork').Pool(6) as pool:
    for data in pool.imap(frame,range(297)):
        sys.stdout.buffer.write(data)
