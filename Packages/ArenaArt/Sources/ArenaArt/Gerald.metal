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
  float3 ember;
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
  o.ember=float3(0);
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
// Ring matrices are indexed independently of the eight base bones.
// Read expression controls once per vertex from the same frame.
vertex Surface spirit(uint i [[vertex_id]], device const uchar *bytes [[buffer(0)]],
                      device const half4x4 *poses [[buffer(1)]], constant Camera &camera [[buffer(2)]],
                      device const uchar *groups [[buffer(3)]], constant float &frame [[buffer(4)]]) {
  device const uchar *p=bytes+i*18;
  device const short *q=reinterpret_cast<device const short *>(p);
  device const char *n=reinterpret_cast<device const char *>(p+6);
  device const ushort *uv=reinterpret_cast<device const ushort *>(p+14);
  Surface o;
  o.restPoint=float3(q[0],q[1],q[2])/6000.f;
  float4x4 bone=float4x4(poses[groups[i]]);
  float4 controls=float4(poses[102][0]);
  int clip=int(controls.w);
  // The studies attack toward +X. Turn into the arena's -Y forward axis.
  float aim=(clip==2||clip==4||clip==5) ?
      smoothstep(0.f,16.f,frame)*(1.f-smoothstep(98.f,131.f,frame)) : 0.f;
  float a=-1.57079633f*aim;
  float2 dir=camera.direction.xy;
  float4 heading=float4(dir*cos(a)+float2(-dir.y,dir.x)*sin(a),camera.direction.zw);
  float3 pos=(bone*float4(o.restPoint,1)).xyz;
  o.position=projectPoint(yawPoint(pos,heading),camera);
  float3 normal=float3(n[0],n[1],n[2])/127.f;
  o.n=yawPoint((bone*float4(normal,0)).xyz,heading);
  o.tint=float4(p[9],p[10],p[11],p[12])/255.f;
  o.tex=float2(uv[0],uv[1])/65535.f;
  o.ember=float3(0);
  if (p[13]==1 && p[12]>0) {
    if (controls.x>.5f) o.tex.x+=.5f;
    else {
      float2 d=float2(min(abs(o.tex.x-.136f),abs(o.tex.x-.35f)),o.tex.y-.466f)/float2(.045f,.078f);
      float eye=exp(-dot(d,d)*dot(d,d));
      float gaze=controls.z>=2.f ? saturate(controls.z-2.f) : controls.z;
      o.tex+=eye*float2(.012f*gaze-.008f*controls.y,.026f*controls.y);
    }
  }
  if (p[13]==3) o.ember=float3(1.f,float2(poses[102][1].xy));
  else if (p[13]==2 || (i>=42230 && i<50862)) {
    float fade=clip==6 ? smoothstep(44.f,99.f,frame) : 0.f;
    o.tint.rgb=o.tint.rgb*(1.20f-.43f*fade)+float3(.14f,.055f,0);
  }
  return o;
}

