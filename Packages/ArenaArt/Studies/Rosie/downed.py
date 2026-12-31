"""Downed study. Frame 31 contact, held
final pose for the board."""
import hit
from hit import turn,sys,np,get_context,at, \
  rotate,pivot,joint,core,ramp,pulse,sin,cos,pi
from run_preview import leg

turn.attack=sys.modules[__name__]
sleeve=slice(0,0)
from glide_preview import left,right, \
  close_hand,fist_faces

def grip(n):
    return ramp(n,47,63)

def triangles(i):
    return fist_faces if grip(i-132)==1 \
       else turn.faces

def unit(v):
    return v/np.linalg.norm(v)

def align(a,b):
    a,b=unit(a),unit(b)
    x,y,z=np.cross(a,b)
    k=np.array([[0,z,-y],[-z,0,x],[y,-x,0]])
    return np.eye(3)+k+k@k/(1+a@b)

def fold_arms(i,p,m):
    n=i-132
    if n<=46:return
    body=turn.motion[i,0]
    inward=ramp(n,55,85)
    catch=ramp(n,46,64)

    upper_start=turn.keys['leftSleeve']
    for s,sl in ((-1,right),(1,left)):
        start=upper_start+sl.start-left.start
        cuff=sl.start-432
        if s<0:
            a,b,c=np.array([[-.32,0,2.047],[-.902,-.089,1.87],[-.667,-.51,1.54]])
        else:
            a,b,c=np.array([[.58,0,2.001],[1.068,-.19,1.827],[1.418,-.56,2.316]])
        root=m[start].copy()
        fore=m[cuff].copy()
        u=unit((b-a)@root[:3,:3])
        v=unit((c-b)@fore[:3,:3])
        # Bring the released arm to the
        # guard, then fold both toward the
        # lap.
        if s>0:
            u=unit((1-catch)*u+catch*np.array([.582,-.089,-.177])@body[:3,:3]/.615)
            v=unit((1-catch)*v+catch*np.array([-.235,-.421,-.33])@body[:3,:3]/.584)
        u=unit((1-inward)*u+inward*np.array([s*.63,-.47,-.62])@body[:3,:3])
        v=unit((1-inward)*v+inward*np.array([-s*.73,-.67,.24])@body[:3,:3])
        origin=at(a,root)*(1-inward)+at([.13+s*.45,0,2.047],body)*inward
        def segment(x,y,d,base,target, \
          length):
            axis=unit(y-x)
            size=np.linalg.norm(y-x)
            fit=1+(length/size-1)*(catch if \
               s>0 else 0)
            rotation=base[:3,:3]@align(axis@base[:3,:3],d)
            return joint(x,(np.eye(3)+(fit- \
              1)*np.outer(axis,axis))@rotation,target)
        upper=segment(a,b,u,root,origin,.615)
        lower=segment(b,c,v,fore,at(b,upper),.584)
        m[start:cuff]=upper
        m[cuff:sl.stop]=lower
        for ring,w in ((4,.1),(5,.45),(6, \
          .86),(7,1),(8,1)):
            j=start+18*ring
            m[j:j+18]=(1-w)*upper+w*lower
    close_hand(i,p,m,body,grip(n))

def fall(i):
    return ramp(i,43,78)
def spark_scale(i):
    return 1-ramp(i-132,47,53)

def pose(i):
    b,h,c,bob,l,r,fist,hand,arm=hit.pose(min(i,87))
    if i<=43:return b,h,c,bob,l,r,fist,hand \
      ,arm
    d=fall(i)
    lean=ramp(i,63,91)
    bow=ramp(i,66,97)+.18*pulse(i,72,82,83,94)
    land=pulse(i,68,77,78,86)
    hip=np.array([0,0,1.18])
    root=joint(hip,rotate(x=.18*lean-.14*d,y=.09*lean,z=.15*d),hip+[-.23*d,0,-.899*d-.011*land])
    neck=at([.258,0,2.39],h)
    slump=pivot(neck,rotate(x=.39*bow,y=.15*bow,z=.07*bow))
    droop=pivot(at([.16,.23,3.14],c),rotate(y=-.46*ramp(i,71,104),z=.17*d))
    # Let Bob react to the impact, then
    # vanish at the top of his bounce.
    center=at(core,hit.pose(min(i,49))[3])
    ember=joint(core,bob[:3,:3]*spark_scale(132+i),center)
    return [b@root,h@slump@root,c@droop \
      @slump@root,ember,l,r,
            fist@root,hand@root,arm@root]

