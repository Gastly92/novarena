// One breath per clip. Vary the toss on successive preview breaths.
const period=2.2
function pose(time){return idlePose(time,1,0)}
function idlePose(time,amount,drift,airborne=true,split=false,cycle=0){
 const {sin,cos,PI,max,exp}=Math
 const t=2*PI*time/period
 const pulse=(phase,width)=>exp(-(((t-phase)/width)**2))
 // A short toss spends less time in the air at the same gravity.
 const half=.365*Math.sqrt(amount)
 const apex=1.08
 const release=apex-half,receive=apex+half
 const cue=(at,width)=>amount*pulse(at*2*PI/period,width*2*PI/period)
 const prep=cue(release-.156,.145)
 const push=cue(release+.074,.122)
 const ready=cue(receive-.084,.147)
 const dip=cue(receive+.112,.142)
 const watch=cue(apex-.022,.23+half*.45)
 // The chest leads the throw. Let the elbow and head settle later.
 const breath=sin(t-.83)
 const lean=cue(release-.19,.21)-.69*cue(release+.18,.29)+cue(receive+.08,.22)
 const body=pivot(.02,0,1.09,-.009*breath,.016*lean+.005*drift,
    .029*watch-.012*prep+.009*sin(t-.25),.019*drift+.008*lean,0,
    .025*breath-.011*cue(release-.16,.205)+.008*cue(release+.09,.22)-.014*cue(receive+.14,.215))
 // During the first pause, glance out past the arena. After the
 // bigger toss, tip the head toward the spark and relax the fist.
 const glance=cycle===1 ? exp(-(((time-.99)/.52)**4)) : 0
 const tilt=cycle===1 ? pulse(3.29,1.02) : 0
 const settle=cycle===3 ? pulse(2.24,.92) : 0
 const head=chain(body,pivot(.258,0,2.39,-.021-.036*glance+.049*settle-.143*watch+.034*cue(receive+.17,.185),
    -.014*drift-.016*watch-.078*tilt+.051*settle+.009*sin(t-.9),.266-.174*glance+.042*settle+.094*watch+.011*sin(t-.84),
    0,0,.006*sin(t-1.45)))
 const crest=chain(head,pivot(.16,.23,3.14,.027*sin(t-.58),
    .031*sin(t-1.9)+.036*cue(receive+.23,.184)-.026*push+.025*tilt-.017*settle,-.14+.024*cos(t)))
 const lift=.019*sin(t-1.16)-.115*prep+.143*push+.098*ready-.111*dip+.013*cue(receive+.355,.16)
 const arm=chain(body,pivot(.64,0,2.006,-.65*lift,-lift,.012*sin(t-.66)))
 const upperLift=.013*sin(t-.95)+-.055*cue(release-.18,.174)+.063*cue(release+.045,.15)+.041*cue(receive-.105,.17)-.056*cue(receive+.09,.17)
 const shoulder=chain(body,pivot(.64,0,2.006,-.65*upperLift,-upperLift,.012*sin(t-.66)))
 const bend=1.38*(lift-upperLift)
 const hand=split ? chain(shoulder,pivot(1.068,-.19,1.827,-.76*bend,-bend,.18*bend)) : arm
 // Pivot around the glowing core. Keep the hovering flame upright
 // as her palm rolls beneath it.
 const origin=[1.48454,-.60,2.658]
 const center=(m,k)=>m[12+k]+origin.reduce((sum,x,j)=>sum+x*m[4*j+k],0)
 const spark=pivot(...origin,.047*sin(t),-.12*sin(2*t)+.16*(push-ready),.15*sin(t))
 for(let k=0;k<3;k++){
   const palm=center(hand,k)
   const target=k===2 ? palm+.012*cos(2*t)+.032 : .34*palm+.66*center(body,k)
   spark[12+k]+=target-origin[k]
 }
 // Free flight in world space. Blend across liftoff and contact
 // so the core accelerates off the hand and decelerates with it.
 if(airborne && amount && time>release-.11 && time<receive+.11){
   const end=at=>idlePose(at,amount,drift,false,split).slice(48,64)
   const start=end(release),finish=end(receive)
   const u=(time-release)/(2*half)
   const d=Math.min(time-release,receive-time)
   const f=Math.min(1,(d+.11)/.22)
   const mix=f*f*(3-2*f)
   for(let k=0;k<3;k++){
     const target=(1-u)*center(start,k)+u*center(finish,k)
       +(k===2?5.95*(half**2-(time-apex)**2):0)
     const delta=target-center(spark,k)
     const pad=.24*Math.sqrt(amount)
     const smooth=Math.abs(delta)<pad ? (delta+pad)**2/(4*pad) : max(0,delta)
     spark[12+k]+=k===2 && d<.11 ? smooth : mix*delta
   }
 }
 const foot=pivot(0,0,0,0,0,0)
 const fist=chain(body,pivot(-.34,0,2.061,.023*sin(t-1.49)+.022*dip-.044*settle,.014*watch+.039*tilt,.029*settle))
 return new Float32Array([body,head,crest,spark,foot,foot,fist,hand,...(split?[shoulder]:[])].flat())
}
function beat(t){
 return {attack:pose(t),defend:pose(t),drive:0,back:0,t}
}
function finish(frame){return [...pose(frame/60),0]}
