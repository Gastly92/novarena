"""Rosie's rest mesh. Run inside Blender
via build.py."""
import bpy
import json
features = {}
def mark(key):
    features[key] = len(points)

from math import sin, cos, pi, sqrt, exp
from mathutils import Vector as V
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__) \
  .resolve().parents[2]/'Tools'))
from model import build

points, faces = [], []
coal='622b30'
dark='230f1c'
teal='407775'
edge='789a82'
gold='efa447'
boot='9a5232'
padding='302a42'
plate='305369'
steel='568699'
bronze='bc7133'
fire='ff6321'


def point(p, c):
    rgb=bytes.fromhex(c) if isinstance(c, \
      str) else c
    points.append((*(round(x*6000) for x in \
       p),0,0,0,*rgb,0,bone,0,0))


def smooth_hand(first,offset):
    # Fuse the palm, wrist and digits so the
    # light follows one surface.
    mesh=bpy.data.meshes.new('hand')
    mesh.from_pydata([tuple(x/6000 for x in \
       p[:3]) for p in points[first:]],[],
                     [tuple(i-first for i \
                        in f) for f in \
                        faces[offset:]])
    obj=bpy.data.objects.new('hand',mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    mesh.remesh_voxel_size=.009
    bpy.ops.object.voxel_remesh()
    smooth=obj.modifiers.new( \
      'Round webbing','SMOOTH')
    smooth.factor=.87
    smooth.iterations=14 if bone==7 else 8
    reduce=obj.modifiers.new('Budget','DECIMATE')
    reduce.ratio=min(1,3400/len(obj.data.vertices))
    final=obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    del points[first:]
    del faces[offset:]
    for v in final.vertices:
        point(v.co,coal)
    final.calc_loop_triangles()
    faces.extend(tuple(first+i for i in tri \
      .vertices) for tri in final \
      .loop_triangles)
    bpy.data.objects.remove(obj,do_unlink=True)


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
            x,y,z=[a*b for a,b in zip(scale \
              ,(cos(u)*cos(v),sin(u)*cos(v),sin(v)))]
            p=V(pos)+V((x*cos(tilt)-z*sin(tilt),y,z*cos(tilt)+x*sin(tilt)))
            point(p,color)
        if j:
            strip(start-n,n)


def tube(path,c,n=12,depth=1,flame=False, \
  trim=0):
    # Catmull-Rom centreline with variable
    # section.
    data=list(map(V,path))
    d=[data[0]]+data+[data[-1]]
    rows=[]
    for k in range(len(data)-1):
        a,b,e,f=d[k:k+4]
        for j in range(5):
            t=j/5
            rows.append(.5*(2*b+(e-a)*t+(2*a-5*b+4*e-f)*t*t+(-a+3*b-3*e+f)*t**3))
    rows.append(data[-1])
    if trim:
        rows=rows[:-trim]
    for j,row in enumerate(rows):
        p=V(row[:3])
        tangent=V((rows[min(j+1,len(rows)-1)]-rows[max(0,j-1)])[:3]).normalized()
        if j==0:
            side=V((0,1,0)) if abs(tangent \
              .y)<.9 else V((1,0,0))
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
    for ring,reverse in [(start,False),( \
      start-n*(len(rows)-1),True)]:
        for i in range(1,n-1):
            tri=(ring,ring+i,ring+i+1)
            faces.append(tri[::-1] if \
               reverse else tri)


def band(x,y,z,rx,ry,r,c):
    path=[(x+rx*cos(i*pi/16),y+ry*sin(i*pi/ \
      16),z,r) for i in range(33)]
    tube(path,c,8)


# Fit rigid trim after posing the centerline.
# Applying the shoulder
# blend to individual rim vertices skews the
# rings on the raised arm.
def arm_position(p,joint):
    x,y,z=p
    x+=.13-.085*max(0,x-.65)
    reach=max(0,min(1,(x-.828)/.385))
    z+=.46+(-.099+.294*reach*reach*(3-2* \
      reach) if joint==7 else -.053)
    return V((x,y,z))

fitted=set()

# The boots flare where they meet the calves.
for s in (-1,1):
    bone=4+(s>0)
    x=.805*s
    y=-.135*s
    tube([(x,y,.21,.185),(.752*s,y,.49,.186),(.445*s,.27*y,.753,.213),(.17*s,0,1.045,.19)],plate,22)
    # Fitted greaves and a rounded poleyn
    # above each boot.
    tube([(.76*s,y,.47,.21),(.702*s,.91*y,.56,.246),
          (.53*s,.49*y,.718,.231),(.409*s,.2*y,.79,.217)],plate,20)
    ball((.64*s,.68*y-.146,.629),(.228,.123,.188),gold,20,-s*.58)
    ball((.64*s,.68*y-.18,.629),(.203,.115,.165),steel,20,-s*.58)
    ball((.64*s,.68*y-.29,.629),(.045,.023,.051),gold,10)
    toe_start=len(points)
    ball((x+.044*s,y-.119,.13),(.332,.477,.127),'442234',24)
    ball((x+.052*s,y-.132,.204),(.323,.459,.177),boot,24)
    band(x+.05*s,y-.119,.14,.327,.465,.011,'b4683b')
    toe_end=len(points)
    for index in range(toe_start,toe_end):
        px,py,pz,*data=points[index]
        theta=s*.64-.28
        dx,dy=px/6000-x,py/6000-y
        px=round(6000*(x+dx*cos(theta)-dy*sin(theta)))
        py=round(6000*(y+dx*sin(theta)+dy*cos(theta)))
        points[index]=(px,py,pz,*data)
    tube([(x,y,.209,.279),(x,y,.347,.24),(.739*s,y,.526,.208)],boot,24)
    # Rings share the cuff axis, including
    # its tilt.
    def cuff(t,r):
        return ((.79-.056*t)*s,y,.371+.18*t \
          ,r)
    tube([cuff(0,.271),cuff(1,.278)],plate,24)
    for t in (0,.93):
        tube([cuff(t,.28+.009*t),cuff(t+.062,.28+.009*t)],gold,24)

bone=0
ball((0,0,.903),(.554,.431,.142),plate,28)
ball((0,0,1.28),(.465,.39,.55),padding,28)
# Open front panels with piping, on both
# sides of the tunic.
def panel(s,top):
    def at(t,u):
        a=(.193*(1-t) if not top else .058* \
          (1-t)) + u*(pi+.02)
        if top:
            r=.52+.082*sin(t*pi)
            z=1.325+.425*t+(.218*(1-t)-.231*t)*exp(-6*u)
        else:
            r=.809-.317*t
            z=.774+.357*t+.15*(sin(a)**2)*(1-t)
        return (s*r*sin(a),-.822*r*cos(a),z)
    n=32
    for j in range(11):
        for i in range(n+1):
            point(at(j/10,i/n),teal)
            k=len(points)-1
            if i and j:
                for tri in [(k-n-2,k-n-1,k) \
                  ,(k-n-2,k,k-1)]:
                    faces.append(tri if s>0 \
                       else tri[::-1])
    tube([(*at(0,i/15),.03) for i in range( \
      16)],edge,8)
    if not top:
        tube([(*at(i/6,0),.029) for i in \
           range(7)],edge,8)

tube([(0,0,1.071,.541),(0,0,1.219,.528)],'864028',36,.81)
for z in (1.074,1.22):
    band(0,0,z,.532,.434,.014,'b1643b')
tube([(1.16*x,-.491,1.15+.75*(z-1.15),.028) \
   for x,z in [(-.134,1.08),(-.134,1.223),( \
  -.104,1.25),(.104,1.25),(.145,1.217),(.132,1.08),(.1,1.052),(-.102,1.052),(-.134,1.08)]],gold)
tube([(-.154,-.486,1.15,.018),(-.028,-.486,1.15,.02)],gold)
# Overlapping cuirass lames dip below the
# spiral clasp.
for row in range(3):
    for j in range(6):
        t=j/5
        start=len(points)
        for i in range(40):
            angle=i*pi/20
            front=max(0,cos(angle))**4
            z=1.22+.11*row+.153*t-(.022+.039*row)*front
            r=.55+.026*row-.043*t+.012*sin(pi*t)
            point((r*sin(angle),-(.814*r+.036*front)*cos(angle),z),
                  (bronze,gold,plate,steel,plate,plate)[j])
        if j:
            strip(start-40,40)
for s in (-1,1):
    panel(s,False)
    panel(s,True)
    ball((s*.224,-.407,1.15),(.018,.017,.018),dark,10)
    # A continuous raised collar, opening
    # below the jaw.
    def seam(q,t):
        a=q*pi
        rise=1-exp(-7*q)
        x=s*(.48+.146*t)*sin(a)
        y=-(.514+.132*t)*cos(a)-.012*exp(-8*q)
        z=1.471+.057*t+(.161+.301*t)*rise-.027*s*rise
        return x,y,z
    for j in range(8):
        for i in range(49):
            point(seam(i/48,j/7),teal)
            k=len(points)-1
            if i and j:
                for tri in [(k-50,k-49,k),( \
                  k-50,k,k-1)]:
                    faces.append(tri if s>0 \
                       else tri[::-1])
    # Recessed inner lining ties both sides
    # of the jacket to the neck.
    for j in range(5):
        f=j/4
        for i in range(49):
            a=i*pi/48
            x,y,z=seam(i/48,1)
            point(((1-f)*x+f*.198*s*sin(a),
                   (1-f)*y-f*.202*cos(a),
                   (1-f)*z+f*1.655),'20383b')
            k=len(points)-1
            if i and j:
                for tri in [(k-50,k-49,k),( \
                  k-50,k,k-1)]:
                    faces.append(tri if s>0 \
                       else tri[::-1])
    tube([(*seam(q/20,1),.029) for q in \
       range(21)],edge,10)
    tube([(*seam(q/20,.69),.043) for q in \
       range(21)],teal,10)
    bone=6+(s>0)
    if s<0:
        path=[(-.45,0,1.64,.21),(-1.032,-.089,1.463,.191),(-.797,-.51,1.133,.16)]
    else:
        path=[(.45,0,1.64,.21),(.965,-.19,1.30,.17),(1.347,-.56,1.661,.145)]
    if s>0:
        mark('leftSleeve')
    tube(path,padding,18,trim=2)
    tube([path[0][:3]+(.27,),(.7*s,-.06,1.52,.253)],teal,20)
    tube([(.655*s,-.05,1.55,.262),(.72*s,-.07,1.51,.26)],edge,20)
    # Domed pauldrons with rolled brass edges
    # and a central stud.
    first=len(points)
    shoulder,elbow,wrist_end=[arm_position( \
      row[:3],bone) for row in path]
    upper=elbow-shoulder
    def cap(t,r):
        return (*shoulder.lerp(elbow,t),r)
    tube([cap(.06,.219),cap(.28,.306),cap(.49,.316),cap(.71,.268)],plate,24)
    tube([cap(.637,.299),cap(.716,.279)],gold,24)
    front=upper.normalized()
    facing=(V((0,-1,0))+front.y*front).normalized()
    stud=shoulder+.43*upper+.306*facing
    ball(stud,(.064,.052,.064),gold,14)
    if s>0:
        mark('leftBracer')
    def bracer(t,r):
        return (*elbow.lerp(wrist_end,t),r)
    tube([bracer(.318,.246),bracer(.793,.197)],'c17a30',24)
    for f,r in ((.336,.256),(.772,.211)):
        tube([bracer(f-.032,r),bracer(f+.032,r)],gold,24)
    fitted.update(range(first,len(points)))
    a=V(path[1][:3])
    b=V(path[2][:3])
    # Make the palm and digits in a wrist-
    # local frame. The forward
    # axis points from the wrist to the
    # knuckles. The palm normal
    # points away from the back of the hand.
    left=s>0
    forward=V((.858,-.451,.244) if left \
       else (.44,-.68,-.59)).normalized()
    normal=V((-.21,-.08,1) if left else ( \
      .72,.68,-.245))
    normal=(normal-forward*normal.dot(forward)).normalized()
    radial=normal.cross(forward) if left \
       else forward.cross(normal)
    wrist=b-(b-a)*.145
    def local(d,w,h):
        return wrist+d*forward+w*radial+h* \
          normal

    def digit(path):
        # Close the last joint with a round
        # pad.
        end=V(path[-1][:3])
        axis=(end-V(path[-2][:3])).normalized()
        r=path[-1][3]
        cap=[(*(end+axis*r*sin(t)),max(.002,r*cos(t)))
             for t in (.52,1.05,1.56)]
        tube([(*local(d,w,h),radius) for d, \
          w,h,radius in path+cap],coal,14)

    key='left' if left else 'right'
    mark(key+'Palm')
    offset=len(faces)
    tube([(*a.lerp(b,.55),.145),(*a.lerp(b,.76),.137),
          (*local(.03,0,-.015),.128),(*local(.118,0,-.013),.098)],coal,20)
    # Rounded, slightly flattened palm. Its
    # arch cups the spark.
    for j in range(19):
        t=(j/18-.5)*3.138
        start=len(points)
        for k in range(32):
            u=2*pi*k/32
            w=.186*cos(t)*cos(u)
            h=(.095 if left else -.112)*cos \
              (t)*sin(u)
            p=local(.102+.186*sin(t),w,h+.027*(w/.186)**2-.017)
            point(p,coal)
        if j:
            strip(start-32,32)
    for i in range(4):
        # Index to little finger, beginning
        # at the radial edge.
        w=.133-.089*i
        r=(.05,.051,.047,.043)[i]
        if left:
            tip=(.407,.436,.411,.362)[i]
            rise=(.085,.082,.073,.064)[i]
            digit([(.143,w*.87,-.012,r*1.12),
                   (.248,w,.002,r),
                   (.248+.56*(tip-.248),w*1.125,rise*.35,r*.94),
                   (tip,w*1.22,rise,r*.84)])
        else:
            reach=(.269,.281,.264,.229)[i]
            digit([(.111,.88*w,-.056,r*1.13),
                   (reach-.058,w,-.065,r*1.12),
                   (reach,w,-.031,r*1.08),
                   (reach+.008,w,.062,r),
                   (reach-.038,w,.128,r*.96),
                   (reach-.115,w*.88,.114,r*.91)])
    if left:
        digit([(.033,.078,.009,.062),
               (.077,.135,.034,.056),
               (.129,.19,.061,.049),
               (.19,.22,.079,.042)])
    else:
        digit([(.009,.075,.015,.084),
               (.081,.16,.082,.073),
               (.157,.151,.161,.065),
               (.204,.057,.189,.059)])
    smooth_hand(features[key+'Palm'],offset)
    mark(key+'End')
    bone=0

ball((0,-.614,1.525),(.135,.068,.131),gold,20)
tube([(.101*cos(i*.44)*i/25,-.685,1.525+ \
  .101*sin(i*.44)*i/25,.014) for i in range \
  (26)],'75321f',7)
# The neck belongs to the torso and is
# recessed behind the jaw.
mark("neck")
tube([(0,-.055,1.48,.236),(.026,-.029,1.719,.221),
      (.054,0,1.935,.247),(.079,.008,2.107,.27)],'47202a',48)
bone=1
mark("face")
# Continuous cheek-to-chin curvature, in
# final model coordinates.
ball((.258,0,2.665),(.705,.677,.556),coal,128)

mark("hair")
ball((0,.186,2.81),(.923,.717,.73),'ed4821',32)
def curl(path,depth=.7):
    tube(path,fire,24,depth,True)
for s in (-1,1):
    curl([(.25*s,.38,3.18,.32),(.71*s,.415,2.93,.249),(.737*s,.59,2.625,.162),(.44*s,.714,2.415,.076),(.321*s,.74,2.47,.004)])
    curl([(.51*s,.32,3.193,.23),(.55*s,.62,2.973,.222),(.255*s,.89,2.71,.199),(-.012*s,.875,2.417,.112),(.126*s,.79,2.312,.061),(.28*s,.72,2.361,.003)])
    # Sweep the side layers behind the
    # cheeks, then turn up at the tips.
    curl([(.23*s,.018,3.213,.31),(.738*s,.061,2.936,.304),
          (.946*s,.108,2.509,.231),(.891*s,.221,2.189,.187),
          (.781*s,.512,2.091,.091),(.796*s,.684,2.258,.007)])
curl([(-.404,-.19,3.09,.31),(-.837,-.176,2.786,.282),
      (-1.034,-.058,2.46,.209),(-.916,-.026,2.171,.171),
      (-.763,.034,1.99,.022)])
mark("tendrils")
# Face framing curls have different lengths
# and tips.
curl([(.133,-.265,3.209,.246),(-.368,-.459,3.073,.256),
      (-.804,-.428,2.709,.223),(-.982,-.402,2.421,.184),
      (-1.039,-.391,2.241,.141),(-.946,-.459,2.091,.096),
      (-.821,-.501,2.112,.073),(-.813,-.542,2.021,.058),(-.912,-.564,1.936,.027),(-1.009,-.57,1.925,.003)])
curl([(-.125,-.209,3.189,.207),(.458,-.351,3.06,.231),
      (.779,-.351,2.728,.167),(.953,-.382,2.47,.132),
      (1.081,-.409,2.288,.116),(1.057,-.447,2.136,.081),
      (.878,-.469,2.006,.051),(.841,-.51,1.944,.019),(.938,-.517,1.93,.002)])
mark("fringe")
curl([(-1.129,-.306,2.278,.004),(-1.103,-.392,2.482,.097),
      (-.675,-.528,2.818,.165),(-.211,-.564,3.155,.21),
      (.061,-.579,3.18,.164),(.203,-.679,3.018,.132),
      (.128,-.745,2.823,.073),(-.034,-.761,2.786,.002)])
curl([(-.874,-.05,2.612,.188),(-.691,-.132,3.042,.232),
      (-.283,-.207,3.337,.191),(.032,-.22,3.486,.103),
      (.006,-.204,3.646,.043),(-.084,-.196,3.729,.002)])
curl([(-.515,.373,2.924,.284),(-.783,.426,2.507,.255),
      (-.886,.477,2.26,.171),(-.979,.56,2.344,.087),(-.986,.634,2.544,.003)])
bone=2
mark("crest")
# Swept teardrop with a narrow root, split
# tips and an open curl.
curl([(.15,.25,3.013,.258),(-.024,.314,3.523,.323),(-.448,.374,3.764,.47),(-.872,.428,3.546,.337),(-1.298,.455,3.343,.254),(-1.551,.46,3.401,.185),(-1.669,.46,3.647,.109),(-1.602,.457,3.827,.053),(-1.517,.453,3.876,.004)],1.15)
curl([(.111,.412,3.03,.232),(-.282,.603,3.512,.311),(-.79,.682,3.33,.273),(-1.018,.661,2.984,.133),(-1.181,.566,2.864,.076),(-1.329,.471,2.939,.031),(-1.341,.444,3.001,.003)])
curl([(-.394,.231,3.416,.256),(-.104,.173,3.63,.242),(.097,.125,3.878,.126),(.077,.114,4.047,.062),(-.03,.096,4.149,.002)])
curl([(-.047,.083,3.317,.153),(-.422,.001,3.652,.245),(-.767,.047,3.559,.157),(-1.081,.12,3.26,.105),(-1.395,.206,3.246,.002)])
curl([(-.327,.208,3.758,.203),(-.686,.302,3.902,.184),(-.992,.321,3.818,.093),(-1.108,.333,3.656,.021),(-1.079,.341,3.615,.002)])
curl([(-.087,-.032,3.285,.102),(-.402,-.166,3.535,.131),(-.691,-.136,3.488,.097),(-1.031,-.054,3.173,.047),(-1.254,.062,3.124,.001)])
curl([(-.428,.137,3.775,.135),(-.689,.085,3.887,.089),(-.817,.107,4.007,.027),(-.934,.127,4.015,.002)])
mark("embers")
for x,y,z,r in [(-1.306,.202,3.857,.045),(- \
  1.611,.32,3.007,.038),(-1.218,.324,3.961,.035),(-1.53,.324,3.708,.031),(-1.54,.212,3.013,.02),(.275,.025,3.727,.038)]:
    ball((x,y,z),(r,r,r*1.55),'ff9627',12,.47)
mark("spark")
bone=3
# One swept surface from Bob's chin to the
# tip. Each section gives
# the two silhouette points in XZ and the
# depth of the oval.
def ember():
    n=40
    sections=[(-.153,0,.153,0,.16),
              (-.144,.064,.153,.044,.155),
              (-.114,.124,.161,.087,.138),
              (-.060,.183,.178,.125,.112),
              (.019,.221,.207,.155,.086),
              (.119,.234,.256,.177,.058),
              (.226,.229,.313,.195,.033),
              (.312,.231,.361,.221,.014),
              (.39,.255,.393,.252,.002)]
    def ring(l,z,r,h,depth):
        first=len(points)
        for j in range(n):
            a=2*pi*j/n
            k=(1+cos(a))/2
            x=l+(r-l)*k
            point((1.42+x,-.6+.17*max(0,(l+r)/2)+depth*sin(a),
                   2.003+z+(h-z)*k),'ff9522')
        if first>features['spark']:
            strip(first-n,n)
    for j in range(11):
        t=-1.56*(1-j/11)
        ring(-.153*cos(t),.158*sin(t),.153*cos(t),.158*sin(t),.16*cos(t))
    rows=[V(row[:4]) for row in sections]
    rows=[V((-.153,-.064,.153,-.044))]+rows+[rows[-1]*2-rows[-2]]
    for j in range(len(sections)-1):
        p,q,r,s=rows[j:j+4]
        for k in range(4):
            t=k/4
            curve=.5*(2*q+(r-p)*t+(2*p-5*q+4*r-s)*t*t+(-p+3*q-3*r+s)*t**3)
            ring(*curve,sections[j][4]*(1-t)+sections[j+1][4]*t)
    ring(*sections[-1])
    for j in range(1,n-1):
        a=features['spark']
        b=len(points)-n
        faces.extend([(a,a+j+1,a+j),(b,b+j,b+j+1)])
ember()
mark('bobSparks')
ball((1.25,-.62,2.173),(.028,.028,.041),gold,10)
ball((1.659,-.552,2.026),(.032,.032,.032),gold,10)

# Fit the rest mesh in world space. The
# reference spans 840 px
# from boot sole to crest at 200 px per unit.
def profile(z, knots):
    for (a,b),(c,d) in zip(knots, knots[1:]):
        if z<=c:
            return b+(z-a)*(d-b)/(c-a)
    return d+(z-c)

for k,(x,y,z,*rest) in enumerate(points):
    x,y,z=x/6000,y/6000,z/6000
    joint=rest[7]
    if joint in (4,5):
        side=1 if joint==5 else -1
        spread=min(1,max(0,(1.15-z)/.65))
        x+=side*(.141*spread+.012+.009*exp(-((z-.57)/.119)**2)-.172*exp(-((z-.91)/.178)**2))
        y+=side*.116
        z=profile(z,[(0,0),(.35,.384),(.56,.701),(1.045,1.272)])
    elif joint==0:
        z=profile(z,[(.774,.974),(1.15,1.446),(1.525,1.935),(1.89,2.184)])
        x*=.952-.135*exp(-((z-1.44)/.216)**2)
        y*=.91
        x+=.138*(z-.86)+.042*max(0,z-1.6)
    elif joint in (6,7):
        if k not in fitted:
            x,y,z=arm_position((x,y,z),joint)
    elif joint==3:
        x+=.13-.085*max(0,x-.65)
        z+=.655
    elif joint==1:
        if k<features["hair"]:
            x=.258+(x-.258)*(1+.063*exp(-((z-2.48)/.166)**2)-.051*exp(-((z-2.129)/.148)**2))
            # Slight forward offset at the
            # chin, leaving the nape clear.
            y-=.159*max(0,(2.59-z)/.497)**2
        else:
            z=profile(z,[(1.689,1.865),(1.938,2.28),(2.41,2.606),(3.17,3.23),(3.65,3.51)])
            x=.818*x+.276
            y*=.94
    else:
        x=1.227*x+.176
        z=3.085+1.018*(z-3.02)
    points[k]=(*(round(c*6000) for c in (x, \
      y,z)),*rest)

# The face and limbs share one skin base.
# Bake local shadows
# by the sleeve and hem, and ember light on
# the fingertips.
skin_vertices=[]
for i,row in enumerate(points[:features[ \
  "hair"]]):
    base=bytes(row[6:9]).hex()
    if base not in (coal,'9e402a','6c3032', \
      '703136','c55a30','b2492e'):
        continue
    skin_vertices.append(i)
    x,y,z=[q/6000 for q in row[:3]]
    joint=row[10]
    shade,ember,rim=1.,0.,0.
    if joint==0:
        shade=1.095
    if joint in (4,5):
        shade=1.01-.2*exp(-((z-1.04)/.23)**2)
        rim=max(0,abs(x)-.78)*1.9
    if joint==6:
        shade=.92-.18*exp(-((x+.65)/.19)**2)
        rim=max(0,-x-.953)*5
        if y<-.36:
            shade=1.05
            ember=1.24*exp(-((x+.538)/.222)**2-((z-1.403)/.198)**2)
    if joint==7:
        shade=.925-.255*exp(-((x-.955)/.28)**2)
        if x>1.19:
            ember=min(1.32,max(0,(x-1.38)/.255)+max(0,(z-2.335)/.135))
    for hand in ('left','right'):
        if features[hand+'Palm']<=i< \
          features[hand+'End']:
            shade=1.0
            if hand=='left':
                ember=min(1.22,max(0,(x-1.47)/.296)+max(0,(z-2.34)/.22))
            else:
                ember=1.07*exp(-((x+.535)/.231)**2-((z-1.385)/.175)**2)
    tint=(98*shade+127*ember+61*rim,44*shade+40*ember+18*rim,48*shade-6*ember)
    points[i]=(*row[:6],*(min(255,round(v)) \
       for v in tint),*row[9:])
features["skin"]=skin_vertices

# Project the painted face onto the curved
# front of the head.
# Fade to the base tint at the temples and
# under the chin.
for k in range(features["face"],features[ \
  "hair"]):
    row=points[k]
    x,y,z=(a/6000 for a in row[:3])
    u=.503+(x-.276)/1.26
    v=.481+(2.612-z)/1.21
    # Place the gaze toward the raised hand
    # while preserving the lids.
    if .606<u<.858 and .342<v<.61:
        u-=.035*sin(pi*(u-.606)/.252)**1.35*sin(pi*(v-.342)/.268)**1.5
    weight=max(0,min(1,(-y-.17)/.155,min(u,1-u,v,1-v)*13))
    points[k]=(*row[:9],round(weight*255),row[10],
               round(32767*max(.002,min(.998,u))),
               round(65535*max(.002,min(.998,v))))

Path(sys.argv[-1]).with_name('features.json').write_text(json.dumps(features,indent=2))
bpy.ops.wm.read_factory_settings(use_empty=True)
obj=build(points,faces,[])
obj.data.attributes.remove(obj.data.attributes['packed'])
del obj['rest']
bpy.ops.wm.save_as_mainfile(filepath=sys.argv[-1])
