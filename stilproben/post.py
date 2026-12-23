import numpy as np, cv2, math
r=np.random.default_rng(5); H,W=1080,1920
lade=lambda n: cv2.cvtColor(cv2.imread(n)[...,:3],cv2.COLOR_BGR2RGB).astype(np.float32)/255
c,ton,nrm=lade('c.png'),lade('ton.png'),lade('nrm.png')
yy,xx=np.mgrid[0:H,0:W].astype(np.float32); blur=lambda a,s: cv2.GaussianBlur(a,(0,0),s)
def rausch(h,w,sk,saat=1,sy=1.):
    q=np.random.default_rng(saat); s=np.zeros((h,w),np.float32); a=.5
    while sk>2: g=q.random((int(h/sk/sy)+3,int(w/sk)+3)).astype(np.float32); s+=a*cv2.resize(g,(w,h),interpolation=cv2.INTER_CUBIC); sk/=2; a*=.5
    return s
lum=lambda a:a@np.array([.3,.59,.11],np.float32)
wagen=np.zeros((H,W),np.float32); cv2.rectangle(wagen,(440,345),(1215,798),1,-1); wagen=blur(wagen,6)
kreis=((xx-752)**2+(yy-672)**2<82**2).astype(np.float32); 
glutmaske=np.clip((c[...,0]-.55)*3,0,1)*np.clip((c[...,0]-c[...,2])*4,0,1)*np.clip(ton[...,0]*0+1,0,1)*wagen
# --- Flammen als Zungen aus Rauschen, im Ofen
def flammen(hoehe,saat):
    u=(xx-752)/80; v=(748-yy)/150; n=rausch(H,W,46,saat,2.2); n2=rausch(H,W,20,saat+1,2.4); f=(1-u*u)*(.35+1.1*n)+.35*(n2-.5)-v*hoehe
    return np.clip(f*2.2,0,1)*(v>-.05)*kreis
def farbe(t): # Temperatur -> Farbe
    st=np.array([[0,0,0],[.35,.03,.0],[.86,.16,.02],[1,.46,.07],[1,.76,.28],[1,.95,.72]],np.float32); q=np.clip(t,0,1)*5; i=np.minimum(q.astype(int),4); f=(q-i)[...,None]; return st[i]*(1-f)+st[i+1]*f
stab=(lum(ton)<.0)
gitter=np.zeros((H,W),np.float32)
for i,x in enumerate((698,725,752,779,806)): cv2.line(gitter,(x,600),(x,748),1,6,cv2.LINE_AA)
def rauchfahne(x0,y0,l,saat,wind=.0011,stark=1.):
    d=np.maximum(0,(y0-yy)); m=x0-wind*d**2-20*np.sin(d/90+saat); b=14+d*.26; n=rausch(H,W,120,saat); return np.exp(-((xx-m)/b)**2)*np.clip((n-.33)*2.3,0,1)*np.clip(d/30,0,1)*np.clip(1-d/l,0,1)*stark
