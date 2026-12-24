"""Landschaft in ruhigen Flächen: Rot = Licht (0 Grundton, 1 Lichtseite), Alpha = Umriss. Farben gibt ui/szene.gd.
Je Gegend fünf Lagen, 1024 Einheiten breit, ohne Naht. Aufruf: python3 landschaft.py -> ../l_*.png"""
import numpy as np, cv2, os
aus=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); W=1024; K=2; S=2; Z=K*S      # Bildpunkte je Einheit, Überabtastung
H=(130,150,250,172,120)
class Lage:
    def __init__(s,h): s.h=h; s.a=np.zeros((h*Z,W*Z),np.uint8); s.r=np.zeros_like(s.a)
    def poly(s,p,hell=0,nur_licht=False):
        for v in(-W,0,W):
            q=[np.round((np.array(p,float)+(v,0))*Z*16).astype(np.int32)]
            if nur_licht: m=np.zeros_like(s.a); cv2.fillPoly(m,q,255,cv2.LINE_AA,4); m=np.minimum(m,s.a); s.r[:]=np.where(m>0,(s.r*(1-m/255.)+hell*255*(m/255.)).astype(np.uint8),s.r)
            else: cv2.fillPoly(s.a,q,255,cv2.LINE_AA,4); cv2.fillPoly(s.r,q,int(hell*255),cv2.LINE_AA,4)
    def kreis(s,x,y,r,hell=0,ry=None): t=np.linspace(0,2*np.pi,48,endpoint=False); s.poly(np.stack([x+np.cos(t)*r,y+np.sin(t)*(ry or r)],1),hell)
    def boden(s,f,hell=0): x=np.arange(0,W+1,2.); s.poly([(0,s.h+4)]+[(a,f(a)) for a in x]+[(W,s.h+4)],hell)
    def sichere(s,n): o=np.dstack([s.r]*3+[s.a]); cv2.imwrite(f'{aus}/{n}.png',cv2.resize(o,(W*K,s.h*K),interpolation=cv2.INTER_AREA))
def welle(r,basis,*teile): # teile: (Zahl der Wellen, Höhe)
    ph=[r.uniform(0,6.28) for _ in teile]; return lambda x: basis+sum(h*np.sin(x*2*np.pi*n/W+p) for (n,h),p in zip(teile,ph))
def laubbaum(l,x,y,g,r):
    l.poly([(x-g*.07,y+2),(x-g*.045,y-g*.6),(x+g*.045,y-g*.6),(x+g*.07,y+2)],0); K_=[(0,-.95,.34),(-.26,-.72,.28),(.27,-.70,.29),(0,-.62,.30)]
    for a,b,c in K_: l.kreis(x+a*g,y+b*g,c*g,0)
    for a,b,c in K_[:3]: l.kreis(x+a*g+.06*g,y+b*g-.06*g,c*g*.68,1)
def tanne(l,x,y,g,r):
    l.poly([(x-g*.04,y+2),(x-g*.04,y-g*.2),(x+g*.04,y-g*.2),(x+g*.04,y+2)],0)
    for i in range(3): t=y-g*(.14+i*.25); b=g*(.27-.06*i); h=g*.40; l.poly([(x-b,t),(x,t-h),(x+b,t)],0); l.poly([(x+b*.12,t),(x,t-h),(x+b,t)],1)
def fels(l,x,y,g,r): l.poly([(x-g,y+2),(x-g*.75,y-g*.5),(x-g*.15,y-g*.85),(x+g*.55,y-g*.6),(x+g,y+2)],0); l.poly([(x-g*.15,y-g*.85),(x+g*.55,y-g*.6),(x+g,y+2),(x+g*.25,y-g*.25)],1)
def kaktus(l,x,y,g,r):
    def arm(p,b): 
        p=np.array(p,float)
        for (a,c) in zip(p[:-1],p[1:]): d=(c-a)/np.hypot(*(c-a)); n=np.array([-d[1],d[0]])*b/2; l.poly([a+n,c+n,c-n,a-n],0)
        for q in p: l.kreis(q[0],q[1],b/2,0)
    arm([(x,y+2),(x,y-g)],g*.17); arm([(x,y-g*.42),(x-g*.28,y-g*.42),(x-g*.28,y-g*.70)],g*.12); arm([(x,y-g*.30),(x+g*.26,y-g*.30),(x+g*.26,y-g*.58)],g*.12)
def gras(l,x,y,g,r,hell=0):
    for i in range(5): a=(i-2)*.24+r.uniform(-.08,.08); b=g*r.uniform(.7,1.1); X=x+(i-2)*g*.13; l.poly([(X-g*.06,y+2),(X+np.sin(a)*b,y-np.cos(a)*b),(X+g*.06,y+2)],hell)
