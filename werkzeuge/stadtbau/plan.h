// Stadtplan von Haversund: Koordinaten in Metern, x = Osten, z = Sueden, Meer im Sueden
#pragma once
#include "haus.h"
#include "clipper2/clipper.h"
namespace C2=Clipper2Lib;using C2::PathD;using C2::PathsD;using C2::PointD;
static const int DEZ=3;
inline PathsD ver(const PathsD&a,const PathsD&b={}){return C2::Union(a,b,C2::FillRule::NonZero,DEZ);}
inline PathsD diff(const PathsD&a,const PathsD&b){return C2::Difference(a,b,C2::FillRule::NonZero,DEZ);}
inline PathsD schnitt(const PathsD&a,const PathsD&b){return C2::Intersect(a,b,C2::FillRule::NonZero,DEZ);}
inline PathsD weiten(const PathsD&a,float d,bool rund=true){return C2::InflatePaths(a,d,rund?C2::JoinType::Round:C2::JoinType::Miter,C2::EndType::Polygon,2.0,DEZ,.01);}
inline PathsD linie(const vector<V2>&p,float halb,bool rund=true){PathD q;for(auto&v:p)q.push_back(PointD(v.x,v.y));return C2::InflatePaths(PathsD{q},halb,C2::JoinType::Round,rund?C2::EndType::Round:C2::EndType::Butt,2.0,DEZ,.01);}
inline PathD recht(float x0,float z0,float x1,float z1){return PathD{PointD(x0,z0),PointD(x1,z0),PointD(x1,z1),PointD(x0,z1)};}
inline PathD vieleck(const vector<V2>&p){PathD q;for(auto&v:p)q.push_back(PointD(v.x,v.y));if(C2::Area(q)<0)reverse(q.begin(),q.end());return q;}
inline bool drin(const PathsD&a,float x,float z){int w=0;for(auto&p:a){size_t n=p.size();for(size_t i=0,j=n-1;i<n;j=i++){const PointD&A=p[j],&B=p[i];if(A.y<=z){if(B.y>z&&(B.x-A.x)*(z-A.y)-(x-A.x)*(B.y-A.y)>0)w++;}else if(B.y<=z&&(B.x-A.x)*(z-A.y)-(x-A.x)*(B.y-A.y)<0)w--;}}return w!=0;}
// ---- Gelaende
inline float strandLinie(float x){return 292+12*sinf(x*.0135f+.6f)+5*sinf(x*.041f);}
inline float beule(float d){return d<1?(1-d*d)*(1-d*d):0;}
inline float H(float x,float z){
 float y=2.0f+3.6f*smooth(165,-230,z);
 float hugel=12.5f*beule(hypotf((x+405)/215,(z+235)/265));                       // Vorort-Hang
 hugel+=36*smooth(-265,-540,z+18*sinf(x*.012f))*(.72f+.28f*sinf(x*.0085f+1.3f));     // Nordwald
 hugel+=30*smooth(290,540,x+16*sinf(z*.02f))*smooth(55,-150,z);                     // Osthang
 hugel+=13*smooth(-455,-560,x)*smooth(200,40,z);                                    // Westrand
 float wild=smooth(250,300,max(fabsf(x+0.f),fabsf(z+70)*1.25f))*smooth(195,120,z);hugel+=wild*1.6f*(fbm(x*.021f+5,z*.021f+9,3)-.5f)*2;
 y+=hugel;
 if(x<-146&&z>196){float zs=strandLinie(x),t=(z-222)/(zs-222);float yb=z<222?mixf(y,2.7f,smooth(196,206,z)):(t<1?mixf(2.7f,0,powf(max(0.f,t),1.15f)):-(z-zs)*.062f);yb+=.16f*(fbm(x*.09f,z*.09f,3)-.5f)*smooth(222,235,z);if(yb<-8)yb=-8;y=yb;}
 if(x>470&&z>200){float t=smooth(215,300,z);y=mixf(y,-6,t)+1.6f*(fbm(x*.13f,z*.13f,3)-.5f)*smooth(205,230,z);}
 {float d=max(fabsf(x+21.2f)-4.6f,fabsf(z+425.0f)-5.6f);if(d<6)y=mixf(y,27.05f,smooth(6,.0f,d));}   // ebener Platz fuer die Waldhuette
 return y;}
