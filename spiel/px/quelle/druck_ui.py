"""Zettel, Tafeln, Knöpfe, Logo, Geräte-Zeichen und kleine Porträts im Holzschnitt. Aufruf: python3 druck_ui.py (nach schneiden.py)"""
import numpy as np, cv2, os, glob
from PIL import Image, ImageDraw, ImageFont
from schneiden import rausch, streifen, gleich, schneide, fest, schrumpf, TINTE, aus, hier
rgb=lambda h: np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],np.float32)
def sp(n,c,a): Image.fromarray((np.clip(np.dstack([c,a]),0,1)*255+.5).astype(np.uint8)).save(f'{aus}/{n}.png')
def block(w,h,farbe,rand,reiss,saat,schnitt=.0,innen=None,wolke=.10):
    """Ein Druckstock: unruhig geschnittener Rand in Tinte, darin Farbe mit Korn, an den Enden ein paar Schnitte."""
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32); d=np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy))+.5
    u=rausch(h,w,22,22,saat)*reiss+rausch(h,w,7,7,saat+1)*reiss*.6; a=np.clip(d-u*.55+.5,0,1); k=np.clip(d-rand-u+.5,0,1)
    r=np.random.default_rng(saat); korn=cv2.GaussianBlur(r.random((h,w)).astype(np.float32),(0,0),.8); korn=(korn-korn.mean())/korn.std(); c=farbe*(1+.35*wolke*korn+wolke*(rausch(h,w,18,18,saat+2)-.5))[...,None]
    if schnitt:
        s=gleich(streifen(np.ones((h,w),np.float32)*.97,np.ones((h,w),np.float32)*-.24,5,46,saat+4),np.ones((h,w),bool)); g=np.clip(np.exp(-(np.minimum(xx,w-xx)/(w*.055))**1.5)*1.1+np.exp(-((h-yy)/(h*.13))**2)*.6,0,1)*schnitt; k=k*np.clip((s-g)/.06+.5,0,1)
    if innen is not None: l=np.clip(1.1-np.abs(d-rand-5-u*.5),0,1)[...,None]; c=c*(1-l)+innen*l
    return TINTE*(1-k[...,None])+c*k[...,None],a
