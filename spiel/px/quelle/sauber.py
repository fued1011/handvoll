"""Der saubere Look: flache Farbe, ein Schattenton, ein Licht, eine ruhige Kontur außen. Kein Strichmuster, nirgends Schwarz.
Nimmt die Blätter von blaetter.py (/tmp/hs/*.npy). Aufruf: python3 sauber.py [namensanfang,...]"""
import numpy as np, cv2, glob, os, sys
from palette import rgb, KONTUR
hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..')
L=np.array([-.42,.52,.74],np.float32); L/=np.linalg.norm(L)
def glatt(a,s): return cv2.GaussianBlur(a.astype(np.float32),(0,0),s) if s>0 else a.astype(np.float32)
def male(B,f=1.0,dick=1.0,innen=1.0,schatten=1.0):
    """f = Bildpunkte je Bildschirmpunkt. Gibt RGBA zurück."""
    B=B.astype(np.float32); r=int(np.ceil(5*f)); B=np.dstack([cv2.copyMakeBorder(B[...,i:i+4],r,r,r,r,cv2.BORDER_CONSTANT,value=0) for i in range(0,16,4)])
    a=B[...,3]; fest=a>.5; c=B[...,:3]/np.maximum(a,1e-3)[...,None]; idd=B[...,4:6]; leucht=(B[...,6]>.5)&fest; n=B[...,12:15]/np.maximum(B[...,15:16],1e-3)*2-1
    ton=(n[...,0]*L[0]-n[...,1]*L[1]+n[...,2]*L[2])*fest; g=glatt(fest,.8*f); ton=glatt(ton,.8*f)/np.maximum(g,.05)      # leicht beruhigt, damit die Schattengrenze eine Linie wird
    w=.045; dunkel=np.clip((.36-ton)/w+.5,0,1)*schatten; hell=np.clip((ton-.93)/w+.5,0,1); dunkel[leucht]=0; hell[leucht]=0
    c=c*(1-dunkel[...,None]*(1-np.array([.70,.60,.72],np.float32))); c=c+(np.array([1,.97,.88],np.float32)-c)*(hell*.15)[...,None]
    # Linien innen: nur zwischen Teilen, im dunklen Ton der Farbe
    k=np.zeros(a.shape,bool); fern=np.zeros(a.shape,np.float32)
    for s in((0,1),(1,0)):
        d=(np.abs(idd-np.roll(idd,s,(0,1))).sum(2)>.004)&fest&np.roll(fest,s,(0,1)); k|=d; fern=np.maximum(fern,np.abs(B[...,:3]-np.roll(B[...,:3],s,(0,1))).sum(2)*d)
    di,lab=cv2.distanceTransformWithLabels((~k).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL)
    if k.any():
        tab=np.zeros(lab.max()+1,np.float32); tab[lab[k]]=fern[k]; st=np.clip(tab[lab]*2.2,.42,1)
        li=np.clip((.62*innen*f-di)/(.6*f)+.5,0,1)*st*fest*np.where(leucht,.5,1); c=c*(1-li[...,None]*(1-np.array([.42,.34,.46],np.float32)))
    da=cv2.distanceTransform((~fest).astype(np.uint8),cv2.DIST_L2,5); A=np.clip((2.0*dick*f-da)/(.8*f)+.5,0,1); m=np.clip(glatt(fest,.45*f)*1.0,0,1)[...,None]; m=np.where(fest[...,None],np.clip((m-.5)*2+.0,0,1)*0+1,0) if f<1.5 else m*fest[...,None]+(1-fest[...,None])*0
    o=np.dstack([c*m+KONTUR*(1-m),np.maximum(A,fest)]); return o[r-int(r):,:] if False else o[r:-r,r:-r]
def klein(d,g):
    a=cv2.resize(d[...,3],g,interpolation=cv2.INTER_AREA); return np.dstack([cv2.resize(d[...,:3]*d[...,3:],g,interpolation=cv2.INTER_AREA)/np.maximum(a,1e-3)[...,None],a])
def sp(n,d): cv2.imwrite(f'{aus}/{n}.png',(np.clip(np.dstack([d[...,2::-1],d[...,3]]),0,1)*255+.5).astype(np.uint8),[cv2.IMWRITE_PNG_COMPRESSION,9])
def bogen(ims,datei,grund=(.29,.24,.31),mass=(1500,2000),mal=1.0):
    B=np.full((*mass,3),grund,np.float32); x=y=20; z=0
    for d in ims:
        d=klein(d,(int(d.shape[1]*mal),int(d.shape[0]*mal))); h,w=d.shape[:2]
        if x+w>mass[1]-20: x=20; y+=z+18; z=0
        if y+h>mass[0]: break
        B[y:y+h,x:x+w]=B[y:y+h,x:x+w]*(1-d[...,3:])+d[...,:3]*d[...,3:]; x+=w+18; z=max(z,h)
    cv2.imwrite(datei,(B[...,::-1]*255).astype(np.uint8))
def zeichen(n,d,gr=300): h,w=d.shape[:2]; f=min(1,gr/max(h,w)); sp('d_'+n,klein(d,(round(w*f),round(h*f))))
if __name__=='__main__':
    nur=sys.argv[1].split(',') if len(sys.argv)>1 else None; ims=[]
    for p in sorted(glob.glob('/tmp/hs/*.npy')):
        n=os.path.basename(p)[:-4]
        if n.startswith(('wi_','raeuber','k_','rad_1','rad_2','rad_3','rad_4','rad_5')) or (nur and not any(n.startswith(x) for x in nur)): continue
        B=np.load(p)
        if n.startswith('i_'):
            d=male(B,2.25,.9); sp(n,d); ims.append(d)
            if 'rueck' not in n: zeichen(n[2:],d)
        else:
            d=male(B,2.0,1.0,.8); h,w=d.shape[:2]; sp(n,klein(d,(w//2,h//2)))
    if ims: bogen(ims,'/tmp/bogen.png',mal=1/1.3)
