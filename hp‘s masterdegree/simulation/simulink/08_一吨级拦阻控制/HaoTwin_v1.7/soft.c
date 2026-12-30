/* Finite stopping horizon NMPC, SI units. The adjoint differentiates
   the two midpoint stages through aircraft, line, spool and brake. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#define N 87
#define M (2*(N+1))
#define NS 10
#define DT (.04/NS)
#define H 12
#define RAD .017453292519943295
typedef struct{ double v[12]; } State;
typedef struct{double L,X,Y,T,free;} Side;
typedef struct{Side a[2];double si,co,fx,fy,ft,vx,vy;} Aux;
typedef struct{State s,b;Aux x,z;double ax,ay,t;} Record;
typedef struct{
 double y0,co0,cy,limit,span;
 double w[12]; Record r[N*NS]; State pred,last;
} Problem;
static double clamp(double x,double l,double h){return x<l?l:x>h?h:x;}
static double sq(double a){return a*a;}
static double over(double x,double a){return x-clamp(x,-a,a);}
static void init(Problem*p,double e,double psi){
 p->y0=e-1.8*sin(psi);p->co0=cos(psi);p->cy=1400;p->limit=800;p->span=570;
 double w[]={215,23000,600,22,2,16,180,4.4,.00019,2.5,70.2,0.12};
 memcpy(p->w,w,sizeof(w));
}
static void rhs(Problem*p,double*v,double*u,double*z,Aux*a){
 double s=a->si=sin(v[4]),c=a->co=cos(v[4]),x=v[0]+1.8*(p->co0-c),y=v[2]-1.8*s;
 double vx=a->vx=v[1]+1.8*s*v[5],vy=a->vy=v[3]-1.8*c*v[5],fx=0,fy=0;
 for(int j=0;j<2;j++){
  Side*d=a->a+j;
  double b=j?-5:5,dy=y-b,L=d->L=sqrt(x*x+dy*dy),X=d->X=x/L,Y=d->Y=dy/L;
  double e=L-fabs(b-p->y0)-v[6+j],om=v[8+j];
  double T=d->T=e<=0?0:fmax(0,40000*e+250*(X*vx+Y*vy-.1*om));
  fx-=T*X;fy-=T*Y;z[6+j]=.1*om;
  double alpha=(.1*T-v[10+j]/.95-.1*om)/.15;
  d->free=om>0||alpha>0;z[8+j]=d->free?alpha:0;
  z[10+j]=(u[j]-v[10+j])/.03;
 }
 a->fx=fx;a->fy=fy;double ft=a->ft=clamp(p->cy*(v[1]*s-v[3]*c),-4400,4400);
 z[0]=v[1];z[1]=.001*(fx-s*ft);z[2]=v[3];z[3]=.001*(fy+c*ft);
 z[4]=v[5];z[5]=(1.8*(s*fx-c*fy)-3500*v[5])/2500;
}
static void back(Problem*p,double*v,Aux*a,double*q,double*dT,double*dv,double*du){
 double s=a->si,c=a->co,fx=.001*q[1]+1.8*s*q[5]/2500,fy=.001*q[3]-1.8*c*q[5]/2500;
 double ds=-.001*a->ft*q[1]+1.8*a->fx*q[5]/2500,dc=.001*a->ft*q[3]-1.8*a->fy*q[5]/2500;
 double ft=fabs(a->ft)<4400?p->cy*.001*(-s*q[1]+c*q[3]):0;
 dv[1]+=q[0]+ft*s;dv[3]+=q[2]-ft*c;dv[5]+=q[4]-1.4*q[5];
 ds+=ft*v[1];dc-=ft*v[3];
 double dx=0,dy=0,dvx=0,dvy=0;
 for(int j=0;j<2;j++){
  Side*d=a->a+j;double alpha=q[8+j]*d->free/.15;
  dv[8+j]+=.1*(q[6+j]-alpha);dv[10+j]-=alpha/.95+q[10+j]/.03;du[j]+=q[10+j]/.03;
  if(d->T<=0)continue;
  double T=-fx*d->X-fy*d->Y+.1*alpha+dT[j];
  dv[6+j]-=40000*T;dv[8+j]-=25*T;
  dvx+=250*T*d->X;dvy+=250*T*d->Y;
  double X=-fx*d->T+250*T*a->vx,Y=-fy*d->T+250*T*a->vy;
  double L=40000*T-(X*d->X+Y*d->Y)/d->L;
  dx+=X/d->L+L*d->X;dy+=Y/d->L+L*d->Y;
 }
 dv[0]+=dx;dv[2]+=dy;dv[1]+=dvx;dv[3]+=dvy;
 dc-=1.8*(dx+v[5]*dvy);ds+=1.8*(v[5]*dvx-dy);
 dv[5]+=1.8*(s*dvx-c*dvy);dv[4]+=c*ds-s*dc;
}
static double stage(Problem*p,Record*r,double*q,double*dv,double*dT){
 double*v=r->b.v,*w=p->w,ay=r->ay,ax=r->ax;
 double y=over(ay,w[7]),x=over(ax,13.8),psi=over(v[4],3.8*RAD);
 double cost=w[6]*y*y+.085*ay*ay+8*x*x+.045*sq(ax+11.5)
 +w[11]*sq(v[2])+60*sq(v[4])+1.3*sq(v[5])+30000*sq(psi);
 q[3]+=DT*(2*w[6]*y+.17*ay);q[1]+=DT*(16*x+.09*(ax+11.5));
 dv[2]+=DT*2*w[11]*v[2];dv[4]+=DT*(120*v[4]+60000*psi);dv[5]+=DT*2.6*v[5];
 for(int j=0;j<2;j++){
  double T=r->z.a[j].T,A=fmax(0,T-(r->t<.10?7600:8120));
  double rate=r->t<.10?1.2:1;
  cost+=w[8]*rate*A*A;dT[j]=2*DT*w[8]*rate*A;
 }
 return DT*cost;
}
static double eval(Problem*p,int k,State start,double*u,double*g){
 double cost=0,*w=p->w; State st=start;
 memset(g,0,M*sizeof(double));
 for(int i=k*NS;i<N*NS;i++){
  Record*r=p->r+i;r->s=st;r->t=(i+.5)*DT;
  int j=2*(i/NS);double f=(i%NS+.25)/NS,b[2],z[12];
  for(int l=0;l<2;l++)b[l]=u[j+l]+f*(u[j+2+l]-u[j+l]);
  rhs(p,st.v,b,z,&r->x);
  for(int l=0;l<12;l++)r->b.v[l]=st.v[l]+.5*DT*z[l];
  rhs(p,r->b.v,b,z,&r->z);
  for(int l=0;l<12;l++)st.v[l]+=DT*z[l];
  st.v[8]=fmax(0,st.v[8]);st.v[9]=fmax(0,st.v[9]);
  r->ax=z[1];r->ay=z[3];if(i==(k+1)*NS-1)p->pred=st;
 }
 p->last=st;
 double adj[12]={0},ww[]={w[4],w[5],w[0],w[3],w[1],w[2]};
 for(int l=0;l<6;l++){
  double e=st.v[l]-(l==0?w[10]:0);cost+=ww[l]*e*e;adj[l]=2*ww[l]*e;
 }
 for(int i=N*NS-1;i>=k*NS;i--){
  Record*r=p->r+i;int j=2*(i/NS);double f=(i%NS+.25)/NS;
  double dT[2]={0},du[2]={0},dv[12]={0},q[12];
  double*end=i==N*NS-1?st.v:r[1].s.v;
  for(int l=8;l<10;l++)if(end[l]<=0)adj[l]=0;
  for(int l=0;l<12;l++)q[l]=DT*adj[l];
  cost+=stage(p,r,q,dv,dT);back(p,r->b.v,&r->z,q,dT,dv,du);
  for(int l=0;l<12;l++){q[l]=.5*DT*dv[l];adj[l]+=dv[l];}
  dT[0]=dT[1]=0;back(p,r->s.v,&r->x,q,dT,adj,du);
  for(int l=0;l<2;l++){g[j+l]+=(1-f)*du[l];g[j+l+2]+=f*du[l];}
 }
 for(int j=2*k;j<M;j++){
  double a=fmax(0,u[j]-740);
  cost+=.00009*a*a;g[j]+=.00018*a;
  if(j>=2){
   double d=u[j]-u[j-2],wt=w[9]*1e-6;
   cost+=wt*d*d;g[j]+=2*wt*d;if(j>=2*k+2)g[j-2]-=2*wt*d;
  }
 }
 return cost;
}
static void project(Problem*p,int k,double*u){
 for(int i=2*k;i<M;i+=2){
  double a=u[i],b=u[i+1],s=p->span;
  if(i==4){u[i]=clamp(a,0,225);u[i+1]=clamp(b,0,225);continue;}
  if(i<=2){double m=i>0?0:clamp((fabs(p->y0)-.25)*185,0,110);
   u[i]=p->y0>=0?0:clamp(a,0,m);u[i+1]=p->y0<=0?0:clamp(b,0,m);continue;}
  if(fabs(clamp(a,0,p->limit)-clamp(b,0,p->limit))>s){
   double c=clamp(.5*(a+b),.5*s,p->limit-.5*s);
   double d=a>b?.5*s:-.5*s;u[i]=c+d;u[i+1]=c-d;
  }else{u[i]=clamp(a,0,p->limit);u[i+1]=clamp(b,0,p->limit);}
 }
}
static double dot(double*a,double*b){double v=0;for(int j=0;j<M;j++)v+=a[j]*b[j];return v;}
/* Projected limited memory BFGS with Armijo backtracking. */
static double solve(Problem*p,int k,State start,double*u,int iters){
 double S[H][M],Y[H][M],rho[H],alpha[H],g[M],gg[M],d[M],z[M],scale=500;
 int nh=0,head=0;project(p,k,u);double val=eval(p,k,start,u,g);
 for(int iter=0;iter<iters;iter++){
  for(int l=0;l<M;l++)d[l]=u[l]-g[l]*.1;
  project(p,k,d);for(int l=0;l<M;l++)d[l]=(u[l]-d[l])*10;
  for(int i=0;i<nh;i++){
   int j=(head+H-1-i)%H;alpha[j]=rho[j]*dot(S[j],d);
   for(int l=0;l<M;l++)d[l]-=alpha[j]*Y[j][l];
  }
  for(int l=0;l<M;l++)d[l]*=scale;
  for(int i=nh-1;i>=0;i--){
   int j=(head+H-1-i)%H;double b=alpha[j]-rho[j]*dot(Y[j],d);
   for(int l=0;l<M;l++)d[l]+=b*S[j][l];
  }
  double v=val;int ok=0;
  for(int a=0;a<2&&!ok;a++){
   if(a)for(int l=0;l<M;l++)d[l]=scale*g[l];
   for(double h=1;h>1e-6;h*=.45){
    for(int l=0;l<M;l++)z[l]=u[l]-h*d[l];
    project(p,k,z);double desc=0;for(int l=0;l<M;l++)desc+=g[l]*(z[l]-u[l]);
    if(desc>=-1e-12)break;
    v=eval(p,k,start,z,gg);
    if(v<val+1e-4*desc){ok=1;break;}
   }
  }
  if(!ok)break;
  for(int l=0;l<M;l++){S[head][l]=z[l]-u[l];Y[head][l]=gg[l]-g[l];}
  double sy=dot(S[head],Y[head]);if(sy>1e-13){
   rho[head]=1/sy;scale=clamp(sy/dot(Y[head],Y[head]),.1,1e5);
   head=(head+1)%H;if(nh<H)nh++;
  }else{nh=0;head=0;}
  memcpy(u,z,sizeof(z));memcpy(g,gg,sizeof(g));val=v;
 }
 return eval(p,k,start,u,g);
}
static void seed(double*u){for(int j=0;j<M;j++)u[j]=j<2?0:j<4?0:j<6?140:j<8?240:j<14?450:550;}

