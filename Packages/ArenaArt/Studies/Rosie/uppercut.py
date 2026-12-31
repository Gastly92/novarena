"""Molten Uppercut. Preview the right fist,
with Bob held in the left palm."""
from idle_preview import turn,np,sys, \
  get_context
from glide_preview import left,right, \
  fist_faces,close_hand
from run_preview import rotate,joint,pivot
from math import sin,cos,exp,pi
def ease(x):
 x=max(0,min(1,x))
 return x*x*(3-2*x)
def ramp(i,a,b):return ease((i-a)/(b-a))
def pulse(i,a,b,c,d):return ramp(i,a,b)*(1- \
  ramp(i,c,d))
def g(i,k,w):return exp(-((i-k)/w)**2)
def at(v,m):return (np.r_[v,1]@m)[:3]
def unit(v):return v/np.linalg.norm(v)
def aim(v,d):
 a,b=unit(v),unit(d)
 x,y,z=np.cross(a,b)
 k=np.array([[0,z,-y],[-z,0,x],[y,-x,0]])
 return np.eye(3)+k+k@k/(1+a@b)
# Only stretch the draw. Sample it at full
# rate, then resume the
# original 18-sample hold, acceleration and
# follow-through.
extra=16
frames=180+extra
def beat(n):
 if n<=18:return n
 if n>=41+extra:return n-extra
 return 18+(n-18)*23/(23+extra)
def power(i):return pulse(i,15,58,84,117)
def gaze(i):return 2+pulse(beat(i),6,26,108 \
  ,144)
def mood(n):
 i=beat(n)
 return g(i,78,4),.46*pulse(i,18,49,100,138 \
   ),-1-g(i,84,12)
origin=np.array([1.48454,-.60,2.658])
shoulder=np.array([-.32,0,2.047])
elbow=np.array([-.902,-.089,1.87])
wrist=np.array([-.667,-.51,1.54])
upper=elbow-shoulder
fore=wrist-elbow
start=np.flatnonzero(turn.ids==6)[0]
cuff=turn.keys['rightPalm']-432
free_start=turn.keys['leftSleeve']
sleeve=np.r_[start:start+162,free_start:free_start+162]
palm=turn.part('rightPalm','rightEnd')
knuckles=turn.xyz[palm].mean(0)
base=turn.motion.copy()
turn.attack=sys.modules[__name__]
def key(i,rows):
 for (a,v),(b,w) in zip(rows,rows[1:]):
    if i<=b:
        t=ramp(i,a,b)
        return (1-t)*unit(v)+t*unit(w)
 return unit(rows[-1][1])
def spark_scale(n):
 i=beat(n)
 return 1-ramp(i,8,16)+ramp(i,155,165)+.09* \
   g(i,166,3)
def grip(i):
 return pulse(beat(i),10,25,136,153)
def triangles(i):
 return fist_faces if grip(i)==1 else turn \
   .faces