fahne=np.clip(rauchfahne(1512,398,480,3,.0022,1.0)+rauchfahne(1112,15,60,4),0,1)
eisdampf=rauchfahne(830,400,60,8,0,.8)
# ============ C: Diorama
g=c.copy(); fl=flammen(.78,11); T=fl
halb=(lum(ton)**.9)[...,None]; g=g*(1+wagen[...,None]*.55*halb)+wagen[...,None]*halb*np.array([.055,.034,.020])*1.25
heiss=np.clip((c[...,0]-.62)*4,0,1)*wagen*(1-kreis)*(c[...,0]-c[...,2]>.10)*(((xx>915)&(xx<1032)&(yy>446)&(yy<486))|((xx>918)&(xx<956)&(yy>580)&(yy<630))); hf=farbe(np.clip(.48+.42*blur(lum(c),3)*rausch(H,W,30,21)*1.5,0,1)); g=g*(1-heiss[...,None])+hf*heiss[...,None]
bett=np.clip((750-yy)/60,0,1); ofen=farbe(np.clip(T*.95+.22*np.exp(-((yy-735)/26)**2)*(1+rausch(H,W,16,9)),0,1)); g=g*(1-kreis[...,None])+ofen*kreis[...,None]; k=(gitter*kreis)[...,None]; g=g*(1-k)+k*np.array([.07,.035,.02])
ring_=((np.hypot(xx-752,yy-672)>80)&(np.hypot(xx-752,yy-672)<101)).astype(np.float32)
f=fahne[...,None]; hell=.30+.42*rausch(H,W,60,30); warm=np.exp(-((yy-398)/60)**2)*np.exp(-((xx-1512)/70)**2)
g=g*(1-f*.78)+f*.78*(np.dstack([hell*.62,hell*.68,hell*.80])+warm[...,None]*np.array([.5,.22,.05]))
e=eisdampf[...,None]*.5; g=g*(1-e)+e*np.array([.62,.76,.88])
funken=np.zeros((H,W,3),np.float32)
def funke(x,y,l,w,st,rad=1.6):
    cv2.line(funken,(int(x*8),int(y*8)),(int((x-math.cos(w)*l)*8),int((y-math.sin(w)*l)*8)),(1.0*st,.50*st,.12*st),max(1,int(rad)),cv2.LINE_AA,3)
