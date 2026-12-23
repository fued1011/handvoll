"""Palette, Farbtabelle, Rahmen, Zeichen, Logo und Porträts. Aufruf: python3 oberflaeche.py"""
import numpy as np, cv2, os, glob
from PIL import Image, ImageDraw, ImageFont
hier=os.path.dirname(os.path.abspath(__file__)); aus=os.path.join(hier,'..'); alt=os.path.join(hier,'vorlagen')
P='0b0a14 12121f 1b1a30 232a4a 2e3d66 3f5688 5a7cab 86a9c9 bcd7e2 1a0f14 2a171b 40221f 5c3228 7d4632 a4623f c98a54 e6b67a f6dfae 34101a 5e1822 942a24 cc3f1f ee6b1f fb9c34 ffce5c fff2b4 0f2b33 175058 2b8078 5bb79a a9e3c3 1f2f24 37502f 5f7a3a 96a854 2f2a38 4a4456 6c6678 948fa0 c0bcc6 ece8e6 4b2748 7c3f66 b8647f e79a94 7a2f38 b04c4e d98a7c 23404f 6a4a3a'.split()
pal=np.array([[int(c[i:i+2],16) for i in(0,2,4)] for c in P],np.float32)
def lab(a): return cv2.cvtColor((a/255).astype(np.float32).reshape(-1,1,3),cv2.COLOR_RGB2LAB).reshape(-1,3)*np.array([1.25,1,1],np.float32)
pl=lab(pal)
def naechste(a):
    s=a.shape; q=lab(a.reshape(-1,3).astype(np.float32)); o=np.empty(len(q),int)
    for i in range(0,len(q),20000): o[i:i+20000]=((q[i:i+20000,None]-pl[None])**2).sum(2).argmin(1)
    return pal[o].reshape(s)
