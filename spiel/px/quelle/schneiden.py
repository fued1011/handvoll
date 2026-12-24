"""Aus den Blättern von holzschnitt.py wird Druck: n.png = Farbe, n_s.png = Schnittplan (Rot = Schwelle, Grün/Blau = Normale x/oben, Alpha 1).
Aufruf: python3 schneiden.py [name,...] [--probe]"""
import numpy as np, cv2, glob, os, sys
hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..')
TINTE=np.array([0x14,0x0e,0x10],np.float32)/255
SCHMAL={'schwert','runenschwert','axt','kristall','kraut','pilz','glas','heiltrank','zaubertrank','brandflasche','greifer','met','wasser'}      # dünne Dinge brauchen einen dünnen Umriss
def rausch(h,w,sx,sy,saat):
    r=np.random.default_rng(saat); return cv2.resize(r.random((int(h/sy)+4,int(w/sx)+4)).astype(np.float32),(int(w)+int(3*sx),int(h)+int(3*sy)),interpolation=cv2.INTER_CUBIC)[:h,:w]
def gleich(a,m):
    """Werte gleich verteilen: Schwelle 0.3 heißt dann wirklich 30 Prozent schwarz."""
    v=np.sort(a[m]); return (np.searchsorted(v,a)/max(1,len(v))).astype(np.float32)
def streifen(dx,dy,breite,lang,saat):
    """Rauschen entlang der Richtung verschmieren: ergibt spitz zulaufende Schnitte, die der Form folgen."""
    h,w=dx.shape; q=rausch(h,w,breite,breite,saat); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); s=np.zeros((h,w),np.float32); g=0
    for z in(1,-1):
        x,y=xx.copy(),yy.copy(); n=int(lang/3)
        for i in range(n):
            k=1-i/n; s+=cv2.remap(q,x,y,cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)*k; g+=k
            u=cv2.remap(dx,x,y,cv2.INTER_NEAREST,borderMode=cv2.BORDER_REFLECT); v=cv2.remap(dy,x,y,cv2.INTER_NEAREST,borderMode=cv2.BORDER_REFLECT); x+=u*3*z; y+=v*3*z
    return s/g
def schneide(B,f=1.0,dick=1.0,saat=3):
    """f = Bildpunkte je Bildschirmpunkt. Gibt Farbe (RGBA) und Schnittplan zurück."""
    B=B.astype(np.float32); H,W=B.shape[:2]; rand=int(4*f); B=cv2.copyMakeBorder(B,rand,rand,rand,rand,cv2.BORDER_CONSTANT,value=0) if B.shape[2]<=4 else np.dstack([cv2.copyMakeBorder(B[...,i:i+4],rand,rand,rand,rand,cv2.BORDER_CONSTANT,value=0) for i in range(0,16,4)])
    h,w=B.shape[:2]; a=B[...,3]; c=B[...,:3]/np.maximum(a,1e-3)[...,None]; idd=B[...,4:6]; leucht=(B[...,6]>.5)&(a>.5); rd=B[...,8:11]; n=B[...,12:15]/np.maximum(B[...,15:16],1e-3)*2-1; fest=a>.5
    nx,ny,nz=n[...,0]*fest,-n[...,1]*fest,n[...,2]*fest
    # Umrisse: zwischen Teilen, an Knicken, außen
    k=np.zeros((h,w),bool)
    for s_ in((0,1),(1,0)):
        d=np.abs(idd-np.roll(idd,s_,(0,1))).sum(2)>.004; k|=d
        kn=(np.abs(nx-np.roll(nx,s_,(0,1)))+np.abs(nz-np.roll(nz,s_,(0,1)))+np.abs(ny-np.roll(ny,s_,(0,1))))>.55; k|=kn
    k&=fest
    aussen=fest^np.roll(fest,1,0)|fest^np.roll(fest,1,1)
    wob=rausch(h,w,9*f,9*f,saat)*.9+rausch(h,w,3*f,3*f,saat+1)*.35
    di=cv2.distanceTransform((~k).astype(np.uint8),cv2.DIST_L2,5); da=cv2.distanceTransform((~aussen).astype(np.uint8),cv2.DIST_L2,5)
    li=np.clip(((.25+1.15*wob)*f*dick-di)/(.7*f)+.5,0,1); la=np.clip(((1.1+1.5*wob)*f*dick-da)/(.7*f)+.5,0,1)
    linie=np.maximum(li*fest,la)
    # Richtung: gestreckte Teile längs, runde Teile quer zur Lichtkante, flache schräg
    gx,gy=nx,-nz; l=np.hypot(gx,gy); rund=np.clip((l-.25)*3,0,1); tx,ty=np.where(l>1e-3,gx/np.maximum(l,1e-3),0),np.where(l>1e-3,gy/np.maximum(l,1e-3),0)
    sx,sy=.80,-.60; s=np.sign(tx*sx+ty*sy+1e-6); tx,ty=tx*s*rund+sx*(1-rund),ty*s*rund+sy*(1-rund)
    lx,ly=(rd[...,0]*2-1),-(rd[...,1]*2-1); q=np.where(rd[...,2]>.35,1,0)*(np.hypot(lx,ly)>.5); tx,ty=np.where(q,lx,tx),np.where(q,ly,ty); l=np.maximum(np.hypot(tx,ty),1e-3); tx,ty=(tx/l).astype(np.float32),(ty/l).astype(np.float32)
    grob=streifen(tx,ty,5.5*f,34*f,saat+5); fein=streifen(tx,ty,2.6*f,16*f,saat+9); m=fest if fest.any() else np.ones_like(fest); cut=gleich(gleich(grob,m)*.78+gleich(fein,m)*.22,m)
    # Hohlkehlen: nahe an inneren Kanten eher schwarz
    cut=np.clip(cut+.22*np.exp(-di/(5*f))+.18*np.exp(-da/(6*f)),0,1)
    cut=np.where(leucht,.0,cut); cut=np.maximum(cut,linie)      # Umriss: immer schwarz (1)
    # Druckkorn und leichte Farbunterschiede je Teil
    r=np.random.default_rng(saat); korn=cv2.GaussianBlur(r.random((h,w)).astype(np.float32),(0,0),.8*f); korn=(korn-korn.mean())/korn.std(); wolke=rausch(h,w,14*f,14*f,saat+3)-.5; teil=np.modf(idd[...,0]*7.13)[0]-.5
    c=c*(1+.055*korn[...,None]+.16*wolke[...,None]+.16*teil[...,None]*~leucht[...,None]); A=np.maximum(a,la)
    out=np.dstack([np.clip(c,0,1),A]); plan=np.dstack([cut,nx*.5+.5,nz*.5+.5]); sl=np.s_[rand:-rand,rand:-rand]
    w_=cv2.GaussianBlur((fest).astype(np.float32),(0,0),3*f); cc=cv2.GaussianBlur(out[...,:3]*fest[...,None],(0,0),3*f)/np.maximum(w_,1e-3)[...,None]; out[...,:3]=np.where(fest[...,None],out[...,:3],TINTE)      # draußen Tinte, sonst bleibt ein heller Saum
    return out[sl],plan[sl]
