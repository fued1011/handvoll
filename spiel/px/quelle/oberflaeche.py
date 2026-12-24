"""Zettel, Knöpfe, Logo, Geräte-Zeichen, Dampf und Symbole. Aufruf: python3 oberflaeche.py (nach sauber.py)"""
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
from sauber import male, sp, klein, aus, gold, rausch, glatt, S01
from palette import rgb, hx, KONTUR
from tiere import Blatt
def runde(b,h,S,x0,y0,x1,y1,r): i=Image.new('L',(b*S,h*S)); ImageDraw.Draw(i).rounded_rectangle([x0*S,y0*S,x1*S-1,y1*S-1],max(0,r)*S,fill=255); return cv2.resize(np.array(i),(b,h),interpolation=cv2.INTER_AREA).astype(np.float32)[...,None]/255
def block(b,h,ringe,rund=8):
    """Kasten aus Ringen von außen nach innen: (Breite in Bildpunkten, Farbe oder 'gold'). Der letzte Ring füllt den Rest."""
    o=np.zeros((h,b,3),np.float32); d=0; A=runde(b,h,4,0,0,b,h,rund)
    for w,f in ringe: m=runde(b,h,4,d,d,b-d,h-d,rund-d*.7); o=o*(1-m)+(gold(h,b,3,1.2) if isinstance(f,str) and f=='gold' else hx(f))*m; d+=w
    return np.dstack([o,A[...,0]]),d
def raute(h,w,grund,z=44,saat=3,f=1.0,muster='gold'):
    """Rautengrund mit Vierpass, wie hinter den Figuren alter Handschriften. Nahtlos, wenn h und w Vielfache von z sind."""
    y,x=np.mgrid[0:h,0:w].astype(np.float32); a=(x+y)%z; b=(x-y)%z; d=np.minimum(np.minimum(a,z-a),np.minimum(b,z-b))/1.414; cx=(x+y+z/2)%z-z/2; cy=(x-y+z/2)%z-z/2; cx=(x+y)%z-z/2; cy=(x-y)%z-z/2; r=np.hypot(cx,cy)/1.414; m=np.maximum(S01(1.2*f-d+.4),np.maximum(S01(2.4*f-r+.5),S01(1.3*f-np.abs(r-z*.13)+.4)*(np.cos(4*np.arctan2(cy,cx))>.1)))[...,None]
    c=hx(grund)*(1+.025*rausch(h,w,4,saat,2))[...,None]; return c*(1-m)+(gold(h,w,saat,3.) if muster=='gold' else hx(muster))*m
