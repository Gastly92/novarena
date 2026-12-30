for(let i=0;i<198;i++){
 const t=i/60, g=(k,d)=>Math.exp(-(((i-k)/d)**2))
 const ease=x=>{x=Math.max(0,Math.min(1,x));return x*x*(3-2*x)}
 const hold=ease((i-10)/32)*(1-ease((i-85)/32))
 const prep=g(55,14),cast=g(69,6),ready=g(114,10),catchBob=g(131,8)
 const watch=g(94,25),nod=g(151,13)
 const m=idlePose(t,0,0,false,true)
 const body=chain(pivot(0,0,1.1,0,.062*hold-.061*cast-.05*catchBob,.105*hold,0,0,-.035*prep-.05*catchBob),Array.from(m.slice(0,16)))
 const meet=ease((i-4)/14)*(1-ease((i-166)/21))
 const head=chain(body,pivot(.258,0,2.39,-.02+.04*meet,-.05*hold+.035*nod,.26-.095*hold+.056*meet+.03*nod))
 const crest=chain(head,pivot(.16,.23,3.14,.024*Math.sin(4*t),.1*g(74,10),-.14+.03*Math.cos(4*t)))
 const arm=chain(body,pivot(.64,0,2.006,0,-.58*hold+.084*cast-.07*ready+.1*catchBob,.12*hold+.01*Math.sin(t*4)))
 const hand=chain(arm,pivot(1.068,-.19,1.857,0,1.20*hold-.12*ready+.16*catchBob,.14*hold))
 const fist=chain(body,pivot(-.34,0,2.061,.16*cast,.34*prep-.28*cast,.1*prep))
 process.stdout.write(Buffer.from(new Float32Array([body,head,crest,...[3,4,5].map(k=>Array.from(m.slice(k*16,k*16+16))),fist,hand,arm].flat()).buffer))
}
