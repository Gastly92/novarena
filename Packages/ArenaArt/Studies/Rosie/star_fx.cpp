// Falling Star preview. Work in camera-facing units with the moving
// star or the struck ward as origin. Composite in the same HDR pass.
#include <algorithm>
#include <cmath>
using namespace std;
namespace {
float sat(float x){ return clamp(x,0.f,1.f); }
float cubic(float x){x=sat(x);return x*x*(3-2*x);}
float hash2(int x,int y){
 unsigned n=unsigned(x)*15823u+unsigned(y)*1836311903u;
 n=(n^(n>>16))*2246822519u;
 return float((n^(n>>13))&65535)/65535;
}
float noise(float x,float y){
 int a=floorf(x),b=floorf(y);
 float u=cubic(x-a),v=cubic(y-b);
 return (1-v)*((1-u)*hash2(a,b)+u*hash2(a+1,b))+
          v*((1-u)*hash2(a,b+1)+u*hash2(a+1,b+1));
}
float detail(float x,float y){
 return noise(x,y)*.55f+noise(2.4f*y,-2.4f*x)*.28f+noise(5.8f*x,5.8f*y)*.17f;
}
float sq(float a){return a*a;}
float halo(float d,float w){return 1/(1+sq(d/w));}
}
extern "C" void stellar(int W,unsigned char*img,float X,float Y,float scale,int t){
 for(int j=W/5;j<4*W/5;j++)for(int i=max(0,int(X-4*scale));i<W;i++){
    float x=(i-X)/scale,y=(Y-j)/scale,r=sqrtf(x*x+y*y);
    auto dst=img+3*(j*W+i);
    float R=dst[0],G=dst[1],B=dst[2];
    auto light=[&](float a,float b,float c){R+=a;G+=b;B+=c;};
    auto flame=[&](float a,float h){
        a=sat(a);
        R+=a*(255*sat(h*3+.45f)-R);
        G+=a*(255*sat(1.26f*h)-G);
        B+=a*(22+215*sat((h-.57f)*2.4f)-B);
    };
    if(t<0){
        if(y< -1.8f||fabsf(x)>3.99f)continue;
        float u=.782f*x+.623f*y,v=.782f*y-.623f*x;
        float z=detail(3*u,1.3f*v-.23f*t)-.5f;
        float w=.55f-.10f*v+.82f*z;
        float d=fabsf(u+.08f*sin(4*v-.32f*t)*sat(v));
        float heat=w-d;
        float tail=cubic((v+.28f)*4);
        flame(tail*cubic(8*heat),.13f+heat*1.7f);
        float haze=tail*sat(1-.25f*v)*halo(heat,.14f);
        light(113*haze,36*haze,7*haze);
        float corona=halo(r,.73f)+tail*halo(u,.6f)*.51f;
        light(140*corona,47*corona,13*corona);
        // Concave five-point silhouette with a gold bevel and pale facets.
        float a=atan2f(x,y)+.033f*t+.51f;
        float b=fabsf(remainderf(a,1.256637f));
        float side=r*(cosf(b)+2.07f*sinf(b));
        flame(cubic((.95f-side)*44),.29f);
        flame(cubic((.84f-side)*46),.69f+.33f*sat(1-side)+.19f*sinf(5*a));
        float glint=halo(y,.016f)*halo(x,1.05f)+halo(r,.22f);
        light(178*glint,156*glint,119*glint);
    }else{
        // Expand a pointed flash through a crown of round, cel-shaded puffs.
        float rise=cubic(t/9.f), clear=cubic((t-13)/22.f);
        float scaleUp=.36f+.76f*rise-.15f*cubic((t-9)/6.f);
        float a=atan2f(x,y);
        float wave=1-expf(-.19f*t);
        float flash=expf(-.22f*t);
        auto ink=[&](float d,float red,float gold,float blue){
            float alpha=cubic(.5f+scale*d*.46f);
            R+=alpha*(red-R);G+=alpha*(gold-G);B+=alpha*(blue-B);
        };
        float ring=halo(r-2.14f*wave,.031f)*(1-cubic((t-6)/10.f));
        light(243*ring,144*ring,46*ring);
        if(t<36 && r<3.6f){
            float distance=-4, gloss=-4;
            for(int l=0;l<9;l++){
                float angle=l*.69813f+.13f+.08f*sin(5*l);
                float fade=cubic((t-12.f)/(12.f+8.f*hash2(l,3)));
                float orbit=scaleUp*(.89f+.15f*sin(13*l))+.57f*fade;
                float dx=x-orbit*sin(angle);
                float dy=y-orbit*cos(angle)-.022f*t-.65f*fade*hash2(l,8);
                float radius=scaleUp*(.70f+.14f*cos(17*l))*(1-fade);
                distance=max(distance,radius-sqrtf(dx*dx+dy*dy));
                gloss=max(gloss,radius*.73f-sqrtf(sq(dx+.075f)+sq(dy-.13f)));
            }
            distance=max(distance,scaleUp*(1-cubic((t-12)/12.f))-sqrtf(x*x+sq(y-.022f*t)));
            float dissolve=cubic((t-15)/16.f);
            distance-=.29f*dissolve*(.45f+detail(3*x,3*y-.18f*t));
            float k=1-clear;
            ink(distance,199,45,40);
            ink(distance-.065f*k,255,88,19);
            ink(min(distance-.1f*k,gloss),255,157,28);
            float spokes=1-fabsf(remainderf(a+.09f,.785398f))/.392699f;
            float spike=spokes*spokes*(1+.21f*cosf(3*a));
            float burst=(.96f+.76f*spike)*scaleUp*(1-cubic((t-10)/14.f));
            ink(burst-r,255,206,44);
            ink(.78f*burst-r,255,248,153);
            ink((.45f+spike)*scaleUp*(1-cubic((t-6)/11.f))-r,255,255,241);
        }
        float flare=flash*(halo(y,.019f)*halo(x,1.8f)+halo(r,1.4f));
        float glow=halo(r,1.74f)*(1-cubic((t-10)/41.f));
        light(197*flare+89*glow,135*flare+36*glow,70*flare+5*glow);
    }
    float fade=t<0 ? cubic((4.f-fabsf(x))*1.2f)*cubic((y+1.8f)*1.45f) : cubic((x+4)*.8f);
    dst[0]=min(255.f,dst[0]+fade*(R-dst[0]));
    dst[1]=min(255.f,dst[1]+fade*(G-dst[1]));
    dst[2]=min(255.f,dst[2]+fade*(B-dst[2]));
 }
}
