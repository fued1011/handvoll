"""Die Landschaft des Buchs: sanfte Hügel, Kugelbäume mit einzeln gesetzten Blättern, gestufte Felsen, Wiesen voller Blumen, Ranken im Vordergrund.
Je Gegend fünf Lagen in voller Farbe, 1024 Einheiten breit, ohne Naht. Tageszeit und Dunst gibt der Shader. Aufruf: python3 landschaft.py [gegend] -> ../l_*.png"""
import numpy as np, cv2, sys
from palette import hx, KONTUR
from sauber import aus
W=1024; K=3; H=(130,150,250,172,120); N=lambda t,s:np.sin(t*1.7+s)*.5+np.sin(t*3.9+s*2.1)*.3+np.sin(t*8.3+s*3.3)*.2
class Lage:
    def __init__(s,h): s.h=h; s.c=np.zeros((h*K,W*K,3),np.float32); s.a=np.zeros((h*K,W*K),np.float32); s.n=0
    def form(s,p,farbe,linie=.42,hoch=.55,rand=.20,zitter=.35,voll=False):
        """Fläche mit Pigmentrand, Weißhöhung oben links und Sepialinie; linie/zitter in Einheiten."""
        s.n+=1; f=hx(farbe) if isinstance(farbe,str) else farbe; p=np.array(p,float); q=np.r_[p,p[:1]]; l=np.r_[0,np.cumsum(np.hypot(*np.diff(q,axis=0).T))]; m=max(12,int(l[-1]/1.6)); t=np.linspace(0,l[-1],m,endpoint=False); p=np.c_[np.interp(t,l,q[:,0]),np.interp(t,l,q[:,1])]
        if zitter: p=p+np.c_[N(t*.22,s.n),N(t*.22,s.n+40)]*zitter
        x0,y0=np.floor(p.min(0)-4); x1,y1=np.ceil(p.max(0)+4); U=2; b,h=int((x1-x0)*K),int((y1-y0)*K)
        if b<2 or h<2: return
        M=np.zeros((h*U,b*U),np.uint8); cv2.fillPoly(M,[np.round((p-(x0,y0))*K*U*16).astype(np.int32)],255,cv2.LINE_AA,4); v=(M>127).astype(np.uint8); dn=cv2.resize(cv2.distanceTransform(v,cv2.DIST_L2,5),(b,h),interpolation=cv2.INTER_AREA)/(K*U); da=cv2.resize(cv2.distanceTransform(1-v,cv2.DIST_L2,5),(b,h),interpolation=cv2.INTER_AREA)/(K*U); a=cv2.resize(M,(b,h),interpolation=cv2.INTER_AREA).astype(np.float32)/255
        c=np.ones((h,b,3),np.float32)*f*(1-rand*np.exp(-dn/1.3))[...,None]
        if hoch: g=cv2.GaussianBlur(a,(0,0),2.2*K/2); q_=(np.roll(g,-3,0)-np.roll(g,3,0))+.6*(np.roll(g,-3,1)-np.roll(g,3,1)); yy,xx=np.mgrid[0:h,0:b]/K; ho=np.exp(-((dn-1.15)/.22)**2)*np.clip(q_*7,0,1)*np.clip(.55+N((xx+yy)*.35,s.n)*1.4,0,1); c+=(hx('fff8e0')-c)*(ho*hoch)[...,None]
        if linie: li=np.clip((linie-da)*K+.5,0,1); A=np.maximum(a,li); c=c*a[...,None]+KONTUR*(1-a[...,None])
        else: A=a
        for vx in((0,) if voll else (-W,0,W)):      # was über die ganze Breite geht, wird nicht wiederholt, sonst sieht man das Ende
            X0,Y0=int((x0+vx)*K),int(y0*K); u0,w0=max(X0,0),max(Y0,0); u1,w1=min(X0+b,W*K),min(Y0+h,s.h*K)
            if u1<=u0 or w1<=w0: continue
            z=(slice(w0-Y0,w1-Y0),slice(u0-X0,u1-X0)); o=(slice(w0,w1),slice(u0,u1)); al=A[z][...,None]; aus_=al+s.a[o][...,None]*(1-al); s.c[o]=(c[z]*al+s.c[o]*s.a[o][...,None]*(1-al))/np.maximum(aus_,1e-4); s.a[o]=aus_[...,0]
    def blatt(s,x,y,l,b,w,farbe,linie=0,hoch=0): t=np.linspace(0,np.pi,7); u=np.r_[-np.cos(t),np.cos(t[1:-1])]*l/2; v=np.r_[np.sin(t)**1.3,-np.sin(t[1:-1])**1.3]*b/2; c,e=np.cos(w),np.sin(w); s.form(np.c_[x+u*c-v*e,y+u*e+v*c],farbe,linie,hoch,0 if not linie else .15,0)
    def kreis(s,x,y,r,farbe,ry=None,**k): t=np.linspace(0,2*np.pi,40,endpoint=False); s.form(np.c_[x+np.cos(t)*r,y+np.sin(t)*(ry or r)],farbe,**k)
    def zug(s,p,b0,b1,farbe,**k): p=np.array(p,float); d=np.gradient(p,axis=0); d/=np.maximum(np.hypot(*d.T),1e-6)[:,None]; b=np.linspace(b0,b1,len(p))[:,None]/2; n=np.c_[-d[:,1],d[:,0]]*b; s.form(np.r_[p+n,(p-n)[::-1]],farbe,**k)
    def boden(s,f,farbe,**k): x=np.arange(-12,W+13,3.); s.form(np.r_[[(-12,s.h+9)],np.c_[x,[f(a) for a in x]],[(W+12,s.h+9)]],farbe,zitter=0,voll=True,**k)
    def sichere(s,n): cv2.imwrite(f'{aus}/{n}.png',(np.clip(np.dstack([s.c[...,::-1],s.a]),0,1)*255+.5).astype(np.uint8),[cv2.IMWRITE_PNG_COMPRESSION,9])
