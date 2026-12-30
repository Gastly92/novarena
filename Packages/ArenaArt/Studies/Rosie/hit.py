"""Rosie hit study. Contact at sample 31 of
the 132-frame reaction."""
from idle_preview import turn, np, sys, \
   get_context
from run_preview import joint, pivot, rotate
from math import sin, cos, exp, pi

turn.attack=sys.modules[__name__]
sleeve=slice(0,0)
core=np.array([1.48454,-.60,2.658])
rest=turn.motion.copy()
turn.motion=rest.copy()

def ramp(t,a,b):
    u=max(0,min(1,(t-a)/(b-a)))
    return u*u*(3-2*u)

def pulse(t,a,b,c,d):
    return ramp(t,a,b)*(1-ramp(t,c,d))

def at(p,m):
    return (np.r_[p,1]@m)[:3]

def pose(i):
    # Borrow a resting breath with no toss.
    # Hold four samples at contact.
    t=max(0,i-35)
    b,h,c,bob,leg1,leg2,fist,hand,arm=rest[396+i-min(4,max(0,i-31))]
    kick=pulse(t,0,6,8,25)
    brace=pulse(t,9,19,22,41)
    slide=pulse(t,1,9,19,41)
    hip=np.array([0.,0.,1.15])
    recoil=joint(hip,rotate(x=-.07*kick,y=-.265*kick+.09*brace,z=-.19*kick+.06*brace),
                 hip+[-.14*slide,0,-.062*kick-.12*brace])
    # Head, crest and wrists follow the chest
    # at different rates.
    nod=.13*pulse(t,2,8,9,19)-.115*pulse(t,12,22,23,41)
    neck=at([.258,0,2.39],h)
    tilt=pivot(neck,rotate(y=-nod,z=.08*kick))
    tail=.24*sin(t*.30)*exp(-.069*t)*(1-ramp(t,32,51))
    flick=pivot(at([.16,.23,3.14],c),rotate(y=tail,z=-.13*kick))
    guard=pivot(at([-.32,0,2.047],fist),rotate(y=.29*kick-.19*brace,z=.12*kick))
    flinch=pivot(at([.58,0,2.001],arm),rotate(y=.32*kick+.16*brace,z=-.14*kick))
    # The ember briefly loses contact, then
    # bobs once on the catch.
    u=min(1,t/29)
    catch=pulse(t,24,29,30,39)
    lift=.58*4*u*(1-u)-.043*catch
    palm=at(core,hand@flinch@recoil)
    pos=palm+(at(core,bob)-at(core,hand))+[.24*sin(pi*u),0,lift]
    ember=joint(core,bob[:3,:3]@rotate(y=.23*sin(2*pi*u)),pos)
    return [b@recoil,h@tilt@recoil,c@flick \
      @tilt@recoil,ember,leg1,leg2,
            fist@guard@recoil,hand@flinch@recoil,arm@flinch@recoil]

for i in range(132):
    turn.motion[132+i]=pose(i)

def act(i,p,m):
    t=i-132
    return float(31<=t<53 or 73<=t<=77),0,0 \
      ,turn.normal[:0]

def gaze(i):
    t=i-132
    if 31<=t<53:return 5
    return 2+.94*pulse(t,30,43,60,74)

def mood(i):
    t=i-132
    return pulse(t,30,32,35,38)+pulse(t,60, \
      63,65,70),pulse(t,39,51,70,90),-1-pulse(t,33,39,55,69)

def stage(i,buf,mesh,R,W,center,span):
    t=i-163
    if t<=-10 or t>=31:return buf,mesh
    # A short training strike gives the
    # direction of the incoming hit.
    q=np.array([.63,-.99,1.83])
    flash=pulse(t,-1,0,3,9)
    buf[turn.idx<turn.keys['neck'],3:6]+=flash*np.array([87,53,33])
    verts=[];tris=[]
    def burst(p,r,n,ratio,angle,col):
        start=len(buf)+len(verts)
        verts.append([*p,255,255,245,*p,2,0,0,0,1,0])
        for k in range(2*n):
            a=k*pi/n+angle
            v=p+np.array([cos(a),0,sin(a)]) \
              *r*(ratio if k%2 else 1)
            verts.append([*v,*col,*v,1,0,0,0,1,0])
            tris.append((start,start+k+1,start+1+(k+1)%(2*n)))
    if t<5:
        d=max(0,-t*.45)
        p=q+[d,.14,.32*d]
        r=.084*pulse(t,-10,-4,0,5)
        burst(p,r,8,1,0,[148,224,255])
        for j in range(2):
            start=len(buf)+len(verts)
            for k in range(3):
                pos=p+[1.95*(k==2),-.02*j, \
                  .624*(k==2)+r*(1-2*k if k \
                  <2 else 0)*(1-.54*j)]
                color=[193,245,255] if j \
                   else [91,175,255]
                verts.append([*pos,*color,*pos,1,0,0,0,1,0])
            tris.append((start,start+1,start+2))
    if 0<=t<12:
        r=.68*(1-ramp(t,3,12))
        burst(q,r,7,.34,.32,[255,112,18])
        burst(q+[0,-.05,0],r*.81,7,.29,.32,[255,238,129])
    if t>2:
        for j in range(14):
            u=(t-2)/(17+j%12)
            if u>=1:continue
            a=j*2.4
            d=.28+(.97+.42*cos(7*j))*(1-(1-u)**3)
            p=q+[d*cos(a),-.08,d*sin(a)-.52*u*u]
            burst(p,(.039+.069*(j%3==0))*(1-u),4,.25,a+u,[255,184,56])
    if not verts:return buf,mesh
    v=np.array(verts)
    v[:,:3]=(v[:,:3]-center)@R
    v[:,:2]=v[:,:2]*W/span+W/2
    return np.vstack([buf,v.astype('f')]), \
      np.vstack([mesh,np.array(tris,np.uint16)])

def frame(n,W=1080):
    close=n>=66
    i=132+(n-66 if close else 2*n)
    span=8.13 if close else 9.24
    center=np.array([-.21 if close else 0., \
      0.,2.22])
    img=turn.render(i,-13,5,W,shot=(center,span))
    return img[W//5:W-W//5].tobytes()

if __name__=='__main__':
    with get_context('fork').Pool(5) as pool:
        for data in pool.imap(frame,range( \
          198)):
            sys.stdout.buffer.write(data)
