"""Fireheart regeneration study over the
quiet beat of Rosie's idle."""
from idle_preview import turn, np, sys, \
   get_context
from math import sin, cos, pi, exp

turn.attack=sys.modules[__name__]
sleeve=slice(0,0)
clasp=turn.xyz[turn.keys['neck']-26*7:turn.keys['neck']].mean(0)
armor=(turn.idx<turn.keys["neck"]) & ~turn \
  .skin & (turn.xyz[:,2]>.44)
gold=turn.brass & armor

def bell(x,width):
    return exp(-(x/width)**2)

def ease(x):
    x=max(0,min(x,1))
    return x*x*(3-2*x)

def act(i,p,m):
    return bell(i-177,10),0,0,turn.normal[:0]

def gaze(i):return 0
def mood(i):return bell(i-232,4),.43*bell(i \
  -186,28),-1

def stage(i,buf,mesh,R,W,center,span):
    t=i-132
    if not 11<t<120:return buf,mesh
    body=turn.motion[i,0]
    origin=(np.r_[clasp,1]@body)[:3]
    pulse=bell(t-31,6)+1.26*bell(t-49,7)
    life=ease((t-11)/17)*(1-ease((t-60)/25))
    # Reconstruct posed positions for light
    # falloff on the moving armor.
    pos=buf[:,:3].astype(float)
    pos[:,:2]=(pos[:,:2]-W/2)*span/W
    pos=pos@R.T+center
    dist=np.linalg.norm(pos-origin,axis=1)
    wave=np.exp(-((t-46-17*dist)/9)**2)
    rim=np.exp(-((t-46-17*dist)/3.6)**2)
    light=(.48*life+pulse)*np.exp(-2.6*dist)
    buf[:,3:6]+=light[:,None]*[185,77,16]
    buf[armor,3:6]+=wave[armor,None]*[68,28,4]+rim[armor,None]*[50,30,5]
    buf[gold,3:6]+=wave[gold,None]*[75,60,31]
    buf[gold,9]+=.83*wave[gold]
    verts=[]; tris=[]
    def vertex(q,col,h):
        k=len(verts)+len(buf)
        verts.append([*q,*col,*q,h,0,0,0,1,0])
        return k
    def fan(q,points,inside,outside,heat):
        b=vertex(q,inside,heat)
        for j,point in enumerate(points):
            vertex(point,outside,.62*heat)
            tris.append([b,b+j+1,b+1+(j+1)%len(points)])
    def glint(q,r):
        points=[]
        for j in range(8):
            a=j*pi/4
            d=r*(.22 if j%2 else 1)
            points.append(q+[.74*d*cos(a),0,d*sin(a)])
        fan(q,points,[255,255,240],[255,181,41],2)
    def heart_flame(q,r,s,age):
        # The two lobes lift independently.
        # The point trails the wave.
        angle=s*(.23+.09*sin(2*pi*age))
        for scale,depth,inside,edge,heat in [
            (1,0,[255,167,25],[241,65,12],1.08),
            (.82,.026,[255,239,87],[255,151,16],1.46),
            (.54,.048,[255,255,213],[255,240,113],1.84)]:
            pts=[]
            center=q+[0,-depth,-.08*r*(1-scale)]
            for j in range(48):
                a=j*pi/24
                x=sin(a)**3
                z=(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)+2)/16
                curl=max(0,z)**3
                z+=curl*(.19+.38*s*x+.12*sin(t*.28+j*pi/24))
                x+=s*(.29*curl-.21*max(0,-z)**3)
                pts.append(center+r*scale*np.array([x*cos(angle)+z*sin(angle),0,
                                                     z*cos(angle)-x*sin(angle)]))
            fan(center,pts,inside,edge,heat)
    # Stagger the shoulder and hem waves,
    # leaving space between silhouettes.
    for s in (-1,1):
        for j in range(3):
            age=(t-39-8*j)/32
            if not 0<age<1:continue
            k=sin(pi*age)**.85
            q=origin+[s*(.29+.28*j+.26*age),-.19,.01+.25*age+.07*sin(j*2)]
            heart_flame(q,k*(.115+.025*j),s,age)
        for j in range(2):
            age=(t-55-9*j)/31
            if not 0<age<1:continue
            k=sin(pi*age)**.85
            q=origin+[s*(.23+.35*j+.34*age),-.23,-.86-.3*j+.37*age]
            heart_flame(q,k*(.128+.035*j),s,age)
    if life>0:
        radius=life*(.202+.079*pulse)
        # Pointed heart cut with a raised
        # enamel center and luminous edge.
        q=origin+[0,-.17,0]
        for f,col,inner,heat in [(1,[255, \
          169,22],[255,245,140],1.6),(.88,[255,249,166],[255,250,174],2),(.75,[245,55,21],[255,153,31],.95),(.49,[255,170,32],[255,251,192],1.65)]:
            pts=[]
            for j in range(60):
                a=j*pi/30
                x=sin(a)**3
                z=(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)+2)/16
                pts.append(q+[x*radius*f,.024*abs(x)*f,z*radius*f])
            fan(q,pts,inner,col,heat)
            q=q+[0,-.043*life,0]
        glint(q+[-.55*radius,-.03,.46*radius],radius*(.16+.18*pulse))
    for j in range(29):
        age=(t-34-j*1.71)/32
        if not 0<age<1:continue
        s=(-1)**j
        x=s*(.59+.61*(.5+.5*sin(17*j))+.19*age)
        q=origin+[x,-.28,-1.35+.48*cos(3*j)+1.09*age+.97*(j%3==0)]
        glint(q,(.041+.064*(j%4==0))*sin(pi*age)**1.3)
    if not verts:return buf,mesh
    v=np.array(verts)
    v[:,:3]=(v[:,:3]-center)@R
    v[:,:2]=v[:,:2]*W/span+W/2
    return np.vstack([buf,v.astype('f')]), \
      np.vstack([mesh,np.array(tris,np.uint16)])

def frame(n,W=1080):
    close=n>=66
    i=132+(n-66 if close else 2*n)
    span=6.72 if close else 8.38
    center=np.array([0.,-.15,1.89 if close \
       else 2.21])
    img=turn.render(i,-13,5,W,shot=(center,span))
    return img[W//5:W-W//5].tobytes()

if __name__=='__main__':
    with get_context('fork').Pool(5) as pool:
        for data in pool.imap(frame,range( \
          198)):
            sys.stdout.buffer.write(data)
