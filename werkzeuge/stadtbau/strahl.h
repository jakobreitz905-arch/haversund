// Strahlentest gegen Dreiecke (8 gleichzeitig, AVX2)
#pragma once
#include <immintrin.h>
#include "basis.h"
inline V3 vmin(V3 a,V3 b){return{min(a.x,b.x),min(a.y,b.y),min(a.z,b.z)};}inline V3 vmax(V3 a,V3 b){return{max(a.x,b.x),max(a.y,b.y),max(a.z,b.z)};}
struct Ray{V3 o,d;float tmin,tmax;};
struct Hit{float t=1e30f,u=0,v=0;uint32_t tri=~0u;};
struct alignas(32) Node8{float b[6][8];uint32_t c[8];};
struct alignas(32) Tri8{float v0[3][8],e1[3][8],e2[3][8];uint32_t id[8];};
struct Bvh{vector<V3> P;/* je 3 Ecken */vector<Node8> N;vector<Tri8> T;V3 lo,hi;
 struct B2{V3 lo,hi;int l,r,first,n;};
 vector<B2> b2;vector<uint32_t> idx;vector<V3> cen,blo,bhi;atomic<int> nn{0};
 static float area(V3 l,V3 h){V3 d=h-l;return d.x<0?0:d.x*d.y+d.y*d.z+d.z*d.x;}
 void split(int ni,int f,int n,int depth){B2&nd=b2[ni];V3 l(1e30f),h(-1e30f),cl(1e30f),ch(-1e30f);for(int i=f;i<f+n;i++){uint32_t t=idx[i];l=vmin(l,blo[t]);h=vmax(h,bhi[t]);cl=vmin(cl,cen[t]);ch=vmax(ch,cen[t]);}
  nd.lo=l;nd.hi=h;nd.first=f;nd.n=n;nd.l=nd.r=-1;if(n<=6)return;
  const int NB=16;float best=1e30f;int bax=-1,bsp=0;V3 ext=ch-cl;
  for(int ax=0;ax<3;ax++){if(ext[ax]<1e-7f)continue;V3 bl[NB],bh[NB];int bc[NB]={0};for(int i=0;i<NB;i++){bl[i]=V3(1e30f);bh[i]=V3(-1e30f);}float k=NB*0.9999f/ext[ax];
   for(int i=f;i<f+n;i++){uint32_t t=idx[i];int b=(int)((cen[t][ax]-cl[ax])*k);bc[b]++;bl[b]=vmin(bl[b],blo[t]);bh[b]=vmax(bh[b],bhi[t]);}
   float ra[NB];int rc[NB];V3 a(1e30f),c(-1e30f);int cc=0;for(int i=NB-1;i>0;i--){a=vmin(a,bl[i]);c=vmax(c,bh[i]);cc+=bc[i];ra[i]=area(a,c);rc[i]=cc;}
   a=V3(1e30f);c=V3(-1e30f);cc=0;for(int i=0;i<NB-1;i++){a=vmin(a,bl[i]);c=vmax(c,bh[i]);cc+=bc[i];if(!cc||!rc[i+1])continue;float cost=area(a,c)*cc+ra[i+1]*rc[i+1];if(cost<best){best=cost;bax=ax;bsp=i;}}}
  int m;if(bax<0){m=f+n/2;}else{float k=NB*0.9999f/ext[bax];auto it=partition(idx.begin()+f,idx.begin()+f+n,[&](uint32_t t){return (int)((cen[t][bax]-cl[bax])*k)<=bsp;});m=it-idx.begin();if(m==f||m==f+n)m=f+n/2;}
  int c0=nn.fetch_add(2);nd.l=c0;nd.r=c0+1;nd.n=0;
  if(depth<4&&n>20000){thread th([&,c0,f,m,depth]{split(c0,f,m-f,depth+1);});split(c0+1,m,f+n-m,depth+1);th.join();}else{split(c0,f,m-f,depth+1);split(c0+1,m,f+n-m,depth+1);}}
 uint32_t leaf(const B2&n){uint32_t first=T.size();int k=0;while(k<n.n){Tri8 t;for(int i=0;i<8;i++){if(k<n.n){uint32_t id=idx[n.first+k];V3 a=P[id*3],b=P[id*3+1]-a,c=P[id*3+2]-a;for(int q=0;q<3;q++){t.v0[q][i]=a[q];t.e1[q][i]=b[q];t.e2[q][i]=c[q];}t.id[i]=id;k++;}else{for(int q=0;q<3;q++)t.v0[q][i]=t.e1[q][i]=t.e2[q][i]=0;t.id[i]=~0u;}}T.push_back(t);}
  uint32_t cnt=T.size()-first;return 0x80000000u|(first<<3)|min(7u,cnt);}
 uint32_t collapse(int ni){int ch[8];int n=1;ch[0]=ni;while(n<8){int b=-1;float ba=-1;for(int i=0;i<n;i++)if(b2[ch[i]].l>=0){float a=area(b2[ch[i]].lo,b2[ch[i]].hi);if(a>ba){ba=a;b=i;}}if(b<0)break;int c=ch[b];ch[b]=b2[c].l;ch[n++]=b2[c].r;}
  uint32_t me=N.size();N.emplace_back();for(int i=0;i<8;i++){Node8&nd=N[me];if(i<n){B2&c=b2[ch[i]];nd.b[0][i]=c.lo.x;nd.b[1][i]=c.lo.y;nd.b[2][i]=c.lo.z;nd.b[3][i]=c.hi.x;nd.b[4][i]=c.hi.y;nd.b[5][i]=c.hi.z;}else{for(int q=0;q<3;q++){nd.b[q][i]=1e30f;nd.b[q+3][i]=-1e30f;}nd.c[i]=0xFFFFFFFFu;}}
  for(int i=0;i<n;i++){uint32_t c=b2[ch[i]].l>=0?collapse(ch[i]):leaf(b2[ch[i]]);N[me].c[i]=c;}return me;}
 void build(){size_t n=P.size()/3;idx.resize(n);cen.resize(n);blo.resize(n);bhi.resize(n);for(size_t i=0;i<n;i++){V3 a=P[i*3],b=P[i*3+1],c=P[i*3+2];idx[i]=i;blo[i]=vmin(a,vmin(b,c));bhi[i]=vmax(a,vmax(b,c));cen[i]=(blo[i]+bhi[i])*.5f;}
  b2.resize(2*n+4);nn=1;split(0,0,n,0);N.reserve(n/3);T.reserve(n/3);collapse(0);lo=b2[0].lo;hi=b2[0].hi;b2=vector<B2>();cen=blo=bhi=vector<V3>();idx=vector<uint32_t>();}
 template<bool ANY>bool trace(const Ray&r,Hit&h)const{
  V3 id(1.f/(fabsf(r.d.x)>1e-12f?r.d.x:1e-12f),1.f/(fabsf(r.d.y)>1e-12f?r.d.y:1e-12f),1.f/(fabsf(r.d.z)>1e-12f?r.d.z:1e-12f));
  __m256 ox=_mm256_set1_ps(r.o.x),oy=_mm256_set1_ps(r.o.y),oz=_mm256_set1_ps(r.o.z),ix=_mm256_set1_ps(id.x),iy=_mm256_set1_ps(id.y),iz=_mm256_set1_ps(id.z);
  __m256 dx=_mm256_set1_ps(r.d.x),dy=_mm256_set1_ps(r.d.y),dz=_mm256_set1_ps(r.d.z),tmn=_mm256_set1_ps(r.tmin);
  int nx=id.x>=0?0:3,ny=id.y>=0?1:4,nz=id.z>=0?2:5,fx=nx?0:3,fy=ny==1?4:1,fz=nz==2?5:2;
  float tb=r.tmax;struct E{uint32_t c;float t;}st[160];int sp=0;st[sp++]={0,r.tmin};bool found=false;
  while(sp){E e=st[--sp];if(e.t>tb)continue;
   if(e.c&0x80000000u){uint32_t f=(e.c&0x7FFFFFFFu)>>3,cnt=e.c&7;for(uint32_t q=0;q<cnt;q++){const Tri8&t=T[f+q];
     __m256 e1x=_mm256_load_ps(t.e1[0]),e1y=_mm256_load_ps(t.e1[1]),e1z=_mm256_load_ps(t.e1[2]),e2x=_mm256_load_ps(t.e2[0]),e2y=_mm256_load_ps(t.e2[1]),e2z=_mm256_load_ps(t.e2[2]);
     __m256 px=_mm256_fmsub_ps(dy,e2z,_mm256_mul_ps(dz,e2y)),py=_mm256_fmsub_ps(dz,e2x,_mm256_mul_ps(dx,e2z)),pz=_mm256_fmsub_ps(dx,e2y,_mm256_mul_ps(dy,e2x));
     __m256 det=_mm256_fmadd_ps(e1x,px,_mm256_fmadd_ps(e1y,py,_mm256_mul_ps(e1z,pz)));__m256 inv=_mm256_div_ps(_mm256_set1_ps(1),det);
     __m256 tx=_mm256_sub_ps(ox,_mm256_load_ps(t.v0[0])),ty=_mm256_sub_ps(oy,_mm256_load_ps(t.v0[1])),tz=_mm256_sub_ps(oz,_mm256_load_ps(t.v0[2]));
     __m256 u=_mm256_mul_ps(inv,_mm256_fmadd_ps(tx,px,_mm256_fmadd_ps(ty,py,_mm256_mul_ps(tz,pz))));
     __m256 qx=_mm256_fmsub_ps(ty,e1z,_mm256_mul_ps(tz,e1y)),qy=_mm256_fmsub_ps(tz,e1x,_mm256_mul_ps(tx,e1z)),qz=_mm256_fmsub_ps(tx,e1y,_mm256_mul_ps(ty,e1x));
     __m256 v=_mm256_mul_ps(inv,_mm256_fmadd_ps(dx,qx,_mm256_fmadd_ps(dy,qy,_mm256_mul_ps(dz,qz))));
     __m256 tt=_mm256_mul_ps(inv,_mm256_fmadd_ps(e2x,qx,_mm256_fmadd_ps(e2y,qy,_mm256_mul_ps(e2z,qz))));
     __m256 zero=_mm256_setzero_ps();__m256 m=_mm256_and_ps(_mm256_cmp_ps(u,zero,_CMP_GE_OQ),_mm256_and_ps(_mm256_cmp_ps(v,zero,_CMP_GE_OQ),_mm256_cmp_ps(_mm256_add_ps(u,v),_mm256_set1_ps(1),_CMP_LE_OQ)));
     m=_mm256_and_ps(m,_mm256_and_ps(_mm256_cmp_ps(tt,tmn,_CMP_GT_OQ),_mm256_cmp_ps(tt,_mm256_set1_ps(tb),_CMP_LT_OQ)));m=_mm256_and_ps(m,_mm256_cmp_ps(det,zero,_CMP_NEQ_OQ));
     int mk=_mm256_movemask_ps(m);if(!mk)continue;alignas(32)float ta[8],ua[8],va[8];_mm256_store_ps(ta,tt);_mm256_store_ps(ua,u);_mm256_store_ps(va,v);
     while(mk){int i=__builtin_ctz(mk);mk&=mk-1;uint32_t id8=t.id[i];if(id8==~0u)continue;if(ANY)return true;if(ta[i]<tb){tb=ta[i];h.t=ta[i];h.u=ua[i];h.v=va[i];h.tri=id8;found=true;}}}
    continue;}
   const Node8&n=N[e.c];
   __m256 t0=_mm256_max_ps(_mm256_max_ps(_mm256_mul_ps(_mm256_sub_ps(_mm256_load_ps(n.b[nx]),ox),ix),_mm256_mul_ps(_mm256_sub_ps(_mm256_load_ps(n.b[ny]),oy),iy)),_mm256_max_ps(_mm256_mul_ps(_mm256_sub_ps(_mm256_load_ps(n.b[nz]),oz),iz),tmn));
   __m256 t1=_mm256_min_ps(_mm256_min_ps(_mm256_mul_ps(_mm256_sub_ps(_mm256_load_ps(n.b[fx]),ox),ix),_mm256_mul_ps(_mm256_sub_ps(_mm256_load_ps(n.b[fy]),oy),iy)),_mm256_min_ps(_mm256_mul_ps(_mm256_sub_ps(_mm256_load_ps(n.b[fz]),oz),iz),_mm256_set1_ps(tb)));
   int mk=_mm256_movemask_ps(_mm256_cmp_ps(t0,_mm256_mul_ps(t1,_mm256_set1_ps(1.0000004f)),_CMP_LE_OQ));if(!mk)continue;alignas(32)float tn[8];_mm256_store_ps(tn,t0);
   int base=sp;while(mk){int i=__builtin_ctz(mk);mk&=mk-1;E x={n.c[i],tn[i]};if(x.c==0xFFFFFFFFu)continue;int j=sp++;while(j>base&&st[j-1].t<x.t){st[j]=st[j-1];j--;}st[j]=x;}}
  return found;}
};
