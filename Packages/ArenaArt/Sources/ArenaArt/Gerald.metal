#include <metal_stdlib>
using namespace metal;

struct Camera {
  float4 placement; // centre in NDC, clip units per model unit
  float4 direction; // cosine, sine, depth offset, reserved
};
struct Surface {
  float4 position [[position]];
  float3 n;
  float3 restPoint;
  float2 tex;
  float4 tint;
};
float3 yawPoint(float3 p, float4 r) {
  return float3(p.x*r.x-p.y*r.y,p.x*r.y+p.y*r.x,p.z);
}
float4 projectPoint(float3 p, constant Camera &camera) {
  float2 xy=float2(p.x,0.5*p.y+0.8660254*p.z);
  float depth=0.8660254*p.y-0.5*p.z+camera.direction.z;
  return float4(camera.placement.xy+xy*camera.placement.zw,0.5+depth/24.0,1.0);
}
vertex Surface knight(uint i [[vertex_id]], device const uchar *bytes [[buffer(0)]],
                      constant float4x4 *bones [[buffer(1)]], constant Camera &camera [[buffer(2)]]) {
  device const uchar *p=bytes+i*18;
  device const short *q=reinterpret_cast<device const short *>(p);
  Surface o;
  o.restPoint=float3(q[0],q[1],q[2])/6000.0;
  float4x4 bone=bones[p[13]];
  float3 pos=(bone*float4(o.restPoint,1.0)).xyz;
  o.position=projectPoint(yawPoint(pos,camera.direction),camera);
  device const char *n=reinterpret_cast<device const char *>(p+6);
  float3 normal=float3(n[0],n[1],n[2])/127.0;
  o.n=yawPoint((bone*float4(normal,0.0)).xyz,camera.direction);
  o.tint=float4(p[9],p[10],p[11],p[12])/255.0;
  device const ushort *uv=reinterpret_cast<device const ushort *>(p+14);
  o.tex=float2(uv[0],uv[1])/65535.0;
  return o;
}
fragment float4 ink(Surface in [[stage_in]], texture2d<float> atlas [[texture(0)]]) {
  constexpr sampler paint(coord::normalized,address::clamp_to_edge,filter::linear);
  float3 n=normalize(in.n);
  float light=dot(n,normalize(float3(-.52,-.7,1.)));
  float rim=max(0.f,dot(n,normalize(float3(.55,.75,.72))));
  float edge=smoothstep(0.f,.31f,abs(dot(n,float3(0.,-.8660254,.5))));
  float grain=fract(sin(dot(floor(in.restPoint*92.),float3(1.32,9.71,4.43)))*4375.);
  float3 rgb=(in.tint.rgb*(.82+.31*light+.07*(grain-.5))+.095*rim*rim*rim)*(.56+.44*edge);
  float shine=pow(max(0.f,dot(n,normalize(float3(-.29,-.72,.63)))),18.f);
  if(in.tint.r>=.78 && in.tint.g>=.50)rgb+=shine*float3(.41,.41,.34);
  float4 art=atlas.sample(paint,in.tex);
  return float4(mix(rgb,art.rgb*(.76+.24*edge),art.a*in.tint.a),1.);
}
struct Glow { float4 position [[position]]; float4 color; };
vertex Glow trail(uint i [[vertex_id]],device const float4 *points [[buffer(0)]],
                  constant Camera &camera [[buffer(2)]]) {
  Glow o;
  o.position=projectPoint(yawPoint(points[2*i].xyz,camera.direction),camera);
  o.color=points[2*i+1];
  return o;
}
fragment float4 shine(Glow in [[stage_in]]) { return in.color; }
