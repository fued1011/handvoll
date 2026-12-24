"""Die Leute: innere schwarze Schnitte werden zum dunklen Ton der eigenen Farbe, Korn verschwindet, nur die Kontur bleibt dunkel.
Aufruf: python3 gesichter.py -> ../g_*.png (groß, frei), ../p_*.png, ../q_*.png (klein, vor Farbe)"""
import numpy as np, cv2, glob, os
from palette import rgb, KONTUR
from sauber import aus, hier, sp
def saubere(c,A):
    """c = Farbe 0..1, A = Deckung."""
    u=(c*255).astype(np.uint8)
    for _ in range(3): u=cv2.bilateralFilter(u,9,34,7)
    c=u.astype(np.float32)/255; h=c.max(2); tinte=np.clip((.36-h)/.10+.5,0,1); hart=(tinte>.35)&(A>.3)
    d,lab=cv2.distanceTransformWithLabels(cv2.dilate(hart.astype(np.uint8),np.ones((5,5))),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL)
    frei=~(cv2.dilate(hart.astype(np.uint8),np.ones((5,5)))>0)&(A>.9); tab=np.zeros((lab.max()+1,3),np.float32); tab[lab[frei]]=c[frei]; nah=tab[lab] if frei.any() else c
    w=(frei|hart).astype(np.float32)[...,None]; nah=cv2.GaussianBlur(nah*w,(0,0),5)/np.maximum(cv2.GaussianBlur(w,(0,0),5)[...,None],1e-3)
    innen=cv2.distanceTransform((A>.5).astype(np.uint8),cv2.DIST_L2,5); aussen=np.clip((11-innen)/3+.5,0,1)[...,None]     # die Kontur außen bleibt Kontur
    dicke=cv2.distanceTransform(hart.astype(np.uint8),cv2.DIST_L2,5); fett=np.clip((glatt_max(dicke,9)-5.5)/3,0,1)[...,None]
    ton=nah*np.array([.56,.43,.46],np.float32)*(1-.35*fett)+KONTUR*.10; zeile=ton*(1-aussen)+KONTUR*aussen
    t=tinte[...,None]; hell=np.where(t>.02,np.maximum(c,nah*.9),c); o=hell*(1-t)+zeile*t
    g=o.mean(2,keepdims=True); return np.clip(g+(o-g)*.93,0,1)**.92
def glatt_max(a,k): return cv2.dilate(a,np.ones((k,k)))
if __name__=='__main__':
    import subprocess
    for p in sorted(glob.glob(f'{hier}/vorlagen/g_*.png')):
        n=os.path.basename(p)[2:-4]; q=cv2.imread(p,cv2.IMREAD_UNCHANGED).astype(np.float32)/255; c,A=q[...,2::-1],q[...,3]; o=saubere(c,A); sp('g_'+n,np.dstack([o,A]))
        k=int(o.shape[1]*.62); ys=np.where(A.max(1)>.5)[0][0]; Y=max(0,ys-12); S=A[Y:Y+k].sum(0); m=(S*np.arange(len(S))).sum()/S.sum(); X=int(np.clip(m-k/2,0,o.shape[1]-k)); b=o[Y:Y+k,X:X+k]; a=A[Y:Y+k,X:X+k,None]; b=b*a+rgb('petrol')*(1-a)
        for v,s in(('p',224),('q',96)): sp(f'{v}_{n}',np.dstack([cv2.resize(b,(s,s),interpolation=cv2.INTER_AREA),np.ones((s,s),np.float32)]))
