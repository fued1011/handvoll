"""Wiederholbare Streifen je Gegend und Tiefe aus den gerenderten Bäumen und Steinen. Aufruf: python3 landschaft.py (nach wagen.py)"""
import numpy as np, cv2, os, random, math
hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..'); W=1024
from packen import klein
def lade(n,k):
    im=cv2.imread(f'/tmp/px/{n}.png',-1).astype(np.float32)/255; a=klein(im[...,3],k); c=klein(im[...,:3]*im[...,3:],k)/np.maximum(a,1e-3)[...,None]; return np.dstack([c,(a>(.42 if k<4 else .33)).astype(np.float32)])
def setze(z,s,x,y,ton=1.):
    h,w=s.shape[:2]; y0=y-h
    for j in range(h):
        if 0<=y0+j<z.shape[0]:
            ix=(np.arange(w)+x)%W; m=s[j,:,3]>.5; z[y0+j,ix[m],:3]=s[j,m,:3]*ton; z[y0+j,ix[m],3]=1
def welle(r,n,h):  # wiederholbare Linie
    x=np.arange(W)/W*2*math.pi; y=np.zeros(W)
    for i in range(1,n): y+=np.sin(x*i+r.uniform(0,6.28))*r.uniform(.4,1)/i**.9
    return y*h