def welle(r,basis,*teile): ph=[r.uniform(0,6.28) for _ in teile]; return lambda x: basis+sum(h*np.sin(x*2*np.pi*n/W+p) for (n,h),p in zip(teile,ph))
def heller(f,k): c=hx(f) if isinstance(f,str) else f; return np.clip(c*k if k<1 else c+(hx('fff3c0')-c)*(k-1),0,1)
def kugelbaum(l,x,y,g,r,f='4f8f45'):
    l.form([(x-g*.07,y+2),(x-g*.035,y-g*.5),(x+g*.035,y-g*.5),(x+g*.07,y+2)],'8f5f38'); KR=[(.17,-.44,.19),(-.17,-.44,.19),(.28,-.66,.20),(-.28,-.66,.20),(0,-.84,.25)]
    for a,b,c in KR:
        t=np.linspace(0,2*np.pi,54,endpoint=False); z=1+.06*np.abs(np.sin(t*4.5)); l.form(np.c_[x+a*g+np.cos(t)*c*g*z,y+b*g+np.sin(t)*c*g*z],f,hoch=.4)
        if g>26:
            for i in range(int(5+g*.16*c/.22)): q=i*2.4; R=c*g*.76*np.sqrt((i+.5)/(5+g*.16*c/.22)); X,Y=np.cos(q)*R,np.sin(q)*R; l.blatt(x+a*g+X,y+b*g+Y,min(7,g*.075),min(3,g*.034),np.arctan2(Y,X)+r.uniform(-.4,.4),heller(f,1.42 if Y<X*.3 else 1.16))
def tanne(l,x,y,g,r,f='2f7058'):
    l.form([(x-g*.045,y+2),(x-g*.03,y-g*.2),(x+g*.03,y-g*.2),(x+g*.045,y+2)],'7d4c2c')
    for i in range(4):
        t=y-g*(.12+i*.20); b=g*(.27-.052*i); h=g*.36; z=[(x+b*(1-2*k/8),t-(0 if k%2 else -g*.035)) for k in range(9)]; l.form([(x,t-h)]+z,f,hoch=.45,zitter=.2)
        if g>40:
            for k in range(5): u=(k-2)/2.4; l.zug([(x+u*b*.25,t-h*.62),(x+u*b*.55,t-h*.34),(x+u*b*.82,t-h*.10)],min(1.3,g*.012),.3,heller(f,1.32),linie=0,hoch=0,rand=0,zitter=0)
def fels(l,x,y,g,r,f='b9a07c',hoehe=1.):
    """Gestufte Felsen, wie sie in alten Handschriften wachsen: schräge Platten mit heller Kante."""
    n=max(2,int(round(3*hoehe)))
    for i in range(n):
        u=i/n; b=g*(1-.62*u); X=x+g*.20*np.sin(i*2.1+x); t=y-g*.62*i*hoehe/ max(1,n/3)/1.0; h=g*.80; l.form([(X-b*.85,t+3),(X-b*.95,t-h*.55),(X-b*.55,t-h*.92),(X+b*.05,t-h),(X+b*.75,t-h*.80),(X+b*.98,t-h*.35),(X+b*.80,t+3)],heller(f,.88+.10*(i%2)),hoch=.6); l.form([(X-b*.55,t-h*.92),(X+b*.05,t-h),(X+b*.75,t-h*.80),(X+b*.30,t-h*.70),(X-b*.25,t-h*.74)],heller(f,1.45),linie=.25,hoch=0,zitter=.15)
