"""Buchmalerei: Pigment, das sich am Rand sammelt, Weißhöhung an der Lichtseite, Blattgold, eine feine Sepialinie von Hand.
Nimmt die Blätter von blaetter.py (/tmp/hs/*.npy). Aufruf: python3 sauber.py [namensanfang,...]"""
import numpy as np, cv2, glob, os, sys
from palette import rgb, hx, KONTUR, P0, BUCH, WAGEN
hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..'); NAM=list(P0); PAL=np.array([hx(P0[n]) for n in NAM])
S01=lambda x:np.clip(x,0,1)
def glatt(a,s): return cv2.GaussianBlur(a.astype(np.float32),(0,0),s) if s>0 else a.astype(np.float32)
def rausch(h,w,s,saat=0,okt=1):
    r=np.random.default_rng(abs(saat)); o=np.zeros((h,w),np.float32); g=0
    for k in range(okt): q=max(s/2**k,1.01); o+=cv2.resize(r.normal(0,1,(int(h/q)+3,int(w/q)+3)).astype(np.float32),(w,h),interpolation=cv2.INTER_CUBIC)/2**k; g+=1/2**k
    return o/g
def gold(h,w,saat=2,f=1.0):
    """Blattgold: ruhiger Verlauf, kein Fleckenmuster. Den wandernden Glanz legt der Shader darüber."""
    y,x=np.mgrid[0:h,0:w]; u=S01(.46+.30*np.sin((x*.8+y)/(46*f)+saat)+.05*rausch(h,w,3*f,saat+1,2)+.10*rausch(h,w,60*f,saat+2,2)); return hx('b87814')+(hx('ffdc6a')-hx('b87814'))*u[...,None]
def male(B,f=1.0,dick=1.0,innen=1.0,schatten=1.0,farben=None,saat=1):
    """f = Bildpunkte je Bildschirmpunkt. Gibt RGBA zurück."""
    r=int(6*f); B=np.dstack([cv2.copyMakeBorder(B[...,i:i+4].astype(np.float32),r,r,r,r,cv2.BORDER_CONSTANT,value=0) for i in range(0,16,4)]); h,w=B.shape[:2]
    y,x=np.mgrid[0:h,0:w].astype(np.float32); dx=rausch(h,w,22*f,saat)*.62*f; dy=rausch(h,w,22*f,saat+9)*.62*f; B=np.dstack([cv2.remap(B[...,i:i+4],x+dx,y+dy,cv2.INTER_NEAREST) for i in range(0,16,4)])      # die Hand zittert ein wenig
    a=B[...,3]; fest=a>.5; c0=B[...,:3]/np.maximum(a,1e-3)[...,None]; idx=np.zeros((h,w),int); d0=np.full((h,w),9.,np.float32)
    for i,p in enumerate(PAL): d=((c0-p)**2).sum(2); m=d<d0; idx[m]=i; d0[m]=d[m]
    pg={**BUCH,**(farben or {})}; c=np.array([hx(pg[n]) for n in NAM])[idx]; n=B[...,12:15]/np.maximum(B[...,15:16],1e-3)*2-1; idd=B[...,4:6]
    k=np.zeros((h,w),bool); fern=np.zeros((h,w),np.float32)
    for s in((0,1),(1,0)): d=(np.abs(idd-np.roll(idd,s,(0,1))).sum(2)>.004)&fest&np.roll(fest,s,(0,1)); k|=d; fern=np.maximum(fern,np.abs(c-np.roll(c,s,(0,1))).sum(2)*d)
    st=np.ones((h,w),np.float32); di=np.full((h,w),99,np.float32)
    if k.any(): di,lab=cv2.distanceTransformWithLabels((~k).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); tab=np.zeros(lab.max()+1,np.float32); tab[lab[k]]=fern[k]; st=np.clip(.45+tab[lab]*1.6,0,1)
    da=cv2.distanceTransform((~fest).astype(np.uint8),cv2.DIST_L2,5); dn=cv2.distanceTransform(fest.astype(np.uint8),cv2.DIST_L2,5)
    L=(-.45,.62,.64); t=glatt((n[...,0]*L[0]-n[...,1]*L[1]+n[...,2]*L[2])*fest,1.2*f)/np.maximum(glatt(fest,1.2*f),.05); g=rausch(h,w,5*f,saat+3,3); g2=rausch(h,w,40*f,saat+4,2); fl=rausch(h,w,14*f,saat+6,2)
    leucht=(B[...,6]>.5)&fest; sch=S01((.57-t)*4.5+g*.22)*.86*schatten*(~leucht); c=c*(1-sch[...,None]*(1-np.array([.60,.52,.58],np.float32))*.92); nah=np.minimum(di,dn); c=c*(1-.15*np.exp(-nah/(2.6*f)))[...,None]*(1+.045*g+.04*g2)[...,None]
    au=np.isin(idx,[NAM.index('ocker')]); c=np.where(au[...,None],gold(h,w,saat,f)*(1-.42*sch[...,None]),c)
    ho=np.exp(-((nah-3.1*f)/(.62*f))**2)*S01((t-.70)*7)*S01(fl*1.6+.75)*fest*(~au); c=c+(hx('fffaf0')-c)*(ho*S01(1.25-c.mean(2)*.9)*.80)[...,None]
    di_=(1.0+.34*rausch(h,w,16*f,saat+7))*f; li=S01((.60*innen*di_-di)/(.7*f)+.5)*.82*st*fest; c=c+(KONTUR-c)*li[...,None]; A=S01((1.6*dick*di_-da)/(.8*f)+.5); m=(glatt(fest,.4*f)*fest)[...,None]
    return np.dstack([S01(c*m+KONTUR*(1-m)),np.maximum(A,fest)]).astype(np.float32)[r:-r,r:-r]
