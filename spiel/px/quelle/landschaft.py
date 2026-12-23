"""Wiederholbare Streifen je Gegend und Tiefe aus den gerenderten Bäumen und Steinen. Zwei Bildpunkte je Einheit: Der Hintergrund darf weicher sein als der Wagen.
Aufruf: python3 landschaft.py (nach wagen.py)"""
import numpy as np, cv2, os, random, math
from packen import klein, saum
hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..'); W=2048; S=2
def lade(n,k,weich=0):
    im=cv2.imread(f'/tmp/px/{n}.png',-1).astype(np.float32)/255; a=im[...,3]; c=im[...,:3]*a[...,None]
    a=klein(a,k); c=klein(c,k)
    if weich: a=cv2.GaussianBlur(a,(0,0),weich); c=cv2.GaussianBlur(c,(0,0),weich)
    return np.dstack([c/np.maximum(a,1e-3)[...,None],a])
def setze(z,s,x,y,ton=1.):
    h,w=s.shape[:2]; y0=y-h; a0=max(0,-y0); a1=min(h,z.shape[0]-y0)
    if a1<=a0: return
    ix=(np.arange(w)+x)%W; al=s[a0:a1,:,3:]; alt=z[y0+a0:y0+a1][:,ix]; A=al+alt[...,3:]*(1-al); c=(s[a0:a1,:,:3]*ton*al+alt[...,:3]*alt[...,3:]*(1-al))/np.maximum(A,1e-4); z[y0+a0:y0+a1,ix]=np.dstack([c,A])
def welle(r,n,h):
    x=np.arange(W)/W*2*math.pi; y=np.zeros(W)
    for i in range(1,n): y+=np.sin(x*i+r.uniform(0,6.28))*r.uniform(.4,1)/i**.9
    return y*h*S
