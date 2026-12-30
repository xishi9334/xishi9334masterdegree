/* Optional build: gcc -O3 gradient_check.c -o gradient_check -lm */
#include "stop_mpc.c"
int main(void){
 Problem *p=calloc(1,sizeof(*p));double u[M],g[M],tmp[M];
 State st={{0,40,1.5,0,6*RAD,0}};
 init(p,1.5,6*RAD);seed(u);eval(p,0,st,u,g);
 double h=.0001,mx=0,rel=0,norm=0;
 for(int j=0;j<M;j++){
  double old=u[j];u[j]=old+h;double a=eval(p,0,st,u,tmp);
  u[j]=old-h;double b=eval(p,0,st,u,tmp);u[j]=old;
  double fd=(a-b)/(2*h);
  mx=fmax(mx,fabs(fd-g[j]));rel+=sq(fd-g[j]);norm+=sq(fd);
 }
 printf("count=%d  h=%.6g  relative_L2=%.8g max_abs=%.8g\n",M,h,sqrt(rel/norm),mx);
 free(p);return rel<norm*1e-8?0:1;
}
