"""Die Leute: Der alte schwarze Schnitt wird zur Lasur im dunklen Ton der eigenen Farbe, nur feine Striche (Augen, Mund, Falten) bleiben als Sepialinie. Farben werden Pigmente.
Aufruf: python3 gesichter.py [name,...] -> ../g_*.png (groß, frei), ../p_*.png, ../q_*.png (klein, vor Gold)"""
import numpy as np, cv2, glob, os, sys
from palette import hx, KONTUR
from sauber import hier, sp, rausch, glatt, gold, S01, klein
from scipy.interpolate import RBFInterpolator
ANK=[('f5a03c','f8d8b2'),('d97f2a','e9ad86'),('b45f26','c5805a'),('f3d9a5','fdf4dc'),('d8bd8a','ead9b4'),('8f3a1c','c33427'),('6a2a16','962620'),('a8431f','d6402c'),('8a4a22','955c34'),('5a3018','704028'),('7c7434','3f8250'),('5a5526','2f6642'),('a59a45','6fae58'),('8a8a85','a9b2ba'),('b9b7ae','dce1e0'),('5f6f80','2f5ca8'),('8494a4','5b8acb'),('4a4a48','6b6460'),('1b1410','4a3026'),('303030','4a3630'),('f7b53a','f0b83a'),('c49a5a','d8b47c')]
_a=np.array([hx(a) for a,b in ANK]); _b=np.array([hx(b) for a,b in ANK]); _g=np.linspace(0,1,17); LUT=np.clip(RBFInterpolator(_a,_b,kernel='linear',smoothing=.002)(np.stack(np.meshgrid(_g,_g,_g,indexing='ij'),-1).reshape(-1,3)).reshape(17,17,17,3),0,1)
def pigment(c):
    q=S01(c)*16; i=np.minimum(q.astype(int),15); f=q-i; o=0
    for a in(0,1):
        for b in(0,1):
            for d in(0,1): w=np.where(a,f[...,0],1-f[...,0])*np.where(b,f[...,1],1-f[...,1])*np.where(d,f[...,2],1-f[...,2]); o=o+LUT[i[...,0]+a,i[...,1]+b,i[...,2]+d]*w[...,None]
    return o.astype(np.float32)
def mensch(c,A,saat):
    u=(c*255).astype(np.uint8)
    for _ in range(3): u=cv2.bilateralFilter(u,9,34,7)
    c=u.astype(np.float32)/255; h,w=A.shape; weiss=((c.min(2)>.90)&(c.max(2)-c.min(2)<.075)&(A>.3)).astype(np.uint8); A=np.minimum(A,1-S01(glatt(cv2.dilate(cv2.morphologyEx(weiss,cv2.MORPH_OPEN,np.ones((5,5))),np.ones((5,5))),.8)*1.2)); c=np.where((cv2.dilate(weiss,np.ones((7,7)))>0)[...,None],np.minimum(c,.30),c) if weiss.any() else c; h_=c.max(2); ti=S01((.36-h_)/.10+.5)*(A>.3); hart=(ti>.5).astype(np.uint8); w5=cv2.dilate(hart,np.ones((5,5)))
    _,lab=cv2.distanceTransformWithLabels(w5,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); frei=(w5==0)&(A>.9); tab=np.zeros((lab.max()+1,3),np.float32); tab[lab[frei]]=c[frei]; nah=tab[lab]; m=(w5>0)[...,None]; nah=np.where(m,nah,c); sanft=np.dstack([cv2.medianBlur((nah[...,i]*255).astype(np.uint8),9) for i in range(3)]).astype(np.float32)/255; nah=np.where(m,sanft,c)
    f=pigment(nah); din=cv2.distanceTransform(hart,cv2.DIST_L2,5); voll=cv2.distanceTransform((A>.5).astype(np.uint8),cv2.DIST_L2,5)
    kern=cv2.dilate((din>4.2).astype(np.uint8),cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(11,11))).astype(np.float32); dick=S01(glatt(kern,1.6)*1.0)        # wo der Schnitt breit war
    saum=S01(1.6-np.abs(din-1.2)); tief=f*np.array([.50,.40,.42],np.float32)+KONTUR*.10; ganz=S01(glatt(cv2.dilate((din>13).astype(np.uint8),np.ones((23,23))),3))[...,None]; tief=tief*(1-ganz)+hx('4e352c')*ganz; f_=f+(tief-f)*(ti*dick)[...,None]; linie=ti*(1-dick)*.92; linie=np.maximum(linie,ti*dick*.35*saum)
    f=f_*(1+.040*rausch(h,w,5,saat,3)+.040*rausch(h,w,60,saat+2,2))[...,None]; f=f+(KONTUR-f)*linie[...,None]; k=S01((3.6-voll)/1.2+.5)[...,None]; f=f*(1-k)+KONTUR*k; return np.dstack([S01(f),A])
if __name__=='__main__':
    nur=sys.argv[1].split(',') if len(sys.argv)>1 else None
    for z,p in enumerate(sorted(glob.glob(f'{hier}/vorlagen/g_*.png'))):
        n=os.path.basename(p)[2:-4]
        if nur and n not in nur: continue
        q=cv2.imread(p,-1).astype(np.float32)/255; d=mensch(q[...,2::-1],q[...,3],z*7+3); sp('g_'+n,d); o,A=d[...,:3],d[...,3]
        k=int(o.shape[1]*.62); ys=np.where(A.max(1)>.5)[0][0]; Y=max(0,ys-12); S=A[Y:Y+k].sum(0); m=(S*np.arange(len(S))).sum()/S.sum(); X=int(np.clip(m-k/2,0,o.shape[1]-k)); b=o[Y:Y+k,X:X+k]; a=A[Y:Y+k,X:X+k,None]; b=b*a+gold(*b.shape[:2],z,2)*(1-a)
        for v,s in(('p',224),('q',96)): sp(f'{v}_{n}',np.dstack([cv2.resize(b,(s,s),interpolation=cv2.INTER_AREA),np.ones((s,s),np.float32)]))