def rausch(h,w,k,r): q=np.random.default_rng(r).random((h//k+2,w//k)).astype(np.float32); q=np.hstack([q,q[:,:1]]); return cv2.resize(q,(w+k,h+2*k),interpolation=cv2.INTER_LINEAR)[k//2:h+k//2,k//2:w+k//2]
def sp(n,z): cv2.imwrite(f'{aus}/{n}.png',(np.clip(z,0,1)*255).astype(np.uint8))
def huegel(z,lin,ton,r,zackig=0):
    yy=np.arange(z.shape[0])[:,None]; m=yy>=lin[None]; t=yy-lin[None]; n=rausch(z.shape[0],W,8,r)*.6+rausch(z.shape[0],W,3,r+1)*.4; li=np.convolve(np.pad(lin,20,mode="wrap"),np.ones(9 if zackig else 5)/(9 if zackig else 5),"same")[20:-20]; g=np.gradient(li)[None]; l=.50+np.clip(g*.35*(1 if zackig else .6),-.25,.3)+(n-.5)*.30-np.clip(t/160,0,.2); c=np.dstack([l*ton[0],l*ton[1],l*ton[2]]); z[...,:3]=np.where(m[...,None],c,z[...,:3]); z[...,3]=np.where(m,1,z[...,3])
def berg(r,b,h):
    y=np.full(W,999.)
    for i in range(b):
        x0=r.randrange(W); hh=h*r.uniform(.55,1.); s1,s2=r.uniform(.7,1.3),r.uniform(.7,1.3); d=(np.arange(W)-x0+W//2)%W-W//2; y=np.minimum(y,-(hh-np.where(d<0,-d*s1,d*s2)))
    k=np.array([r.gauss(0,1) for _ in range(W//4)]); return np.minimum(y,0)+np.round(np.repeat(k,4)*1.6+np.array([r.gauss(0,.6) for _ in range(W)]))
KA=['k_kahl_%d'%i for i in range(4)]; TA=['k_tanne_%d'%i for i in range(4)]
GEG={'wiese':(KA,(1,1,1),0),'wald':(TA+['k_kahl_1'],(.9,1.05,.95),0),'pass':(TA,(1.15,1.05,1),1),'wueste':(['k_kahl_2','k_kahl_0'],(.75,.95,1.2),2)}
def baue(g,saat):
    b,ton,art=GEG[g]; r=random.Random(saat); cache={}
    def L(n,k):
        if (n,k) not in cache: cache[n,k]=lade(n,k)
        return cache[n,k]
    # 1 Ferne
    z=np.zeros((130,W,4),np.float32)
    if art==1: lin=berg(r,16,120)+128
    elif art==2:
        lin=np.full(W,112.)
        for i in range(9): x=r.randrange(W); w=r.randrange(40,130); h=r.uniform(20,85); ix=(np.arange(w)+x)%W; lin[ix]=np.minimum(lin[ix],112-h+np.array([abs(q-w/2)>w/2-3 for q in range(w)])*6)
        lin+=welle(r,9,3)
    else: lin=62+welle(r,7,16)
    huegel(z,lin,ton,saat,art==1)
    if art==1:
        yy=np.arange(130)[:,None]; schnee=(yy>=lin[None])&(yy<lin[None]+10+14*rausch(130,W,8,5))&(lin[None]<75); z[schnee,:3]=np.where((np.gradient(np.convolve(np.pad(lin,20,mode="wrap"),np.ones(13)/13,"same")[20:-20])[None].repeat(130,0)>0)[schnee][:,None],(1.,.95,.90),(.75,.66,.60))
    sp(f'l_{g}_1',z)
    # 2 ferner Baumgürtel, halbe Größe
    z=np.zeros((150,W,4),np.float32); lin=128+welle(r,6,5); n={0:30,1:26,2:7}[art] if g!='wald' else 60
    for i in range(n): x=r.randrange(W); s=L(r.choice(b),4); setze(z,s,x,int(lin[(x+s.shape[1]//2)%W])+4,r.uniform(.8,1.1))
    huegel(z,lin,ton,saat+3); sp(f'l_{g}_2',z)
    # 3 nahe Bäume, volle Größe
    z=np.zeros((250,W,4),np.float32); lin=226+welle(r,6,4); n={0:9,1:8,2:5}[art] if g!='wald' else 15
    for i in range(n): x=int((i+r.uniform(-.25,.25))*W/n); s=L(r.choice(b),2); setze(z,s if r.random()<.5 else s[:,::-1],x,int(lin[(x+s.shape[1]//2)%W])+5,r.uniform(.85,1.1))
    huegel(z,lin,ton,saat+6)
    if g=='wiese':
        for i in range(5): setze(z,L('k_zaun',2),200+i*94,int(lin[(200+i*94+47)%W])+5)
        setze(z,L('k_schild',2),700,int(lin[724])+8)
    for i in range(16): x=r.randrange(W); s=L('k_fels_%d'%r.randrange(3),2); setze(z,s,x,int(lin[(x+30)%W])+10,r.uniform(.8,1))
    for i in range({0:60,1:20,2:22}[art] if g!='wald' else 40): x=r.randrange(W); s=L('k_gras_%d'%r.randrange(3),2 if r.random()<.5 else 4); setze(z,s,x,int(lin[(x+20)%W])+6+r.randrange(8),r.uniform(.8,1.15))
    sp(f'l_{g}_3',z)
    # 4 Straße
    H=150; yy=np.arange(H)[:,None]; n=rausch(H,W,16,saat+9)*.45+rausch(H,W,4,saat+10)*.35+rausch(H,W,2,saat+11)*.2; l=.34+(n-.5)*.55
    for y0,b0 in((26,5),(58,7)): q=yy-(y0+welle(r,5,1.4)[None]); l=np.where(np.abs(q)<b0,l*.62,l); l=np.where((q>=b0)&(q<b0+2),l*1.45,l)
    l=l*(1-np.clip((yy-70)/140,0,.6)); z=np.dstack([l*.80*ton[0],l*.84*ton[1],l*.98*ton[2],np.ones((H,W))]).astype(np.float32); kante=6+welle(r,14,1.6); z[yy[:,0][:,None]<kante[None],3]=0
    for i in range(46): x=r.randrange(W); y=r.randrange(12,H); s=L('k_fels_%d'%r.randrange(3),4); setze(z,s,x,y,r.uniform(.5,.9))
    for i in range(46): x=r.randrange(W); s=L('k_gras_%d'%r.randrange(3),2 if r.random()<.6 else 4); setze(z,s,x,11+r.randrange(6) if r.random()<.7 else r.randrange(84,H),r.uniform(.6,1))
    sp(f'l_{g}_4',z)
    # 5 Vordergrund, dunkel
    z=np.zeros((120,W,4),np.float32)
    for i in range(30): x=r.randrange(W); s=np.repeat(np.repeat(L('k_gras_%d'%r.randrange(3),2),2,0),2,1); setze(z,s,x,122+r.randrange(12),.35)
    for i in range(5): x=r.randrange(W); s=np.repeat(np.repeat(L('k_fels_%d'%r.randrange(3),2),2,0),2,1); setze(z,s,x,128,.35)
    sp(f'l_{g}_5',z)
for i,g in enumerate(GEG): baue(g,40+i*7)
