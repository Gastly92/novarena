// A shared contact at frame 31 lets a
// faster pommel beat reuse the hit pose.
function finish(frame, kind) {
 const ease=(a,b)=>{
  const u=(frame-a)/(b-a)
  const x=Math.min(1,Math.max(0,u))
  return x*x*(3-2*x)
 }
 const wave=(a,b,c,d)=>ease(a,b)-ease(c,d)
 const fall=kind==='down'
 const jab=kind==='hilt'
 const drop=fall?ease(34,74):0
 const kick=fall?wave(31,40,42,60):0
 const wind=fall?0:wave(0,19,22,31)
 const hit=fall?0:wave(21,31,38,jab?76:96)
 const step=fall?0:jab
  ?wave(22,31,39,73):wave(18,31,50,96)
 const lift=jab?wave(20,25,26,31)
  +wave(39,53,54,73):wave(15,23,24,31)
  +wave(49,67,68,102)
 const idle=pose(Math.min(frame,
  fall?83:131)/60,0,0,0,0,period)
 const bone=i=>idle.slice(16*i,16*i+16)
 // Level the sword before lunging.
 // For Dawn, lift the inverted hilt,
 // then punch down from ear height.
 const aim=fall?0:wave(2,18,22,31)
 const snap=jab?wave(10,24,24,31):0
 const recoil=jab?wave(38,52,53,72):0
 const yaw=.44*hit-.32*wind
 const body=pivot(0,0,.75,
  (jab?.06:.24)*hit-.12*wind
  -.32*kick+.65*drop,
  .12*wind-.14*drop,yaw,
  .09*wind,.21*wind-.48*hit+.2*kick,
  -.14*wind-.16*hit-.155*drop
  +.36*snap-.13*recoil)
 const head=chain(body,pivot(0,0,2.31,
  -.18*hit+.32*drop-.1*kick,
  0,-.78*yaw))
 const parts=[chain(body,bone(0)),
  chain(head,bone(1))]
 for(const j of [-1,1]){
  const lag=wave(29,39,42,65)
  const flick=fall?kick:lag
  const ear=pivot(.61*j,.12,3.04,
   -.28*flick+.31*drop,
   j*(.17*wind-.25*flick+.38*drop),0)
  parts.push(chain(head,chain(ear,
   bone(parts.length))))
 }
 parts.push(pivot(-.64,0,.13,
  0,0,-.18*step,0,-.8*step,
  fall?0:.2*lift))
 parts.push(Array.from(bone(5)))
 // Keep the blade high and pull back
 // its point on the pommel strike.
 const arm=pivot(-.86,-.13,1.82,
  (jab?-1.19:1.27)*hit+(jab?-1.72:1.38)*aim,
  (jab?-.21:.45)*hit+(jab?-.16:.47)*aim,
  (jab?-.44:.40)*hit+(jab?-.5:.77)*aim,
  (jab?.29:.12)*hit-.55*snap,
  .27*wind-(jab?1.1:.35)*hit,
  .19*wind-.12*drop+.64*snap
  -(jab?.32:0)*hit)
 const shield=pivot(.86,-.13,1.82,
  .22*wind+.65*snap-.34*hit-.4*drop,0,
  -.33*wind+.26*hit,.18*hit,
  .09*hit,-.08*drop)
 parts.push(chain(body,chain(arm,bone(6))),
  chain(body,chain(shield,bone(7))))
 const drive=(jab?1.36:1.05)*step
 return [...parts.flat(),drive]
}
