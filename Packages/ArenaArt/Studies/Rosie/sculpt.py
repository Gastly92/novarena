"""Rosie's rest mesh. Run inside Blender via build.py."""
import bpy
from math import sin, cos, pi, sqrt, exp
from mathutils import Vector as V
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[2]/'Tools'))
from model import build

points, faces = [], []
coal='663445'
dark='29162b'
teal='237073'
edge='59aaa0'
gold='efa447'
boot='854632'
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
                h=(.5+.5*cos(2*u+2*t+.42*sin(t*7)))**3
                l=(.5+.5*cos(6*u-4*t))**4
                col=(255,int(72+112*h+35*l+23*sin(t*pi)),int(14+45*h+22*l))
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


for s in (-1,1):
    bone=4+(s>0)
    x=.68*s
    y=-.13*s
    ball((x,y-.13,.18),(.315,.45,.18),'432333')
    ball((x,y-.16,.26),(.305,.415,.205),boot)
    tube([(x,y,.25,.245),(x,y,.5,.225),(.39*s,0,1.02,.21)],coal)
    tube([(x,y,.24,.26),(x,y,.52,.24),(x-.04*s,y,.62,.265)],boot)
    band(x-.04*s,y,.58,.25,.25,.055,'b56939')
    band(x,y,.39,.24,.24,.024,'573031')
    ball((x,y-.25,.53),(.074,.035,.065),gold)

bone=0
ball((0,0,1.32),(.59,.45,.72),teal,32)
tube([(0,0,.82,.634),(0,0,.91,.63),(0,0,1.23,.477)],teal,32,.76)
band(0,0,.85,.63,.48,.035,edge)
tube([(0,0,1.083,.59),(0,0,1.24,.573)],boot,32,.8)
for z in (1.09,1.24):
    band(0,0,z,.58,.46,.019,'be7541')
ball((0,-.478,1.16),(.15,.05,.12),gold)
ball((0,-.516,1.16),(.09,.03,.068),boot)
for s in (-1,1):
    tube([(0,-.46,1.43,.045),(.32*s,-.415,1.67,.103),(.62*s,-.14,1.83,.135),(.46*s,.26,1.83,.1),(0,.38,1.8,.1)],edge)
    tube([(.04*s,-.49,.84,.021),(.16*s,-.444,1.09,.019)],edge)
    bone=6+(s>0)
    if s<0:
        path=[(-.45,0,1.64,.21),(-.93,-.06,1.37,.17),(-.72,-.47,1.16,.16)]
    else:
        path=[(.45,0,1.64,.21),(.92,-.19,1.33,.17),(1.32,-.56,1.57,.145)]
    tube(path,coal,18)
    tube([path[0][:3]+(.27,),(.7*s,-.06,1.52,.253)],teal,20)
    tube([(.655*s,-.05,1.55,.262),(.72*s,-.07,1.51,.26)],edge,20)
    a=V(path[1][:3])
    b=V(path[2][:3])
    tube([(*a.lerp(b,.51),.207),(*a.lerp(b,.87),.196)],gold,20)
    tube([(*a.lerp(b,.65),.211),(*a.lerp(b,.72),.211)],'ae5828',20)
    ball(b,(.224,.202,.126 if s>0 else .19),'8c403b')
    for i in range(3):
        ball(b+V((.17 if s>0 else .09,-.13+i*.115,.06 if s>0 else -.07)),(.118,.077,.087),'dc6331')
    ball(b+V((-.022,-.15,.081)),(.09,.095,.104),'b4492e')
    bone=0

ball((0,-.505,1.51),(.155,.079,.155),gold)
tube([(.103*cos(i*.44)*i/25,-.585,1.51+.103*sin(i*.44)*i/25,.016) for i in range(26)],boot,7)
bone=1
ball((0,0,2.42),(.91,.735,.802),coal,48)
def skin(x,z):
    return -.735*sqrt(max(.012,1-(x/.91)**2-((z-2.42)/.802)**2))
