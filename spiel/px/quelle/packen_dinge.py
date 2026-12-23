"""i_*.png aus /tmp/px ins Spiel, dazu die Leute groß und freigestellt (g_*.png). Aufruf: python3 packen_dinge.py"""
import numpy as np, cv2, glob, os
from PIL import Image
from packen import laden, zeichnung, raus, aus
from oberflaeche import alt
for p in sorted(glob.glob('/tmp/px/i_*.png')):
    n=os.path.basename(p)[:-4]; c,a=laden(p); c=zeichnung(c,a,2,.35); c=zeichnung(c,a,16,.25); f=np.array([.92,1.0,1.06],np.float32)*(.50 if n.startswith('i_rueck') else 1.42 if n in('i_eisen','i_hufeisen') else 1.10); raus(n,np.clip(c*f,0,1),a)
for p in glob.glob(f'{alt}/*.jpg'):
    n=os.path.basename(p)[:-4]; a=np.array(Image.open(p).convert('RGB')).astype(np.float32)/255; H,W=a.shape[:2]; a=a[int(H*.02):int(H*.985),int(W*.02):int(W*.98)]
    hell=a.min(2); m=(cv2.GaussianBlur(hell,(0,0),1.5)>.70).astype(np.uint8); z,l=cv2.connectedComponents(m); r=set(l[0])|set(l[:,0])|set(l[:,-1]); r.discard(0); bg=np.isin(l,list(r)).astype(np.uint8); bg=cv2.dilate(bg,np.ones((5,5))); A=1-cv2.GaussianBlur(bg.astype(np.float32),(0,0),1.6)
    c=a*np.array([1.0,.94,.84],np.float32); f=560/c.shape[1]; g=(560,int(c.shape[0]*f)); A2=cv2.resize(A,g,interpolation=cv2.INTER_AREA); C=cv2.resize(c*A[...,None],g,interpolation=cv2.INTER_AREA)/np.maximum(A2,1e-3)[...,None]; raus('g_'+n,np.clip(C[...,::-1],0,1),np.clip(A2,0,1))
# Geräte als Symbol: Rückwand, Inhalt und Rahmen in einem Bild (j_*.png)
def lies(n): return np.array(Image.open(f'{aus}/{n}.png').convert('RGBA')).astype(np.float32)/255
for n,(x,y,b,h) in dict(ofen=(1,1,4,3),kessel=(1,1,3,3),werkbank=(0,0,5,3)).items():
    r=lies('i_'+n); w=lies('i_rueck_'+n); H,W=r.shape[:2]; z=np.zeros((H,W,4),np.float32); w[...,:3]=np.clip(w[...,:3]*1.5,0,1)
    hh,ww=h*96,b*96; yy,xx=np.mgrid[0:hh,0:ww].astype(np.float32); u=1-yy/hh
    if n=='ofen':
        f=np.clip(1.15-u*1.25-.35*np.abs(np.sin(xx/ww*3.14*3.5+.6))*u*1.6,0,1); c=np.stack([np.clip(f*2.4,0,1),np.clip(f*1.7-.25,0,1),np.clip(f*1.3-.75,0,1)],2); m=np.clip(f*3,0,1)[...,None]; w[...,:3]=w[...,:3]*(1-m)+c*m
    if n=='kessel': m=(u<.66+.02*np.sin(xx/14)).astype(np.float32)[...,None]*.9; w[...,:3]=w[...,:3]*(1-m)+np.array([.25,.72,.55])*m; [cv2.circle(w,(int(q*ww),int((1-v)*hh)),int(s),(.75,.98,.85,1),-1,cv2.LINE_AA) for q,v,s in((.25,.35,16),(.6,.5,22),(.75,.22,13),(.42,.18,10))]
    if n=='werkbank':
        for a,px,py,d in(('i_eisen',.10,.42,0),('i_hufeisen',.58,.20,0)): t=lies(a); t=t[...,:]; th,tw=t.shape[:2]; X,Y=int(px*ww),int(py*hh); m=t[...,3:]; w[Y:Y+th,X:X+tw]=w[Y:Y+th,X:X+tw]*(1-m)+t*m
    z[y*96:y*96+hh,x*96:x*96+ww]=w; m=r[...,3:]; o=z*(1-m)+r*m; o[...,3]=np.maximum(z[...,3],r[...,3]); Image.fromarray((np.clip(o,0,1)*255).astype(np.uint8)).save(f'{aus}/j_{n}.png')
