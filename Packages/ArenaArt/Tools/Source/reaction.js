// Both units use a single timeline, including the brief pause on contact.
const contact=.505,hold=.07,period=2.2
function beat(clock){
 const t=clock<contact?clock:Math.max(contact,clock-hold)
 const ease=(a,b,x)=>{const v=Math.min(1,Math.max(0,(x-a)/(b-a)));return v*v*(3-2*v)}
 const dt=t-contact
 const bump=(a,b,c,d)=>ease(a,b,dt)-ease(c,d,dt)
 const kick=bump(0,.108,.135,.41),settle=bump(.16,.34,.35,.65)
 const drive=.47*(ease(.33,.50,t)-ease(.76,1.21,t))
 const back=.29*bump(.025,.16,.32,.68)
 const rest=pose(t+.92,0,0)
 const bone=j=>rest.subarray(j*16,j*16+16)
 const ring=(delay,rate,decay)=>{
  const u=Math.max(0,dt-delay)
  return Math.sin(u*rate)*Math.exp(-decay*u)*(1-ease(.43,.68,dt))
 }
 const torso=pivot(0,0,.7,-.29*kick+.115*settle,.095*kick,-.21*kick+.07*settle,0,.16*kick,-.105*kick-.09*settle)
 const skull=chain(torso,pivot(0,0,2.25,-.19*ring(.027,22,5),-.06*kick,.085*kick))
 const joints=[chain(torso,bone(0)),chain(skull,bone(1))]
 for(const j of [-1,1]){
  const flick=ring(.028+.012*j,25,6)
  joints.push(chain(skull,chain(pivot(j*.61,.12,3.04,-.66*flick,.43*j*flick,.08*j*kick),bone(j<0?2:3))))
 }
 joints.push(chain(pivot(-.64,.1,.13,.22*kick,0,0,0,.12*kick,.16*bump(.015,.09,.10,.19)),bone(4)),bone(5))
 joints.push(chain(torso,chain(pivot(-.86,-.13,1.82,.38*kick,-.31*kick,.14*settle),bone(6))))
 const shake=ring(0,72,10)
 joints.push(chain(torso,chain(pivot(1.26,-.92,1.56,.27*shake,.24*ring(.01,52,9),.32*shake,-.12*kick,.22*kick+.086*shake,.065*shake),bone(7))))
 return {t,attack:swing(t,t),defend:new Float32Array(joints.flatMap(j=>Array.from(j))),drive,back}
}
function pair(clock,angle,cx,cy,s){
 const b=beat(clock),r=angle*Math.PI/180
 // Screen-space separation for the foreshortened player view. Preserve world depth.
 const clearance=openingView(angle)
 function unit(d,a,joints){
  return {x:cx+s*(d*Math.sin(r)+Math.sign(d)*.39*clearance),y:cy-s*d*Math.cos(r)*.4226,depth:d*Math.cos(r)*.9063,a,joints}
 }
 return {t:b.t,clearance,attacker:unit(-2.04+b.drive,angle,b.attack),defender:unit(2.04+b.back,angle+180,b.defend)}
}

function openingView(angle){
 const distance=Math.abs(((angle-45)%360+540)%360-180)
 const u=Math.max(0,1-distance/30)
 return u*u*(3-2*u)
}
