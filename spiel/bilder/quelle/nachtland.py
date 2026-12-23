#!/usr/bin/env python3
"""Nachtlandschaften: je Gegend sechs kachelnde Ebenen als Masken. R = Schattierung, G = Lichtkante, B = Fenster/Lichter, A = Form.
Gefärbt werden sie erst im Spiel (ui/ebene.gdshader), darum wandert die Tageszeit ohne neue Bilder. Aufruf: python3 nachtland.py"""
import numpy as np, cv2, math, random
W,S=2560,2
class Blatt:
    def __init__(s,h): s.h=h; s.r=np.zeros((h*S,W*S),np.uint8); s.a=s.r.copy(); s.b=s.r.copy()
    def poly(s,pts,ton=90,win=0,loch=False):
        p=np.array(pts,float)
        for off in(-W,0,W):
            q=p+[off,0]
            if q[:,0].max()<-5 or q[:,0].min()>W+5: continue
            q=np.round(q*S*16).astype(np.int32)
            cv2.fillPoly(s.a,[q],255,cv2.LINE_AA,4); cv2.fillPoly(s.r,[q],int(ton),cv2.LINE_AA,4); cv2.fillPoly(s.b,[q],int(win),cv2.LINE_AA,4)
    def linie(s,a,b,w1,w2=None,ton=90):
        w2=w1 if w2 is None else w2; d=np.array(b,float)-a; n=np.array([-d[1],d[0]])/(np.hypot(*d)+1e-6)
        s.poly([a+n*w1/2,b+n*w2/2,b-n*w2/2,a-n*w1/2],ton)
    def fertig(s,name,rim=2.2,weich=0,licht=(1,-1)):
        k=lambda x: cv2.resize(x,(W,s.h),interpolation=cv2.INTER_AREA)
        r,a,b=k(s.r),k(s.a),k(s.b); af=a.astype(np.float32)
        def ver(x,dx,dy): return cv2.warpAffine(np.hstack([x[:,-8:],x,x[:,:8]]),np.float32([[1,0,dx],[0,1,dy]]),(W+16,s.h))[:,8:-8]
        g=np.clip(af-ver(af,-licht[0]*rim,-licht[1]*rim),0,255)          # wo Richtung Mond nichts mehr steht
        rf=r.astype(np.float32); g=np.maximum(g,np.clip(rf-ver(rf,-licht[0]*1.3,-licht[1]*1.3),0,60)*1.6)
        b=cv2.GaussianBlur(b,(0,0),.8)
        im=np.dstack([b,g.astype(np.uint8),r,a])
        if weich: 
            im=np.hstack([im[:,-60:],im,im[:,:60]]); im=cv2.GaussianBlur(im,(0,0),weich)[:,60:-60]
        cv2.imwrite(f'../{name}.png',im)
def grat(r,basis,hub,rau,n0=8):
    """Kachelnder Bergkamm durch Mittelpunktverschiebung."""
    p=[r.uniform(-1,1) for _ in range(n0)]; amp=1
    while len(p)<W//5:
        amp*=rau; q=[]
        for i in range(len(p)): q+= [p[i],(p[i]+p[(i+1)%len(p)])/2+r.uniform(-1,1)*amp]
        p=q
    x=np.linspace(0,W,len(p)+1); y=np.array(p+[p[0]]); y=(y-y.min())/(y.max()-y.min())
    return x,basis-y*hub
