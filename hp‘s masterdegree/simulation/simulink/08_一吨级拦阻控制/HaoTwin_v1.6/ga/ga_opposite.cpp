#include <cmath>
#include <cstdio>
#include <algorithm>
#include <vector>
#include <random>
using namespace std;
double tab[1761][8];
const int n=28;
struct Candidate { double w[n],score; };
double lo[n]={.2,.2,.45,.55,.55, .01,.035, .7,.7, 0,0,0,0,0, 0,0,.25,0,.030,.0,0,0,0,0,0,.135,.135,.18};
double hi[n]={1.55,1.55,2,1.85,1.45,.09,.155,1.6,1.65, 90,350,260,185,130,90,115,1,65,.075,.85,160,110,0,.90,1.,.31,.39,.34};
inline double clamp1(double a){return min(1.,max(0.,a));}
inline double sq(double a){return a*a;}
struct State{double x[12];};
struct Pair{double a[2];};
constexpr double rad=3.141592653589793/180,dt=.002;
inline State rhs(const State &s, const Pair &u, Pair &T,double y0,double cp,double cy){
 auto v=s.x; State out;auto z=out.x;
 double si=sin(v[4]),co=cos(v[4]),x=v[0]+1.8*(cp-co),y=v[2]-1.8*si,dx=v[1]+1.8*si*v[5],dy=v[3]-1.8*co*v[5];
 double fx=0,fy=0;
 for(int j=0;j<2;j++){
 double b=5-10*j,d=b-y,l=sqrt(x*x+d*d),e=l-abs(b-y0)-v[j+6],om=max(0.,v[j+8]);
 double t=T.a[j]=e<=0?0:max(0.,40000*e+250*((x*dx-d*dy)/l-.1*om));
 fx-=t*x/l;fy+=t*d/l;z[j+6]=om*.1;
 z[j+8]=(.1*t-v[j+10]/.95-om*.1)/.15;if(om==0)z[j+8]=max(0.,z[j+8]);z[j+10]=(u.a[j]-v[j+10])/.03;}
 double f=clamp(cy*(v[1]*si-v[3]*co),-4400.,4400.);
 z[0]=v[1];z[1]=(fx-si*f)*.001;z[2]=v[3];z[3]=(fy+co*f)*.001;z[4]=v[5];z[5]=(1.8*(si*fx-co*fy)-3500*v[5])/2500;
 return out;
}
Candidate mild,highAnchor;
double cost(double* par,double e,double deg,bool show=false,double cy=1400){
 double severity=clamp1((abs(e+.20*deg)-1.5)/1.20);
 double w[n];for(int j=0;j<n;j++){
 if(highAnchor.w[0]<=0)w[j]=mild.w[0]>0?(1-severity)*mild.w[j]+severity*par[j]:par[j];
 else w[j]=severity<.58?mild.w[j]+severity/.58*(par[j]-mild.w[j]):par[j]+(severity-.58)/.42*(highAnchor.w[j]-par[j]);}
 State s={{0,40,e,0,deg*rad,0}};Pair I={},D={},prev={},T={},u={};
 double y0=e-1.8*sin(deg*rad),cp=cos(deg*rad),a=clamp1(abs(e+deg*.24)/2.94);
 double lat=0;double peak=0,rev=0,near=0,high=0,dlast=0,peakg=0,pmax=0,prms=0,shock=0,maxrate=0,work=0,low=0;
 int i=0;auto v=s.x;
 for(;i<2300&&v[1]>0;i++){
 State k=rhs(s,u,T,y0,cp,cy);
 lat=max(lat,abs(k.x[3])/9.81);double t=i*dt;auto r=tab[min(1760,i)];
 double f=clamp1((t-.38)/.6),g=clamp1((t-1.2)/.65);
 double gy=(1-f)*w[0]+f*((1-g)*w[4]+g);
 double gv=(1-f)*w[1]+f*((1-g)*w[4]+g);
 double gp=(1-f)*w[2]+f*((1-g)*w[7]+g);
 double gr=(1-f)*w[3]+f*((1-g)*w[8]+g);
 double rawd=-1000*(r[2]*gy*(v[2]-copysign(w[22],e+deg*.24)*clamp1((t-.55)/.68))+r[3]*gv*v[3]+r[4]*gp*v[4]+r[5]*gr*v[5]);
 double cap=min(3000.,r[0])*clamp1((t-w[18])/w[5]);
 cap*=1-w[19]*clamp1((t-w[27])/w[25])*clamp1((w[27]+w[25]+w[26]-t)/w[26]);
 cap*=1-w[23]*clamp1((t-1.00)/.95)*clamp1((3.2-t)/.9);
 double d=dlast+clamp(clamp(rawd,-cap,cap)-dlast,-dt*3000/w[6],dt*3000/w[6]);dlast=d;
 double late=clamp1((t-1.38)/.45)*clamp1((3.38-t)/.35);
 double boost=w[9]*clamp1((.20-t)/.08)*clamp1((t-.038)/.04)-w[10]*clamp1((t-.54)/.26)*clamp1((1.52-t)/.37)+w[11]*clamp1((t-1.10)/.35)*clamp1((2.12-t)/.45)+w[12]*late+w[13]*clamp1((t-2.10)/.5)*clamp1((3.4-t)/.4);
 double c=r[1]+boost-w[14]*clamp1((.32-t)/.12)*clamp1(t/.08)+w[17]*clamp1((t-.31)/.12)*clamp1((.75-t)/.23);
 double dx=v[0]-r[6],dv=v[1]-r[7];
 c+=clamp(w[20]*(dv+dx*.65),-160.,200.)*clamp1((t-1.20)/.38)*clamp1((3.3-t)/.6);
 double reserve=w[15]+(w[21]-w[15])*clamp1((t-.6)/.65);
 double h=.095*abs(d);c=clamp(c,h,800-h);
 if(c+h>800-reserve)c-=w[16]*(c+h-800+reserve);
 double shift=w[24]*clamp1((t-1.04)/.50)*min(h,max(0.,r[1]+boost-c));d-=copysign(shift/.095,d);c+=shift;
 double ref=max(abs(d),r[0]+(c-r[1])/.095);
 for(int j=0;j<2;j++){
 double inc=(j?-d:d),err=ref+inc-T.a[j];
 D.a[j]=(.02*D.a[j]+T.a[j]-prev.a[j])/.022;
 double raw=c+.095*inc+.002*err+I.a[j]-.00035*D.a[j];
 if(t<.048)raw=0;
 if((raw<800||err<0)&&(raw>0||err>0)) I.a[j]+=.0005*err;
 u.a[j]=clamp(raw,0.,800.);k.x[j+10]=(u.a[j]-v[j+10])/.03;
 peak=max(peak,T.a[j]);if(t<=.5)shock=max(shock,T.a[j]);if(i>35)maxrate=max(maxrate,abs(T.a[j]-prev.a[j])/.002);
 prev.a[j]=T.a[j];
 }
 double umax=max(u.a[0],u.a[1]);
 near+=umax>=760;high+=umax>=800;low+=min(u.a[0],u.a[1])<=0;
 work+=sq(max(0.,(umax-710)/90));
 peakg=max(peakg,-k.x[1]/9.81);
 double psi=v[4]/rad;rev=max(rev,deg==0?abs(psi):(deg>0?-psi:psi));pmax=max(pmax,abs(psi));prms+=psi*psi;
 State b;for(int j=0;j<12;j++)b.x[j]=v[j]+.001*k.x[j];
 k=rhs(b,u,T,y0,cp,cy);
 for(int j=0;j<12;j++)v[j]+=.002*k.x[j];for(int j=8;j<10;j++)v[j]=max(0.,v[j]);
 }
 double y=abs(v[2]),p=abs(v[4])/rad,rr=abs(v[5])/rad,x=v[0],pk=peak/1000;
 near/=i;high/=i;work/=i;prms=sqrt(prms/i);
 if(show)printf("%4.1f %3.0f  x %5.2f y %6.3f p %6.3f r %5.2f rev %5.2f rms %5.2f pk %5.2f early %5.2f g %4.2f near %4.1f sat %4.1f lat %.2f rate %3.0f low %4.1f\n",e,deg,x,v[2],v[4]/rad,v[5]/rad,rev,prms,pk,shock/1000,peakg,near*100,high*100,lat,maxrate/1000,low/i*100);
 return 110*sq(max(0.,lat-.57))+0.004*sq(max(0.,maxrate*.001-210))+48*y+94*y*y+(highAnchor.w[0]>0?25:12)*p+3*p*p+1*rr+2*abs(v[3])+3*rev+1*rev*rev+(highAnchor.w[0]>0?58:140)*sq(max(0.,rev-4.08))+prms+.6*pmax
 +.95*abs(x-70.2)+3.2*sq(x-70.2)+20*near+180*high+12*work+1.8*max(0.,pk-7.3)+10*sq(max(0.,pk-8.8))+2200*sq(max(0.,peakg-1.39))+35*low/i;
}
double evaluate(Candidate &c){
 if(highAnchor.w[0]>0)return cost(c.w,1.5,4)+.9*cost(c.w,1,6)+.9*cost(c.w,1.5,2)+.9*cost(c.w,1,4)+.55*cost(c.w,.5,6)+.45*cost(c.w,1.3,5);
 if(mild.w[0]>0)return cost(c.w,1.5,6)+.9*cost(c.w,1.5,4)+.65*cost(c.w,1,6)+.65*cost(c.w,1.5,2)+.55*cost(c.w,1,4)+.32*cost(c.w,.5,6);
 double sum=0;for(auto row:vector<pair<double,double>>{{.5,-2},{.5,-6},{1,-2},{1,-4},{1,-6},{1.5,-2},{1.5,-4},{1.5,-6}})
 sum+=cost(c.w,row.first,row.second);return sum;
}
int main(int argc,char**argv){
 FILE*f=fopen("gain.txt","r");for(auto &r:tab)for(auto &x:r)if(fscanf(f,"%lf",&x)!=1)return 2;fclose(f);
 Candidate seed={{.75,.75,1.25,1.25,.92,.065,.08,1.1,1.15,10,300,140,70,45,5,50,.9,25,.032,.55,42,55,0,.05,.02,.19,.236,.24}};
 if(argc>4){f=fopen(argv[4],"r");for(double&x:highAnchor.w)if(fscanf(f,"%lf",&x)!=1)return 3;fclose(f);}
 if(argc>2){f=fopen(argv[2],"r");for(double&x:mild.w)if(fscanf(f,"%lf",&x)!=1)return 3;fclose(f);}
 if(argc>1){f=fopen(argv[1],"r");for(double&x:seed.w)if(fscanf(f,"%lf",&x)!=1)return 3;fclose(f);}
 int N=64,gens=argc>3?atoi(argv[3]):(argc>2?300:185);
 mt19937 gen(234);uniform_real_distribution<double> rnd(0,1);normal_distribution<double> norm;
 vector<Candidate>P(N);for(auto &c:P)for(int j=0;j<n;j++) c.w[j]=lo[j]+rnd(gen)*(hi[j]-lo[j]);P[0]=seed;
 for(int g=0;g<gens;g++){
 #pragma omp parallel for num_threads(8)
 for(int k=0;k<N;k++)P[k].score=evaluate(P[k]);
 sort(P.begin(),P.end(),[](auto& a,auto& b){return a.score<b.score;});
 printf("%d %.5f\n",g,P[0].score);fflush(stdout);
 f=fopen("opposite.txt","w");for(double x:P[0].w)fprintf(f,"%.12g ",x);fclose(f);
 auto old=P;for(int k=5;k<N;k++){
 auto &a=old[int(17*rnd(gen))],&b=old[int(17*rnd(gen))];
 for(int j=0;j<n;j++){
 double t=rnd(gen)*1.4-.2;
 double mut=rnd(gen)<.26?norm(gen)*(.12*(1.-1.*g/gens)+.012):0;
 P[k].w[j]=clamp(a.w[j]*t+b.w[j]*(1-t)+mut*(hi[j]-lo[j]),lo[j],hi[j]);}}
 }
 for(double e:{0.,.5,1.,1.5})for(double d:{-6.,-4.,-2.,0.,2.,4.,6.})cost(P[0].w,e,d,true);
}