def druck(o,p,ton,f=1.0):
    k=np.clip((ton-p[...,0])/(.05)+.5,0,1); k=np.where(p[...,0]>.985,0,k); return np.dstack([o[...,:3]*k[...,None]+TINTE*(1-k[...,None]),o[...,3]])

def speichere(n,o,s,plan=True):
    cv2.imwrite(f'{aus}/{n}.png',(np.dstack([o[...,2::-1],o[...,3]])*255+.5).astype(np.uint8),[cv2.IMWRITE_PNG_COMPRESSION,9])
    if plan: cv2.imwrite(f'{aus}/{n}_s.png',(np.clip(s[...,::-1],0,1)*255+.5).astype(np.uint8),[cv2.IMWRITE_PNG_COMPRESSION,9])
def fest(o,s,ton=.80): 
    """Ohne Licht im Spiel: ein fertiger Druck für Zettel und Knöpfe."""
    t=np.clip(ton-.22*(s[...,1]*2-1)+.22*(s[...,2]*2-1),0,1); return druck(o,s,t)
def schrumpf(d,g): a=cv2.resize(d[...,3],g,interpolation=cv2.INTER_AREA); return np.dstack([cv2.resize(d[...,:3]*d[...,3:],g,interpolation=cv2.INTER_AREA)/np.maximum(a,1e-3)[...,None],a])
if __name__=='__main__':
    nur=sys.argv[1].split(',') if len(sys.argv)>1 else None
    for p in sorted(glob.glob('/tmp/hs/*.npy')):
        n=os.path.basename(p)[:-4]
        if n.startswith(('wi_','raeuber','rad_1','rad_2','rad_3','rad_4','rad_5')) or (nur and not any(n.startswith(x) for x in nur)): continue
        if n.startswith('k_'):
            o,s=schneide(np.load(p),1.0); d=fest(o,s,.55); cv2.imwrite(f'/tmp/hs/{n}.png',(np.dstack([d[...,2::-1],d[...,3]])*255).astype(np.uint8)); continue
        o,s=schneide(np.load(p),2.25 if n.startswith('i_') else 1.1,(.55 if n[2:] in SCHMAL else .95) if n.startswith('i_') else 1.0)
        if n.startswith('u_'): speichere(n,fest(o,s,.62 if n=='u_theke' else 1.05),s,False); continue
        speichere(n,o,s)
        if n.startswith('i_') and 'rueck' not in n:      # Zeichenfassung: dickerer Strich, weniger Schnitte
            o2,s2=schneide(np.load(p),2.9,.95); h,w=o2.shape[:2]; f=min(1,300/max(h,w)); speichere('d_'+n[2:],schrumpf(fest(o2,s2,1.02),(round(w*f),round(h*f))),None,False)
