"""Bringt die Blender-Bilder ins Spiel: volle Auflösung, weiche Kante, etwas mehr Zeichnung. Aufruf: python3 packen.py
Ein Feld sind 128 Bildpunkte. Im Spiel zählt es 32 Einheiten; stil.gd teilt beim Laden durch vier (Landschaft und Häuser durch zwei)."""
import numpy as np, cv2, glob, os
hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..')
def klein(a,k):
    if k==1: return a
    h,w=a.shape[:2]; return cv2.resize(a,(w//k,h//k),interpolation=cv2.INTER_AREA)
def saum(c,a):
    """Farbe über den Rand hinausziehen, damit beim Vergrößern kein dunkler Saum entsteht."""
    m=np.maximum(cv2.GaussianBlur(a,(0,0),3),1e-4); q=cv2.GaussianBlur(c*a[...,None],(0,0),3)/m[...,None]; return np.where(a[...,None]>.02,c,np.clip(q,0,1))
def laden(p): im=cv2.imread(p,-1).astype(np.float32)/255; return im[...,:3],im[...,3]
def zeichnung(c,a,s,k):
    """Kontrast in der Fläche: hebt Kanten und Material, ohne harte Linien."""
    w=np.maximum(cv2.GaussianBlur(a,(0,0),s),1e-3)[...,None]; bl=cv2.GaussianBlur(c*a[...,None],(0,0),s)/w; return np.clip(c+(c-bl)*k,0,1)
def raus(n,c,a): cv2.imwrite(f'{aus}/{n}.png',(np.dstack([np.clip(saum(c,a),0,1),a])*255+.5).astype(np.uint8),[cv2.IMWRITE_PNG_COMPRESSION,9])
def mini(n,g,vor):
    c,a=laden(f'/tmp/px/{n}.png')
    if n=='ofen': yy,xx=np.mgrid[0:256,0:256]; d=np.hypot(xx-127.5,yy-139.5); f=np.clip((yy-84)/112,0,1)[...,None]; m=np.clip((64-d)/2,0,1)[...,None]; c=c*(1-m)+(np.array([.02,.10,.62])*(1-f)+np.array([.38,.80,1.])*f)*m   # hier brennt es auch
    ys,xs=np.where(a>.3); s=np.s_[ys.min():ys.max()+1,xs.min():xs.max()+1]; c,a=c[s],a[s]; h,w=a.shape; f=g/max(h,w); W,H=max(4,round(w*f)),max(4,round(h*f)); art=cv2.INTER_AREA if f<1 else cv2.INTER_CUBIC
    A=np.clip(cv2.resize(a,(W,H),interpolation=art),0,1); C=cv2.resize(c*a[...,None],(W,H),interpolation=art)/np.maximum(A,1e-3)[...,None]; C=np.clip((C-.45)*1.18+.52,0,1); raus(f'{vor}_{n}',zeichnung(C,A,1.2,.5),A)
def packe(n,k=1,licht=1.):
    c,a=laden(f'/tmp/px/{n}.png'); A=klein(a,k); C=klein(c*a[...,None],k)/np.maximum(A,1e-3)[...,None]; C=zeichnung(C,A,2.2,.45); C=zeichnung(C,A,14,.22)*licht
    if n=='ofen': yy,xx=np.mgrid[0:256,0:256]; A=A*np.clip((np.hypot(xx-127.5,yy-139.5)-64)/1.5,0,1).astype(np.float32)      # Öffnung: dahinter brennt das Feuer
    raus(n,C,A); p=f'/tmp/px/{n}_n.png'
    if os.path.exists(p) and not n.startswith(('k_','o_')):
        q,qa=laden(p); q=klein(q*qa[...,None],2)/np.maximum(klein(qa,2),1e-3)[...,None]     # Bild ist BGR = (z,y,x) der Welt; halbe Auflösung reicht fürs Licht
        x,y,z=q[...,2]*2-1,-(q[...,1]*2-1),q[...,0]*2-1; l=np.sqrt(x*x+y*y+z*z)+1e-4; N=np.dstack([y/l,z/l,x/l])*.5+.5; cv2.imwrite(f'{aus}/{n}_n.png',(np.clip(N,0,1)*255).astype(np.uint8),[cv2.IMWRITE_PNG_COMPRESSION,9])
def glut():
    c,a=laden('/tmp/px/stahl.png'); l=c.mean(2); i=a>.5; l=np.clip((l-l[i].min())/(np.percentile(l[i],96)-l[i].min()),0,1); r=np.random.default_rng(2); l=np.clip(l*.95+(cv2.resize(r.random((9,9)).astype(np.float32),l.shape[::-1],interpolation=cv2.INTER_CUBIC)-.5)*.45,0,1)*4
    T=np.array([[.10,.09,.37],[.10,.24,.80],[.12,.45,.95],[.30,.72,1.],[.72,.96,1.]],np.float32); i=np.minimum(l.astype(int),3); f=(l-i)[...,None]; cv2.imwrite('/tmp/px/glut.png',(np.dstack([T[i]*(1-f)+T[i+1]*f,a])*255).astype(np.uint8)); os.system('cp /tmp/px/stahl_n.png /tmp/px/glut_n.png')
if __name__=='__main__':
    glut()
    for p in sorted(glob.glob('/tmp/px/*.png')):
        n=os.path.basename(p)[:-4]
        if n.endswith('_n') or n.startswith(('u_','l_','i_')): continue
        packe(n)
        if not n.startswith(('w_','wi_','wr_','lok','k_','rad','o_','raeuber')) and not n.endswith(('_1','_2','_3')) and n!='gitter': mini(n,120,'m'); mini(n,52,'s')