def pose(n):
 i=beat(n)
 prep=pulse(i,18,41,59,77)
 reach=pulse(i,59,78,93,150)
 air=pulse(i,61,88,91,141)
 pull=pulse(i,5,43,101,157)
 dip=pulse(i,21,42,60,74)
 dx=-.28*prep+1.26*reach
 dz=-.18*dip+.63*air-.107*g(i,143,7)
 hip=np.array([0,0,1.12])
 travel=joint(hip,rotate(y=-.038*prep+.16*g(i,70,10)-.09*air),hip+[dx,0,dz])
 yaw=1.23*pull+.26*reach-.59*prep
 body=pivot(hip,rotate(z=yaw))@travel
 head=pivot([.258,0,2.39],rotate(x=.065*prep-.13*air,y=-.04*prep-.08*air,z=.26+.23*pulse(i,6,37,99,151)))@travel
 crest=pivot([.16,.23,3.14],rotate(x=.03*sin(i*.06),y=.14*g(i,78,12)-.09*g(i,104,12),z=-.14))@head
 # Draw the free fist to the belt with a bent
 # elbow. Match the
 # length of the other forearm as the fingers
 # curl into its rest pose.
 tuck=pulse(i,14,43,116,154)
 settle=pulse(i,16,41,119,152)
 S=np.array([.58,0,2.001])
 E=np.array([1.068,-.19,1.857])
 W=np.array([1.418,-.56,2.316])
 u=unit(E-S)*(1-tuck)+tuck*np.array([.69,-.24,-.68])
 v=unit(W-E)*(1-settle)+settle*np.array([-.41,-.92,-.14])
 arm=pivot(S,aim(E-S,u))@body
 axis=unit(W-E)
 length=1+grip(i)*(np.linalg.norm(fore)/np.linalg.norm(W-E)-1)
 fit=np.eye(3)+(length-1)*np.outer(axis,axis)
 hand=joint(E,fit@aim(axis,v)@body[:3,:3],at(E,arm))
 pos=at(origin,hand)+[0,0,.074+.04*sin(i*.14)+.09*g(i,166,5)]
 bob=joint(origin,spark_scale(n)*rotate(y=.11*sin(i*.11),z=.12*pull),pos)
 footbase=joint(hip,rotate(y=.13*air,z=.52*pull+.21*air),hip+[dx,0,.63*air])
 legs=[pivot([s*.24,0,1.2],rotate(y=.30*air \
   *s+.25*air))@footbase for s in (-1,1)]
 # Show the guard first, then chamber the
 # fist for 18 samples.
 # The hips lead the elbow out of the hold.
 # Contact stays at 74.
 u=key(i,[(0,upper),(18,[-.44,-.55,-.74]),(41,[-.96,-.29,-.45]),(60,[-.96,-.29,-.45]),(76,[.94,-.39,-.10]),(91,[.96,-.34,.32]),(121,[.28,-.84,-.48]),(159,upper)])
 v=key(i,[(0,fore),(18,[.67,-.85,.18]),(41,[.025,-1.,.055]),(59,[.025,-1.,.055]),(72,[.98,-.15,.32]),(85,[.70,-.31,.84]),(96,[.69,-.35,.83]),(120,[.81,-.48,.46]),(158,fore)])
 # Drop below the guard before sweeping up
 # into the target.
 v[2]-=.52*pulse(i,59,66,67,74)
 u[2]-=.16*pulse(i,59,66,67,74)
 S=at(shoulder,body)
 swivel=rotate(z=yaw)
 high=joint(shoulder,swivel@aim(upper@swivel,u),S)
 low=joint(elbow,swivel@aim(fore@swivel,v),at(elbow,high))
 return np.array([body,head,crest,bob,*legs \
   ,low,hand,arm,high])
motion=turn.motion=np.array([pose(i) for i \
   in range(frames)])
fist=np.array([at(knuckles,m[6]) for m in \
   motion])
