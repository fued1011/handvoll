"""Verkleinert die Blender-Bilder auf Pixelgröße: harte Kante, kräftiger Kontrast, dunkler Umriss. Aufruf: python3 packen.py"""
import numpy as np, cv2, glob, os
K=4; hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..')
def klein(a,k=K): h,w=a.shape[:2]; return cv2.resize(a,(w//k,h//k),interpolation=cv2.INTER_AREA)
def mini(n,g,vor):
    p=f'/tmp/px/{n}.png'; im=cv2.imread(p,-1).astype(np.float32)/255; ys,xs=np.where(im[...,3]>.4); im=im[ys.min():ys.max()+1,xs.min():xs.max()+1]; h,w=im.shape[:2]; f=g/max(h,w); W,H=max(1,round(w*f)),max(1,round(h*f)); a=cv2.resize(im[...,3],(W,H),interpolation=cv2.INTER_AREA); c=cv2.resize(im[...,:3]*im[...,3:],(W,H),interpolation=cv2.INTER_AREA)/np.maximum(a,1e-3)[...,None]
    c=np.clip((c-.45)*1.25+.5,0,1); m=(a>.45).astype(np.float32); cv2.imwrite(f'{aus}/{vor}_{n}.png',(np.dstack([c,m])*255).astype(np.uint8))
def packe(n,umriss=True,schaerfe=.9,schwelle=.5,k=K):
    im=cv2.imread(f'/tmp/px/{n}.png',-1).astype(np.float32)/255; al=im[...,3]; c=klein(im[...,:3]*al[...,None],k); a=klein(al,k); c=c/np.maximum(a,1e-3)[...,None]
    m=(a>schwelle).astype(np.float32); w=cv2.GaussianBlur(m,(0,0),1.); bl=cv2.GaussianBlur(c*m[...,None],(0,0),1.)/np.maximum(w,1e-3)[...,None]; c=np.clip(c+(c-bl)*schaerfe,0,1)
    if umriss:
        inn=cv2.erode(m,np.ones((3,3),np.uint8),borderValue=0); rand=(m-inn)*(1 if 1 else 0); u=np.zeros_like(m); u[:-1]=np.maximum(u[:-1],m[:-1]-m[1:]); u[-1]=m[-1]; r=np.zeros_like(m); r[:,:-1]=np.maximum(0,m[:,:-1]-m[:,1:]); r[:,-1]=m[:,-1]
        c*=(1-.55*np.maximum(u,r*.8))[...,None]
    if n=='ofen': yy,xx=np.mgrid[0:64,0:64]; m[np.hypot(xx-31.5,yy-34.6)<16.2]=0      # Öffnung: dahinter brennt das Feuer
    cv2.imwrite(f'{aus}/{n}.png',(np.dstack([np.clip(c,0,1),m])*255).astype(np.uint8))
    p=f'/tmp/px/{n}_n.png'
    if os.path.exists(p):
        q=cv2.imread(p,-1).astype(np.float32)/255; q=klein(q[...,:3]*q[...,3:],k)/np.maximum(klein(q[...,3],k),1e-3)[...,None]; # Bild ist BGR = (z,y,x) der Welt
        x,y,z=q[...,2]*2-1,-(q[...,1]*2-1),q[...,0]*2-1; l=np.sqrt(x*x+y*y+z*z)+1e-4; N=np.dstack([y/l,z/l,x/l])*.5+.5; cv2.imwrite(f'{aus}/{n}_n.png',(np.dstack([np.clip(N,0,1),m])*255).astype(np.uint8))
if __name__=='__main__':
    import sys
    st=cv2.imread('/tmp/px/stahl.png',-1).astype(np.float32)/255; l=st[...,:3].mean(2); l=np.clip((l-l[st[...,3]>.5].min())/(np.percentile(l[st[...,3]>.5],96)-l[st[...,3]>.5].min()),0,1); r=np.random.default_rng(2); l=np.clip(l*.95+(cv2.resize(r.random((9,9)).astype(np.float32),l.shape[::-1],interpolation=cv2.INTER_CUBIC)-.5)*.45,0,1)*4
    T=np.array([[.10,.09,.37],[.10,.24,.80],[.12,.45,.95],[.30,.72,1.],[.72,.96,1.]],np.float32); i=np.minimum(l.astype(int),3); f=(l-i)[...,None]; cv2.imwrite('/tmp/px/glut.png',(np.dstack([T[i]*(1-f)+T[i+1]*f,st[...,3]])*255).astype(np.uint8)); os.system('cp /tmp/px/stahl_n.png /tmp/px/glut_n.png')
    for p in sorted(glob.glob('/tmp/px/*.png')):
        n=os.path.basename(p)[:-4]
        if n.endswith('_n') or n.startswith(('w_','wi_','lok','k_','rad','o_','raeuber')): continue
        if n.startswith('k_'): continue
        packe(n)
        if not n.endswith(('_1','_2','_3')) and n!='gitter': mini(n,30,'m'); mini(n,13,'s')
    for p in sorted(glob.glob('/tmp/px/*.png')):
        n=os.path.basename(p)[:-4]
        if n.endswith('_n'): continue
        if n.startswith(('w_','wi_','lok','rad')): packe(n,umriss=not n.startswith('wi_'),schaerfe=.35)
        if n.startswith('o_') or n=='raeuber': packe(n,k=2,schaerfe=.7)
        if n.startswith('k_'): packe(n,k=2,schwelle=.42); os.path.exists(f'{aus}/{n}_n.png') and os.remove(f'{aus}/{n}_n.png')