if __name__=='__main__':
    P=block(192,192,((3,'432a1e'),(8,'f7e7c0'),(3,'c33427'),(9,'f9edcd')),8)[0]; y,x=np.mgrid[0:192,0:192]; d=np.minimum(np.minimum(x,191-x),np.minimum(y,191-y)); P[...,:3]*=(1-.07*np.exp(-np.maximum(d-14,0)/9))[...,None]; sp('u_papier',P)
    sp('u_tafel',block(144,144,((3,'432a1e'),(6,'gold'),(2,'432a1e'),(9,'233f86')),8)[0]); sp('u_fach',block(152,152,((4,'432a1e'),(9,'f3e2b6')),8)[0]); sp('u_fach_an',block(152,152,((4,'432a1e'),(6,'gold'),(9,'fdf4dc')),8)[0])
    for n,f,du in(('u_knopf','cf3a28','8f2018'),('u_knopf2','2a56a8','1a3570')):
        K,_=block(400,104,((3,'432a1e'),(6,'gold'),(2,'432a1e'),(9,f)),12); m=runde(400,104,4,11,11,389,93,5); u=runde(400,104,4,11,11,389,85,5); K[...,:3]=K[...,:3]*(1-(m-u*m))+hx(du)*(m-u*m); l=runde(400,104,4,18,16,382,18,1); K[...,:3]+=(hx('fff3d8')-K[...,:3])*l*.45; sp(n,K)
    # Theke: gewirkte Decke mit Goldborte, 64x96 Einheiten; oben schaut die Holzkante heraus
    h,w=384,256; T=raute(h,w,'2c5c4a',64,5,1.15,'4f8a68'); T[:52]=hx('9a6236'); T[0:3]=hx('432a1e'); T[3:6]=hx('d99a5c'); T[13:14]=hx('7d4c2c'); T[24:27]=hx('432a1e'); T[27:46]=hx('d9a236'); T[46:49]=hx('432a1e'); [cv2.circle(T,(x_,36),5,[float(t) for t in hx('c33427')],-1,cv2.LINE_AA) for x_ in range(16,256,32)]; [cv2.circle(T,(x_,36),2,[float(t) for t in hx('2a56a8')],-1,cv2.LINE_AA) for x_ in range(0,257,32)]; sp('u_theke',np.dstack([S01(T),np.ones((h,w),np.float32)]))
    # Initiale: Feld für den großen Anfangsbuchstaben
    I,_=block(132,132,((3,'432a1e'),(7,'gold'),(3,'432a1e'),(9,'2a56a8')),4); q=runde(132,132,4,13,13,119,119,1); I[...,:3]=I[...,:3]*(1-q)+raute(132,132,'2a56a8',33,3,.6)*q; sp('u_initiale',I)
    # Logo: Blattgold auf rotem Grundstrich, Sepiakontur
    k=4; W,H=478*k,74*k; F=ImageFont.truetype(f'{aus}/schrift/grenze-gotisch-700.ttf',69*k); im=Image.new('L',(W,H)); q=ImageDraw.Draw(im); w=q.textlength('Lebende Fracht',font=F); q.text(((W-w)/2,-15*k),'Lebende Fracht',font=F,fill=255); g=np.array(im).astype(np.float32)/255
    tief=g.copy()
    for i in range(1,12): tief=np.maximum(tief,np.roll(g,i,0))
    hof=glatt(cv2.dilate(tief,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(25,25))),1); innen=cv2.distanceTransform((g>.5).astype(np.uint8),cv2.DIST_L2,5); hh=glatt(np.minimum(innen,9),1.6); gy=np.roll(hh,1,0)-np.roll(hh,-1,0); gx=np.roll(hh,1,1)-np.roll(hh,-1,1); li=S01(.5-(gy*.55+gx*.4)*.62)
    G=hx('a8660f')+(hx('ffe58a')-hx('a8660f'))*S01(li*.95+.10*rausch(H,W,90,7,2))[...,None]; c=KONTUR*(1-tief[...,None])+hx('c33427')*tief[...,None]; rnd=S01(3.2-innen)[...,None]*.0; c=c*(1-g[...,None])+G*g[...,None]; kante=np.exp(-((innen-1.2)/1.2)**2)*(g>.5); c=c+(KONTUR-c)*(kante*.55)[...,None]; sp('logo',np.dstack([S01(c),np.maximum(hof,tief)]))
    voll=lambda n: np.load(f'/tmp/hs/i_{n}.npy')
    for n,(x,y,b,h) in dict(ofen=(1,1,4,3),kessel=(1,1,3,3),werkbank=(0,0,5,3)).items():
        r=male(voll(n),3.0,1.0,.8); H_,W_=r.shape[:2]; bk=male(voll('rueck_'+n),3.0,1,.6); ho,wo=bk.shape[:2]; Y,X=np.mgrid[0:ho,0:wo].astype(np.float32); X/=wo; Y=1-Y/ho; c=(bk[...,:3]*.62).copy()
        if n=='ofen':
            hh=.42+.26*np.abs(np.sin(X*3.14*3+.5))
            for f,z in(('rot',.10),('orange',-.02),('gelb',-.20),('fff3d6',-.38)): c=np.where((Y<hh+z)[...,None],rgb(f),c)
        if n=='kessel':
            c=np.ascontiguousarray(np.where((Y<.62)[...,None],rgb('petrolh'),c).astype(np.float32))
            for a,v,d in((.25,.35,15),(.6,.45,22),(.75,.2,12),(.4,.15,10)): cv2.circle(c,(int(a*wo),int((1-v)*ho)),d,[float(t) for t in rgb('c8f0e4')],-1,cv2.LINE_AA)
        if n=='werkbank':
            c=np.ascontiguousarray(c.astype(np.float32))
            for t,px,py in(('eisen',.08,.45),('hufeisen',.56,.15)): d=male(voll(t),3.0); a,e=int(py*ho),int(px*wo); z=c[a:a+d.shape[0],e:e+d.shape[1]]; d=d[:z.shape[0],:z.shape[1]]; z[:]=z*(1-d[...,3:])+d[...,:3]*d[...,3:]
        G=np.zeros((H_,W_,4),np.float32); G[y*96:y*96+ho,x*96:x*96+wo]=np.dstack([c,np.ones((ho,wo))]); m=r[...,3:]; Z=G*(1-m)+r*m; Z[...,3]=np.maximum(G[...,3],m[...,0]); sp('j_'+n,klein(Z,(int(W_*.55),int(H_*.55))))
    for i in range(5):      # Dampf: Wolken, wie Buchmaler sie setzen, mit eingerollten Bögen
        r=np.random.default_rng(i+3); b=Blatt(2,2); KR=[(1+np.cos(k*1.05)*.50,1+np.sin(k*1.05)*.46,r.uniform(.33,.43)) for k in range(6)]
        [b.oval(x,y,R,R,'creme') for x,y,R in KR]; b.oval(1,1,.56,.52,'creme',flach=True)
        for x,y,R in KR[::2]: t=np.linspace(0,4.4,14); b.zug(np.stack([x+np.cos(t+i)*R*.62*(1-t/6),y+np.sin(t+i)*R*.62*(1-t/6)],1),.055,.03,'petrolh',flach=True,rand=False)
        sp(f'dampf_{i}',klein(male(b.fertig(),1.6,1.0),(192,192)))
    def zeichen(n,g,f): b=Blatt(1,1); f(b); sp(n,klein(male(b.fertig(),1.7,1.2),(g,g)))
    def muenze(b): b.oval(.5,.5,.44,.44,'gelb',flach=True); b.oval(.5,.5,.31,.31,'ocker',flach=True); b.form([(.5,.30),(.62,.5),(.5,.70),(.38,.5)],'creme',eckig=True,flach=True)
    def sonne(b):
        for i in range(8): a=i*np.pi/4; u,v=np.cos(a),np.sin(a); b.form([(.5+u*.30-v*.09,.5+v*.30+u*.09),(.5+u*.49,.5+v*.49),(.5+u*.30+v*.09,.5+v*.30-u*.09)],'gelb',eckig=True,flach=True)
        b.oval(.5,.5,.27,.27,'orange',flach=True)
    zeichen('z_muenze',64,muenze); zeichen('z_sonne',64,sonne)
