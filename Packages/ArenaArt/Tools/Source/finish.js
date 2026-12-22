// Frame 31 is shared with the hit effects and defender reaction.
function finish(frame, kind) {
 const ease=(a,b)=>{
  const x=Math.min(1,Math.max(0,(frame-a)/(b-a)))
  return x*x*(3-2*x)
 }
 const wave=(a,b,c,d)=>ease(a,b)-ease(c,d)
 const fall=kind==='down'
 const dawn=kind==='hilt'
 const thrust=kind==='thrust'
 const idle=pose(Math.min(frame,fall?83:131)/60,0,0,0,0,period)
 const bone=i=>idle.slice(16*i,16*i+16)
 const drop=fall?ease(34,74):0
 const kick=fall?wave(31,40,42,60):0

 // Thrust coils low behind the shield. Plant the foot first,
 // then send the point out and draw it up into a high guard.
 const coil=thrust?wave(2,18,24,31):0
 const draw=thrust?wave(0,9,10,20):0
 const guard=thrust?wave(42,61,66,98):0
 const stab=thrust?wave(24,31,42,58):0
 // Dawn springs off both feet. Carry the sword behind the
 // shoulder, drop the pommel, then bounce out of the strike.
 const crouch=dawn?wave(0,8,8,16):0
 const raise=dawn?wave(6,18,23,31):0
 const air=dawn?wave(9,21,21,31):0
 const bounce=dawn?wave(35,45,46,67):0
 const smash=dawn?wave(23,31,35,49):0
 const hit=stab+smash
 const step=thrust?wave(19,30,57,89)
  :dawn?wave(19,31,36,67):0
 const yaw=.44*hit-.46*coil-.23*raise-.28*guard
 const body=pivot(0,0,.75,
  .10*stab+.06*smash+.16*crouch-.2*raise
  -.16*guard-.32*kick+.65*drop,
  .21*coil-.12*raise-.14*drop,yaw,
  -.12*coil,.29*coil-.48*hit+.2*kick,
  -.39*coil-.16*hit-.155*drop-.29*crouch
  +.77*air+.14*bounce)
 const head=chain(body,pivot(0,0,2.31,
  -.10*hit+.24*raise+.32*drop-.1*kick,
  -.14*coil,-.78*yaw))
 const parts=[chain(body,bone(0)),chain(head,bone(1))]
 for(const j of [-1,1]){
  const flick=fall?kick:wave(29,39,42,65)-.7*air
  const ear=pivot(.61*j,.12,3.04,
   -.28*flick+.31*drop,
   j*(.17*coil-.25*flick+.38*drop),0)
  parts.push(chain(head,chain(ear,bone(parts.length))))
 }
 const lift=thrust?wave(15,22,22,29)+wave(57,71,71,89)
  :dawn?wave(36,48,48,67):0
 parts.push(pivot(-.64,0,.13,
  air?-.32*air:0,0,-.18*step,0,-.8*step,.24*lift+.85*air))
 parts.push(dawn?pivot(.64,0,.13,
  .65*air,0,0,0,.33*air,.95*air):Array.from(bone(5)))

 const arm=pivot(-.86,-.13,1.82,
  1.74*coil-.68*draw+1.24*stab-.23*guard
  -2.52*raise-1.19*smash-.32*bounce,
  .16*coil-.36*draw+.45*stab-.28*guard
  -.22*raise-.21*smash-.53*bounce,
  .82*coil+.4*stab-.5*raise-.44*smash,
  -.48*coil-.25*guard+.12*stab-.45*raise+.29*smash-.42*bounce,
  .42*coil-.55*stab-.38*raise-1.1*smash-.42*bounce,
  -.43*coil+.34*draw+.08*stab+.43*guard-.12*drop
  +.98*raise-.32*smash+.45*bounce)
 const shield=pivot(.86,-.13,1.82,
  -.21*coil+.39*raise-.34*hit-.4*drop,0,
  -.36*coil+.26*hit,.18*hit,.09*hit,-.08*drop)
 parts.push(chain(body,chain(arm,bone(6))),
  chain(body,chain(shield,bone(7))))
 const drive=(dawn?1.36:1.05)*step
 return [...parts.flat(),drive]
}