if __name__=='__main__':
    sp('u_papier',*block(192,192,rgb('f2dcae'),7,5,2,0,None,.0)); sp('u_tafel',*block(144,144,rgb('1d1416'),3,3,3,0,rgb('c9862c'),.0))
    sp('u_knopf',*block(400,104,rgb('ef7f22'),7,4,4,.85)); sp('u_knopf2',*block(400,104,rgb('1f5f5b'),7,4,5,.85)); sp('u_fach',*block(152,152,rgb('1b5652'),6,4,6)); sp('u_fach_an',*block(152,152,rgb('ef9a30'),6,4,7))
    # Logo: heller Schnitt auf schwarzem Stock, unten von Glut durchfärbt
    k=4; W,H=478*k,74*k; F=ImageFont.truetype(f'{aus}/schrift/grenze-gotisch-700.ttf',69*k); im=Image.new('L',(W,H)); q=ImageDraw.Draw(im); w=q.textlength('Lebende Fracht',font=F); q.text(((W-w)/2,-14*k),'Lebende Fracht',font=F,fill=255); g=np.array(im).astype(np.float32)/255
    s=gleich(streifen(np.full((H,W),.80,np.float32),np.full((H,W),-.60,np.float32),6,60,8),np.ones((H,W),bool)); y=np.mgrid[0:H,0:W][0]/H; tief=np.clip((y-.42)/.5,0,1); rot=np.clip((tief*1.05-s)/.05+.5,0,1)[...,None]; schw=np.clip(((y-.66)/.55-s)/.05+.5,0,1)[...,None]
    c=rgb('f6e0b2')*(1-rot)+rgb('ef7a20')*rot; c=c*(1-schw)+TINTE*schw; hof=cv2.dilate(g,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(23,23))); hof=np.maximum(hof,np.roll(hof,(9,7),(0,1))); hof=np.clip((cv2.GaussianBlur(hof,(0,0),2)-.5)*3+.5,0,1); sp('logo',c*g[...,None]+TINTE*(1-g[...,None]),hof)
    # Geräte als Zeichen: Rückwand, Inhalt, Rahmen
    def voll(n): return np.load(f'/tmp/hs/i_{n}.npy')
    for n,(x,yy_,b,h) in dict(ofen=(1,1,4,3),kessel=(1,1,3,3),werkbank=(0,0,5,3)).items():
        o,s=schneide(voll(n),3.2,1.1); r=fest(o,s,1.0); H_,W_=r.shape[:2]; o,s=schneide(voll('rueck_'+n),3.2); bk=fest(o,s,.40); ho,wo=bk.shape[:2]; Y,X=np.mgrid[0:ho,0:wo].astype(np.float32); X/=wo; Y=1-Y/ho; c=bk[...,:3]
        if n=='ofen':
            hoehe=.45+.30*np.abs(np.sin(X*3.14*3+.5))+.12*np.sin(X*17)
            for f,z in(('140e10',.10),('c23a1a',.04),('f08a2a',-.12),('f7bf3a',-.30),('f6e6bc',-.46)): m=(Y<hoehe+z)[...,None]; c=np.where(m,rgb(f),c)
        if n=='kessel':
            m=(Y<.62)[...,None]; c=np.where(m,rgb('3f9a8c'),c); c=np.where((np.abs(Y-.62)<.025)[...,None],TINTE,c); c=np.ascontiguousarray(c.astype(np.float32))
            for a,v,d in((.25,.35,17),(.6,.45,24),(.75,.2,13),(.4,.15,11)): cv2.circle(c,(int(a*wo),int((1-v)*ho)),d,[float(t) for t in TINTE],-1,cv2.LINE_AA); cv2.circle(c,(int(a*wo),int((1-v)*ho)),d-6,[float(t) for t in rgb('f2dcae')],-1,cv2.LINE_AA)
        if n=='werkbank':
            c=np.ascontiguousarray(c.astype(np.float32))
            for t,px,py in(('eisen',.08,.45),('hufeisen',.56,.15)): o,s=schneide(voll(t),3.0,1.1); d=fest(o,s,.9); a,e=int(py*ho),int(px*wo); z=c[a:a+d.shape[0],e:e+d.shape[1]]; d=d[:z.shape[0],:z.shape[1]]; z[:]=z*(1-d[...,3:])+d[...,:3]*d[...,3:]
        G=np.zeros((H_,W_,4),np.float32); G[yy_*96:yy_*96+ho,x*96:x*96+wo]=np.dstack([c,np.ones((ho,wo))]); m=r[...,3:]; Z=G*(1-m)+r*m; Z[...,3]=np.maximum(G[...,3],m[...,0]); d=schrumpf(Z,(int(W_*.55),int(H_*.55))); sp('j_'+n,d[...,:3],d[...,3])
    # Porträts klein: Kopf vor flacher Farbe
    from schneiden import cv2 as _
    for p in glob.glob(f'{hier}/vorlagen/*.jpg'):
        n=os.path.basename(p)[:-4]; a=np.array(Image.open(p).convert('RGB')).astype(np.float32)/255; W=a.shape[1]; a=a[int(W*.04):int(W*.96),int(W*.04):int(W*.96)]; hell=a.min(2); u=np.clip((cv2.GaussianBlur(hell,(0,0),4)-.62)/.2,0,1)
        m=(u>.4).astype(np.uint8); z,l=cv2.connectedComponents(m); rand=set(l[0])|set(l[:,0])|set(l[:,-1]); rand.discard(0); bg=np.isin(l,list(rand)).astype(np.uint8); bg=cv2.GaussianBlur(cv2.dilate(bg,np.ones((9,9))).astype(np.float32),(0,0),1.5)[...,None]; c=a*np.array([1.0,.94,.84],np.float32)*(1-bg)+rgb('2a7a74')*bg
        for v,s in(('p',224),('q',96)): b=cv2.resize(c.astype(np.float32),(s,s),interpolation=cv2.INTER_AREA); b=np.clip(b+(b-cv2.GaussianBlur(b,(0,0),1))*.4,0,1); sp(f'{v}_{n}',b,np.ones((s,s),np.float32))
    # Rauch: geschnittene Ballen, drei Platten
    for i in range(5):
        S=192; q=np.mgrid[0:S,0:S].astype(np.float32)-S/2+.5; r_=np.random.default_rng(i+3); d=np.full((S,S),9.,np.float32); hell=np.full((S,S),9.,np.float32)
        for k in range(8): a=k*.785+r_.uniform(-.2,.2); m=r_.uniform(.30,.46)*S*.62; R_=r_.uniform(.17,.25)*S; c=(np.sin(a)*m,np.cos(a)*m); d=np.minimum(d,np.hypot(q[0]-c[0],q[1]-c[1])-R_); hell=np.minimum(hell,np.hypot(q[0]-c[0]+R_*.30,q[1]-c[1]+R_*.22)-R_*.78)
        d=np.minimum(d,np.hypot(*q)-.30*S); hell=np.minimum(hell,np.hypot(q[0]+10,q[1]+8)-.24*S); d+=(rausch(S,S,12,12,i)-.5)*7; hell+=(rausch(S,S,9,9,i+9)-.5)*10
        a=np.clip(.5-d,0,1); k1=np.clip(-d-5.5,0,1)[...,None]; k2=np.clip(-hell-5,0,1)[...,None]; c=TINTE*(1-k1)+rgb('5f8f86')*k1; c=c*(1-k2*k1)+rgb('dfe0bd')*k2*k1; sp(f'dampf_{i}',c,a)