def zaun(l,x,y,n):
    for i in range(n): l.poly([(x+i*13-1.6,y+2),(x+i*13-1.6,y-14),(x+i*13,y-16),(x+i*13+1.6,y-14),(x+i*13+1.6,y+2)],0)
    for h in(5,10): l.poly([(x-5,y-h-1),(x+n*13-8,y-h-1),(x+n*13-8,y-h+1),(x-5,y-h+1)],0)
BAUM=dict(wiese=laubbaum,wald=tanne,**{'pass':tanne},wueste=kaktus)
for g_i,g in enumerate(('wiese','wald','pass','wueste')):
    r=np.random.default_rng(g_i+21); B=BAUM[g]; L=[Lage(h) for h in H]
    # 1 Ferne
    l=L[0]
    if g=='pass':
        x=0
        while x<W: b=r.uniform(90,150); h=r.uniform(60,112); m=x+b*.5; l.poly([(x-b*.35,130),(m,130-h),(x+b*1.35,130)],0); l.poly([(m,130-h),(x+b*1.35,130),(m+b*.22,130)],.35); l.poly([(m-h*.20,130-h*.72),(m,130-h),(m+h*.24,130-h*.70),(m+h*.11,130-h*.76),(m+.02*h,130-h*.66),(m-h*.08,130-h*.75)],1); x+=b
    elif g=='wueste':
        for i in range(8): x=i*128+r.uniform(-20,20); b=r.uniform(36,70); h=r.uniform(45,100); l.poly([(x-b-14,130),(x-b,130-h*.55),(x-b*.8,130-h),(x+b*.8,130-h),(x+b,130-h*.55),(x+b+14,130)],0); l.poly([(x+b*.25,130-h),(x+b*.8,130-h),(x+b,130-h*.55),(x+b+14,130),(x+b*.4,130)],.6)
        l.boden(welle(r,112,(2,6),(5,3)))
    else: l.boden(welle(r,62,(2,20),(3,12),(7,4)))
    # 2 Hügel mit kleinen Bäumen
    l=L[1]; f=welle(r,78,(2,12),(3,9),(5,4)); l.boden(f)
    n=dict(wiese=26,wald=80,wueste=9)[g] if g!='pass' else 44
    for x in np.sort(r.uniform(0,W,n)): B(l,x,f(x)+3,r.uniform(16,30)*(1.25 if g!='wiese' else 1),r)
    # 3 Nahes: wenige große Umrisse in Gruppen, dazwischen Ruhe
    l=L[2]; f=welle(r,222,(2,4),(5,2)); l.boden(f)
    for x0 in dict(wiese=(90,430,760),wald=(60,270,480,700,900),wueste=(120,520,830))[g] if g!='pass' else (80,360,640,880):
        for i in range(r.integers(1,4) if g!='wueste' else 1): x=x0+i*46+r.uniform(-12,12); B(l,x,f(x)+2,r.uniform(74,132)*(.62 if g=='wueste' else 1),r)
    if g=='wiese': zaun(l,250,f(300),9); zaun(l,590,f(640),8)
    for x in r.uniform(0,W,7): fels(l,x,f(x)+3,r.uniform(7,14),r)
    # 4 Straße: Grasnarbe, Bahn, ein paar flache Steine und Spuren
    l=L[3]; l.boden(lambda x:16+1.2*np.sin(x*2*np.pi*9/W),0); l.poly([(-2,30),(W+2,30),(W+2,176),(-2,176)],.62)
    for x in np.arange(0,W,8.): l.poly([(x-5,31),(x,25+2.5*np.sin(x*.21)),(x+5,31)],0)
    for i in range(26): x,y=r.uniform(0,W),r.uniform(44,165); l.kreis(x,y,r.uniform(3,9)*(y/80),.80,r.uniform(1,2.2)*(y/80))
    for y in(52,74,104): 
        x=r.uniform(0,60)
        while x<W-60: b=r.uniform(30,110); l.poly([(x,y),(x+b,y-.4),(x+b,y+1.0),(x,y+1.4)],.42); x+=b+r.uniform(30,120)
    # 5 Vordergrund
    l=L[4]; f=welle(r,104,(3,3),(7,2)); l.boden(f)
    for x in np.sort(r.uniform(0,W,60)): (gras if g!='wueste' or r.random()<.5 else fels)(l,x,f(x)+2,r.uniform(9,20),r)
    for i,l in enumerate(L): l.sichere(f'l_{g}_{i+1}')