def palme(l,x,y,g,r,f='4c8c50'):
    q=np.linspace(0,1,9); l.zug(np.c_[x+np.sin(q*1.5)*g*.13,y+2-q*g*.74],g*.10,g*.055,'a5713f'); X,Y=x+np.sin(1.5)*g*.13,y+2-g*.74
    for i in range(1,8): l.blatt(x+np.sin(i/8*1.5)*g*.13,y+2-i/8*g*.74,g*.085,g*.018,.2,'7d4c2c')
    for a in(-2.9,-.25,-2.45,-.7,-2.0,-1.15,-1.57): u=np.linspace(0,1,8); e=np.c_[X+np.cos(a)*u*g*.42,Y+np.sin(a)*u*g*.36+u**2*g*.17]; d=np.gradient(e,axis=0); d/=np.hypot(*d.T)[:,None]; b=(np.sin(np.pi*(u*.92+.06))*g*.055)[:,None]; m=np.c_[-d[:,1],d[:,0]]; l.form(np.r_[e+m*b,(e-m*b)[::-1]],f,hoch=.5,zitter=.15)
    for a in(-.4,.35): l.kreis(X+a*g*.09,Y+g*.045,g*.035,'d98a2c',hoch=.5)
def blume(l,x,y,g,r,farben):
    s=r.uniform(-.25,.25); q=np.linspace(0,1,5); l.zug(np.c_[x+s*g*q*q,y+1-q*g],.8,.5,'3f7a3e',linie=0,hoch=0,rand=0,zitter=0); X,Y=x+s*g,y+1-g
    for e in(-1,1): l.blatt(x+e*g*.16,y-g*.30,g*.36,g*.13,-e*.7,'5a9a48',.18)
    f=farben[r.integers(len(farben))]; n=5; R=max(1.0,g*.17)
    for i in range(n): a=i*2*np.pi/n+s; l.kreis(X+np.cos(a)*R,Y+np.sin(a)*R,R*.78,f,linie=.2,hoch=0,zitter=0)
    l.kreis(X,Y,R*.6,'f6c944' if f!='f6c944' else 'c4492f',linie=.15,hoch=0,zitter=0)
def busch(l,x,y,g,r,f):
    for i in range(5): a=(i-2)*.42+r.uniform(-.1,.1); q=np.linspace(0,1,6); b=g*r.uniform(.75,1.05); e=np.c_[x+(i-2)*g*.06+np.sin(a)*b*q,y+1.5-np.cos(a)*b*q+q*q*abs(a)*g*.22]; l.zug(e,g*.14,.3,heller(f,1+.12*(i%2)),linie=.28,hoch=.3,zitter=.1)
