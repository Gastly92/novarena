#include <algorithm>
#include <cmath>
#include <vector>
using namespace std;
// Offline orthographic preview for the exported arena triangles.
struct P {float x,y,z,r,g,b,X,Y,Z,heat;};
float grain(int x,int y,int z){
 unsigned a=x*34784971u+y*1274126177u+z*73856093u;
 a=(a^(a>>16))*2654435761u;
 return ((a^(a>>13))&65535)/65535.f-.5f;
}
extern "C" void draw(int w,int h,int n,P*p,unsigned short*f,unsigned char*img){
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
 float g=grain(int(X*178),int(Y*178),int(Z*178))*21+
         grain(int(X*78),int(Y*78),int(Z*78))*10;
 float r=mix(&P::r),l=mix(&P::g),b0=mix(&P::b);
 float H=mix(&P::heat);
 heat[j]=H;
 if(l>r*1.08 && b0>r*1.04 && Z<2.01){
   float A=atan2f(X,-Y)*.56;
   float q=abs(sinf((A+Z)*16)*sinf((A-Z)*16));
   float v=.71+.39*sqrtf(q);
   r*=v;l*=v;b0*=v;
   if(q<.12 && sinf(126*Z)>.45)g+=28;
 }
 if(H>.1)g+=7*sinf(193*Z+62*X+21*sinf(X*4)+18*sinf(Y*6));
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
  float v=1-.034f*occ*(1-min(1.f,heat[j]));
  float light=glow[j];
  float ambient[3]={81,32,7};
  for(int k=0;k<3;k++){
   float c=d[j]>-100?buf[j*3+k]*v:img[j*3+k];
   img[j*3+k]=clamp(c+light*ambient[k],0.f,255.f);
  }
 }
}
