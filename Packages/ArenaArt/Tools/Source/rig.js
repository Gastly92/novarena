// Column-major transforms. All pivots are in the model's rest space.
function pivot(x,y,z,rx,ry,rz,dx=0,dy=0,dz=0){
 const a=Math.cos(rx),b=Math.sin(rx),c=Math.cos(ry),d=Math.sin(ry),e=Math.cos(rz),f=Math.sin(rz)
 const t=[e*c,f*c,-d,0,e*d*b-f*a,f*d*b+e*a,c*b,0,e*d*a+f*b,f*d*a-e*b,c*a,0,0,0,0,1]
 for(let j=0;j<3;j++)t[12+j]=[x+dx,y+dy,z+dz][j]-x*t[j]-y*t[j+4]-z*t[j+8]
 return t
}
function chain(a,b){
 let r=[]
 for(let j=0;j<16;j++){
  const i=j%4,k=j-i
  r.push(a[i]*b[k]+a[i+4]*b[k+1]+a[i+8]*b[k+2]+a[i+12]*b[k+3])
 }
 return r
}
const stride=2.82
function pose(time,phase,m,lean=0,look=0,loop=0){
 const {sin,cos,PI,max,exp}=Math
 const t=time*2*PI/(loop||2.75),s=sin(phase),up=cos(phase),rest=1-m
 const breath=rest*sin(t),sway=rest*sin(t*(loop?1:.47)),hop=m*(.085+.104*cos(phase*2-.29))
 const body=pivot(0,0,.84,.024*breath+.078*m,.032*sway-.042*m*up+.068*lean,-.102*s*m+.013*sway,
 .043*sway-.06*m*up,0,.042*breath+hop)
 const head=chain(body,pivot(0,0,2.31,-.041*m+.028*m*sin(2*phase-.27)-.027*rest*sin(t-.56),
 -.017*sway+.023*m*up+.027*lean,.068*m*s+.033*rest*sin(t*(loop?1:.58))+look,0,0,.018*rest*sin(t-.57)))
 let parts=[body,head]
 for(const j of [-1,1]){
  let pulse=loop ? time-(j<0?0:.96) : (time+(j<0?0:2.35))%6.8
  let flick=(exp(-(((pulse-.53)/.07)**2))-.48*exp(-(((pulse-.67)/.105)**2)))*rest
  parts.push(chain(head,pivot(j*.61,.12,3.04,.047*m*sin(2*phase-.88),j*(.028*rest*sin(t-.9)+.13*flick+.081*m*sin(2*phase-.85)),j*.043*flick)))
 }
 for(const j of [-1,1]){
  // Swing for half the cycle. The support foot travels backwards at route speed.
  const lift=max(0,j*up),step=j*s,travel=j*up>0?step*1.14-step**3*.14:Math.asin(Math.max(-1,Math.min(1,step)))*2/PI
  const height=.345*m*lift**1.45
  parts.push(pivot(.64*j,-.1*j,.13,-.22*m*lift+.19*lift*step*m,0,-.15*j*m,
   -.105*j*m,m*(-travel*stride/4+.10*j),height))
 }
 for(const j of [-1,1]){
  const swing=j*m*sin(phase-.25)
  parts.push(chain(body,pivot(.76*j,-.04,1.9,-.27*swing+.043*breath,j*.028*breath+.048*swing,.064*s*m,0,.078*swing,.015*breath)))
 }
 return new Float32Array(parts.flat())
}