def boden(x,y,h): return np.vstack([np.column_stack([x,y]),[[W,h+5],[0,h+5]]])
def hoehe(x,y): return lambda q: float(np.interp(q%W,x,y))
def berge(b,r,basis,hub,rau,ton=70,schnee=0,falten=26):
    x,y=grat(r,basis,hub,rau); b.poly(boden(x,y,b.h),ton); f=hoehe(x,y)
    gip=[i for i in range(2,len(y)-2) if y[i]==min(y[max(0,i-14):i+15]) and y[i]<basis-hub*.35]
    for i in gip:                                     # Licht- und Schattenflanken
        px,py=x[i],y[i]; t=r.uniform(.45,.8)*(basis-py)
        z=[(px,py)]; w=0
        for k in range(1,9): w+=r.uniform(-3,11)*t/90; z.append((px-w*.35+r.uniform(-4,4),py+t*k/8))
        re=[]
        for k in range(8,0,-1): xx=px+t*k/8*r.uniform(.62,.8); re.append((xx,max(py+t*k/8,f(xx))))
        b.poly(z+re,ton+46)
        for _ in range(falten//6):
            a=r.uniform(.15,.7); xx=px+t*a*.5; yy=max(f(xx),py+t*a*.75); b.poly([(xx,yy),(xx+t*.10,yy+t*.24),(xx+t*.02,yy+t*.2)],ton+8)
        if schnee:
            c=[(px,py)]; s_=schnee*(basis-py)
            for k in range(1,6): xx=px+s_*k/5*.62; c.append((xx,max(f(xx),py+s_*k/5*.9)))
            for k in range(5): xx=px+s_*(.5-k*.23); c.append((xx,max(f(xx),py+s_*(.62+(.28 if k%2 else 0)))))
            for k in range(5,0,-1): xx=px-s_*k/5*.5; c.append((xx,max(f(xx),py+s_*k/5*.6)))
            b.poly(c,232)
    return f
def tanne(b,r,x,y,h,ton=60):
    n=int(5+h/16); w=h*.24
    b.linie((x,y+4),(x,y-h*.5),h*.035,h*.02,ton-20)
    for seite,t in((-1,ton),(1,ton+34)):
        p=[(x,y-h)]
        for i in range(n):
            u=(i+1)/n; ww=w*(u**.85)*r.uniform(.78,1.1); yy=y-h+h*.93*u
            p+=[(x+seite*ww,yy+r.uniform(0,h*.03)),(x+seite*ww*.45,yy-h*.02)]
        p.append((x,y-h*.05)); b.poly(p,t)
def krone(b,r,x,y,rad,ton):
    for i,(dx,dy,k,t) in enumerate([(0,0,1,0),(-.6,.2,.72,-8),(.62,.16,.74,10),(-.25,-.5,.7,6),(.34,-.46,.72,30),(.5,-.1,.5,40)]):
        a=np.linspace(0,2*np.pi,40,endpoint=False); q=rad*k*(1+.10*np.sin(a*7+r.uniform(0,6))+.07*np.sin(a*13+r.uniform(0,6)))
        b.poly(np.column_stack([x+dx*rad+q*np.cos(a),y+dy*rad+q*np.sin(a)*.86]),ton+t)
def laub(b,r,x,y,h,ton=60):
    b.linie((x,y+5),(x+h*.03,y-h*.5),h*.07,h*.035,ton-22)
    for s in(-1,1): b.linie((x+h*.02,y-h*.32),(x+s*h*.2,y-h*.58),h*.03,h*.012,ton-22)
    krone(b,r,x,y-h*.68,h*.29,ton)
def kahl(b,r,x,y,h,ton=40,wink=-math.pi/2,w=None,tiefe=0):
    w=w or h*.085; l=h*(.34 if tiefe==0 else .30); e=(x+math.cos(wink)*l,y+math.sin(wink)*l); b.linie((x,y),e,w,w*.68,ton+(18 if tiefe>2 else 0))
    if tiefe<6 and w>.7:
        for s in((-1,1) if r.random()<.85 else (r.choice((-1,1)),)): kahl(b,r,*e,h*r.uniform(.70,.86),ton,wink+s*r.uniform(.22,.62),w*.66,tiefe+1)
def haus(b,r,x,y,k,ton=50):
    w,h=k*r.uniform(.8,1.2),k*r.uniform(.55,.8); d=k*r.uniform(.5,.8)
    b.poly([(x-w/2,y+6),(x-w/2,y-h),(x+w/2,y-h),(x+w/2,y+6)],ton); b.poly([(x+w*.12,y+6),(x+w*.12,y-h),(x+w/2,y-h),(x+w/2,y+6)],ton+22)
    b.poly([(x-w*.64,y-h+3),(x-w*.18,y-h-d),(x+w*.36,y-h-d),(x+w*.64,y-h+3)],ton-18); b.poly([(x+w*.12,y-h+3),(x+w*.36,y-h-d),(x+w*.64,y-h+3)],ton+30)
    b.poly([(x-w*.3,y-h-d*.4),(x-w*.3,y-h-d*1.35),(x-w*.17,y-h-d*1.35),(x-w*.17,y-h-d*.4)],ton-10)
    for wx in(-.3,-.06,.28):
        if r.random()<.75: b.poly([(x+wx*w-k*.05,y-h*.36),(x+wx*w-k*.05,y-h*.68),(x+wx*w+k*.055,y-h*.68),(x+wx*w+k*.055,y-h*.36)],120,255)
def turm(b,r,x,y,w,h,ton=50,spitz=True):
    b.poly([(x-w/2,y+8),(x-w*.46,y-h),(x+w*.46,y-h),(x+w/2,y+8)],ton); b.poly([(x+w*.1,y+8),(x+w*.1,y-h),(x+w*.46,y-h),(x+w/2,y+8)],ton+26)
    if spitz: b.poly([(x-w*.66,y-h),(x,y-h-w*1.7),(x+w*.66,y-h)],ton-16); b.poly([(x+w*.1,y-h),(x,y-h-w*1.7),(x+w*.66,y-h)],ton+28)
    else:
        for i in range(4): b.poly([(x-w*.6+i*w*.34,y-h+2),(x-w*.6+i*w*.34,y-h-w*.28),(x-w*.6+i*w*.34+w*.2,y-h-w*.28),(x-w*.6+i*w*.34+w*.2,y-h+2)],ton+i*8)
        b.poly([(x-w*.62,y-h+w*.16),(x-w*.62,y-h),(x+w*.62,y-h),(x+w*.62,y-h+w*.16)],ton)
    for k in(.35,.7): b.poly([(x-w*.08,y-h*k),(x-w*.08,y-h*k-w*.26),(x+w*.06,y-h*k-w*.26),(x+w*.06,y-h*k)],120,255)
def burg(b,r,x,y,k,ton=46):
    b.poly([(x-k*1.3,y+20),(x-k*1.3,y-k*.6),(x+k*1.3,y-k*.6),(x+k*1.3,y+20)],ton)
    turm(b,r,x-k*1.25,y,k*.5,k*1.2,ton,False); turm(b,r,x+k*1.2,y,k*.5,k*1.05,ton); turm(b,r,x-k*.3,y,k*.62,k*2.1,ton); turm(b,r,x+k*.45,y,k*.42,k*1.5,ton,False)
def muehle(b,r,x,y,k,ton=48):
    b.poly([(x-k*.36,y+8),(x-k*.22,y-k*1.1),(x+k*.22,y-k*1.1),(x+k*.36,y+8)],ton); b.poly([(x+k*.05,y+8),(x+k*.04,y-k*1.1),(x+k*.22,y-k*1.1),(x+k*.36,y+8)],ton+26)
    b.poly([(x-k*.28,y-k*1.08),(x,y-k*1.5),(x+k*.28,y-k*1.08)],ton-14); b.poly([(x-k*.07,y-k*.5),(x-k*.07,y-k*.68),(x+k*.06,y-k*.68),(x+k*.06,y-k*.5)],120,255)
    for i in range(4):
        a=.5+i*math.pi/2; c,s_=math.cos(a),math.sin(a); o=np.array([x,y-k*1.12]); e=o+np.array([c,s_])*k*.95; b.linie(o,e,k*.05,k*.03,ton)
        n=np.array([-s_,c]); b.poly([o+np.array([c,s_])*k*.25,e,e+n*k*.2,o+np.array([c,s_])*k*.25+n*k*.2],ton+12)
def tafel(b,r,x,y,w,h,ton=70):
    l,re=[],[]
    for i in range(7): u=i/6; q=r.uniform(-.04,.04)*w; l.append((x-w/2*(1.25-.35*u)+q,y+10-h*u)); re.append((x+w/2*(1.25-.35*u)+q,y+10-h*u))
    b.poly(l+re[::-1],ton); b.poly([(x+w*.12,y+10)]+[(p[0]-w*.0,p[1]) for p in re]+[(x+w*.16,y-h+10)],ton+44)
    for i in range(1,5): yy=y-h*i/5; b.linie((x-w*.5,yy),(x+w*.52,yy+r.uniform(-4,4)),h*.018,h*.03,ton-18)
def bogen(b,r,x,y,k,ton=60):
    a=np.linspace(math.pi,2*math.pi,24); au=[(x+k*1.15*math.cos(t)*(1+.05*math.sin(t*9)),y-k*.2+k*1.1*math.sin(t)) for t in a]; inn=[(x+k*.62*math.cos(t),y-k*.2+k*.72*math.sin(t)) for t in a]
    b.poly([(x-k*1.3,y+15)]+au+[(x+k*1.3,y+15),(x+k*.66,y+15)]+inn[::-1]+[(x-k*.66,y+15)],ton)
def kaktus(b,r,x,y,h,ton=45):
    b.linie((x,y+5),(x,y-h),h*.15,h*.13,ton); b.linie((x+h*.03,y+5),(x+h*.03,y-h),h*.05,h*.045,ton+34)
    a=np.linspace(0,2*math.pi,14)
    b.poly([(x+h*.065*math.cos(t),y-h+h*.07*math.sin(t)) for t in a],ton+10)
    for s_,q in((-1,.45),(1,.6)):
        b.linie((x,y-h*q),(x+s_*h*.24,y-h*q),h*.1,h*.1,ton); b.linie((x+s_*h*.24,y-h*q+h*.05),(x+s_*h*.24,y-h*(q+.3)),h*.1,h*.085,ton+(24 if s_>0 else 0)); b.poly([(x+s_*h*.24+h*.045*math.cos(t),y-h*(q+.3)+h*.05*math.sin(t)) for t in a],ton+20)
def fels(b,r,x,y,k,ton=60):
    p=[(x-k,y+10),(x-k*.85,y-k*.35),(x-k*.4,y-k*r.uniform(.6,.9)),(x+k*.15,y-k*r.uniform(.7,1)),(x+k*.7,y-k*.45),(x+k,y+10)]; b.poly(p,ton); b.poly([p[3],p[4],p[5],(x+k*.2,y+10),(x+k*.05,y-k*.4)],ton+40)
def gras(b,r,f,n,lo,hi,ton,neig=.35):
    for _ in range(n):
        x=r.uniform(0,W); y=f(x)+5
        for _ in range(r.randint(3,7)): h=r.uniform(lo,hi); q=r.uniform(-neig,neig)*h; xx=x+r.uniform(-9,9); b.poly([(xx-1.8,y),(xx+q*.4-.8,y-h*.6),(xx+q,y-h),(xx+q*.4+1.2,y-h*.6),(xx+1.8,y)],ton+r.randint(-14,40))
def zaun(b,r,f,x0,x1,h,ton=40):
    x=x0; alt=None
    while x<x1:
        k=r.uniform(-.06,.06)*h; o=(x+k,f(x)-h*r.uniform(.85,1.08)); b.linie((x,f(x)+8),o,h*.12,h*.1,ton)
        if alt: 
            for q in(.35,.72): b.linie((alt[0],f(alt[0])-h*q),(x,f(x)-h*(q+r.uniform(-.08,.08))),h*.07,h*.06,ton+14)
        alt=(x,); x+=h*1.25
def laterne(b,r,x,y,h,ton=30):
    b.linie((x,y+10),(x,y-h),h*.05,h*.035,ton); b.linie((x,y-h),(x+h*.2,y-h*1.02),h*.035,h*.03,ton); lx,ly=x+h*.2,y-h*.86
    b.linie((lx,y-h),(lx,ly-h*.08),2,2,ton); b.poly([(lx-h*.045,ly+h*.05),(lx-h*.05,ly-h*.06),(lx+h*.05,ly-h*.06),(lx+h*.045,ly+h*.05)],120,255); b.poly([(lx-h*.07,ly-h*.055),(lx,ly-h*.12),(lx+h*.07,ly-h*.055)],ton)
def hang(b,r,basis,hub,rau,ton): x,y=grat(r,basis,hub,rau,5); y=cv2.GaussianBlur(np.concatenate([y,y,y]).astype(np.float32).reshape(1,-1),(0,0),9)[0][len(y):2*len(y)]; y[-1]=y[0]; b.poly(boden(x,y,b.h),ton); return hoehe(x,y)
H=dict(e1=620,e2=560,e3=480,e4=420,e5=430,e6=520)
def streu(r,n,v=.32): return [((i+.5+r.uniform(-v,v))*W/n) for i in range(n)]
def bau(g,s):
    r=random.Random(s)
    b=Blatt(H['e1'])
    if g=='wueste':
        f=berge(b,r,470,130,.55,60)
        for x in streu(r,5): tafel(b,r,x,f(x)+60,r.uniform(130,320),r.uniform(170,330),66)
    else: berge(b,r,520,{'pass':440,'wiese':250,'wald':300}[g],.54 if g!='wiese' else .5,64,.36 if g=='pass' else .2 if g=='wald' else 0)
    b.fertig(f'n_{g}_1',1.6)
    b=Blatt(H['e2'])
    if g=='pass': f=berge(b,r,470,330,.56,56,.3); burg(b,r,1840,f(1840)+30,56)
    elif g=='wueste':
        f=hang(b,r,430,70,.45,58)
        for x in streu(r,4): tafel(b,r,x,f(x)+20,r.uniform(90,230),r.uniform(90,240),60)
        bogen(b,r,620,f(620)+20,130)
    else:
        f=hang(b,r,400,150,.5,54)
        for x in streu(r,150 if g=='wald' else 60,.5): (tanne if g=='wald' or r.random()<.35 else laub)(b,r,x,f(x)+8,r.uniform(40,92) if g=='wald' else r.uniform(28,58),50)
        if g=='wiese': burg(b,r,1900,f(1900)+8,44)
        else: turm(b,r,700,f(700)+10,46,190,40)
    b.fertig(f'n_{g}_2',1.6)
    b=Blatt(H['e3'])
    if g=='wueste':
        f=hang(b,r,360,90,.42,50)
        for x in streu(r,14): (kaktus if r.random()<.6 else fels)(b,r,x,f(x)+6,r.uniform(36,80),46)
        for i,x in enumerate((1500,1580,1650,1730)): haus(b,r,x,f(x)+6,r.uniform(48,70),44)
        turm(b,r,1615,f(1615)+4,30,120,40)
    else:
        f=hang(b,r,350,100,.45,48)
        n={'wiese':22,'wald':64,'pass':40}[g]
        for x in streu(r,n,.6): (laub if g=='wiese' and r.random()<.75 else tanne)(b,r,x,f(x)+8,r.uniform(80,150)*(1.35 if g=='wald' else .8),42)
        for x in {'wiese':(900,975,1060,1150,1225),'wald':(1900,1980),'pass':(520,600,690)}[g]: haus(b,r,x,f(x)+8,r.uniform(56,84),40)
        if g=='wiese': muehle(b,r,1700,f(1700)+8,105); turm(b,r,1015,f(1015)+6,34,150,36)
    b.fertig(f'n_{g}_3',2)
    b=Blatt(H['e4']); f=hang(b,r,290,50,.4,40)
    if g=='wueste':
        for x in streu(r,9): (kaktus if r.random()<.65 else fels)(b,r,x,f(x)+8,r.uniform(80,170),36)
    else:
        for x in streu(r,{'wiese':9,'wald':22,'pass':14}[g],.45):
            q=r.random()
            if g=='wiese': (laub if q<.7 else kahl)(b,r,x,f(x)+8,r.uniform(150,235) if q<.7 else 120,34)
            elif g=='wald': (tanne if q<.8 else kahl)(b,r,x,f(x)+8,r.uniform(190,285) if q<.8 else 150,32)
            else: (tanne if q<.55 else fels)(b,r,x,f(x)+8,r.uniform(120,220) if q<.55 else r.uniform(36,80),36)
    zaun(b,r,f,300,760,30); zaun(b,r,f,1500,1830,30)
    gras(b,r,f,260 if g!='wueste' else 60,8,24,44)
    b.fertig(f'n_{g}_4',2.2)
    b=Blatt(H['e5']); f=hang(b,r,46,10,.35,58)                      # Straße
    for _ in range(420):
        x,y=r.uniform(0,W),60+370*r.random()**1.5; k=2+(y-50)*.03*r.uniform(.6,1.6); b.poly([(x-k,y),(x-k*.6,y-k*.5),(x+k*.5,y-k*.55),(x+k,y)],58+r.randint(-26,50))
    for yy,wd in((104,8),(128,9)):
        for x in range(0,W,40): b.linie((x,yy+r.uniform(-2,2)),(x+44,yy+r.uniform(-2,2)),wd*r.uniform(.6,1.1),ton=30)
    gras(b,r,f,340 if g!='wueste' else 130,8,30,50)
    b.fertig(f'n_{g}_5',2)
    b=Blatt(H['e6']); f=hang(b,r,470,36,.4,20)                       # Vordergrund, unscharf
    for x in streu(r,3,.3):
        if g=='wueste': kaktus(b,r,x,f(x)+20,r.uniform(240,330),16)
        elif g=='wiese': kahl(b,r,x,f(x)+20,r.uniform(230,300),14)
        else: kahl(b,r,x,f(x)+20,r.uniform(240,310),14)
    gras(b,r,f,300,26,80,16,.5)
    b.fertig(f'n_{g}_6',4,3.2)
for i,g in enumerate(('wiese','wald','pass','wueste')): bau(g,21+i)
