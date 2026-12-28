"""Rosie's rest mesh. Run inside Blender via build.py."""
import bpy
from math import sin, cos, pi, sqrt, exp
from mathutils import Vector as V
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[2]/'Tools'))
from model import build

points, faces = [], []
coal='673646'
dark='230f1c'
teal='336366'
edge='739384'
gold='efa447'
boot='944c31'
fire='ff6321'


def point(p, c):
    rgb=bytes.fromhex(c) if isinstance(c,str) else c
    points.append((*(round(x*6000) for x in p),0,0,0,*rgb,0,bone,0,0))


def strip(start,n):
    for i in range(n):
        a=start+i
        b=start+(i+1)%n
        faces.extend([(a,b,a+n),(b,b+n,a+n)])


def ball(pos,scale,color,n=16,tilt=0):
    for j in range(n//2+1):
        v=(2*j/n-.5)*3.139
        start=len(points)
        for i in range(n):
            u=2*pi*i/n
            x,y,z=[a*b for a,b in zip(scale,(cos(u)*cos(v),sin(u)*cos(v),sin(v)))]
            p=V(pos)+V((x*cos(tilt)-z*sin(tilt),y,z*cos(tilt)+x*sin(tilt)))
            point(p,color)
        if j:
            strip(start-n,n)


def tube(path,c,n=12,depth=1,flame=False):
    # Catmull-Rom centreline with variable section.
    data=list(map(V,path))
    d=[data[0]]+data+[data[-1]]
    rows=[]
    for k in range(len(data)-1):
        a,b,e,f=d[k:k+4]
        for j in range(5):
            t=j/5
            rows.append(.5*(2*b+(e-a)*t+(2*a-5*b+4*e-f)*t*t+(-a+3*b-3*e+f)*t**3))
    rows.append(data[-1])
    for j,row in enumerate(rows):
        p=V(row[:3])
        tangent=V((rows[min(j+1,len(rows)-1)]-rows[max(0,j-1)])[:3]).normalized()
        if j==0:
            side=V((0,1,0)) if abs(tangent.y)<.9 else V((1,0,0))
        up=tangent.cross(side).normalized()
        side=up.cross(tangent).normalized()
        start=len(points)
        for i in range(n):
            u=i*2*pi/n
            col=c
            if flame:
                t=j/(len(rows)-1)
                f=cos(2*u+.84*sin(t*5)+1.25*t)
                h=(.5+.5*f)**2
                l=(.5+.5*cos(8*u-3*t+sin(7*t)))**4
                m=sin(t*pi)**.5
                col=(int(212+43*m),int(44+m*(30+118*h+34*l)),int(12+m*(38*h*h+16*l)))
                if bone==3:
                    col=(255,int(112+116*h),int(19+112*h))
            point(p+max(.002,row.w)*(side*cos(u)*depth+up*sin(u)),col)
        if j:
            strip(start-n,n)
    for ring,reverse in [(start,False),(start-n*(len(rows)-1),True)]:
        for i in range(1,n-1):
            tri=(ring,ring+i,ring+i+1)
            faces.append(tri[::-1] if reverse else tri)


def band(x,y,z,rx,ry,r,c):
    path=[(x+rx*cos(i*pi/16),y+ry*sin(i*pi/16),z,r) for i in range(33)]
    tube(path,c,8)


# The boots flare where they meet the calves.
for s in (-1,1):
    bone=4+(s>0)
    x=.805*s
    y=-.135*s
    tube([(x,y,.21,.185),(.752*s,y,.49,.173),(.449*s,.27*y,.753,.186),(.22*s,0,1.045,.19)],coal,22)
    ball((x+.044*s,y-.119,.13),(.332,.477,.127),'442234',24)
    ball((x+.052*s,y-.132,.204),(.323,.459,.177),boot,24)
    band(x+.05*s,y-.119,.14,.327,.465,.018,'b4683b')
    tube([(x,y,.209,.279),(x,y,.347,.24),(.739*s,y,.526,.208)],boot,24)
    # Rings share the cuff axis, including its tilt.
    def cuff(t,r):
        return ((.79-.094*t)*s,y,.395+.16*t,r)
    tube([cuff(0,.265),cuff(1,.281)],'aa5d38',24)
    for t in (0,.93):
        tube([cuff(t,.273+.017*t),cuff(t+.062,.274+.017*t)],'d18752',24)

bone=0
ball((0,0,1.28),(.479,.372,.61),coal,28)
# Open front panels with piping, on both sides of the tunic.
def panel(s,top):
    def at(t,u):
        a=(.193*(1-t) if not top else .058*(1-t)) + u*(pi+.02)
        if top:
            r=.52+.082*sin(t*pi)
            z=1.325+.425*t+.218*exp(-6*u)*(1-t)
        else:
            r=.797-.305*t
            z=.774+.357*t+.02*cos(3*a)*(1-t)
        return (s*r*sin(a),-.822*r*cos(a),z)
    n=32
    for j in range(11):
        for i in range(n+1):
            point(at(j/10,i/n),teal)
            k=len(points)-1
            if i and j:
                for tri in [(k-n-2,k-n-1,k),(k-n-2,k,k-1)]:
                    faces.append(tri if s>0 else tri[::-1])
    tube([(*at(0,i/15),.03) for i in range(16)],edge,8)
    tube([(*at(i/6,0),.029) for i in range(7)],edge,8)

tube([(0,0,1.071,.541),(0,0,1.219,.528)],'864028',36,.81)
for z in (1.074,1.22):
    band(0,0,z,.532,.434,.014,'b1643b')
tube([(x,-.491,z,.028) for x,z in [(-.134,1.08),(-.134,1.223),(-.104,1.25),(.104,1.25),(.132,1.217),(.132,1.08),(.1,1.052),(-.102,1.052),(-.134,1.08)]],gold)
tube([(-.154,-.486,1.15,.018),(-.028,-.486,1.15,.02)],gold)
for s in (-1,1):
    panel(s,False)
    panel(s,True)
    ball((s*.224,-.407,1.15),(.018,.017,.018),dark,10)
    for i in range(2):
        z=1.55+i*.155
        tube([(0,-.462,1.508,.06),(.287*s,-.445,z+.048,.104),(.572*s,-.25,z+.107,.13),(.52*s,.267,z+.128,.131),(0,.421,z+.091,.113)],teal if i==0 else edge)
    bone=6+(s>0)
    if s<0:
        path=[(-.45,0,1.64,.21),(-1.035,-.089,1.39,.17),(-.797,-.51,1.133,.16)]
    else:
        path=[(.45,0,1.64,.21),(.951,-.19,1.341,.17),(1.347,-.56,1.661,.145)]
    tube(path,coal,18)
    tube([path[0][:3]+(.27,),(.7*s,-.06,1.52,.253)],teal,20)
    tube([(.655*s,-.05,1.55,.262),(.72*s,-.07,1.51,.26)],edge,20)
    a=V(path[1][:3])
    b=V(path[2][:3])
    tube([(*a.lerp(b,.318),.219),(*a.lerp(b,.793),.197)],'c17a30',24)
    for f,r in ((.336,.233),(.772,.211)):
        tube([(*a.lerp(b,f-.032),r),(*a.lerp(b,f+.032),r)],gold,20)
    if s<0:
        ball(b,(.2,.174,.182),coal)
        for i in range(3):
            ball(b+V((.018+i*.082,-.103,-.102+i*.054)),(.071,.073,.093),'a04731',12,.51)
        ball(b+V((.119,-.042,.084)),(.095,.122,.09),'873a2e')
    else:
        ball(b,(.223,.181,.107),'8c403b',20,.21)
        for i in range(4):
            q=-.129+i*.085
            tube([(1.349,-.55+q,1.66,.049),(1.505,-.565+q,1.69,.053),(1.601-.017*abs(i-1.5),-.558+q,1.754,.044),(1.634-.017*abs(i-1.5),-.55+q,1.791,.006)],'c55a30',10)
        tube([(1.273,-.64,1.683,.069),(1.31,-.743,1.776,.061),(1.411,-.756,1.819,.014)],'b2492e',12)
    bone=0

ball((0,-.516,1.525),(.135,.068,.131),gold,20)
tube([(.101*cos(i*.44)*i/25,-.581,1.525+.101*sin(i*.44)*i/25,.014) for i in range(26)],'75321f',7)
bone=1
# Round cheeks with a tapered chin. Fit the eyes to the surface.
def cheek(z):
    return 1+.091*exp(-((z-2.209)/.231)**2)
start=len(points)
ball((0,0,2.418),(.852,.714,.729),coal,64)
for k in range(start,len(points)):
    x,y,z,*rest=points[k]
    points[k]=(round(x*cheek(z/6000)),y,z,*rest)

def skin(x,z):
    return -.714*sqrt(max(.006,1-(x/(.852*cheek(z)))**2-((z-2.418)/.729)**2))

def line(path,col):
    tube([(x,skin(x,z)-.015,z,r) for x,z,r in path],col,10)

for s in (-1,1):
    def eye(u,v):
        x=s*(.347+.194*u)
        z=2.407+.035*u+(.168 if v>0 else .151)*v
        return (x,skin(x,z)-.013-.033*(1-u*u-v*v),z)
    # Iris and lid follow a curved patch rather than raised eyeballs.
    n=50
    for j in range(n+1):
        for i in range(n+1):
            u=1.998*i/n-.999
            v=(2*j/n-1)*sqrt(1-u*u)
            x,y,z=eye(u,v)
            t=(s*u-.21)**2/.596**2+((v-.229)/.871)**2
            c=(255,int(202-52*v),int(56-27*v))
            if t<1:
                c=(int(139-68*v),int(60-44*v),17)
                if t>.83: c=(81,32,9)
                if t<.525: c=(41,13,16)
            if (s*u-.023)**2+((v-.549)*.801)**2<.028:
                c=(255,251,234)
            point((x,y,z),c)
            k=len(points)-1
            if i and j:
                for tri in [(k-n-2,k-n-1,k),(k-n-2,k,k-1)]:
                    faces.append(tri if s>0 else tri[::-1])
    tube([(*eye(-cos(i*pi/12),sin(i*pi/12)),.004+.019*(sin(i*pi/16)**.8)) for i in range(13)],dark,10)
    line([(s*.486,2.568,.021),(s*.559,2.534,.024),(s*.631,2.563,.002)],dark)
    line([(s*.516,2.507,.021),(s*.568,2.49,.015),(s*.609,2.505,.002)],dark)
    line([(s*.166,2.661,.009),(s*.305,2.735,.028),(s*.411,2.753,.02),(s*.518,2.731,.002)],dark)
    for u,z in ((.443,2.182),(.536,2.137),(.602,2.207),(.522,2.233)):
        ball((s*u,skin(u,z)-.008,z),(.024,.025,.023),'ffb440',10)
line([(-.166,2.158,.012),(-.043,2.106,.016),(.075,2.104,.017),(.175,2.173,.011)],dark)
ball((0,.186,2.81),(.923,.717,.73),'ed4821',32)
def curl(path,depth=.7):
    tube(path,fire,24,depth,True)
for s in (-1,1):
    curl([(.25*s,.38,3.18,.32),(.71*s,.415,2.93,.249),(.737*s,.59,2.625,.162),(.44*s,.714,2.415,.076),(.321*s,.74,2.47,.004)])
    curl([(.51*s,.32,3.193,.23),(.55*s,.62,2.973,.222),(.255*s,.89,2.71,.199),(-.012*s,.875,2.417,.112),(.126*s,.79,2.312,.061),(.28*s,.72,2.361,.003)])
    curl([(.17*s,-.23,3.17,.334),(.62*s,-.32,2.99,.299),(.846*s,-.365,2.64,.186),(.946*s,-.41,2.318,.133),(.846*s,-.497,2.125,.084),(.746*s,-.54,2.167,.042),(.755*s,-.55,2.254,.002)])
curl([(-.853,-.206,2.48,.168),(-.52,-.46,2.99,.225),(.085,-.47,3.218,.275),(.406,-.618,3.057,.133),(.374,-.71,2.886,.092),(.179,-.743,2.802,.003)])
curl([(-.25,.052,3.23,.328),(-.74,.028,2.98,.281),(-.907,.091,2.607,.202),(-.782,.258,2.353,.112),(-.66,.381,2.315,.002)])
bone=2
curl([(.402,.08,3.02,.405),(.074,.153,3.487,.535),(-.58,.37,3.644,.521),(-1.215,.458,3.331,.354),(-1.598,.503,3.445,.19),(-1.61,.51,3.724,.072),(-1.517,.51,3.821,.002)],1.05)
curl([(.27,.517,3.08,.36),(-.35,.797,3.28,.452),(-1.092,.743,2.893,.238),(-1.47,.797,2.915,.092),(-1.491,.78,3.08,.003)])
curl([(.17,.18,3.21,.287),(-.047,.109,3.85,.197),(.212,.133,4.134,.102),(.14,.14,4.31,.045),(.038,.14,4.323,.002)])
curl([(-.03,-.112,3.267,.193),(-.546,-.13,3.59,.223),(-1.121,.024,3.47,.087),(-1.394,.13,3.607,.002)])
for x,y,z,r in [(-1.394,.202,3.941,.045),(-1.79,.32,3.072,.038),(-.826,.324,4.346,.035),(-1.848,.324,3.65,.031),(-1.54,.212,3.013,.02),(.573,.025,3.864,.038)]:
    ball((x,y,z),(r,r,r*1.55),'ff9627',12,.47)
bone=3
ball((1.42,-.6,2.003),(.148,.142,.158),'ff8c16',24)
curl([(1.41,-.59,2.01,.135),(1.56,-.56,2.174,.085),(1.783,-.515,2.21,.002)])
ball((1.403,-.684,2.005),(.11,.084,.114),'fff696')
ball((1.25,-.62,2.173),(.028,.028,.041),gold,10)
ball((1.659,-.552,2.026),(.032,.032,.032),gold,10)

for k,(x,y,z,*rest) in enumerate(points):
    if rest[7] in (1,2):
        points[k]=(round(1.05*x),round(1.06*y),round(2.455*6000+(z-2.418*6000)*1.036),*rest)

bpy.ops.wm.read_factory_settings(use_empty=True)
obj=build(points,faces,[])
obj.data.attributes.remove(obj.data.attributes['packed'])
del obj['rest']
bpy.ops.wm.save_as_mainfile(filepath=sys.argv[-1])