def sp(n,a): Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save(f'{aus}/{n}.png')
if __name__=='__main__':
    # Farbtabelle 64³ als 512x512: im Spiel wird jeder Punkt damit auf die Palette gelegt
    g=np.arange(64)/63*255; b_,g_,r_=np.meshgrid(g,g,g,indexing='ij'); f=naechste(np.stack([r_,g_,b_],3).reshape(-1,3)).reshape(64,64,64,3); L=np.zeros((512,512,3))
    for b in range(64): L[(b//8)*64:(b//8)*64+64,(b%8)*64:(b%8)*64+64]=f[b]
    sp('lut',L)
    F=lambda n,s: ImageFont.truetype(f'{aus}/schrift/{n}.ttf',s)
    C=lambda i:tuple(int(x) for x in pal[i])+(255,)
    def leer(w,h): im=Image.new('RGBA',(w,h)); return im,ImageDraw.Draw(im)
    # Tafel: dunkles Holz, Messingkante, Nieten
    r=np.random.default_rng(3)
    im,d=leer(36,36); d.rectangle((0,0,35,35),fill=C(0)); d.rectangle((1,1,34,34),fill=C(14)); d.rectangle((1,1,34,1),fill=C(16)); d.rectangle((1,34,34,34),fill=C(12)); d.rectangle((2,2,33,33),fill=C(9)); d.rectangle((3,3,32,32),fill=C(10))
    for y in(12,22): d.line((3,y,32,y),fill=C(9))
    for x,y in((3,3),(31,3),(3,31),(31,31)): d.rectangle((x-1,y-1,x+1,y+1),fill=C(15)); d.point((x-1,y-1),fill=C(17)); d.point((x+1,y+1),fill=C(12))
    im.save(f'{aus}/u_tafel.png')
    # Papier mit gerissenem Rand
    im,d=leer(48,48); px=im.load(); hoehe=[r.integers(0,3) for _ in range(200)]
    def rand(i,s): return 2+hoehe[(i//2*2+s*37)%200]
    for y in range(48):
        for x in range(48):
            if x>=rand(y,0) and x<48-rand(y,1) and y>=rand(x,2) and y<48-rand(x,3):
                e=min(x-rand(y,0),47-rand(y,1)-x,y-rand(x,2),47-rand(x,3)-y); px[x,y]=C(12 if e==0 else 15 if e==1 else 16 if e<4 or r.random()<.05 else 17)
    im.save(f'{aus}/u_papier.png')
    for n,a in(('u_knopf',(12,16,24,23,22,21)),('u_knopf2',(9,15,13,12,12,11))):
        im,d=leer(32,24); d.rectangle((1,0,30,23),fill=C(0)); d.rectangle((0,1,31,22),fill=C(0)); d.rectangle((1,1,30,21),fill=C(a[1])); d.rectangle((2,2,29,20),fill=C(a[3])); d.rectangle((2,2,29,3),fill=C(a[2])); d.rectangle((2,12,29,18),fill=C(a[4])); d.rectangle((2,19,29,20),fill=C(a[5])); d.rectangle((1,21,30,22),fill=C(a[0]))
        for x in(4,27): d.point((x,11),fill=C(0)); d.point((x,10),fill=C(25 if n=='u_knopf' else 16))
        im.save(f'{aus}/{n}.png')
    # Fach der Theke
    for n,k in(('u_fach',15),('u_fach_an',24)):
        im,d=leer(38,38); d.rectangle((0,0,37,37),fill=C(0)); d.rectangle((1,1,36,36),outline=C(k)); d.rectangle((2,2,35,35),fill=C(10 if k==15 else 11)); d.rectangle((2,2,35,7),fill=C(9)); d.rectangle((2,2,3,35),fill=C(9)); d.rectangle((2,31,35,35),fill=C(12)); d.line((2,31,35,31),fill=C(13)); im.save(f'{aus}/{n}.png')
    # Theke: Bohlen
    im=np.zeros((60,64,4),np.uint8); im[...,3]=255; q=cv2.resize(r.normal(0,1,(60,64//8)).astype(np.float32),(64,60),interpolation=cv2.INTER_LINEAR); 
    for y in range(60):
        for x in range(64):
            v=q[y,x]; i=11 if v>.5 else 10
            if y<9: i=14 if y in(1,2) else 13 if (y<6 and v>-.3) else 12
            if y==0: i=16
            if y==9: i=0
            if y in(10,): i=15
            if y==11: i=13
            if y>11 and y<15: i=9
            if y>14 and x%16==0: i=9
            if y>14 and x%16==1 and v>-.6: i=12
            im[y,x,:3]=pal[i]
    Image.fromarray(im).save(f'{aus}/u_theke.png')
    # Zeichen: aus den alten Vorlagen auf 16 Pixel, Palette, dunkler Rand
    for p in glob.glob(f'{alt}/z_*.png'):
        n=os.path.basename(p)[:-4]; a=np.array(Image.open(p).convert('RGBA')).astype(np.float32); s=16 if n!='z_medaille' else 20; al=a[...,3:]/255; k=cv2.resize(a[...,:3]*al,(s,s),interpolation=cv2.INTER_AREA); m=cv2.resize(al[...,0],(s,s),interpolation=cv2.INTER_AREA); c=k/np.maximum(m,1e-3)[...,None]
        c=np.clip((c-128)*1.15+136,0,255); sp(n,np.dstack([naechste(c),(m>.45)*255]))
    # Marke: Messingring
    im,d=leer(23,23); d.ellipse((0,0,22,22),fill=C(0)); d.ellipse((1,1,21,21),fill=C(15)); d.arc((1,1,21,21),180,300,fill=C(17)); d.ellipse((3,3,19,19),fill=C(9)); im.save(f'{aus}/u_marke.png'); d.ellipse((3,3,19,19),fill=C(17)); im.save(f'{aus}/u_marke_hell.png')
    # Siegel
    im,d=leer(19,19); d.ellipse((0,0,18,18),fill=C(0)); d.ellipse((1,1,17,17),fill=C(20)); d.ellipse((3,3,15,15),fill=C(19)); d.arc((1,1,17,17),190,290,fill=C(21)); d.line((5,9,8,12,13,6),fill=C(17),width=2); im.save(f'{aus}/u_siegel.png')
    # Logo
    t='Lebende Fracht'; f=F('jacquard-24',43); im=Image.new('1',(300,50)); q=ImageDraw.Draw(im); q.text((2,2),'Lebende',font=f,fill=1); w1=2+int(f.getlength('Lebende'))+6; q.text((w1,2),'Fracht',font=f,fill=1); im=im.crop((0,0,w1+int(f.getlength('Fracht'))+2,50)); a=np.array(im).astype(np.uint8); ys=np.where(a.any(1))[0]; a=a[ys[0]:ys[-1]+1]
    def s2(a): # Scale2x: verdoppeln, Kanten runden
        p=np.pad(a,1); E=p[1:-1,1:-1];B=p[:-2,1:-1];D=p[1:-1,:-2];FF=p[1:-1,2:];H=p[2:,1:-1]; o=np.zeros((a.shape[0]*2,a.shape[1]*2),np.uint8); u=(B!=H)&(D!=FF)
        o[::2,::2]=np.where(u&(D==B),D,E); o[::2,1::2]=np.where(u&(B==FF),FF,E); o[1::2,::2]=np.where(u&(D==H),D,E); o[1::2,1::2]=np.where(u&(H==FF),FF,E); return o
    a=np.pad(s2(a),((3,9),(4,4))); h,w=a.shape; o=np.zeros((h,w,4)); K3=np.ones((3,3),np.uint8); voll=a.copy()
    for i in range(1,6): voll|=np.roll(a,i,0)
    rd=cv2.dilate(voll,K3,iterations=2); o[rd>0]=(*pal[0],255); o[voll>0]=(*pal[19],255); 
    for i in range(1,4): o[np.roll(a,i,0)>0]=(*pal[20],255)
    yy=np.arange(h)[:,None]*np.ones((1,w)); B4=np.tile(np.array([[0,2],[3,1]])/4.,(h//2+1,w//2+1))[:h,:w]; v=(yy-3)/(h-12)*4.2+B4*.9; idx=np.array([25,24,24,23,23,22])[np.clip(v,0,5).astype(int)]; m=a>0; o[m]=np.dstack([pal[idx],np.full((h,w),255)])[m]
    ob=m&(np.roll(a,1,0)==0); o[ob]=(*pal[25],255); un=m&(np.roll(a,-1,0)==0); o[un]=(*pal[21],255); sp('logo',o)
    a=np.array(Image.open(f'{alt}/z_raeuber.png').convert('RGBA')).astype(np.float32); al=a[...,3:]/255; k=cv2.resize(a[...,:3]*al,(46,46),interpolation=cv2.INTER_AREA); m=cv2.resize(al[...,0],(46,46),interpolation=cv2.INTER_AREA); sp('raeuber',np.dstack([naechste(k/np.maximum(m,1e-3)[...,None]),(m>.5)*255]))
    a=np.array(Image.open(f'{alt}/z_medaille.png').convert('RGBA')).astype(np.float32); al=a[...,3:]/255; k=cv2.resize(a[...,:3]*al,(44,44),interpolation=cv2.INTER_AREA); m=cv2.resize(al[...,0],(44,44),interpolation=cv2.INTER_AREA); sp('z_medaille_g',np.dstack([naechste(k/np.maximum(m,1e-3)[...,None]),(m>.5)*255]))
    g=np.hypot(*(np.mgrid[0:128,0:128].astype(np.float32)-63.5))/63.5; sp('schein',np.dstack([np.full((128,128,3),255),np.clip(1-g,0,1)**1.9*255]))
    for i,rr in enumerate((3,5,7,10,13)):
        q=np.mgrid[0:rr*2+1,0:rr*2+1]-rr; dd=np.hypot(*q); l=.5-(q[0]*.45+q[1]*.25)/rr*.5; sp('dampf_%d'%i,np.dstack([np.repeat((np.digitize(l,[.25,.5,.72])[...,None]*52+98),3,2),(dd<=rr+.3)*255]))
    # Porträts
    for p in glob.glob(f'{alt}/*.jpg'):
        a=np.array(Image.open(p).convert('RGB')).astype(np.float32); W=a.shape[1]; a=a[int(W*.04):int(W*.04)+int(W*.92),int(W*.04):int(W*.96)]; a=cv2.resize(a,(56,56),interpolation=cv2.INTER_AREA); l=a@np.array([.3,.59,.11],np.float32); a=np.clip((a-110)*1.35+118,0,255); hg=(l>196)&(a[...,2]>140); hg=(cv2.dilate(hg.astype(np.uint8),np.ones((3,3),np.uint8))>0)&(l>120)
        z=naechste(a); 
        bg=np.where((np.add.outer(np.arange(56),np.arange(56))%2==0)[...,None]&(np.arange(56)[:,None,None]>30),pal[3],pal[2]); z=np.where(hg[...,None],bg,z); sp('p_'+os.path.basename(p)[:-4],np.dstack([z,np.full((56,56),255)]))