def rausch(h,w,k,r):
    k*=S; q=np.random.default_rng(r).random((h//k+3,w//k)).astype(np.float32); q=np.hstack([q[:,-2:],q,q[:,:2]]); return cv2.resize(q,((w//k+4)*k,(h//k+3)*k),interpolation=cv2.INTER_CUBIC)[k:h+k,2*k:w+2*k]
def fbm(h,w,k,r): return rausch(h,w,k,r)*.5+rausch(h,w,max(1,k//2),r+1)*.28+rausch(h,w,max(1,k//4),r+2)*.22
def sp(n,z): cv2.imwrite(f'{aus}/{n}.png',(np.clip(np.dstack([saum(z[...,:3].astype(np.float32),z[...,3].astype(np.float32)),z[...,3]]),0,1)*255+.5).astype(np.uint8),[cv2.IMWRITE_PNG_COMPRESSION,9])
def glatt(l,n): return np.convolve(np.pad(l,60,mode='wrap'),np.ones(n)/n,'same')[60:-60]
def verzerrt(g,H,r):   # Licht- und Schattenseite greifen in Graten ineinander
    yy=np.arange(H)[:,None]; x=np.arange(W)[None]+(fbm(H,W,34,r+40)-.5)*300*np.clip(yy/(H*.5),.15,1)+(rausch(H,W,6,r+44)-.5)*46; return cv2.GaussianBlur(np.interp(x.ravel()%W,np.arange(W),g).reshape(H,W).astype(np.float32),(0,0),2.)
def huegel(z,lin,ton,r,zackig=0):
    H=z.shape[0]; yy=np.arange(H)[:,None]; m=np.clip(yy-lin[None]+.5,0,1)[...,None]; t=np.maximum(0,yy-lin[None]); n=fbm(H,W,16,r); g=np.gradient(glatt(lin,31 if zackig else 21))[None]
    if zackig: g=verzerrt(g[0],H,r)*.62
    l=.46+np.clip(g*.35*(1 if zackig else .6),-.22,.26)+(n-.5)*.34-np.clip(t/(160*S),0,.2); l+=.16*np.exp(-t/(5*S)); c=np.dstack([l*ton[0],l*ton[1],l*ton[2]]); z[...,:3]=c*m+z[...,:3]*(1-m); z[...,3]=np.maximum(z[...,3],m[...,0])
def berg(r,b,h):
    y=np.full(W,999.)
    for i in range(b):
        x0=r.randrange(W); hh=h*S*r.uniform(.55,1.); s1,s2=r.uniform(.7,1.3),r.uniform(.7,1.3); d=(np.arange(W)-x0+W//2)%W-W//2; y=np.minimum(y,-(hh-np.where(d<0,-d*s1,d*s2)))
    k=np.zeros(W)
    for st,am in((64,7),(32,4),(16,2.4),(8,1.4)): q=np.array([r.gauss(0,1) for _ in range(W//st)]); k+=np.interp(np.arange(W)/st,np.arange(W//st+1),np.append(q,q[0]))*am
    return glatt(np.minimum(y,0)+k,3)
KA=['k_kahl_%d'%i for i in range(4)]; TA=['k_tanne_%d'%i for i in range(4)]
GEG={'wiese':(KA,(1,1,1),0),'wald':(TA+['k_kahl_1'],(.9,1.05,.95),0),'pass':(TA,(1.15,1.05,1),1),'wueste':(['k_kahl_2','k_kahl_0'],(.75,.95,1.2),2)}
def baue(g,saat):
    b,ton,art=GEG[g]; r=random.Random(saat); cache={}
    def L(n,k,w=0):
        if (n,k,w) not in cache: cache[n,k,w]=lade(n,k,w)
        return cache[n,k,w]
    # 1 Ferne
    H=130*S; z=np.zeros((H,W,4),np.float32)
    if art==1: lin=berg(r,16,120)+128*S
    elif art==2:
        lin=np.full(W,112.*S)
        for i in range(9): x=r.randrange(W); w=r.randrange(40,130)*S; h=r.uniform(20,85)*S; ix=(np.arange(w)+x)%W; u=np.abs(np.arange(w)-w/2)/(w/2); lin[ix]=np.minimum(lin[ix],112*S-h*np.clip((1-u)*9,0,1)**.6)
        lin+=welle(r,9,2)+welle(r,40,1.2)
    else: lin=62*S+welle(r,7,16)
    huegel(z,lin,ton,saat,art==1)
    if art==1:
        yy=np.arange(H)[:,None]; tief=(10+26*fbm(H,W,10,5))*S; s=np.clip((lin[None]+tief-yy)/3,0,1)*np.clip((78*S-lin[None])/(8*S),0,1); g_=np.clip(verzerrt(np.gradient(glatt(lin,25)),H,saat)*2+.5,0,1)[...,None]; f=np.array([.95,.89,.84])*g_+np.array([.66,.57,.51])*(1-g_); z[...,:3]=z[...,:3]*(1-s[...,None])+f*s[...,None]
    z[...,:3]=cv2.GaussianBlur(z[...,:3],(0,0),1.2); sp(f'l_{g}_1',z)
    # 2 ferner Baumgürtel, halbe Größe, etwas unscharf
    z=np.zeros((150*S,W,4),np.float32); lin=128*S+welle(r,6,5); n={0:30,1:26,2:7}[art] if g!='wald' else 60
    for i in range(n): x=r.randrange(W); s=L(r.choice(b),2,.8); setze(z,s if r.random()<.5 else s[:,::-1],x,int(lin[(x+s.shape[1]//2)%W])+4*S,r.uniform(.8,1.1))
    huegel(z,lin,ton,saat+3); sp(f'l_{g}_2',z)
    # 3 nahe Bäume, volle Größe
    z=np.zeros((250*S,W,4),np.float32); lin=226*S+welle(r,6,4); n={0:9,1:8,2:5}[art] if g!='wald' else 15
    for i in range(n): x=int((i+r.uniform(-.25,.25))*W/n); s=L(r.choice(b),1); setze(z,s if r.random()<.5 else s[:,::-1],x,int(lin[(x+s.shape[1]//2)%W])+5*S,r.uniform(.85,1.1))
    huegel(z,lin,ton,saat+6)
    if g=='wiese':
        for i in range(5): setze(z,L('k_zaun',1),(200+i*94)*S,int(lin[(247+i*94)*S])+5*S)
        setze(z,L('k_schild',1),700*S,int(lin[724*S])+8*S)
    for i in range(16): x=r.randrange(W); s=L('k_fels_%d'%r.randrange(3),1); setze(z,s,x,int(lin[(x+30*S)%W])+10*S,r.uniform(.8,1))
    for i in range({0:150,1:50,2:40}[art] if g!='wald' else 100): x=r.randrange(W); s=L('k_gras_%d'%r.randrange(3),1 if r.random()<.5 else 2); setze(z,s,x,int(lin[(x+20*S)%W])+(6+r.randrange(8))*S,r.uniform(.8,1.15))
    sp(f'l_{g}_3',z)
    # 4 Straße: Erde mit zwei Fahrspuren
    O=22; H=(150+O)*S; yy=np.arange(H)[:,None]/S-O; n=fbm(H,W,30,saat+9)*.30+fbm(H,W,5,saat+10)*.35+rausch(H,W,1,saat+13)*.35; q=np.random.default_rng(saat).random((H,W)).astype(np.float32); n=n+(cv2.GaussianBlur(q,(0,0),.7)-.5)*.9; l=.30+(n-.5)*.40
    for y0,b0 in((26,5),(58,7)): q=(yy-(y0+welle(r,5,.7)[None]))/b0; l=l*(1-.34*np.exp(-q**4)); l=l*(1+.16*np.exp(-((q-1.35)/.35)**2)*(n+.2))
    l=l*(1-np.clip((yy-70)/140,0,.6)); kante=6+welle(r,14,.8)+(rausch(1,W,3,saat+12)[0]-.5)*4; z=np.dstack([l*.80*ton[0],l*.84*ton[1],l*.98*ton[2],np.clip((yy-kante[None])/1.5,0,1)]).astype(np.float32)
    for i in range(420): x=r.randrange(W); y=r.randrange((12+O)*S,H); s=L('k_fels_%d'%r.randrange(3),4 if r.random()<.10 else 8 if r.random()<.35 else 16); setze(z,s,x,y,r.uniform(.45,.85))
    for i in range(130): x=r.randrange(W); s=L('k_gras_%d'%r.randrange(3),1 if r.random()<.6 else 2); setze(z,s,x,(11+O+r.randrange(6))*S if r.random()<.7 else r.randrange((84+O)*S,H),r.uniform(.6,1))
    sp(f'l_{g}_4',z)
    # 5 Vordergrund, dunkel und unscharf, weil ganz nah
    z=np.zeros((120*S,W,4),np.float32)
    def gross(s,f): return cv2.GaussianBlur(cv2.resize(s,None,fx=f,fy=f,interpolation=cv2.INTER_CUBIC),(0,0),2.4)
    for i in range(44): x=r.randrange(W); s=gross(L('k_gras_%d'%r.randrange(3),1),r.uniform(1.6,2.4)); setze(z,np.clip(s,0,1),x,(122+r.randrange(12))*S,.28)
    for i in range(5): x=r.randrange(W); s=gross(L('k_fels_%d'%r.randrange(3),1),2); setze(z,np.clip(s,0,1),x,130*S,.28)
    sp(f'l_{g}_5',z)
for i,g in enumerate(GEG): baue(g,40+i*7)
