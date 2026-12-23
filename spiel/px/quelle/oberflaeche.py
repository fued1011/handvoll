"""Rahmen einfärben, Papier, Zeichen, Logo, Porträts, Schein und Dampf. Aufruf: python3 oberflaeche.py (nach rahmen.py)"""
import numpy as np, cv2, os, glob
from PIL import Image, ImageDraw, ImageFont
from packen import saum
hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..'); alt=os.path.join(hier,'vorlagen'); r=np.random.default_rng(5)
def sp(n,c,a): Image.fromarray((np.dstack([np.clip(saum(c.astype(np.float32),a.astype(np.float32)),0,1),a])*255+.5).astype(np.uint8)).save(f'{aus}/{n}.png')
def rgb(h): return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],np.float32)
def rausch(h,w,k,um=False):
    q=r.random((h//k+3,w//k+3)).astype(np.float32); return cv2.resize(q,((w//k+3)*k,(h//k+3)*k),interpolation=cv2.INTER_CUBIC)[k:h+k,k:w+k]
def verkleinern(p,s):
    a=np.array(Image.open(p).convert('RGBA')).astype(np.float32)/255; m=cv2.resize(a[...,3],(s,s),interpolation=cv2.INTER_AREA); return cv2.resize(a[...,:3]*a[...,3:],(s,s),interpolation=cv2.INTER_AREA)/np.maximum(m,1e-3)[...,None],m
if __name__=='__main__':
    # Rahmen: kühles Blender-Licht ins Warme ziehen, Flächen beruhigen
    for p in glob.glob('/tmp/px/u_*.png'):
        n=os.path.basename(p)[:-4]; a=np.array(Image.open(p)).astype(np.float32)/255; c,m=a[...,:3],a[...,3]; hart={'u_tafel':.62,'u_theke':.60,'u_fach':.66,'u_fach_an':1.0,'u_knopf2':.80,'u_marke':.8}.get(n,1.)
        c=np.clip((c-.02)*np.array([1.12,.98,.82],np.float32)*hart,0,1); c=np.clip((c-.35)*1.18+.35*(.94 if hart<1 else 1),0,1); sp(n,c,m)
    # Papier: 48 Einheiten = 192 Punkte, gerissener Rand, Fasern, dunkler zum Rand hin
    W=192; yy,xx=np.mgrid[0:W,0:W].astype(np.float32); d=np.minimum(np.minimum(xx,W-1-xx),np.minimum(yy,W-1-yy)); riss=5+rausch(W,W,12)*5+rausch(W,W,5)*3.2+rausch(W,W,2)*1.2; e=d-riss; a=np.clip(e/1.6,0,1)
    f=rausch(W,W,2)*.4+rausch(W,W,7)*.3+cv2.GaussianBlur(r.random((W,W)).astype(np.float32),(0,0),.8)*.6; c=rgb('e9cf9c')[None,None]*(.93+.12*(f-.6))[...,None]; tief=np.exp(-np.maximum(e,0)/9); c=c*(1-tief[...,None]*(1-rgb('b07a45'))*.8); c=c*(1-.55*np.exp(-np.maximum(e,0)/1.4))[...,None]; sp('u_papier',c,a)
    # Zeichen: 16 Einheiten = 64 Punkte, mit dunklem Hof
    for p in glob.glob(f'{alt}/z_*.png'):
        n=os.path.basename(p)[:-4]; s=64 if n!='z_medaille' else 80; c,m=verkleinern(p,s-6); c=np.pad(c,((3,3),(3,3),(0,0))); m=np.pad(m,3); hof=np.clip(cv2.GaussianBlur(cv2.dilate(m,np.ones((3,3))),(0,0),1.2)*1.3,0,1); A=np.maximum(m,hof*.85); l=c@np.array([.3,.59,.11],np.float32); c=(l[...,None]*.30+c*.70)*np.array([1.03,.93,.78],np.float32)*(.90+.16*rausch(*m.shape,3))[...,None]; C=(np.clip(c,0,1)*m[...,None]+rgb('120b12')*(1-m[...,None])); sp(n,C,A)
    c,m=verkleinern(f'{alt}/z_medaille.png',176); sp('z_medaille_g',c,m)
    # Logo: 478x74 Einheiten, gegossenes Metall mit Glut von unten
    k=4; W,H=478*k,74*k; F=ImageFont.truetype(f'{aus}/schrift/grenze-gotisch-700.ttf',69*k); im=Image.new('L',(W,H)); q=ImageDraw.Draw(im); w=q.textlength('Lebende Fracht',font=F); q.text(((W-w)/2,-14*k),'Lebende Fracht',font=F,fill=255); g=np.array(im).astype(np.float32)/255
    dist=cv2.distanceTransform((g>.5).astype(np.uint8),cv2.DIST_L2,5); ho=np.minimum(dist,9.)/9; ho=cv2.GaussianBlur(ho,(0,0),1.6); gx=cv2.Sobel(ho,cv2.CV_32F,1,0); gy=cv2.Sobel(ho,cv2.CV_32F,0,1); licht=np.clip(.80+(-gy*.9-gx*.45)*.55,.45,1.25); y=np.mgrid[0:H,0:W][0]/H; v=np.clip((y-.12)/.72,0,1)[...,None]
    ton=np.where(v<.5,rgb('ffe9b0')*(1-v*2)+rgb('f3a63c')*v*2,rgb('f3a63c')*(2-v*2)+rgb('a83414')*(v*2-1)); ton=ton*(.90+.22*(rausch(H,W,6)*.5+rausch(H,W,24)*.5-.5))[...,None]; c=np.clip(ton*(.28+.80*licht[...,None]),0,1)*np.clip(dist/5,.25,1)[...,None]
    sch=cv2.GaussianBlur(cv2.dilate(np.roll(g,(7,0),(0,1)),np.ones((9,9))),(0,0),3.); glueh=cv2.GaussianBlur(g,(0,0),20); hin=rgb('100910')*(1-np.clip(glueh*.35,0,1))[...,None]+rgb('7a2410')*np.clip(glueh*.35,0,1)[...,None]; A=np.clip(np.maximum(g,sch*.95),0,1); Image.fromarray((np.dstack([np.clip(c*g[...,None]+hin*(1-g[...,None]),0,1),A])*255).astype(np.uint8)).save(f'{aus}/logo.png')
    # Schein und Dampf
    g=np.hypot(*(np.mgrid[0:256,0:256].astype(np.float32)-127.5))/127.5; Image.fromarray((np.dstack([np.ones((256,256,3)),np.clip(1-g,0,1)**2.1])*255).astype(np.uint8)).save(f'{aus}/schein.png')
    for i in range(5):
        S=128; q=np.mgrid[0:S,0:S].astype(np.float32)-S/2+.5; n=rausch(S,S,24)*.6+rausch(S,S,11)*.4; dd=np.hypot(*q)/(S/2)+(n-.5)*.55; a=np.clip((.86-dd)/.62,0,1)**1.3; l=np.clip(.80-(q[0]*.55+q[1]*.25)/(S/2)*.32+(n-.5)*.5,0,1); Image.fromarray((np.dstack([np.repeat(l[...,None],3,2),a])*255).astype(np.uint8)).save(f'{aus}/dampf_{i}.png')
    # Porträts: groß 56 Einheiten, klein 24
    for p in glob.glob(f'{alt}/*.jpg'):
        n=os.path.basename(p)[:-4]; a=np.array(Image.open(p).convert('RGB')).astype(np.float32)/255; W=a.shape[1]; a=a[int(W*.04):int(W*.96),int(W*.04):int(W*.96)]; hell=a.min(2); u=np.clip((cv2.GaussianBlur(hell,(0,0),4)-.62)/.2,0,1)
        # nur die helle Fläche, die am Rand hängt, ist Hintergrund
        m=(u>.4).astype(np.uint8); z,l=cv2.connectedComponents(m); rand=set(l[0])|set(l[:,0])|set(l[:,-1]); rand.discard(0); bg=np.isin(l,list(rand)).astype(np.float32); bg=cv2.GaussianBlur(bg,(0,0),2.2)
        yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]/a.shape[0]; ab=np.hypot(xx-.5,yy-.42)[...,None]; hg=rgb('4a3a52')*np.clip(1-ab*1.3,0,1)+rgb('15101c')*np.clip(ab*1.3,0,1); c=a*np.array([1.0,.93,.82],np.float32)*(1-bg[...,None])+hg*bg[...,None]; c=c*np.clip(1.12-ab*.55,0,1)
        for v,s in(('p',224),('q',96)): b=cv2.resize(c.astype(np.float32),(s,s),interpolation=cv2.INTER_AREA); b=np.clip(b+(b-cv2.GaussianBlur(b,(0,0),1))*.4,0,1); Image.fromarray((np.dstack([b,np.ones((s,s))])*255).astype(np.uint8)).save(f'{aus}/{v}_{n}.png')
