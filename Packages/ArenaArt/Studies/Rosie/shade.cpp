#include <algorithm>
#include <cmath>
#include <vector>
using namespace std;
// Offline orthographic preview for the exported arena triangles.
struct P {float x,y,z,r,g,b,X,Y,Z,heat,U,V,alpha,edge,quilt;};
float grain(int x,int y,int z){
 unsigned a=x*34784971u+y*1274126177u+z*73856093u;
 a=(a^(a>>16))*2654435761u;
 return ((a^(a>>13))&65535)/65535.f-.5f;
}
extern "C" void draw(int w,int h,int n,P*p,unsigned short*f,unsigned char*img,const unsigned char*atlas){
 vector<float>d(w*h,-999),heat(w*h),buf(w*h*3);
 for(int i=0;i<n;i++,f+=3){
 auto a=p[f[0]],b=p[f[1]],c=p[f[2]];
 float bx=b.x-a.x,by=b.y-a.y,cx=c.x-a.x,cy=c.y-a.y,det=bx*cy-by*cx;
 if(abs(det)<1e-6)continue;
 for(int y=max(0,(int)min({a.y,b.y,c.y}));y<=min(h-1,(int)max({a.y,b.y,c.y}));y++)
 for(int x=max(0,(int)min({a.x,b.x,c.x}));x<=min(w-1,(int)max({a.x,b.x,c.x}));x++){
 float s=((x-a.x)*cy-(y-a.y)*cx)/det,t=(bx*(y-a.y)-by*(x-a.x))/det,u=1-s-t;
 if(min({s,t,u})<-.00001)continue;
 float z=a.z*u+b.z*s+c.z*t;int j=y*w+x;
 if(z<d[j])continue;
 d[j]=z;
 auto mix=[&](float P::*q){return a.*q*u+b.*q*s+c.*q*t;};
 float X=mix(&P::X),Y=mix(&P::Y),Z=mix(&P::Z);
 float g=grain(int(X*178),int(Y*178),int(Z*178))*23+
         grain(int(X*78),int(Y*78),int(Z*78))*14;
 float r=mix(&P::r),l=mix(&P::g),b0=mix(&P::b);
 float H=mix(&P::heat);
 heat[j]=H;
 float A=mix(&P::alpha);
 if(A>0){
    float tx=clamp(768*mix(&P::U)-.5f,0.f,766.999f);
    float ty=clamp(384*mix(&P::V)-.5f,0.f,382.999f);
    float drive=clamp(mix(&P::quilt)-2.f,0.f,1.f);
    // Closed-eye flinch. Invert the painted smile around its midline.
    if(mix(&P::quilt)>4.5f && tx>520 && tx<636 && ty>239 && ty<285)ty=524-ty;
    if(drive>0 && tx<384){
       float x=fabsf(tx-193.5f);
       float brow=clamp((151-ty)/12,0.f,1.f)*clamp((ty-73)/15,0.f,1.f);
       ty-=drive*brow*clamp(12-.20f*(x-56),-7.f,13.f);
       // Flatten the painted smile into a focused, slightly upturned mouth.
       if(ty>229 && x<45)ty+=drive*(11-.0067f*x*x)*clamp((ty-229)/18,0.f,1.f);
    }
    int ix=int(tx),iy=int(ty);
    const auto* pixel=atlas+4*(ix+768*iy);
    float fx=tx-ix,fy=ty-iy;
    auto sample=[&](int channel){
        auto q=pixel+channel;
        return (1-fy)*((1-fx)*q[0]+fx*q[4])+fy*((1-fx)*q[3072]+fx*q[3076]);
    };
    A*=sample(3)/255;
    // Move the iris inside the painted lid without moving the face UVs.
    float gaze=mix(&P::quilt);
    if(gaze>=2){ gaze=drive; }
    float eye[3]={sample(0),sample(1),sample(2)};
    if(gaze>0 && ty>151 && ty<218 && tx<330){
       bool left=tx<190;
       float x=left ? 387-tx : tx;
       const float inner[]={278,268,262,257,253,250,248,246,244,242,241,240,239,238,238,238,238,238};
       int row=int((ty-150)/4);
       float f=(ty-150)/4-row;
       float edge=inner[row]*(1-f)+inner[row+1]*f;
       float mask=clamp((x-edge)/2,0.f,1.f)*clamp((324-x)/2,0.f,1.f);
       float top=153.f+.012f*(x-289)*(x-289);
       mask*=clamp((ty-top)/2,0.f,1.f);
       float dx=x-269,dy=ty-179;
       float sx=dx+(left?7:-24)*gaze,sy=dy-3*gaze;
       float old=hypotf(dx,dy),dist=hypotf(sx,sy);
       auto channel=[&](float x,float y,int k){
          int a=int(x),b=int(y);
          float u=x-a,v=y-b;
          auto q=atlas+4*(a+768*b)+k;
          return (1-v)*((1-u)*q[0]+u*q[4])+v*((1-u)*q[3072]+u*q[3076]);
       };
       float active=mask*clamp(7*gaze,0.f,1.f);
       for(int k=0;k<3;k++){
          float base=eye[k];
          float light=clamp((ty-155)/55,0.f,1.f);
          float gold=(k==0?249.f:k==1?145+69*light:26+61*light)+grain(int(x),int(ty),3)*10;
          float reveal=clamp((36-old)/4,0.f,1.f);
          float iris=channel(269+sx,179+sy,k);
          if(sx<0 && (sy<0 || sx<-22)) {
             float repair=clamp((-sx-5)/6,0.f,1.f)*clamp((4-sy)/6,0.f,1.f);
             iris+=repair*(channel(269-sx,179+sy,k)-iris);
          }
          float c=base+(gold-base)*reveal;
          c+=clamp((31.8f-dist)/1.7f,0.f,1.f)*(iris-c);
          eye[k]+=active*(c-base);
       }
    }
    float value=A*mix(&P::edge);
    r=r*(1-A)+value*eye[0];
    l=l*(1-A)+value*eye[1];
    b0=b0*(1-A)+value*eye[2];
    g*=1-.58f*A;
 }
 if(mix(&P::quilt)>.5f && l>r*1.08 && b0>r*1.04 && Z<2.23){
   float A=atan2f(X,-Y)*.56;
   float q=abs(sinf((A+Z)*16)*sinf((A-Z)*16));
   float v=.58+.55*sqrtf(q);
   r*=v;l*=v;b0*=v;
   if(q<.12 && sinf(126*Z)>.45)g+=28;
 }
 if(H>.1)g+=7*sinf(193*Z+62*X+21*sinf(X*4)+18*sinf(Y*6));
 // Bob's face lives on the curved surface of the ember in rest space.
 // U controls the eyelids and V turns his gaze toward Rosie.
 if(mix(&P::quilt)<-.5f){
   float dx=X-1.48454f,dy=Y+.6f,dz=Z-2.658f;
   float blink=mix(&P::U),look=mix(&P::V);
   float angle=atan2f(dx,-dy)+.38f+.054f*look;
   float x=.5f*(.151f*angle+dx+.054f+.012f*look),y=dz-.012f*look-x*.14f*look;
   float core=expf(-49*(dx*dx+dz*dz));
   r=255;l=86+115*core+max(0.f,dz)*116;b0=12+38*core;
   g*=.32f;
   float charge=clamp(H-1.79f,0.f,1.f);
   l+=38*charge;b0+=48*charge;
   H=heat[j]=.72f+1.2f*charge;
   if(fabsf(angle)<1.22f && dy<-.054f && fabsf(y)<.107f){
     // Echo Rosie's amber eyes and crooked smile with a few marks.
     float shock=clamp(-mix(&P::quilt)-1.f,0.f,1.f);
     float s=x<0?-1.f:1.f;
     float ex=(fabsf(x)-.059f)/(.023f+.0015f*shock+.002f*blink);
     float ey=y-.009f-.008f*shock;
     float h=(.026f+.005f*shock)*(1-blink)+.0055f*blink;
     float arch=blink*(.009f-.013f*ex*ex);
     float v=(ey-arch)/h;
     float lid=.56f+.52f*shock+.5f*blink+.17f*look+.14f*ex;
     // The right corner lifts first. The grin broadens on the catch.
     float joy=blink+.5f*look;
     float u=(x-.003f*(1-shock))/(.039f+.005f*joy-.023f*shock);
     float arc=(.011f*u+.010f*u*u)*(1-shock);
     float lip=(y+.042f+.006f*shock-arc)/(.0125f+.008f*joy+.008f*shock);
     float fullness=1.f-u*u;
     float opening=fullness*(1-shock)+sqrtf(max(0.f,fullness))*shock;
     if(ex*ex+v*v<1 && v<lid){
       r=50;l=16;b0=25;g=0;heat[j]=0;
       if(blink<.45f){
         float amber=clamp(-v-.13f,0.f,1.f);
         r+=149*amber;l+=76*amber;
         if(hypotf(ex*s+.26f,v-.19f)<.24f){ r=255;l=246;b0=195; }
       }
     }else if(fullness>0 && fabsf(lip)<opening){
       r=67;l=16;b0=25;g=0;heat[j]=0;
       if(lip<-.29f-.92f*(u+.14f)*(u+.14f)-.85f*shock){
         r=255;l=102;b0=66;
       }
     }else if(hypotf(fabsf(x)-.078f,y+.025f)<.006f ||
              hypotf(fabsf(x)-.093f,y+.017f)<.004f){
       r=255;l=247;b0=156;g=0;
     }
   }
 }
 buf[3*j]=r+g;buf[3*j+1]=l+g;buf[3*j+2]=b0+g;
 }
 }
 // Local occlusion across overlapping painted layers.
 vector<float> glow(w*h),tmp(w*h);
 for(int j=0;j<w*h;j++)glow[j]=heat[j]*(.18f+buf[j*3+1]/225);
 for(int pass=0;pass<3;pass++){
  int m=max(1,w/43);
  for(int j=0;j<w*h;j+=w){
   float sum=0;
   for(int i=-m;i<w;i++){
    if(i+m<w)sum+=glow[j+i+m];
    if(i>m)sum-=glow[j+i-m-1];
    if(i>=0)tmp[j+i]=sum/(2*m+1);
   }
  }
  for(int x=0;x<w;x++){
   float sum=0;
   for(int y=-m;y<h;y++){
    if(y+m<h)sum+=tmp[x+(y+m)*w];
    if(y>m)sum-=tmp[x+(y-m-1)*w];
    if(y>=0)glow[x+y*w]=sum/(2*m+1);
   }
  }
 }
 for(int y=0;y<h;y++)for(int x=0;x<w;x++){
  int j=x+w*y;
  float occ=0;
  if(d[j]>-100){
   for(int r:{w/280,w/100,w/40})for(int off:{-r,r,-r*w,r*w,-r*w-r,r*w+r,-r*w+r,r*w-r}){
    int k=j+off;
    if(k>=0&&k<w*h&&d[k]>d[j]+r*6.f/w)occ+=1;
   }
  }
  float v=1-.026f*occ*(1-min(1.f,heat[j]));
  float light=glow[j];
  float ambient[3]={68,23,5};
  for(int k=0;k<3;k++){
   float c=d[j]>-100?buf[j*3+k]*v:img[j*3+k];
   img[j*3+k]=clamp(c+light*ambient[k],0.f,255.f);
  }
 }
}