float3 wisp(float3 rest,float2 mood) {
  float3 d=rest-float3(1.48454f,-.60f,2.658f);
  float x=d.x+.054f+.012f*mood.y;
  float y=d.z-.012f*mood.y;
  float hot=exp(-49.f*dot(d.xz,d.xz));
  float3 flame=float3(1,.35f+.49f*hot,.06f+.18f*hot);
  if(d.y>-.055f) return flame;
  float2 eye=float2(abs(x)-.059f,y-.01f)/float2(.024f,.026f-.020f*saturate(mood.x));
  float smile=abs(y+.046f-5.f*x*x-.075f*x);
  float ink=max(1.f-smoothstep(.65f,1.08f,length(eye)),
    (1.f-smoothstep(.005f,.011f,smile))*(1.f-smoothstep(.035f,.052f,abs(x))));
  return mix(flame,float3(.22f,.045f,.055f),ink);
}
fragment float4 ink(Surface in [[stage_in]], texture2d<float> atlas [[texture(0)]]) {
  constexpr sampler paint(coord::normalized,address::clamp_to_edge,filter::linear);
  if(in.ember.x>.5f) return float4(wisp(in.restPoint,in.ember.yz),1);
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

// Camera-facing seal, in model units.
// Keep its silhouette at every heading.
struct Seal {
  float4 position [[position]];
  float2 uv;
  float2 axis;
  float3 phase;
};

vertex Seal sigil(
  uint i [[vertex_id]],
  device const float4 *data [[buffer(0)]],
  constant Camera &cam [[buffer(2)]]
) {
  Seal s;
  float4 dir = cam.direction;
  float3 p = yawPoint(data[0].xyz,dir);
  s.position = projectPoint(p,cam);
  s.uv = float2(i & 1, i >> 1)*5.f-2.5f;
  // Double the reach of the light only.
  s.position.xy += 2.f*s.uv*cam.placement.zw;
  // Clear the shield even from behind.
  s.position.z = 0.01f;
  float3 blade = yawPoint(data[2].xyz,dir);
  float2 delta = float2(blade.x,
    .5f*blade.y+.8660254f*blade.z);
  s.axis = length(delta) > .0001f
    ? normalize(delta) : float2(1.f,0.f);
  s.phase = data[1].xyz;
  return s;
}

float halo(float r, float radius) {
  return 1.f-smoothstep(.035f,.14f,
    abs(r-radius));
}

// Tapered shafts with a hot core.
float shaft(float2 p, float reach,
            float width) {
  float d = dot(abs(p),1.f/float2(
    reach,width));
  return 1.f-smoothstep(.3f,1.f,d);
}

float sparks(float2 p, float t) {
  // A fan of ivory rays and rising stars.
  float light = shaft(p,.43f,2.1f);
  float2 wing = float2(abs(p.x),p.y);
  float2 ray = float2(.8f,.6f);
  float2 q = float2(dot(wing,ray),
    dot(wing,float2(-ray.y,ray.x)));
  light += shaft(q,2.25f,.22f);
  light += .6f*halo(length(p),.6f+t);
  for (int i=0; i<7; ++i) {
    float a = 2.4f*float(i);
    float d = .5f+t*1.35f+.16f*float(i%3);
    float2 star = p-d*float2(cos(a),sin(a));
    light += shaft(star,.11f,.31f)
      + shaft(star.yx,.09f,.2f);
  }
  return light;
}

float lance(float2 uv, float2 axis) {
  float2 across = float2(-axis.y,axis.x);
  float2 p = float2(dot(uv,axis),
    dot(uv,across));
  float beam = shaft(p,2.44f,.31f);
  for (int i=0; i<2; ++i) {
    float2 ring = p;
    ring.x = (ring.x+.85f-.68f*i)*2.7f;
    beam += halo(length(ring),.93f-.23f*i);
  }
  return beam;
}

float dawn(float2 p, float t) {
  float r = length(p);
  float a = atan2(p.y,p.x+.00001f);
  float spoke = cos(a*6.f+.78f);
  float rays = pow(abs(spoke),12.f);
  float edge = 1.f-smoothstep(.6f,2.4f,r);
  return rays*edge+halo(r,.55f+t*.93f);
}

fragment float4 radiance(
  Seal s [[stage_in]]
) {
  float f = s.phase.x;
  float charge = smoothstep(-23.f,0.f,f);
  float t = saturate(f/30.f);
  float fade = 1.f-smoothstep(.38f,1.f,t);
  float r = length(s.uv);
  float shine = .0f;
  if (f<0.f) {
    // Contract onto the blade or pommel.
    shine = halo(r,1.5f-1.2f*charge)*.9f
      + .6f*halo(r,.15f+.45f*charge);
  } else {
    float2 p = s.uv/(.82f+.18f*
      smoothstep(0.f,.26f,t));
    if (s.phase.y>.5f) {
      shine = sparks(p,t);
    } else if (s.phase.z>.5f) {
      shine = lance(p,s.axis);
    } else {
      shine = dawn(p,t);
      shine += .7f*halo(r,.25f+1.72f*t);
    }
  }
  float core = exp(-r*r*4.f);
  float glow = exp(-r*r*1.2f);
  float3 gold = float3(1.f,.49f,.055f);
  float3 ivory = float3(1.f,1.f,.82f);
  float3 rgb = mix(gold,ivory,
    saturate(shine*shine+core));
  float alpha = saturate(shine+glow*.58f);
  return float4(rgb,alpha*fade*charge);
}