#ifndef MATLAB_MEX_FILE
int main(int argc,char**argv){
 Problem*p=calloc(1,sizeof(*p));double u[M],g[M];
 double sets[][2]={{1.5,6},{1.5,4},{1,6},{1,4},{1.5,-6},{0,6},{.5,-6},{0,0},{1.5,0},{1.25,5}};
 for(int a=0;a<6;a++){
  double e=sets[a][0],psi=sets[a][1]*RAD;
  State v={{0,40,e,0,psi,0}};init(p,e,psi);seed(u);
  for(int j=1;j<argc&&j<=12;j++)p->w[j-1]=atof(argv[j]);
  double cost=0;
  double impulse=0,peak=0,hit=0,lat=0,ax=0,rev=0,py=0,near=0;
  for(int i=0;i<N*NS;i++){
   if(i%NS==0){cost=solve(p,i/NS,v,u,i?14:280);v=p->pred;}
   Record*r=p->r+i;
   double T=fmax(r->z.a[0].T,r->z.a[1].T);
   if(r->t<.1)impulse+=DT*(r->z.a[0].T+r->z.a[1].T);peak=fmax(peak,T);if(r->t<.10)hit=fmax(hit,T);
   ax=fmax(ax,-r->ax);lat=fmax(lat,fabs(r->ay));
   rev=fmax(rev,(psi<0?1:-1)*r->s.v[4]/RAD);py=fmax(py,fabs(r->s.v[2]));
   if(i%NS==0&&fmax(u[i/NS*2],u[i/NS*2+1])>=760)near++;
   if(a==0&&(i%NS==0||i<50))printf("tr %.3f p %.2f y %.2f ay %.2f T %4.0f %4.0f U %4.0f %4.0f\n",r->t,r->s.v[4]/RAD,r->s.v[2],r->ay/9.81,r->z.a[0].T,r->z.a[1].T,u[2*(i/NS)],u[2*(i/NS)+1]);
  }
  double*o=p->last.v;
  printf("res %.2f %2.0f y %.3f p %.3f r %.2f x %.2f v %.2f ay %.3f ax %.2f T %4.0f hit %4.0f rev %.2f maxy %.2f near %.0f impulse %.2f\n",e,psi/RAD,o[2],o[4]/RAD,o[5]/RAD,o[0],o[1],lat/9.81,ax/9.81,peak,hit,rev,py,near,impulse);
 }
 return 0;
}
#endif
