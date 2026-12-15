// Centre of the four end vertices on the exported blade.
const bladeTip=[-1.97596,-.82167,3.09621]
function jointPoint(m,[x,y,z],offset=0){
 return [0,1,2].map(i=>m[offset+i]*x+m[offset+i+4]*y+m[offset+i+8]*z+m[offset+i+12])
}
function finishSweep(arm,t,blend){
 if(!blend)return arm
 const [u,v,w]=jointPoint(arm,[-.86,-.13,1.82])
 const [x,y,z]=jointPoint(arm,bladeTip)
 // A single decelerating sweep replaces the separate drop and second turn.
 const q=Math.max(0,1-(t-.50)/.105)
 const theta=(54-64.4*q*q)*Math.PI/180
 const tx=2.80*Math.sin(theta)-u,ty=-2.80*Math.cos(theta)-v,tz=1.09+.71*q*q-w
 const yaw=Math.atan2(y-v,x-u),angle=Math.atan2(ty,tx)
 const pitch=Math.atan2(z-w,Math.hypot(x-u,y-v))-Math.atan2(tz,Math.hypot(tx,ty))
 const turn=pivot(u,v,w,0,0,-yaw)
 const aim=pivot(u,v,w,0,pitch*blend,yaw+blend*Math.atan2(Math.sin(angle-yaw),Math.cos(angle-yaw)))
 return chain(aim,chain(turn,arm))
}
// Timings in seconds. Hold the anticipation and contact poses for legibility at arena size.
const swingDuration=1.32
function swing(t,time){
 const ease=(l,r)=>{let x=Math.max(0,Math.min(1,(t-l)/(r-l)));return x*x*(3-2*x)}
 const wave=(l,r,b,c)=>ease(l,r)-ease(b,c)
 const wind=wave(0,.315,.388,.565),cut=wave(.39,.564,.716,1.22)
 const reach=wave(.391,.552,.63,1.05),land=wave(.505,.625,.69,.94)
 const hop=wave(.344,.48,.49,.624),spring=wave(.695,.955,.98,1.31)
 const recoil=wave(.58,.695,.7,.98)
 const idle=pose(time,0,0),p=i=>idle.slice(16*i,16*i+16)
 // Keep the shoulder moving around the body through the finish.
 const follow=wave(.485,.601,.72,1.18)
 const yaw=.76*follow-.84*wind+.76*cut+.13*recoil-.08*spring
 const body=pivot(0,0,.78,-.1*wind+.156*land+.055*reach,.13*wind-.155*cut,yaw,
  .175*wind-.14*reach,.17*wind-.54*reach-.21*land,-.155*wind+.34*hop-.21*land+.08*spring)
 const head=chain(body,pivot(0,0,2.33,.105*wind-.075*reach-.066*spring,-.09*wind+.085*land,-.72*yaw+.125*wave(.235,.41,.42,.54)))
 const parts=[chain(body,p(0)),chain(head,p(1))]
 for(const j of [-1,1]){
  const lag=t-.024*j
  const flap=.34*Math.sin(24*(lag-.55))*Math.exp(-Math.max(0,lag-.55)*5.6)*ease(.49,.58)*(1-ease(1.1,1.31))
  const ear=pivot(.61*j,.12,3.04,-.18*wind+.22*reach-.13*land,j*(.14*wind-.23*hop+flap),-.19*reach+.13*recoil)
  parts.push(chain(head,chain(ear,p(parts.length))))
 }
 for(const j of [-1,1]){
  const step=j<0?wave(.34,.54,.82,1.19):0
  parts.push(pivot(.64*j,0,.13,j*.16*hop,0,-.19*wind+.24*step,
   j*.1*step,-.77*step+.15*hop,.26*hop+(j<0?.14*wave(.815,.96,.97,1.185):0)))
 }
 const arm=pivot(-.86,-.13,1.82,-.23*wind+.17*reach+.32*cut-.24*follow,-.64*wind-1.04*cut,
   -.16*wind+1.39*cut-.72*follow+.11*recoil,-.14*wind,-.23*reach-.14*follow,.13*wind)
 const shield=pivot(.86,-.13,1.82,.33*wind-.27*cut,.24*cut,.48*cut-.18*wind,.12*cut,.11*cut,.15*wind)
 parts.push(finishSweep(chain(body,chain(arm,p(6))),t,wave(.48,.514,.754,.94)),chain(body,chain(shield,p(7))))
 return new Float32Array(parts.flat())
}
function sweep(t,time,x,y,s,a,current=swing(t,time),depth=0,clearance=0){
 if(t<.398||t>.78)return
 const r=(180-a)*Math.PI/180,C=Math.cos(r),S=Math.sin(r)
 const project=(m,u,v,w)=>{
  const [X,Y,Z]=jointPoint(m,[u,v,w],96)
  const d=X*S+Y*C
  return [x+s*(X*C-Y*S),y-s*(.4226*d+.9063*Z),depth+.9063*d-.4226*Z]
 }
 const alpha=Math.min(1,(.78-t)/.17),start=.398,end=t
 if(end<=start)return
 const path=[]
 const stop=Math.min(end,.605),held=swing(stop,time+stop-t)
 for(let i=0;i<=36;i++){
  // Keep the curve evenly sampled during the hold. Carry its leading edge with the live pose.
  const u=i/36,q=start+(stop-start)*u,m=i===36?current:swing(q,time+q-t)
  const tip=project(m,...bladeTip),grip=project(m,-1.33,-.646,1.61)
  if(end>stop&&i<36){
   for(const [point,local] of [[tip,bladeTip],[grip,[-1.33,-.646,1.61]]]){
    const now=project(current,...local),then=project(held,...local)
    for(let k=0;k<3;k++)point[k]+=u**4*(now[k]-then[k])
   }
  }
  path.push({tip,grip})
 }
 // Each vertex carries screen x/y, camera depth, and linear opacity.
 const data=[]
 function triangle(a,b,c,color,opacity){
  for(const p of [a,b,c])data.push(...p,...color,opacity)
 }
 function quad(a,b,c,d,color,opacity){
  triangle(a,b,c,color,opacity);triangle(c,d,a,color,opacity)
 }
 // A tapered outer streak keeps the far-side sweep readable past the silhouette.
 const far=Math.max(0,Math.cos((a-26)*Math.PI/180))**3
 const gold=[1,.63,.19],light=[1,.82,.36],hot=[1,.98,.82]
 for(let i=1;i<path.length;i++){
  const a=path[i-1].tip,b=path[i].tip
  const edge=(j,width)=>{
   const {tip,grip}=path[j],v=width*Math.sin(j/36*1.49)
   return tip.map((x,k)=>x+(grip[k]-x)*v)
  }
  const opacity=alpha*Math.sqrt(i/36)
  for(const [width,color,f] of [[.69,gold,.53],[.39,light,.94],[.13,hot,.95]])
   quad(a,b,edge(i,width),edge(i-1,width),color,opacity*f)
  if(far>.01){
   const outer=(j,w)=>{
    const u=j/36,r=-(1-.75*clearance)*far*Math.sin(Math.PI*u)*w
    const {tip,grip}=path[j]
    const p=tip.map((x,k)=>x+r*(grip[k]-x))
    p[1]+=r*s*1.65
    return p
   }
   quad(outer(i-1,.48),outer(i,.48),outer(i,.23),outer(i-1,.23),light,opacity*.54)
   quad(outer(i-1,.48),outer(i,.48),outer(i,.42),outer(i-1,.42),hot,opacity)
  }
  // Keep a narrow highlight when the ribbon turns edge-on.
  const dx=b[0]-a[0],dy=b[1]-a[1],l=Math.hypot(dx,dy)
  if(l>.01){
   const k=Math.max(.65,s*.025)/l
   const rim=(p,j)=>[p[0]+j*dy*k,p[1]-j*dx*k,p[2]]
   quad(rim(a,1),rim(b,1),rim(b,-1),rim(a,-1),hot,opacity)
  }
 }
 if(t>.502&&t<.78){
  const [px,py,d]=project(swing(.505,time+.505-t),...bladeTip)
  const f=(t-.502)/.278
  for(let j=0;j<11;j++){
   const l=j%3*.29+.80,p=f*l*1.42,r=(j+1)*2.4,c=Math.cos(r),sn=Math.sin(r)
   const size=s*(1+.42*far)
   const point=(u,v)=>[px+size*(u*c-v*sn),py+size*(u*sn+v*c),d]
   quad(point(p,0),point(p+.18,.063*(1-f)),point(p+l*.77*(1-f),0),point(p+.18,-.063*(1-f)),j%2?light:hot,1-f)
  }
 }
 return new Float32Array(data)
}