def footwork(n,m):
 i=beat(n)
 # Step out into the windup. The lead knee
 # rises first and the
 # rear toe leaves the ground as the hips
 # drive through the hit.
 load=pulse(i,10,32,114,143)
 shift=pulse(i,59,78,93,150)
 lift=pulse(i,61,88,91,141)
 root=motion[n,0][3,:3]+np.array([0,0,1.12])@motion[n,0][:3,:3]
 for s in (-1,1):
    lead=s>0
    local=m[3780:7560] if lead else m[:3780]
    A=np.array([s*.958,-s*.019,.23])
    K=np.array([s*.731,s*.027,.772])
    H=np.array([s*.22,s*.08,1.24])
    hip=root+[.105*load*(1-shift),0,0]+rotate(z=.48*load).T@(H-[0,0,1.12])
    if lead:
        w=pulse(i,54,79,94,140)
        up=unit(np.array([.94,-.37,-.18-.42*(1-lift)]))
        down=unit(np.array([-.28,-.05,-.96]))
        pitch=.54*w
        yaw=.28*w
        ankle=A.copy()
    else:
        # Pivot the rear toe forward before
        # lifting the heel behind the knee.
        w=pulse(i,62,83,94,139)
        up=unit(np.array([.17,-.68,-.70]))
        down=unit(np.array([-.76,.12,-.64]))
        pitch=.94*pulse(i,57,83,86,142)
        yaw=1.06*pulse(i,10,32,97,145)+1.59*pulse(i,62,83,87,135)
        ankle=A+[-.13*load,0,.075*g(i,21,5)+.046*g(i,134,5)]
    boot=rotate(z=yaw)@rotate(y=pitch) if \
       lead else rotate(z=yaw)@rotate(x= \
      pitch*.61,y=pitch*.82)
    sole=turn.xyz[1172:3084] if s<0 else \
       turn.xyz[4952:6864]
    floor=.003-((sole-A)@boot[:,2]).min()
    ankle[2]+=max(0,floor-.23)
    L=np.linalg.norm(K-H)
    D=np.linalg.norm(A-K)
    airborne=hip+L*up+D*down
    ankle=(1-w)*ankle+w*airborne
    ankle[2]=max(ankle[2],floor)
    line=ankle-hip
    dist=np.linalg.norm(line)
    axis=line/dist
    # Keep the back boot from stretching the
    # shin on takeoff.
    limit=L+D-.012
    if dist>limit-.095:
        dist=limit-.095*np.exp(-(dist-limit+.095)/.095)
        resolved=hip+axis*dist
        ankle+=pulse(i,9,35,123,155)*(resolved-ankle)
        if lead: ankle[2]=floor+w*max(0, \
          airborne[2]-floor)
        line=ankle-hip
        dist=np.linalg.norm(line)
        axis=line/dist

    if not lead and 83<i<145:
        # Carry the heel under the hip before
        # opening out into the
        # landing stance. Keep the bend plane
        # and boot turning together.

        tuck=pulse(i,88,118,119,145)
        flex=np.deg2rad(76-52*ramp(i,86,134)+9*ramp(i,134,144))
        reach=np.sqrt(L*L+D*D+2*L*D*cos(flex))
        dist+=pulse(i,83,94,135,145)*(reach-dist)
        axis=unit(axis+[.32*tuck,-.14*tuck,0])
        ankle=hip+dist*axis
        ankle[2]=max(floor,ankle[2])
        dist=np.linalg.norm(ankle-hip)
        axis=(ankle-hip)/dist
    along=(L*L-D*D+dist*dist)/(2*dist)
    bend=unit(up-axis*(up@axis))
    pole=np.array([s*.56,-.91,.04])
    if not lead: pole[0]+=.85*load
    pole=unit(pole-axis*(axis@pole))
    knee=hip+axis*along+unit(pole*(1-w)+bend*w)*np.sqrt(max(0,L*L-along**2))
    blend=pulse(i,7,32,132,157)
    knee=K+(knee-K)*blend
    shin=aim(K-A,knee-ankle)
    thigh=aim(H-K,hip-knee)
    lower=joint(K,shin,knee)
    upper_leg=joint(K,thigh,knee)
    local[1172:3084]=joint(A,boot,ankle)
    local[3084:]=joint(A,shin,ankle)
    local[672:1172]=joint(K,aim(H-A,hip-ankle),knee)
    if not lead:
        # Keep the knee plate centered over
        # the bend as the shin folds.
        local[672:1172]=joint(K,rotate(z=.19*w)@aim(H-A,hip-ankle),knee)
    else:
        # Keep the plate over the joint as
        # the leading shin turns inward.
        guard=pulse(i,95,114,121,139)
        local[672:1172]=joint(K,rotate(z=-.36*guard)@aim(H-A,hip-ankle),knee+[0,-.035*guard,.038*guard])
    for first,count,mid in [(0,22,7),(352, \
      20,9)]:
        for j in range(16):
            k=first+j*count
            t=ramp(j,mid-2,mid+2)
            local[k:k+count]=lower*(1-t)+upper_leg*t

def spin_beat(n):
 # Start at contact and ease back into the
 # original landing timing.
 i=beat(n)
 return i+14*max(0,(130-max(i,74))/56)**2

def spin_root(n):
 # Continue the direction of the punch.
 # Follow a shallow arc back to
 # the stance while airborne, then settle
 # before the palm reopens.
 i=spin_beat(n)
 if i<=88 or i>=148:return np.eye(4)
 f=ramp(i,88,142)
 lift=pulse(i,90,112,123,144)
 hip=at([0,0,1.12],motion[n,0])
 offset=np.array([1.26*(ramp(i,93,150)-ramp(i,104,144)),.32*sin(pi*f),.19*lift])
 angle=2*pi*f-.29*pulse(i,103,129,131,147)
 root=joint(hip,rotate(z=angle),hip+offset)
 return root

strike=np.array([at(v,spin_root(n)) for n,v \
   in enumerate(fist)])
