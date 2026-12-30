// solve <grid file>: W H, grid, links n (x y x y), queries (sx sy gx gy). Cells of 8 px. State: feet cell (left of two), phase, jump direction of the last wall jump.
// phase 0 on the ground or climbing, 1..7 rising, 8..11 at the top, 12 falling. Prints the way as cells.
#include <cstdio>
#include <vector>
#include <queue>
#include <map>
#include <algorithm>
#include <cmath>
using namespace std; int W,H; vector<int> G; const int P=13,TALL=4;
int g(int x,int y){ if(x<0||x>=W||y>=H) return 3; if(y<0) return 0; return G[y*W+x]; }
int MAG=0,AQUA=0; bool wall(int c){ return c==3||c==7||c==11||c==16||(c==14); }   // 14 water: a floor with the aqua boots; without them the way must not touch it                                  // 16 = locked door
bool tube(int,int){ return false; }      // 7, the inside of a pipe, is solid: only the passages lead through
bool body(int x,int y,int t=TALL){ if(tube(x,y)) return x>=0&&x+1<W&&y>=0; for(int j=0;j<t;j++) for(int i=0;i<2;i++) { int c=g(x+i,y-j); if(wall(c)||(c==13&&j<2)) return false; } return x>=0&&x+1<W; }
bool hold(int x,int y){ for(int i=0;i<2;i++){ int c=g(x+i,y+1); if((wall(c)&&!(c==14&&!AQUA))||c==1||c==2||c==9||c==10||((c==15||c==17)&&g(x+i,y)!=c)) return true; c=g(x+i,y); if(c==1||c==2||c==9||c==10) return true; } return false; }
bool climb(int x,int y){ if(tube(x,y)) return true; for(int i=0;i<2;i++) if(g(x+i,y+1)==18) return true; for(int j=-1;j<=TALL;j++) for(int i=-1;i<=2;i++){ int c=g(x+i,y-j); if(MAG&&(c==8||c==9||c==10||c==11)) return true; } return false; }
struct S{int x,y,p,d;}; int id(S s){ return ((s.y*W+s.x)*P+s.p)*3+s.d; }
int main(int c,char**v){ FILE*f=fopen(v[1],"r"); fscanf(f,"%d %d %d %d",&W,&H,&MAG,&AQUA); G.resize(W*H); for(int&x:G) fscanf(f,"%d",&x); int n; fscanf(f,"%d",&n); struct K{int x,y,k,tx,ty;}; vector<K> L(n); for(K&l:L) fscanf(f,"%d %d %d %d %d",&l.x,&l.y,&l.k,&l.tx,&l.ty);
 int sx,sy,gx,gy; char name[80]; while(fscanf(f,"%79s %d %d %d %d",name,&sx,&sy,&gx,&gy)==5){ vector<int> D(W*H*P*3,-1),B(W*H*P*3,-1); deque<S> q; vector<int> goals; vector<vector<int>> R(W*H*P*3); 
  auto seat=[&](int&x,int&y){ for(int r=0;r<9;r++) for(int dy=-r;dy<=r;dy++) for(int dx=-r;dx<=r;dx++) if(max(abs(dx),abs(dy))==r&&body(x+dx,y+dy)&&(hold(x+dx,y+dy)||climb(x+dx,y+dy))){ x+=dx;y+=dy; return true; } return false; };
  bool air=false; for(K&l:L) if(l.k==2&&sx>=l.x&&sx<l.x+4&&sy>=l.y&&sy<l.y+4){ sx=l.tx; sy=l.ty; air=true; break; }      // arrives in a pipe
  if(!air&&!seat(sx,sy)){ printf("%s NOSTART\n",name); continue; } S s{sx,sy,air?12:0,0}; D[id(s)]=0; q.push_back(s); S e{-1,0,0,0};
  while(!q.empty()){ S u=q.front(); q.pop_front(); int k=id(u); if(abs(u.x-gx)<=2&&u.y-gy>=-2&&u.y-gy<=5) goals.push_back(k);
   auto go=[&](int x,int y,int p,int d){ if(y<0||y>=H||!body(x,y,p==0?3:TALL)) return; if(p==12||p==0){ if(hold(x,y)){ p=0; d=0; } else if(climb(x,y)){ p=0; d=0; } else p=12; } S w{x,y,p,d}; int i=id(w); R[i].push_back(k); if(D[i]<0){ D[i]=D[k]+1; B[i]=k; q.push_back(w); } };
   for(K&l:L) if(u.x+1>=l.x&&u.x+1<l.x+4&&u.y>=l.y&&u.y<l.y+4&&(l.k==2||(l.k==0?u.p==0:u.p>0))) go(l.tx,l.ty,12,0);      // a passage: the box of $9E30
   if(u.p==0){ for(int d=-1;d<=1;d+=2){ go(u.x+d,u.y,0,0); if(hold(u.x,u.y)) { int c1=g(u.x+d+(d>0),u.y),c0=g(u.x+(d>0),u.y+1); if(c1==1||c1==2||c1==9||c1==10) go(u.x+d,u.y-1,0,0); if(c0==1||c0==2||c0==9||c0==10||g(u.x+d,u.y+1)==0) go(u.x+d,u.y+1,0,0); } }
     if(body(u.x,u.y-1)) go(u.x,u.y-1,1,0); if(climb(u.x,u.y)){ go(u.x,u.y-1,0,0); go(u.x,u.y+1,0,0); }
   }
   else { int nx=u.p>=12?12:u.p+1; if(u.p<7){ go(u.x,u.y-1,nx,u.d); if(u.p%2) for(int d=-1;d<=1;d+=2) go(u.x+d,u.y-1,nx,u.d); if(!body(u.x,u.y-1)) go(u.x,u.y,8,u.d); }
     else if(u.p<12){ go(u.x,u.y,nx,u.d); for(int d=-1;d<=1;d+=2) go(u.x+d,u.y,nx,u.d); }
     else { go(u.x,u.y+1,12,u.d); for(int d=-1;d<=1;d+=2) if((u.y&1)==0) go(u.x+d,u.y+1,12,u.d); }
     // triangle jump: a wall at one side at body height, away from it, never twice the same way
     for(int d=1;d<=2;d++){ int away=d==1?-1:1; int wx=away<0?u.x+2:u.x-1; if(u.d!=d&&wall(g(wx,u.y-2))&&wall(g(wx,u.y-1))) go(u.x+away,u.y-1,1,d); } } }

  if(goals.empty()){ printf("%s UNREACHED\n",name); continue; } vector<int> E(D.size(),-1),N(D.size(),-1); priority_queue<pair<int,int>,vector<pair<int,int>>,greater<pair<int,int>>> w; for(int k:goals){ E[k]=0; w.push({0,k}); }     // the easiest way, not the shortest: a jump off a wall counts like 250 steps
  while(!w.empty()){ int e=w.top().first,k=w.top().second; w.pop(); if(e>E[k]) continue; int kick=k/3%P==1&&k%3>0; for(int m:R[k]){ int n=e+1+(kick&&!(m/3%P==1&&m%3==k%3)?250:0); if(E[m]<0||n<E[m]){ E[m]=n; N[m]=k; w.push({n,m}); } } }
  printf("%s FIELD\n",name);
  for(int y=0;y<H;y++) for(int x=0;x<W;x++){ int k=id({x,y,0,0}); if(E[k]<0){ if(D[k]>=0) printf("%d %d 9999 14\n",x,y); continue; } int m=k,lx=x,ly=y,dir=-1,pass=0,side=0; double vx=0,vy=0;
    for(int n=0;n<60&&N[m]>=0;n++){ m=N[m]; int c=m/3/P,X=c%W,Y=c/W; if(abs(X-lx)>1||abs(Y-ly)>1){ if(n<4){ pass=16; vx=0; vy=(Y-ly); if(abs(X-lx)>40) vy=(Y%30>ly%30)?1:-1; } else { vx=lx-x; vy=ly-y; } break; } lx=X; ly=Y; vx=X-x; vy=Y-y; if(n<5&&Y==y) side=X-x; if(vx*vx+vy*vy>=100) break; }
    if(!pass){ int q=k,air=0,tx=x,ty=y; for(int n=0;n<24&&N[q]>=0;n++){ int c0=q/3/P; q=N[q]; int c=q/3/P,X=c%W,Y=c/W; if(abs(X-c0%W)>1||abs(Y-c0/W)>1) break; if(q/3%P) air=1; else if(air){ if(Y<=y-4){ side=0; if(abs(tx-x)>=2){ vx=tx-x; vy=ty-y; } else { vx=X-x; vy=Y-y; } } break; } else { tx=X; ty=Y; } } }     /* climbing: to the place to jump from, there to the next ledge */
    if(vx==0&&vy==0){ vx=gx-x; vy=gy-y; } if(vx||vy){ double t=atan2(vx,-vy)/3.14159265*4; dir=((int)floor(t+0.5)+8)%8; if(!pass&&side){ if(dir==4) dir=side>0?3:5; if(dir==0&&abs(side)>1) dir=side>0?1:7; } } /* straight up or down only where it begins at once */ printf("%d %d %d %d\n",x,y,E[k],(dir<0?15:dir)+pass); } for(int y=0;y<H;y++) for(int x=0;x<W;x++){ int best=-1; for(int d=0;d<3;d++){ int k=id({x,y,12,d}); if(E[k]>=0&&(best<0||E[k]<E[best])) best=k; } if(best<0) continue;   // falling: where to steer
    int m=best; while(N[m]>=0&&m/3%P==12) m=N[m]; int c=m/3/P,X=c%W,Y=c/W; if(m/3%P||Y-y<4) continue; int g0=y; while(g0<H&&g0-y<9&&!hold(x,g0)) g0++; if(Y-y<9&&g0-y<9) continue; bool jump=false; for(int i=-6;i<=6;i++) for(int j=0;j<9;j++) if(x+i>=0&&x+i+1<W&&y+j<H&&hold(x+i,y+j)&&body(x+i,y+j)) jump=true; if(jump) continue;   // a jump over a gap passes here: the arrow stays
    printf("%d %d %d %d\n",x,y,E[best],32+(X-x>=2?3:X-x<=-2?5:4)); }
  puts("END"); } }
