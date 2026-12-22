// Validate the packed resources without Xcode.
const assert = require('node:assert/strict')
const read = name => require('node:fs').readFileSync('Sources/ArenaArt/Assets/gerald/' + name)
const mesh = read('oak.bin')
const count = mesh.readUInt32LE()
assert.equal(count, 60350)
assert.equal(mesh.length, 1696144)
assert.equal(read('paint.rgba').length, 768 * 384 * 4)
const joints = new Set()
for (let i = 0; i < count; i++) joints.add(mesh[4 + 18*i + 13])
assert.deepEqual(joints, new Set([0,1,2,3,4,5,6,7]))
const offset = 4 + count * 18
assert.equal((mesh.length - offset) % 6, 0)
for (let i = offset; i < mesh.length; i += 2) assert(mesh.readUInt16LE(i) < count)
const data = read('motion.bin')
assert.deepEqual([0,4,8,12].map(i => data.readUInt32LE(i)), [1,60,132,516])
assert.equal(data.length, 16 + 132*516*4)
const value = (frame, field) => data.readFloatLE(16 + (frame*516 + field)*4)
for (let i = 0; i < 132; i++) {
  for (let j = 0; j < 516; j++) assert(Number.isFinite(value(i,j)))
  for (let j = 0; j < 512; j += 16) {
    assert.deepEqual([3,7,11,15].map(k => value(i,j+k)), [0,0,0,1])
  }
  const time = value(i,514)
  if (time > .398 && time < .78) assert((i-23)*64 < 4096)
}
// Bound the idle seam on every joint, including ears and head sway.
for (let field=0; field<128; field++) {
  const delta = i => value((i+1)%132,field)-value(i,field)
  const seam = delta(131)
  const peak = Math.max(...Array.from({length:131},(_,i)=>Math.abs(delta(i))))
  assert(Math.abs(seam)<=peak*1.02+1e-6, 'idle jump at '+field)
  assert(Math.abs(seam-delta(0))<=peak*.15+1e-6, 'idle velocity at '+field)
}
assert.equal(value(31,514), value(33,514))
assert(value(44,513) > 0 && value(110,513) === 0)
console.log('Gerald mesh, atlas, motion, contact hold and recovery passed')

// Validate each optional attack and fall.
for(const name of ['thrust','hilt','down']){
 const pack=read(name+'.bin')
 assert.equal(pack.length,132*129*4)
 const at=(i,k)=>pack.readFloatLE(
  (i*129+k)*4)
 for(let i=0;i<132;i++){
  for(let k=0;k<129;k++){
   assert(Number.isFinite(at(i,k)))
   if(k<128 && k%4===3){
    assert.equal(at(i,k),k%16===15?1:0)
   }
  }
 }
 if(name==='down'){
  for(let k=0;k<129;k++){
   assert.equal(at(90,k),at(131,k))
  }
  assert(at(90,14)<at(0,14)+.1)
  assert(at(90,5)<.85)
  continue
 }
 for(let k=0;k<128;k++){
  assert(at(131,k)===value(131,k))
 }
 // Contact in model space, including
 // the translation of the whole figure.
 const tip=name==='thrust'
  ?[-1.976,-.822,3.096]
  :[-1.16,-.69,1.15]
 // Keep the windups distinct even with the effects disabled.
 const high=k=>at(19,96+k)
 const height=high(2)*tip[0]
  +high(6)*tip[1]+high(10)*tip[2]
  +high(14)
 if(name==='hilt'){
  assert(height>3.8)
  // Both boots clear the ground at the top of the hop.
  for(const foot of [64,80]){
   assert(at(19,foot+14)>.6)
   assert.equal(at(31,foot+14),0)
  }
  assert.equal(at(19,128),0)
 }else{
  assert(height>.15 && height<.8)
  assert.equal(at(19,80+14),0)
  assert(at(19,128)<.05)
 }
 const hand=k=>at(31,96+k)
 const point=[0,1,2].map(k=>
  hand(k)*tip[0]+hand(k+4)*tip[1]
  +hand(k+8)*tip[2]+hand(k+12))
 assert(Math.abs(point[0])<.5)
 assert(point[1]-at(31,128)<-4)
 assert(point[2]>1 && point[2]<1.7)
 assert.equal(at(131,128),0)
}
console.log('Thrust, hilt and fall passed')