def return_spin(n,p,m):
 i=spin_beat(n)
 if i<=88 or i>=148:return
 root=spin_root(n)
 hip=at([0,0,1.12],motion[n,0])
 f=ramp(i,88,142)
 # Spot the turn with the head. Let the crest
 # stream behind it.
 neck=at([.20,0,2.39],motion[n,1])
 lead=.37*pulse(i,88,103,109,128)
 head=pivot(neck,rotate(z=lead))
 for j in (1,2):
    mask=turn.ids==j
    m[mask]=m[mask]@head
 tips=p[turn.part('crest','embers')]
 lag=np.clip(-tips[:,0]/1.85,0,1)**1.5
 tips[:,1]+=.48*lag*pulse(i,91,113,121,147)
 tips[:,2]+=.09*lag*sin(2*pi*f)
 # Keep the legs close for the turn, then
 # open them for landing.
 for s in (-1,1):
    leg=m[:3780] if s<0 else m[3780:7560]
    tuck=pulse(i,90,108,114,139)
    anchor=hip+np.array([s*.22,s*.08,.12])
    leg[:]=leg@pivot(anchor,rotate(y=s*.23*tuck,z=-.18*tuck))
 m[:]=m@root

def act(i,p,m):
 footwork(i,m)
 # Use the unposed fist as the reference,
 # independent of the punch.
 flip=np.diag([-1.,1.,1.])
 base_elbow=np.array([1.068,-.19,1.857])
 direction=np.array([1.418,-.56,2.316])-base_elbow
 alignment=aim(fore@flip,direction@motion[i,7,:3,:3]@motion[i,0,:3,:3].T)
 closed=joint(elbow,flip@alignment@motion[i,0,:3,:3],at(base_elbow,motion[i,7]))
 # Ease the closed grip from the upturned
 # palm into its guard.
 handoff=pulse(beat(i),16,25,136,145)*(1-pulse(beat(i),25,36,125,136))
 center=at(knuckles,closed)
 d=unit(direction@motion[i,7,:3,:3])
 def project(a):
    return unit(a-d*(a@d))
 a=project(np.array([.72,.68,-.245])@closed[:3,:3])
 b=project(np.array([-.307,-.021,.951])@motion[i,7,:3,:3])
 angle=handoff*np.arctan2(d@np.cross(a,b),a@b)
 x,y,z=d
 k=np.array([[0,z,-y],[-z,0,x],[y,-x,0]])
 twist=np.eye(3)+sin(angle)*k+(1-cos(angle))*k@k
 closed=joint(knuckles,closed[:3,:3]@twist@(np.eye(3)-.14*handoff*(np.eye(3)-np.outer(d,d))),center)
 close_hand(i,p,m,motion[i,0],grip(i),closed)
 high=motion[i,9]
 m[start:cuff]=high
 S=at(shoulder,high)
 E=at(elbow,high)
 W=at(wrist,motion[i,6])
 right=fit_sleeve(S,E,W,p,m,start)
 free=fit_sleeve(at([.58,0,2.001],motion[i,8]),at([1.068,-.19,1.857],motion[i,8]),
                 at([1.418,-.56,2.316],motion[i,7]),p,m,free_start)
 return_spin(i,p,m)
 return g(beat(i),142,3),0,0,np.vstack([ \
   right,free])
def fit_sleeve(S,E,W,p,m,index):
 sleeve=slice(index,index+162)
 t=np.linspace(0,1,7)[:,None]
 u,v=E-S,W-E
 center=np.vstack([S,S+.26*u,E-.5*(1-t)**2*u+.52*t*t*v])
 tangent=np.vstack([u,u,.5*(1-t)*u+.52*t*v])
 tangent/=np.linalg.norm(tangent,axis=1,keepdims=True)
 side=np.cross(tangent,[0,0,1] if index== \
   start else [0,1,0])
 side/=np.linalg.norm(side,axis=1,keepdims=True)
 a=np.arange(18)*pi/9
 normal=side[:,None,:]*np.cos(a)[None,:,None]+np.cross(tangent,side)[:,None,:]*np.sin(a)[None,:,None]
 p[sleeve]=(center[:,None,:]+np.linspace(.202,.155,9)[:,None,None]*normal).reshape(-1,3)
 m[sleeve]=np.eye(4)
 return normal.reshape(-1,3)
