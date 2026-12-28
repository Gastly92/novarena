// One breath per toss. The hand tracks a short lift,
// releases the comet and settles under its return.
const period=2.2
function pose(time){
 const {sin,cos,PI,max}=Math
 const t=2*PI*time/period
 const arc=max(0,1-((t-PI)/1.51)**2)
 const lift=.11*sin(t-.55)+.055*sin(2*t-1.6)
 const body=pivot(0,0,.91,.024*cos(t),.026*sin(t),.032*sin(t),0,0,.053*sin(t-.85))
 const head=chain(body,pivot(0,0,2.03,.055+.14*arc,
     -.039*cos(t),.043+.119*arc,0,0,.017*sin(t-1.5)))
 const crest=chain(head,pivot(0,.23,3.15,.073*sin(2*t-.58),
     .106*sin(t-1.9)+.032*sin(3*t),.07*cos(t)))
 const hand=chain(body,pivot(.51,0,1.63,-.65*lift,-lift,0))
 const spark=chain(hand,pivot(1.42,-.60,2,.09*sin(t),-.36*sin(2*t),.4*sin(t),
     .021*arc,0,.047*cos(2*t)+.69*arc))
 const foot=pivot(0,0,0,0,0,0)
 const fist=chain(body,pivot(-.47,0,1.63,.053*sin(t),.035*cos(t),0))
 return new Float32Array([body,head,crest,spark,foot,foot,fist,hand].flat())
}
// Fill the offline preview format. Only idle is authored.
function beat(t){
 return {attack:pose(t),defend:pose(t),drive:0,back:0,t}
}
function finish(frame){return [...pose(frame/60),0]}