def ranke(l,x,y,g,spiegel,f,bl):
    """Akanthusranke vom Seitenrand."""
    t=np.linspace(0,1,40); R=g*(1-t)**.8*.52; a=-1.2+t*7.6; cx,cy=x+spiegel*g*.55,y-g*.52; P=np.c_[cx-spiegel*np.cos(a)*R,cy+np.sin(a+2.6)*R*.95]; st=np.c_[np.linspace(x,P[0,0],14),y+4+(P[0,1]-y-4)*np.linspace(0,1,14)**.8]; P=np.r_[st[:-1],P]; l.zug(P,g*.075,g*.03,f,linie=.35,zitter=.1)
    for i in range(8,len(P)-9,5): d=P[i+1]-P[i]; w=np.arctan2(d[1],d[0]); e=1 if (i//5)%2 else -1; l.blatt(P[i,0]-np.sin(w)*e*g*.09,P[i,1]+np.cos(w)*e*g*.09,g*.22,g*.10,w+e*1.0,heller(f,1.2),.3,.4)
    X,Y=P[-1]; [l.kreis(X+np.cos(i*1.257)*g*.075,Y+np.sin(i*1.257)*g*.075,g*.062,bl,linie=.3,hoch=.4,zitter=0) for i in range(5)]; l.kreis(X,Y,g*.05,'e6b43c',linie=.25,hoch=0,zitter=0)
def bueschel(l,f,farbe,r,n,tief,g=4.):
    for i in range(n):
        x=r.uniform(0,W); y=f(x)+5+r.uniform(0,1)**1.2*tief; k=.6+.6*(y-f(x))/tief
        for e in(-1,0,1): l.zug([(x+e*g*.14*k,y),(x+e*g*.26*k,y-g*.5*k),(x+e*g*.55*k,y-g*(.95-.2*abs(e))*k)],.75*k,.2,farbe,linie=0,hoch=0,rand=0,zitter=0)
G=dict(wiese=(kugelbaum,('9dbb8a','7ba765','4f8a48'),('5b9a4a','4b8a50','86a83f')),wald=(tanne,('86ab96','5a8d74','356b52'),('2f7058','3d7f58','28604f')),wueste=(palme,('e8bd86','dca064','c9824a'),('4c8c50','5d9648','3f7f58')))
G['pass']=(tanne,('b4bfd6','93a6c0','6f8a9c'),('3a6c72','487d80','2f5c68'))
BL=dict(wiese=('cf3322','f3e4c4','3f6fc0','f6c944','eda08c'),wald=('f3e4c4','8d5bb5','cf3322','fdf4dc'),wueste=('cf3322','f6c944','e8842c'),**{'pass':('f3e4c4','3f86c6','8d5bb5','fdf4dc')})
if __name__=='__main__':
  for g_i,g in enumerate(('wiese','wald','pass','wueste')):
    if len(sys.argv)>1 and g!=sys.argv[1]: continue
    r=np.random.default_rng(g_i+21); B,GR,BF=G[g]; L=[Lage(h) for h in H]; fb=lambda:BF[r.integers(len(BF))]
    l=L[0]
    if g in('pass','wueste'):
        f=welle(r,112,(2,6),(5,3))
        for x in np.arange(40,W,92 if g=='pass' else 150): fels(l,x+r.uniform(-18,18),124,r.uniform(24,38)*(1.15 if g=='pass' else 1),r,'c3cbdc' if g=='pass' else 'eab57c',r.uniform(1.0,1.45))
        l.boden(f,GR[0])
    else: l.boden(welle(r,62,(2,20),(3,12),(7,4)),heller(GR[0],1.12)); l.boden(welle(r,88,(3,12),(4,8)),GR[0])
    l=L[1]; f=welle(r,78,(2,12),(3,9),(5,4)); xs=np.sort(r.uniform(0,W,dict(wiese=24,wald=64,wueste=8).get(g,34)))
    for x in xs[::2]: B(l,x,f(x)+5,r.uniform(18,32),r,heller(fb(),1.12))
    l.boden(f,GR[1]); bueschel(l,f,heller(GR[1],.80),r,150,70,4.2); bueschel(l,f,heller(GR[1],1.35),r,90,70,3.4)
    for x in xs[1::2]: B(l,x,f(x)+16,r.uniform(20,34),r,fb())
    l=L[2]; f=welle(r,216,(2,4),(5,2)); l.boden(f,GR[2])
    for x0 in dict(wiese=(90,430,760),wald=(60,270,480,700,900),wueste=(120,520,830)).get(g,(80,360,640,880)):
        for i in range(r.integers(1,4) if g!='wueste' else 1): x=x0+i*46+r.uniform(-12,12); B(l,x,f(x)+4,r.uniform(74,128)*(.85 if g=='wueste' else 1),r,fb())
        if g in('pass','wueste'): fels(l,x0+90,f(x0+90)+6,r.uniform(12,20),r,'b9b4bc' if g=='pass' else 'd99a62',1.0)
    l=L[3]; gras=heller(GR[2],.92); l.boden(lambda x:15+1.4*np.sin(x*2*np.pi*9/W),gras); weg=dict(wiese='e2bd84',wald='cda877',wueste='efc487').get(g,'d3cbc4'); l.form(np.r_[[(-12,190)],[(x,31+1.0*np.sin(x*2*np.pi*13/W)) for x in np.arange(-12,W+13,4.)],[(W+12,190)]],weg,zitter=0,rand=.12,voll=True)
    for i in range(110 if g!='wueste' else 45): x=r.uniform(0,W); blume(l,x,r.uniform(20,31),r.uniform(6,10.5),r,BL[g])
    for i in range(34): x,y=r.uniform(0,W),r.uniform(42,165); l.kreis(x,y,r.uniform(1.6,4.2)*(y/80),heller(weg,1.35),r.uniform(1,1.9)*(y/80),linie=.25,hoch=0)
    for y in(54,78,108):
        x=r.uniform(0,60)
        while x<W-60: b=r.uniform(30,110); l.zug(np.c_[np.linspace(x,x+b,9),y+N(np.linspace(0,3,9),x)*.8],.9,.3,heller(weg,.84),linie=0,hoch=0,rand=0,zitter=0); x+=b+r.uniform(30,120)
    l=L[4]; f=welle(r,106,(3,3),(7,2)); xs=np.sort(r.uniform(0,W,46))
    for i,x in enumerate(xs):
        if i%6==0: ranke(l,x,f(x)+3,r.uniform(34,52),1 if i%12 else -1,heller(BF[0],.92),BL[g][(i//6)%len(BL[g])])
        elif i%2: busch(l,x,f(x)+3,r.uniform(11,20),r,heller(BF[i%3],.9))
        else: blume(l,x,f(x)+3,r.uniform(15,25),r,BL[g])
    l.boden(f,heller(GR[2],.74))
    for i,l in enumerate(L): l.sichere(f'l_{g}_{i+1}')
    print(g,flush=True)