def stage(n,buf,mesh,R,W,center,span):
 i=beat(n)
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
 t=max(0,i-74)
 kick=t/8*exp(1-t/8)
 c=np.array([2.83+.53*kick,-.44,2.62+.05*sin(i*.09)+.87*kick])
 flash=exp(-t/7) if i>=74 else 0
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
 # Each puff stays at the release point as
 # the hand moves away.
 for onset,anchor in ((7,11),(149,160)):
    age=(i-onset)/21
    if 0<age<1:
        center_puff=at(origin,motion[anchor \
           if anchor<18 else anchor+extra,3])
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
 for j in range(32):
    life=16+j%17
    if 0<t<life:
        a=j*2.4
        s=(.68+j%7*.19)*(1-(1-t/life)**2)
        spark([2.51+s*cos(a),-.96,2.46+s*sin(a)-.0013*t*t],(.025+.017*(j%3))*(1-t/life))

 q=power(i)*(1-ramp(i,88,98))*(1+.18*g(i,57,5))
 if q>0:
    # Heat builds from the knuckles out to
    # the leading rim of the bracer.
    buf[palm,3:6]+=q*np.array([125,34,4])
    buf[palm,9]=q*.87
    buf[cuff:palm.start,3:6]+=q*np.array([84,26,4])
    buf[cuff:palm.start,9]=q*.32
    core=strike[n]
    for j in range(16):
        a=j*2.4+n*.117
        u=(n/23+j*.618)%1
        rad=.23+.13*u
        spot=core+[rad*cos(a),.18*sin(a*2),rad*sin(a)+.16*u]
        spark(spot,q*(.011+.025*sin(pi*u)))
    # Thin tongues of flame behind the fist.
    for j in range(7):
        phase=j*1.91+n*.16
        x=(j-3)*.061
        root=core+[x,.16,.09+.028*sin(phase)]
        h=q*(.23+.10*sin(phase)+.06*cos(2*phase))
        base=len(buf)+len(verts)
        for k in range(9):
            u=k/8
            for side in (-1,1):
                width=.078*q*(1-u)**.74
                pt=root+[.043*sin(phase+4*u)*u+side*width,0,u*h]
                col=np.array(hot)*(1-u)+np.array(fire)*u
                verts.append([*pt,*col,*pt,q,0,0,0,1,0])
            b=base+2*k
            if k:tris.extend([(b-2,b-1,b),( \
              b-1,b,b+1)])
 if 60<i<98:
    # Sweep the actual fist path, retaining
    # the hotter inner edge.
    for layer,(size,col) in enumerate([( \
      .205,fire),(.122,[255,165,28]),(.045,[255,242,149])]):
        base=len(buf)+len(verts)
        for j in range(min(22,i-59)):
            k=max(60,i-j)+extra
            u=j/min(21,i-60)
            d=(strike[k+1]-strike[k-1])[[0,2]]
            d=d/max(.001,np.linalg.norm(d))
            for sign in (-1,1):
                w=sign*size*(1-u)*pulse(i,60,70,85,98)
                pos=strike[k]+[-d[1]*w,.21-.044*layer,d[0]*w]
                verts.append([*pos,*col,*pos,1.65*(1-u),0,0,0,1,0])
            z=base+j*2
            if j:tris.extend([(z-2,z-1,z),( \
              z-1,z,z+1)])
 v=np.array(verts)
 v[:,:3]=(v[:,:3]-center)@R
 v[:,:2]=v[:,:2]*W/span+W/2
 return np.vstack([buf,v.astype('f')]),np \
   .vstack([mesh,np.array(tris,np.uint16)])
def frame(n,W=1080):
 close=n>=frames//2
 sample=n-frames//2 if close else 2*n
 i=beat(sample)
 center=np.array([.59,0,2.37])
 span=9.4
 if close:
    prep_camera=pulse(i,18,41,58,77)
    center=np.array([.26+.41*fist[sample,0]+.35*prep_camera,-.3,2.19+.35*pulse(i,60,87,116,145)])
    center[0]+=.27*pulse(i,93,112,117,140)
    span=7.88+.62*pulse(i,54,70,116,145)
 img=turn.render(sample,-10,6,W,shot=(center,span))
 return img[W//5:W-W//5].tobytes()
if __name__=='__main__':
 with get_context('fork').Pool(6) as pool:
    for data in pool.imap(frame,range( \
      frames*3//2)):
        sys.stdout.buffer.write(data)
