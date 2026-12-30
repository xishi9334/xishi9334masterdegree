/* Full four-link axial chain per side, joint, moving point, Coulomb/Stribeck
   contact and payout. The predictor operates in full-scale 1000 kg SI units.
   Input: [x y psi vx vy r beta betaDot qL qR wL wR ML MR s path
           displacementL(3) displacementR(3) velocityL(3) velocityR(3)] */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <stdint.h>
#define PI 3.141592653589793
#define NX 28
#define K 16
#define NU (2*K)
#define H .0002
#define SUB 10
static const int times[K]={0,27,40,60,90,135,200,300,430,600,800,1050,1300,1650,2000,2600};
typedef struct {double x[NX];} State;
typedef struct {double a[NU];} Plan;
typedef struct {double score,slip,peak,x,y,psi,vy,r,t,ymax,violation,stopped;} Result;
typedef struct {double l0[2],massInv[2],co0,slim,tlim,xlim,yawWeight,orient,limit;uint32_t seed;} Problem;
static double mx(double a,double b){return a>b?a:b;}
static double clip(double x,double a,double b){return x<a?a:x>b?b:x;}
static double sq(double a){return a*a;}
static double rnd(Problem*p){uint32_t a=p->seed;a^=a<<13;a^=a>>17;a^=a<<5;p->seed=a;return (a+.5)*2.3283064365386963e-10;}
static void init(Problem*p,const double*c){
 double y0=c[0]-1.8*sin(c[1]);p->co0=cos(c[1]);p->l0[0]=5.0-y0;p->l0[1]=5.0+y0;
 for(int i=0;i<2;i++)p->massInv[i]=8./p->l0[i];
 p->limit=c[7];p->slim=c[2];p->tlim=c[3];p->xlim=c[4];p->yawWeight=c[5];p->orient=c[0]<0?-1:1;
 p->seed=(uint32_t)c[6]+13;
}
static inline double deriv(const Problem*p,const double*x,const double*u,double*z,double*hook){
 double s=sin(x[2]),c=cos(x[2]),sb=sin(x[2]+x[6]),cb=cos(x[2]+x[6]);
 double X=x[0]+1.8*(p->co0-c)+.72*(c-cb),Y=x[1]-1.08*s-.72*sb;
 double vx=x[3]+1.08*s*x[5]+.72*sb*(x[5]+x[7]);
 double vy=x[4]-1.08*c*x[5]-.72*cb*(x[5]+x[7]);
 double nx[2],ny[2],A[2],ext[2],T[2][4],peak=0;
 for(int j=0;j<2;j++){
   double dy=(j?-5.0:5.0)-Y,L=sqrt(X*X+dy*dy);
   nx[j]=-X/L;ny[j]=dy/L;
   double a=x[8+j],v=.1*x[10+j];
   for(int i=0;i<3;i++){
     int k=16+j*3+i;
     double e=x[k]-a,dv=x[k+6]-v;
     T[j][i]=e>0?mx(0,160000*e+1000*dv):0;
     peak=mx(peak,T[j][i]);a=x[k];v=x[k+6];z[k]=v;
   }
   ext[j]=L-p->l0[j]+(j?x[14]:-x[14])-a;
   A[j]=160000*ext[j]+1000*(-nx[j]*vx-ny[j]*vy-v);
 }
 double S=A[0]+A[1],D=A[0]-A[1],sl=0;
 if(S<=0||ext[0]+ext[1]<=0||ext[0]<-1e-10||ext[1]<-1e-10){sl=D/2000;S=D=0;}
 else{
    double theta2=.5*acos(clip(-nx[0]*nx[1]-ny[0]*ny[1],-1,1));
    double cap=S*tanh(.18*theta2);
    if(fabs(D)>cap){
       double lo=0,hi=fabs(D)/2000;
       for(int k=0;k<15;k++){
          double m=.5*(lo+hi);
          if(2000*m+S*tanh((.15+.03*exp(-m*.5))*theta2)<fabs(D))lo=m;else hi=m;
       }
       cap=S*tanh((.15+.03*exp(-(lo+hi)*.25))*theta2);
       double bound=D>0?cap:-cap;sl=(D-bound)/2000;D=bound;
    }
 }
 z[14]=sl;z[15]=S>1e-7?fabs(sl):0;
 T[0][3]=.5*(S+D);T[1][3]=.5*(S-D);
 if(hook){hook[0]=T[0][3];hook[1]=T[1][3];}
 double fx=0,fy=0;
 for(int j=0;j<2;j++){
   peak=mx(peak,T[j][3]);fx+=T[j][3]*nx[j];fy+=T[j][3]*ny[j];
   for(int i=0;i<3;i++)z[22+3*j+i]=(T[j][i+1]-T[j][i])*p->massInv[j];
   double om=x[10+j],a=(.1*T[j][0]-x[12+j]/.95-.1*om)/.15;
   z[8+j]=.1*om;z[10+j]=om>0||a>0?a:0;z[12+j]=(u[j]-x[12+j])/.03;
 }
 double ft=clip(1400*(s*x[3]-c*x[4]),-4400,4400),reac=8000*x[6]+224*x[7];
 z[0]=x[3];z[1]=x[4];z[2]=x[5];
 z[3]=(fx-s*ft)/1000;z[4]=(fy+c*ft)/1000;
 z[5]=(1.08*(s*fx-c*fy)+reac-3500*x[5])/2496.8;
 z[6]=x[7];z[7]=(.72*(sb*fx-cb*fy)-reac)/3.2-z[5];
 return peak;
}
static void command(const Plan*u,int it,double*b){
 int j=0;while(j<K-2&&times[j+1]<=it)j++;
 double f=clip((it-times[j])/(double)(times[j+1]-times[j]),0,1);
 for(int i=0;i<2;i++)b[i]=(1-f)*u->a[2*j+i]+f*u->a[2*j+i+2];
}
static Result rollout(const Problem*p,State st,int start,const Plan*u){
 Result r={0};double *x=st.x;int done=0;
 /* Hook peak and maximum positive 10 ms chord slopes for two windows.
    Keep a rolling 50-sample history within each future trajectory. */
 double buf[50][2],p1=0,p2=0,r1=0,r2=0;int n=0;
 r.ymax=fabs(x[1]);r.t=start*.002;
 for(int it=start;it<2600&&!done;it++){
    double b[2];command(u,it,b);
    for(int j=0;j<SUB;j++){
       double mid[NX],z[NX],hook[2];double a=deriv(p,x,b,z,it<=250?hook:NULL);
       if(it<=250){
          int slot=n%50;
          for(int side=0;side<2;side++){
             double T=hook[side],slope=n>=50?mx(0,100*(T-buf[slot][side])):0;
             buf[slot][side]=T;
             if(it*SUB+j<=500){p1=mx(p1,T);r1=mx(r1,slope);}
             else if(it*SUB+j<=2500){p2=mx(p2,T);r2=mx(r2,slope);}
          }
          n++;
       }
       for(int i=0;i<NX;i++)mid[i]=x[i]+.5*H*z[i];
       mid[10]=mx(mid[10],0);mid[11]=mx(mid[11],0);
       double m=deriv(p,mid,b,z,NULL);
       r.peak=mx(r.peak,mx(a,m));
       double h=H;
       if(x[3]+H*z[3]<=0&&z[3]<0){h=-x[3]/z[3];done=1;}
       for(int i=0;i<NX;i++)x[i]+=h*z[i];
       x[10]=mx(x[10],0);x[11]=mx(x[11],0);r.t+=h;r.ymax=mx(r.ymax,fabs(x[1]));
       if(done)break;
    }
    if(x[15]>p->slim+2.0)break;
 }
 r.stopped=done;r.slip=x[15];r.x=x[0];r.y=x[1];r.psi=x[2]*180/PI;r.vy=x[4];r.r=x[5]*180/PI;
 /* Reduced envelope leaves headroom for step-size and contact switching errors. */
 double ds=mx(0,r.slip-.94*p->slim),dt=mx(0,r.peak-(p->tlim-70)),dx=mx(0,r.x-(p->xlim-.28));
 r.violation=ds/p->slim+dt/1000+dx*.25+(!done)*(30+mx(0,x[3])*.025);
 r.score=fabs(r.y)*.25+.00375*r.ymax+p->yawWeight*(fabs(r.psi)+.025*fabs(r.r)+.2*fabs(r.vy))+.000125*r.x;
 /* Primary cost in full-scale 1000 kg units. Normalized using N and N/s.
    In the next window, suppress rebound without forcing a zero-force gap.
    Continue to discourage peaks at later times and long near-zero-speed tails. */
#ifndef GATE_ONLY
 r.score+=.0006*p1+.00002*r1+.00014*mx(0,p2-7600)+.0000024*mx(0,r2-76000)
          +.00006*mx(0,r.peak-8800)+.020*mx(0,r.t-3.6);
#endif
 if(!isfinite(r.score)||!isfinite(r.violation))r.score=r.violation=1e8;
 return r;
}
static int better(Result a,Result b){
 if(a.violation!=b.violation)return a.violation<b.violation;
 return a.score<b.score;
}
static void pair(const Problem*p,Plan*u,int i,double l,double r){
#ifndef FREE_ONSET
 if(i<2)l=r=0; /* unload before 54 ms */
#endif
 l=clip(l,0,p->limit);r=clip(r,0,p->limit);
#ifdef MEAN_ONLY
 l=r=(l+r)*.5;
#endif
 if(fabs(l-r)>570){double a=(l+r)/2;l=a+(l>r?1:-1)*285;r=2*a-l;}
 u->a[2*i]=l;u->a[2*i+1]=r;
}
static Plan seedPlan(Problem*p,int n){
 Plan u;
 double bias=(n%5)*.065;double slow=((n/5)%3)*.36,late=(n/15)*.20;
 for(int i=0;i<K;i++){
   double a=i<2?0:i==2?2.6:i==3?2.9:i==4?3.1:i<7?3.45:i<9?4-slow:3.6-late;
   double d=bias*(i<2?0:i<4?.65:1)*(i>=10?0.45:1);
   a*=(i>=5?p->limit*.25:200);double b=a*(1-d)/(1+d);
   pair(p,&u,i,p->orient>0?a:b,p->orient>0?b:a);
 }
 return u;
}
static void mutate(Problem*p,Plan*u,int start,double factor){
#ifdef FREE_ONSET
 int first=0;
#else
 int first=2;
#endif
 while(first<K-2&&times[first+1]<=start)first++;
 int i=first+(int)(rnd(p)*(K-first));
 int span=(int)(rnd(p)*rnd(p)*9);
 int mode=(int)(rnd(p)*5);
 double val=(rnd(p)*2-1)*factor*200;
 for(int j=i;j<K&&j<=i+span;j++){
   double l=u->a[2*j],r=u->a[2*j+1];
   if(mode==0)l+=val;else if(mode==1)r+=val;
   else if(mode==2){l+=val;r+=val;}
   else if(mode==3){l+=val*.42;r-=val*.42;}
   else{double avg=clip(.5*(l+r)+val,0,p->limit);double d=.5*(l-r);l=avg+d;r=avg-d;}
   pair(p,u,j,l,r);
 }
}
static Result solve(Problem*p,State x,int st,Plan*u,int budget){
 Result best=rollout(p,x,st,u);
 for(int n=0;n<budget;n++){
   Plan cand=*u;
   if(st==0&&n<30)cand=seedPlan(p,n);
   else{
      double f=(double)n/budget,amp=(.1+1.9*rnd(p))*(1-.94*f);
      mutate(p,&cand,st,amp);
      if(rnd(p)<.32)mutate(p,&cand,st,amp*.75);
   }
   Result r=rollout(p,x,st,&cand);
   if(better(r,best)){*u=cand;best=r;}
 }
 return best;
}
#ifdef MATLAB_MEX_FILE
#include "mex.h"
void mexFunction(int nl,mxArray **out,int nr,const mxArray**in){
 if(nr!=5||nl!=2)mexErrMsgTxt("Use [plan,stats]=contact_mpc(x,step,plan,config,budget)");
 int lens[]={NX,1,NU,8,1};
 for(int j=0;j<5;j++)if(!mxIsDouble(in[j])||mxIsComplex(in[j])||mxIsSparse(in[j])||mxGetNumberOfElements(in[j])!=lens[j])mexErrMsgTxt("Input shape");
 State x;Plan u;Problem p;
 memcpy(x.x,mxGetPr(in[0]),sizeof(x));memcpy(u.a,mxGetPr(in[2]),sizeof(u));
 int st=(int)mxGetScalar(in[1]);init(&p,mxGetPr(in[3]));p.seed+=st*7919;
 Result r=solve(&p,x,st,&u,(int)mxGetScalar(in[4]));
 out[0]=mxCreateDoubleMatrix(NU,1,mxREAL);memcpy(mxGetPr(out[0]),u.a,sizeof(u));
 out[1]=mxCreateDoubleMatrix(12,1,mxREAL);memcpy(mxGetPr(out[1]),&r,sizeof(r));
}
#else
int main(int argc,char**argv){
 double cfg[]={1.5,6*PI/180,.4,10000,80,.008,99,800};
 for(int i=1;i<argc&&i<9;i++)cfg[i-1]=atof(argv[i]);
 if(argc>2)cfg[1]*=PI/180;
 State x={{0}};x.x[1]=cfg[0];x.x[2]=cfg[1];x.x[3]=50;
 Problem p;init(&p,cfg);Plan u=seedPlan(&p,0);clock_t t=clock();
 Result r=solve(&p,x,0,&u,argc>9?atoi(argv[9]):500);
 printf("s %.5f T %.3f x %.4f y %.5f psi %.3f t %.3f violation %.6g sec %.3f\n",r.slip,r.peak,r.x,r.y,r.psi,r.t,r.violation,(clock()-t)/(double)CLOCKS_PER_SEC);
 for(int i=0;i<NU;i++)printf("%.6g ",u.a[i]);
 return 0;
}
#endif
