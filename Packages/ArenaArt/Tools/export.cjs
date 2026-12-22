// Run from the package root. Only the three checked-in study scripts are evaluated.
const fs=require('node:fs'),assert=require('node:assert/strict')
const source=['rig','swing','reaction'].map(f=>fs.readFileSync('Tools/Source/'+f+'.js','utf8')).join('\n')
const {beat,pose,pivot,period}=new Function(source+';return {beat,pose,pivot,period}')()
const rate=60, count=Math.round(period*rate),values=[]
for(let i=0;i<count;i++){
 const t=i/rate,b=beat(t)
 const a=pose(t,0,0,0,0,period),walk=pose(t,t*4*Math.PI,1)
 for(const p of [a,walk,b.attack,b.defend]){
  assert.equal(p.length,128);assert(p.every(Number.isFinite))
  for(let j=0;j<128;j+=16)assert.equal(p[j+15],1)
 }
 values.push(...a,...walk,...b.attack,...b.defend,b.drive,b.back,b.t,0)
}
assert.equal(values.length,516*count)
const data=Buffer.alloc(16+values.length*4)
;[1,rate,count,516].forEach((n,i)=>data.writeUInt32LE(n,i*4))
values.forEach((n,i)=>data.writeFloatLE(n,16+i*4))
fs.writeFileSync('Sources/ArenaArt/Assets/gerald/motion.bin',data)
console.log(count,'samples per clip')

// Each extra pose carries its own drive.
const finish=new Function(source+
 '\n'+fs.readFileSync(
 'Tools/Source/finish.js','utf8')+
 ';return finish')()
for(const name of ['thrust','hilt','down']){
 const bytes=Buffer.alloc(count*129*4)
 for(let i=0;i<count;i++){
  const row=finish(i,name)
  assert.equal(row.length,129)
  row.forEach((n,j)=>{
   assert(Number.isFinite(n))
   bytes.writeFloatLE(n,(i*129+j)*4)
  })
 }
 fs.writeFileSync(
  'Sources/ArenaArt/Assets/gerald/'+name+'.bin',
  bytes)
}