// ---- Strassen: A Hauptstrasse, B Altstadt, C Gasse, D Vorort, E Fussweg, F Hafen
struct Strasse{string name;char typ;vector<V2> p;float fahr,geh;bool gleis=false;};
struct Plan{vector<Strasse> S;PathsD fahrA,fahrB,fahrD,gasse,weg,hafen,fahrAlle,netz,markt,wasser,mole,land,stadt,strand,kai;vector<PathD> bloecke;};
inline Plan planen(){Plan P;auto st=[&](const char*n,char t,vector<V2> p,bool g=false){float f=t=='A'?3.5f:t=='B'?3.0f:t=='C'?2.0f:t=='D'?3.0f:t=='E'?1.3f:4.2f,s=t=='A'?4.6f:t=='B'?2.5f:t=='D'?1.9f:0;P.S.push_back({n,t,p,f,s,g});};
 st("Wallstraße",'A',{{-240,-168},{-180,-171},{-120,-174},{-60,-175},{0,-176},{58,-174},{116,-172},{178,-169},{240,-166}});
 st("Kirchgasse",'B',{{-239,-72},{-120,-76},{-46,-74},{0,-74},{46,-74},{116,-72},{178,-70},{240,-68}});
 st("Salzstraße",'B',{{-238,84},{-180,82},{-119,80},{-62,79},{0,78},{58,79},{116,80},{178,83},{236,86}});
 st("Am Kai",'B',{{-236,182},{-180,180},{-122,178},{-62,177},{0,176},{58,177},{118,178},{178,181},{238,184}},true);
 st("Westwall",'A',{{-240,-168},{-239,-72},{-238,4},{-238,84},{-236,182}});
 st("Böttchergasse",'B',{{-120,-174},{-120,-76},{-119,6},{-119,80},{-122,178}});
 st("Glockengasse",'B',{{0,-176},{0,-74}});
 st("Ankergasse",'B',{{0,10},{0,78},{0,176}},true);
 st("Seilergasse",'B',{{116,-172},{116,-72},{116,6},{116,80},{118,178}});
 st("Ostwall",'A',{{240,-166},{240,-68},{238,6},{236,86},{238,184}});
 st("Fassgang",'C',{{-238,4},{-119,6},{-44,8}});st("Netzgang",'C',{{44,8},{116,6},{238,6}});
 st("Küstergang",'C',{{-60,-175},{-60,-75}});st("Ratsgang",'C',{{58,-174},{58,-74}});st("Wachgang",'C',{{178,-169},{178,-70}});
 st("Teergang",'C',{{-180,82},{-180,180}});st("Lotsengang",'C',{{-62,79},{-62,177}});st("Fischgang",'C',{{58,79},{58,177}});st("Zollgang",'C',{{178,83},{178,181}});
 st("Birkenweg",'D',{{-239,-72},{-292,-80},{-345,-98},{-398,-138},{-432,-196},{-436,-262},{-404,-322},{-340,-348},{-276,-332},{-236,-286},{-222,-228},{-240,-168}});
 st("Möwenweg",'D',{{-238,84},{-296,80},{-356,74},{-418,48},{-462,4},{-478,-58},{-466,-126},{-432,-196}});
 st("Heckenweg",'D',{{-356,74},{-362,20},{-352,-40},{-345,-98}});
 st("Strandstraße",'A',{{-236,182},{-290,190},{-350,193},{-420,190},{-512,184}});
 st("Nordstraße",'A',{{0,-176},{6,-226},{30,-276},{76,-318},{128,-352},{176,-398},{206,-450},{222,-512}});
 st("Hafenstraße",'A',{{238,184},{300,186},{372,184},{440,186},{512,178}});
 st("Werftstraße",'A',{{236,86},{300,90},{372,88},{440,92},{452,130},{440,186}});
 st("Brennerweg",'D',{{240,-68},{292,-62},{340,-40},{366,4},{372,88}});
 // Fusswege
 st("Waldpfad",'E',{{30,-276},{-30,-300},{-92,-322},{-150,-366},{-140,-420},{-80,-440},{-34,-433.5f},{-17,-431.5f},{-7,-421},{40,-380},{76,-318}});
 st("Turmpfad",'E',{{128,-352},{150,-322},{166.9f,-303.4f}});st("Parkweg",'E',{{-228,-120},{-190,-112},{-160,-130},{-130,-122}});st("Parkweg",'E',{{-186,-166},{-178,-140},{-190,-112},{-182,-82}});
 PathsD tA,tB,tD,tC,tE,tF,alleBreit;for(auto&s:P.S){auto f=linie(s.p,s.fahr);PathsD&z=s.typ=='A'?tA:s.typ=='B'?tB:s.typ=='C'?tC:s.typ=='D'?tD:s.typ=='E'?tE:tF;z.insert(z.end(),f.begin(),f.end());if(s.typ!='E'){auto b=linie(s.p,s.fahr+s.geh);alleBreit.insert(alleBreit.end(),b.begin(),b.end());}}
 auto rund=[&](PathsD a,float r){return weiten(weiten(ver(a),r),-r);};
 P.markt=PathsD{recht(-46,-70,46,11)};P.markt=weiten(weiten(P.markt,-1,true),1);
 PathsD abc=tA;abc.insert(abc.end(),tB.begin(),tB.end());abc.insert(abc.end(),tD.begin(),tD.end());P.fahrAlle=rund(abc,4.5f);
 P.fahrA=rund(tA,4.5f);P.fahrD=ver(tD);P.gasse=ver(tC);P.weg=ver(tE);P.hafen=ver(tF);
 P.netz=ver(alleBreit,P.markt);
 // Wasser im Hafenbecken und Mole
 P.wasser=PathsD{vieleck({{-146,192},{150,192},{150,262},{470,262},{470,1400},{-146,1400}})};
 P.mole=linie({{-146,186},{-146,276},{-118,330},{-74,366},{-26,392}},5.0f,true);{PathsD kopf=linie({{-26,392},{-25.9f,392}},10.5f);P.mole=ver(P.mole,kopf);}
 P.stadt=PathsD{vieleck({{-240,-168},{-120,-174},{0,-176},{116,-172},{240,-166},{240,-68},{236,86},{238,184},{118,178},{0,176},{-122,178},{-236,182},{-238,84}})};
 // Haeuserbloecke = Stadtgebiet ohne Strassen
 PathsD b=diff(P.stadt,P.netz);for(auto&p:b)if(C2::Area(p)>250){PathD q=C2::SimplifyPath(p,.25,true);if(C2::Area(q)>0)reverse(q.begin(),q.end());P.bloecke.push_back(q);}
 return P;}