for n in range(132):turn.motion[132+n]=pose \
  (n)
def act(i,p,m):
    n=i-132
    fold_arms(i,p,m)
    d=fall(n)
    if d:
        for s in (-1,1):
            start=0 if s<0 else 3780
            local=m[start:start+3780]
            heel=np.array([s*.958,-s*.019,.23])
            swing=ramp(n,46,80)
            ankle=heel+swing*(np.array([s*.59-.23,-1.04,.30])-heel)
            hip=at([s*.246,0,1.24],turn.motion[i,0])
            axis=hip-ankle
            length=np.linalg.norm(axis)
            axis/=length
            pole=np.array([.24*s,-1.,.28])
            pole-=axis*(axis@pole)
            knee=.5*(hip+ankle)+pole/np.linalg.norm(pole)*np.sqrt(max(0,.62**2-.25*length**2))
            pitch=-1.04*swing
            leg(m,s,0,turn.motion[i,0],hang=(knee,ankle,pitch))
            w=ramp(n,43,64)
            local[:]=np.eye(4)*(1-w)+w*local
            boot=rotate(z=(.28-s*.54)*w)@rotate(x=pitch)@rotate(z=.30*s*swing)
            local[1172:3084]=joint(heel,boot,ankle)
            z=p[start+1172:start+3084]@boot[:,2]+local[1172,3,2]
            local[1172:,3,2]+=.003-z.min()+.055*sin(pi*swing)
        tips=p[turn.part('crest','embers')]
        tips[:]=[.14,.18,3.14]+(tips-[.14,.18,3.14])*(1-.27*ramp(n,56,103))
    return float(n>=31),0,0,turn.normal[:0]
def mood(i):return hit.mood(i)
def gaze(i):return 5 if i>=163 else 2
def stage(i,buf,mesh,R,W,center,span):
    d=ramp(i-132,53,108)
    buf[turn.flame,3:6]*=1-d*np.array([.14,.52,.62])
    buf[turn.flame,9]*=1-.73*d
    buf,mesh=hit.stage(i,buf,mesh,R,W,center,span)
    age=(i-132-45)/21
    if not 0<age<1:return buf,mesh
    center_puff=at(core,turn.motion[132+49,3])
    verts=[];tris=[]
    hot=[255,230,115];fire=[255,99,14]
    def band(c,rings,n=8):
       base=len(verts)+len(buf)
       for j,(r,y,col,heat) in enumerate( \
         rings):
           for k in range(n):
               a=2*pi*k/n
               pos=np.asarray(c)+[r*cos(a),y,r*sin(a)]
               verts.append([*pos,*col,*pos,heat,0,0,0,1,0])
               if j:
                   b=base+j*n+k
                   d=base+j*n+(k+1)%n
                   tris.extend([(b-n,d-n,b),(b,d-n,d)])
    def spark(p,r):
       band(p,[(0,-r,hot,2),(r,0,fire,.9)],4)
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
        band(center_puff+ [0,-.14,0],[(0,- \
          .06,[255,250,180],2),(.18*sin(pi*age/.55),0,hot,1)],18)
    v=np.array(verts)
    v[:,:3]=(v[:,:3]-center)@R
    v[:,:2]=v[:,:2]*W/span+W/2
    return np.vstack([buf,v.astype('f')]), \
      np.vstack([mesh,np.array(tris,np.uint16)])
def frame(n,W=1080):
    close=n>=66
    k=n-66 if close else 2*n
    i=132+min(k,115)
    d=ramp(k,52,100)
    span=8.44-1.52*d if close else 9.24
    center=np.array([-.21 if close else 0., \
      0.,2.26-(.63 if close else .26)*d])
    img=turn.render(i,-13,5,W,shot=(center,span))
    return img[W//5:W-W//5].tobytes()
if __name__=='__main__':
    with get_context('fork').Pool(5) as pool:
        for data in pool.imap(frame,range( \
          198)):
            sys.stdout.buffer.write(data)
