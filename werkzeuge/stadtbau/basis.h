// Haversund-Stadtbau: Mathematik, Zufall, Rauschen
#pragma once
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <algorithm>
#include <chrono>
#include <functional>
#include <map>
#include <string>
#include <thread>
#include <atomic>
#include <vector>
#include <mutex>
#include <array>
using namespace std;
static const float PI=3.14159265f;
struct V2{float x=0,y=0;V2(){}V2(float a,float b):x(a),y(b){}};
inline V2 operator+(V2 a,V2 b){return{a.x+b.x,a.y+b.y};}inline V2 operator-(V2 a,V2 b){return{a.x-b.x,a.y-b.y};}inline V2 operator*(V2 a,float s){return{a.x*s,a.y*s};}
inline float dot(V2 a,V2 b){return a.x*b.x+a.y*b.y;}inline float len(V2 a){return sqrtf(dot(a,a));}inline V2 norm(V2 a){float l=len(a);return l>0?a*(1/l):a;}inline V2 perp(V2 a){return{-a.y,a.x};}inline float kreuz(V2 a,V2 b){return a.x*b.y-a.y*b.x;}
struct V3{float x=0,y=0,z=0;V3(){}explicit V3(float a):x(a),y(a),z(a){}V3(float a,float b,float c):x(a),y(b),z(c){}float&operator[](int i){return(&x)[i];}float operator[](int i)const{return(&x)[i];}};
inline V3 operator+(V3 a,V3 b){return{a.x+b.x,a.y+b.y,a.z+b.z};}inline V3 operator-(V3 a,V3 b){return{a.x-b.x,a.y-b.y,a.z-b.z};}inline V3 operator*(V3 a,float s){return{a.x*s,a.y*s,a.z*s};}inline V3 operator*(V3 a,V3 b){return{a.x*b.x,a.y*b.y,a.z*b.z};}inline V3 operator-(V3 a){return{-a.x,-a.y,-a.z};}inline V3&operator+=(V3&a,V3 b){a=a+b;return a;}
inline float dot(V3 a,V3 b){return a.x*b.x+a.y*b.y+a.z*b.z;}inline V3 cross(V3 a,V3 b){return{a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x};}inline float len(V3 a){return sqrtf(dot(a,a));}inline V3 norm(V3 a){float l=len(a);return l>1e-12f?a*(1/l):V3(0,1,0);}
// Tangente senkrecht zur Normale n machen; liegen beide parallel, irgendeine senkrechte Richtung nehmen (sonst teilt der Schattierer durch null)
inline V3 senkrecht(V3 t,V3 n){V3 q=t-n*dot(t,n);if(!(len(q)>1e-3f)){V3 e=fabsf(n.x)<.8f?V3(1,0,0):V3(0,0,1);q=e-n*dot(e,n);}return norm(q);}
inline float clampf(float x,float a,float b){return x<a?a:(x>b?b:x);}inline float mixf(float a,float b,float t){return a+(b-a)*t;}inline V3 mix(V3 a,V3 b,float t){return a+(b-a)*t;}inline V2 mix(V2 a,V2 b,float t){return a+(b-a)*t;}
inline float smooth(float a,float b,float x){float t=clampf((x-a)/(b-a),0,1);return t*t*(3-2*t);}
inline float fractf(float x){return x-floorf(x);}
struct Rng{uint64_t s;Rng(uint64_t a=1):s(a*0x9E3779B97F4A7C15ull+0x1234567){for(int i=0;i<4;i++)u();}uint32_t u(){s^=s<<13;s^=s>>7;s^=s<<17;return uint32_t((s*0x2545F4914F6CDD1Dull)>>32);}float f(){return u()*(1.f/4294967296.f);}float r(float a,float b){return a+(b-a)*f();}int i(int n){return int(f()*n);}bool w(float p){return f()<p;}template<class T>const T&aus(const vector<T>&v){return v[min((int)v.size()-1,i(v.size()))];}};
inline uint32_t hash2(int x,int y){uint32_t h=x*374761393u+y*668265263u;h=(h^(h>>13))*1274126177u;return h^(h>>16);}
inline float rausch(float x,float y){int xi=floorf(x),yi=floorf(y);float fx=x-xi,fy=y-yi;fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy);auto h=[](int a,int b){return hash2(a,b)*(1.f/4294967296.f);};return mixf(mixf(h(xi,yi),h(xi+1,yi),fx),mixf(h(xi,yi+1),h(xi+1,yi+1),fx),fy);}
inline float fbm(float x,float y,int o=4){float s=0,a=.5f,n=0;for(int i=0;i<o;i++){s+=a*rausch(x,y);n+=a;a*=.5f;x=x*2.03f+17.1f;y=y*2.03f+9.7f;}return s/n;}
struct Xf{V3 o,x,y,z;Xf():o(0),x(1,0,0),y(0,1,0),z(0,0,1){}Xf(V3 a,V3 b,V3 c,V3 d):o(a),x(b),y(c),z(d){}V3 v(V3 a)const{return x*a.x+y*a.y+z*a.z;}V3 v(float a,float b,float c)const{return v(V3(a,b,c));}V3 p(V3 a)const{return o+v(a);}V3 p(float a,float b,float c)const{return p(V3(a,b,c));}
 Xf at(float a,float b,float c)const{Xf r=*this;r.o=p(a,b,c);return r;}Xf roty(float a)const{float c=cosf(a),s=sinf(a);Xf r=*this;r.x=x*c-z*s;r.z=x*s+z*c;return r;}Xf rotx(float a)const{float c=cosf(a),s=sinf(a);Xf r=*this;r.y=y*c+z*s;r.z=z*c-y*s;return r;}Xf rotz(float a)const{float c=cosf(a),s=sinf(a);Xf r=*this;r.x=x*c+y*s;r.y=y*c-x*s;return r;}Xf sk(float s)const{Xf r=*this;r.x=x*s;r.y=y*s;r.z=z*s;return r;}};
inline void uhr(const char*n){static auto t=chrono::steady_clock::now();auto q=chrono::steady_clock::now();printf("[%6.2fs] %s\n",chrono::duration<float>(q-t).count(),n);t=q;fflush(stdout);}
template<class F>void parallel(int n,int block,F f){atomic<int> k{0};vector<thread> T;int c=max(1u,thread::hardware_concurrency());for(int i=0;i<c;i++)T.emplace_back([&]{for(;;){int a=k.fetch_add(block);if(a>=n)return;for(int j=a;j<min(n,a+block);j++)f(j);}});for(auto&t:T)t.join();}