def klein(d,g):
    a=cv2.resize(d[...,3],g,interpolation=cv2.INTER_AREA); return np.dstack([cv2.resize(d[...,:3]*d[...,3:],g,interpolation=cv2.INTER_AREA)/np.maximum(a,1e-3)[...,None],a])
def sp(n,d): cv2.imwrite(f'{aus}/{n}.png',(np.clip(np.dstack([d[...,2::-1],d[...,3]]),0,1)*255+.5).astype(np.uint8),[cv2.IMWRITE_PNG_COMPRESSION,9])
def bogen(ims,datei,grund=(.94,.87,.71),mass=(1500,2000),mal=1.0):
    B=np.full((*mass,3),grund,np.float32); x=y=20; z=0
    for d in ims:
        d=klein(d,(int(d.shape[1]*mal),int(d.shape[0]*mal))); h,w=d.shape[:2]
        if x+w>mass[1]-20: x=20; y+=z+18; z=0
        if y+h>mass[0]: break
        B[y:y+h,x:x+w]=B[y:y+h,x:x+w]*(1-d[...,3:])+d[...,:3]*d[...,3:]; x+=w+18; z=max(z,h)
    cv2.imwrite(datei,(B[...,::-1]*255).astype(np.uint8))
def zeichen(n,d,gr=300): h,w=d.shape[:2]; f=min(1,gr/max(h,w)); sp('d_'+n,klein(d,(round(w*f),round(h*f))))
def pergament(h,w,saat=5,ton='f3e3bd',f=1.0): return hx(ton)*(1+rausch(h,w,110*f,saat,3)*.030+rausch(h,w,5*f,saat+1,2)*.010)[...,None]
if __name__=='__main__':
    nur=sys.argv[1].split(',') if len(sys.argv)>1 else None; ims=[]
    for p in sorted(glob.glob('/tmp/hs/*.npy')):
        n=os.path.basename(p)[:-4]; saat=sum(map(ord,n))%97+1
        if n.startswith(('wi_','raeuber','k_','rad_1','rad_2','rad_3','rad_4','rad_5')) or (nur and not any(n.startswith(x) for x in nur)): continue
        B=np.load(p)
        if n.startswith('wr_'):       # Rückwand: eine leere Seite; die Hilfslinien des Schreibers zieht das Spiel
            h,w=B.shape[0]//2,B.shape[1]//2; y,x=np.mgrid[0:h,0:w]; d=np.minimum(np.minimum(x,w-x),np.minimum(y,h-y)); o=pergament(h,w,saat)*(1-.20*np.exp(-d/16)-.10*np.exp(-y/40))[...,None]; sp(n,np.dstack([S01(o),np.ones((h,w),np.float32)])); continue
        if n.startswith('i_'):
            d=male(B,2.25,.95,saat=saat); sp(n,d); ims.append(d)
            if 'rueck' not in n: zeichen(n[2:],d)
        else:
            d=male(B,2.0,1.0,.9,farben=WAGEN if n.startswith(('w_','lok','rad','laterne')) else None,saat=saat); h,w=d.shape[:2]; sp(n,klein(d,(w//2,h//2)))
    if ims: bogen(ims,'/tmp/bogen.png',mal=1/1.3)
