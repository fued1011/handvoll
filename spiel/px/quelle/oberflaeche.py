"""Zettel, Knöpfe, Logo, Geräte-Zeichen, Dampf und Symbole. Aufruf: python3 oberflaeche.py (nach sauber.py)"""
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
from sauber import male, sp, klein, aus
from palette import rgb, KONTUR
from tiere import Blatt
def block(b,h,farbe,rund=10,rand=4,lippe=0,dunkel=.74,kante=KONTUR):
    """Glatte Fläche mit Kontur; "lippe" ist die dunklere Unterkante, damit Knöpfe greifbar sind. Maße in Bildpunkten (4 je Einheit)."""
    S=4; B,H=b*S,h*S
    def m(x0,y0,x1,y1,r): i=Image.new('L',(B,H)); ImageDraw.Draw(i).rounded_rectangle([x0*S,y0*S,x1*S-1,y1*S-1],r*S,fill=255); return cv2.resize(np.array(i),(b,h),interpolation=cv2.INTER_AREA).astype(np.float32)[...,None]/255
    a=m(0,0,b,h,rund); i=m(rand,rand,b-rand,h-rand,rund-rand*.6); o=m(rand,rand,b-rand,h-rand-lippe,rund-rand*.6); c=kante*(1-i)+farbe*dunkel*i; c=c*(1-o)+farbe*o; return np.dstack([c,a[...,0]])
if __name__=='__main__':
    sp('u_papier',block(192,192,rgb('f8ebcf'),14,4,5,.84)); sp('u_tafel',block(144,144,rgb('3a2a3f'),12,4)); sp('u_fach',block(152,152,rgb('4a3847'),10,4)); sp('u_fach_an',block(152,152,rgb('orange'),10,4))
    sp('u_knopf',block(400,104,rgb('f28b36'),14,4,9)); sp('u_knopf2',block(400,104,rgb('3a8f92'),14,4,9))
    k=4; W,H=478*k,74*k; F=ImageFont.truetype(f'{aus}/schrift/grenze-gotisch-700.ttf',69*k); im=Image.new('L',(W,H)); q=ImageDraw.Draw(im); w=q.textlength('Lebende Fracht',font=F); q.text(((W-w)/2,-15*k),'Lebende Fracht',font=F,fill=255); g=np.array(im).astype(np.float32)/255
    tief=g.copy()
    for i in range(1,14): tief=np.maximum(tief,np.roll(g,i,0))
    hof=cv2.GaussianBlur(cv2.dilate(tief,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(25,25))),(0,0),1); y=(np.mgrid[0:H,0:W][0]/H)[...,None]; licht=np.where(y<.50,rgb('fff3d6'),rgb('ffd98a')); c=KONTUR*(1-tief[...,None])+rgb('c9502f')*tief[...,None]; c=c*(1-g[...,None])+licht*g[...,None]; sp('logo',np.dstack([c,np.maximum(hof,tief)]))
    voll=lambda n: np.load(f'/tmp/hs/i_{n}.npy')
    for n,(x,y,b,h) in dict(ofen=(1,1,4,3),kessel=(1,1,3,3),werkbank=(0,0,5,3)).items():
        r=male(voll(n),3.0,1.0,.8); H_,W_=r.shape[:2]; bk=male(voll('rueck_'+n),3.0,1,.6); ho,wo=bk.shape[:2]; Y,X=np.mgrid[0:ho,0:wo].astype(np.float32); X/=wo; Y=1-Y/ho; c=(bk[...,:3]*.62).copy()
        if n=='ofen':
            hh=.42+.26*np.abs(np.sin(X*3.14*3+.5))
            for f,z in(('rot',.10),('orange',-.02),('gelb',-.20),('fff3d6',-.38)): c=np.where((Y<hh+z)[...,None],rgb(f),c)
        if n=='kessel':
            c=np.ascontiguousarray(np.where((Y<.62)[...,None],rgb('petrolh'),c).astype(np.float32))
            for a,v,d in((.25,.35,15),(.6,.45,22),(.75,.2,12),(.4,.15,10)): cv2.circle(c,(int(a*wo),int((1-v)*ho)),d,[float(t) for t in rgb('c8f0e4')],-1,cv2.LINE_AA)
        if n=='werkbank':
            c=np.ascontiguousarray(c.astype(np.float32))
            for t,px,py in(('eisen',.08,.45),('hufeisen',.56,.15)): d=male(voll(t),3.0); a,e=int(py*ho),int(px*wo); z=c[a:a+d.shape[0],e:e+d.shape[1]]; d=d[:z.shape[0],:z.shape[1]]; z[:]=z*(1-d[...,3:])+d[...,:3]*d[...,3:]
        G=np.zeros((H_,W_,4),np.float32); G[y*96:y*96+ho,x*96:x*96+wo]=np.dstack([c,np.ones((ho,wo))]); m=r[...,3:]; Z=G*(1-m)+r*m; Z[...,3]=np.maximum(G[...,3],m[...,0]); sp('j_'+n,klein(Z,(int(W_*.55),int(H_*.55))))
    for i in range(5):      # Dampf: runde Ballen, zwei Töne
        S=192; q=np.mgrid[0:S,0:S].astype(np.float32)-S/2+.5; r=np.random.default_rng(i+3); K=[(0,0,.30)]+[(np.cos(k*1.05)*.26,np.sin(k*1.05)*.24,r.uniform(.17,.23)) for k in range(6)]; d=np.min([np.hypot(q[1]-x*S,q[0]-y*S)-R*S for x,y,R in K],0); e=np.min([np.hypot(q[1]-(x+.045)*S,q[0]-(y-.05)*S)-R*S*.82 for x,y,R in K],0); k=np.clip(.5-e,0,1)[...,None]; sp(f'dampf_{i}',np.dstack([rgb('c9cbd3')*(1-k)+rgb('f4f1ea')*k,np.clip(.5-d,0,1)]))
    def zeichen(n,g,f): b=Blatt(1,1); f(b); sp(n,klein(male(b.fertig(),2.25,1.1),(g,g)))
    def muenze(b): b.oval(.5,.5,.44,.44,'gelb',flach=True); b.oval(.5,.5,.31,.31,'ocker',flach=True); b.form([(.5,.30),(.62,.5),(.5,.70),(.38,.5)],'creme',eckig=True,flach=True)
    def sonne(b):
        for i in range(8): a=i*np.pi/4; u,v=np.cos(a),np.sin(a); b.form([(.5+u*.30-v*.09,.5+v*.30+u*.09),(.5+u*.49,.5+v*.49),(.5+u*.30+v*.09,.5+v*.30-u*.09)],'gelb',eckig=True,flach=True)
        b.oval(.5,.5,.27,.27,'orange',flach=True)
    zeichen('z_muenze',64,muenze); zeichen('z_sonne',64,sonne)