for s in (-1,1):
    start_eye=len(points)
    x=.372*s
    y=skin(x,2.43)
    ball((x,y,2.43),(.209,.093,.239),dark,28,-s*.27)
    ball((x,y-.023,2.421),(.189,.096,.212),'ffbf30',28,-s*.27)
    ball((x+.032,y-.097,2.457),(.116,.054,.162),'7c3216',24)
    ball((x+.032,y-.118,2.48),(.093,.049,.126),'301322',24)
    ball((x+.068,y-.161,2.544),(.043,.018,.05),'fff9d4')
    ball((x-.017,y-.159,2.44),(.016,.012,.016),'ffd078')
    for k in range(start_eye,len(points)):
        px,py,pz,*rest=points[k]
        py+=round(6000*(skin(px/6000,pz/6000)-y-.005))
        points[k]=(px,py,pz,*rest)
    tube([(x+s*.12,y-.035,2.54,.054),(x+s*.22,y+.095,2.59,.033),(x+s*.28,y+.172,2.66,.003)],dark)
    tube([(s*u,skin(u,z)-.025,z,r) for u,z,r in [(.162,2.707,.022),(.34,2.799,.042),(.54,2.809,.005)]],dark)
    for u,z in ((.49,2.148),(.59,2.107),(.649,2.181)):
        ball((s*u,skin(u,z)-.017,z),(.034,.026,.032),'ffb430',12)
tube([(x,skin(x,z)-.018,z,r) for x,z,r in [(-.154,2.137,.014),(-.041,2.09,.026),(.087,2.099,.024),(.194,2.175,.008)]],dark)
ball((0,.186,2.81),(.935,.74,.73),'ed4821',32)
def curl(path,depth=.7):
    tube(path,fire,24,depth,True)
for s in (-1,1):
    curl([(.25*s,.38,3.18,.32),(.71*s,.415,2.93,.249),(.737*s,.59,2.625,.162),(.44*s,.714,2.415,.076),(.321*s,.74,2.47,.004)])
    curl([(.51*s,.32,3.193,.23),(.55*s,.62,2.973,.222),(.255*s,.89,2.71,.149),(-.012*s,.875,2.417,.052),(.126*s,.85,2.426,.003)])
    curl([(.17*s,-.23,3.17,.32),(.62*s,-.32,2.99,.26),(.87*s,-.365,2.64,.16),(.966*s,-.41,2.32,.111),(.847*s,-.497,2.171,.058),(.789*s,-.51,2.254,.002)])
curl([(-.84,-.21,2.58,.125),(-.52,-.46,2.99,.225),(.085,-.47,3.218,.275),(.406,-.618,3.057,.133),(.196,-.748,2.814,.004)])
bone=2
curl([(.42,.08,3.02,.364),(.074,.153,3.487,.535),(-.58,.37,3.624,.466),(-1.182,.458,3.331,.312),(-1.56,.503,3.445,.143),(-1.521,.51,3.82,.003)],1.05)
curl([(.27,.517,3.08,.36),(-.35,.797,3.28,.452),(-1.092,.743,2.893,.238),(-1.395,.797,3.071,.003)])
curl([(.17,.18,3.21,.287),(-.047,.109,3.85,.197),(.257,.133,4.298,.003)])
curl([(-.03,-.112,3.267,.193),(-.546,-.13,3.59,.223),(-1.121,.024,3.47,.087),(-1.394,.13,3.607,.002)])
for x,y,z,r in [(-1.26,.36,3.86,.065),(-1.66,.63,3.05,.049),(-.75,.36,4.27,.039)]:
    ball((x,y,z),(r,r,r*1.55),'ff9627',12,.47)
bone=3
ball((1.42,-.6,2.003),(.148,.142,.158),'ff8c16',24)
curl([(1.41,-.59,2.01,.135),(1.56,-.56,2.174,.085),(1.783,-.515,2.21,.002)])
ball((1.403,-.684,2.005),(.11,.084,.114),'fff696')
ball((1.25,-.62,2.173),(.028,.028,.041),gold,10)
ball((1.659,-.552,2.026),(.032,.032,.032),gold,10)

bpy.ops.wm.read_factory_settings(use_empty=True)
obj=build(points,faces,[])
obj.data.attributes.remove(obj.data.attributes['packed'])
del obj['rest']
bpy.ops.wm.save_as_mainfile(filepath=sys.argv[-1])