for i in range(70): t=r.random(); funke(1500-600*t**1.5+r.normal(0,26),385-300*t+r.normal(0,30),r.uniform(1,7),r.uniform(2.6,3.9),(1-t)*r.uniform(.5,2.2),r.uniform(1,3))
for i in range(46): w=r.uniform(-2.9,-.2); d=abs(r.normal(0,60)); funke(936+math.cos(w)*d,612+math.sin(w)*d*.8+d*d*.002,r.uniform(2,12),w,r.uniform(.7,2.4),r.uniform(1,2.6))
for i in range(26): funke(752+r.normal(0,60),600-abs(r.normal(0,40)),r.uniform(1,8),-1.5+r.normal(0,.4),r.uniform(.6,2),r.uniform(1,2.4))
g=g+funken
hl=np.clip(g-.62,0,3); g=g+blur(hl,7)*.55+blur(hl,30)*.75+blur(hl*np.array([1.2,.8,.45]),95)*1.2
v=1-.62*np.clip(np.hypot((xx-900)/1180,(yy-560)/760)-.35,0,1)**1.4; g=g*v[...,None]
L=lum(g)[...,None]; g=g*(1+.10*(1-L))+(g-L)*.22; g=np.clip(g,0,1); g=g**1.12; g=g*np.array([1.03,1,.97])+np.array([.0,.004,.010])
g+=blur(r.normal(0,1,(H,W)).astype(np.float32),.7)[...,None]*.014
C=np.clip(g,0,1); speicher=lambda n,a: cv2.imwrite(n,cv2.cvtColor((np.clip(a,0,1)*255).astype(np.uint8),cv2.COLOR_RGB2BGR))
speicher('Stil_1_Diorama.png',C)
# ============ A: Radierung, schwarz mit Knochenweiß, Rot nur für Hitze
S=2; up=lambda a,i=cv2.INTER_CUBIC: cv2.resize(a,(W*S,H*S),interpolation=i)
N=blur(nrm,.8); kx=np.abs(np.roll(N,1,1)-np.roll(N,-1,1)).sum(2)+np.abs(np.roll(N,1,0)-np.roll(N,-1,0)).sum(2); kante=np.clip((up(kx)-.30)*4,0,1)
licht=lum(ton); tief=np.clip(1-lum(c)*0,0,1); innen=wagen; fern=(yy<800)*(1-wagen)
li=licht.copy(); li=li*.95-.10; li[licht<.17]=0; li=li*(1-.0*fern)
li=np.clip((li-.12)*1.35,0,1)**1.25; li=up(li)
nx,ny=up(N[...,0]*2-1),up(N[...,2]*2-1); X,Y=np.meshgrid(np.arange(W*S,dtype=np.float32),np.arange(H*S,dtype=np.float32))
wob=up(rausch(H,W,70,40))*16; win=np.round(np.arctan2(ny,nx+1e-4)/(math.pi/8))*(math.pi/8)
flach=(np.hypot(nx,ny)<.35); win=np.where(flach,.9,win+math.pi/2)
def linien(w,ab): u=X*np.sin(w)-Y*np.cos(w)+wob; return np.abs(((u/ab)%1)-.5)*2
l1=linien(win,9.5); l2=linien(win+1.1,9.5); korn=up(rausch(H,W,5,50)+.15)
tinte=np.clip((li*1.5-l1)*5+.5*(korn-.45),0,1); tinte=np.maximum(tinte,np.clip((li*1.5-.72-l2)*5,0,1)); tinte[li>.9]=1
tinte=np.clip(tinte*(1-kante*1.0*(li>.42)),0,1); rand=np.clip(kante*up(np.clip((licht-.15)*3,0,1))*(li<=.42),0,1)*.85; tinte=np.maximum(tinte,rand)
waerme=up(blur(np.clip((ton[...,0]-ton[...,2])*2.0-.42,0,1),4)+np.clip(kreis+heiss,0,1)); waerme=np.clip(waerme*1.4,0,1); kalt=up(blur(np.clip((ton[...,1]-ton[...,0])*5-.35,0,1)*wagen,2))
knochen=np.array([.90,.85,.74]); rot=np.array([.93,.25,.09]); blau=np.array([.36,.74,.74]); schwarz=np.array([.043,.038,.043])
fb=knochen*(1-waerme[...,None])+rot*waerme[...,None]; fb=fb*(1-kalt[...,None])+blau*kalt[...,None]
A=schwarz*(1-tinte[...,None])+fb*tinte[...,None]
Tu=up(T); kr=up(kreis); fz=np.zeros_like(A)+schwarz; 
for s_,f_ in((.10,(.62,.10,.05)),(.32,rot),(.58,(.98,.55,.20)),(.82,knochen)): fz[Tu+.10*(l1-.5)>s_]=f_
fz[(up(gitter)>.5)]=schwarz; A=np.where((kr>.5)[...,None],fz,A)
sch=np.zeros((H,W),bool); sch[236:304,630:1026]=True; tx=up((lum(c)-blur(lum(c),14))*sch*1.0); A=np.where((tx>.055)[...,None],knochen,A)
hu=up(heiss); A=np.where((hu>.5)[...,None],np.where((l1>.62)[...,None],np.array([.98,.55,.20]),rot),A)
fu=up(lum(funken)); A=np.where((fu>.25)[...,None],np.array([1,.62,.28]),A)
# Mond als ausgesparte Fläche
md=np.hypot(X-1390*S,Y-190*S)/S; frei=(up(licht)<.17)&(up(fahne)<9); mo=(md<105)&frei; A=np.where(mo[...,None],np.where((np.abs(((Y+wob)/11)%1-.5)*2>.18+.5*np.clip((X/S-1390)/105,-.3,1))[...,None],knochen,schwarz),A)
hof=frei&~mo; A=np.where((hof&(np.abs(((md+wob*.4)/13)%1-.5)*2>.80+.24*np.clip((md-105)/420,0,1)))[...,None],knochen*.72,A)
ra_=up(fahne); l3=np.abs(((X*.45+Y+wob*5)/11)%1-.5)*2; A=np.where((ra_>.12)[...,None],np.where(((ra_*1.5+up(hell)*.5)>l3)[...,None],knochen*.93,schwarz),A)
A=cv2.resize(A.astype(np.float32),(W,H),interpolation=cv2.INTER_AREA); A+=((rausch(H,W,3.9,60)-.3)*.035)[...,None]; speicher('Stil_2_Radierung.png',A)
# ============ B: Pixel mit Körnersimulation
w,h=480,270; p=cv2.resize(C*0+np.clip(c*(1+wagen[...,None]*.9*halb)+wagen[...,None]*halb*np.array([.06,.036,.022])*1.4,0,1),(w,h),interpolation=cv2.INTER_AREA)
p=np.clip(p+(p-blur(p,1.1))*1.3,0,1); p=np.clip((p-.03)*1.12,0,1)**1.1
kp=cv2.resize(kx,(w,h),interpolation=cv2.INTER_AREA); p*=(1-np.clip(kp-.35,0,.5))[...,None]
pal=np.array([[int(q[i:i+2],16)/255 for i in(0,2,4)] for q in '0b0a14 14142a 1c2440 27375a 38507a 5574a0 86a5c4 c3d8e0 1a0f12 2c181a 472420 6b3628 94512f bd7a45 e0ab6c f5dda6 3a0d14 6e1720 a8291f dd4a1c f88a2a ffc850 fff2b8 0f3a40 1c6b6c 38a79a 8be0c4 3b3a44 5d5a66 8a8890 bcbcc0 7c4a4a b27468'.split()],np.float32)
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]],np.float32)/16-.47; di=np.tile(B4,(h//4+1,w//4+1))[:h,:w,None]
def rast(a,k=.055): q=np.clip(a+di*k,0,1); gew=np.array([1.0,1.25,.85]); return ((q[:,:,None,:]-pal[None,None])*gew).__pow__(2).sum(3).argmin(2)
idx=rast(p.astype(np.float32)); hz=cv2.resize(heiss,(w,h),interpolation=cv2.INTER_AREA)>.5; br=r.random((h,w)); idx[hz]=np.where(br[hz]<.45,20,np.where(br[hz]<.8,21,22))
kz=cv2.resize(kreis,(w,h),interpolation=cv2.INTER_AREA)>.5
# Feuer als Zellautomat im Ofen
f=np.zeros((h,w)); 
for s in range(160):
    f[185:188,170:206]=r.uniform(.75,1,(3,36)); q=np.roll(f,-1,0); sh=r.integers(-1,2,(h,w)); ix=np.clip(np.arange(w)[None]+sh,0,w-1); f=np.clip(q[np.arange(h)[:,None],ix]-r.uniform(0,.055,(h,w)),0,1); f[~kz]=0
st=np.digitize(f,[.08,.25,.42,.58,.74,.88]); fm=np.array([8,16,18,19,20,21,22])[st]; idx[kz]=fm[kz]; idx[(cv2.resize(gitter,(w,h),interpolation=cv2.INTER_AREA)>.45)&kz]=8
fp=cv2.resize(fahne,(w,h),interpolation=cv2.INTER_AREA)+di[...,0]*.35; hp=cv2.resize(hell,(w,h))+di[...,0]*.10; ra=np.where(hp>.60,30,np.where(hp>.50,29,np.where(hp>.42,28,27))); idx=np.where(fp>.34,ra,idx)
def korn_(x,y,i): 
    if 0<=int(x)<w and 0<=int(y)<h: idx[int(y),int(x)]=i
for i in range(90): t=r.random(); korn_(375-150*t**1.5+r.normal(0,7),96-75*t+r.normal(0,7),r.choice((19,20,21)))
for i in range(60): a=r.uniform(-2.9,-.2); d=abs(r.normal(0,13)); korn_(233+math.cos(a)*d,152+math.sin(a)*d+d*d*.02,r.choice((19,20,21,22)))
for i in range(46): korn_(188+r.normal(0,15),148-abs(r.normal(0,8)),r.choice((18,19,20,21)))
for x in range(195,221):         # Eis taut: Wasser läuft und sammelt sich auf dem Brett
    if r.random()<.5: korn_(x,120,26 if r.random()<.4 else 25)
    if r.random()<.75: korn_(x,121,25)
for x,y0,y1 in((199,121,127),(214,121,125)):
    for y in range(y0,y1): korn_(x,y,25)
for i in range(70): korn_(207+r.normal(0,11),96-abs(r.normal(0,8)),r.choice((6,7,30)))
B=pal[idx]; gl=np.zeros((h,w,3),np.float32); m=np.isin(idx,[19,20,21,22]); gl[m]=B[m]; gl=blur(gl,9)*.55+blur(gl,3)*.18; B=np.clip(B+gl*np.array([1,.55,.25]),0,1)
B=cv2.resize(B.astype(np.float32),(W,H),interpolation=cv2.INTER_NEAREST); speicher('Stil_3_Pixel.png',B)
