#!/usr/bin/env python3
"""Oberfläche: Pergament, Holztafel, Messingknopf, Theke, Fach, Siegel, weiche Lichtflecken. Aufruf: python3 flaechen.py"""
import numpy as np, cv2, math, random
from wagen import *          # Verläufe und Beschläge; wagen.py baut dabei den Wagen neu
def rausch(h,w,skalen,saat):
    r=np.random.default_rng(saat); s=np.zeros((h,w),np.float32)
    for k,a in skalen: q=r.normal(0,1,(max(2,int(h/k)+2),max(2,int(w/k)+2))).astype(np.float32); s+=a*cv2.resize(q,(w,h),interpolation=cv2.INTER_CUBIC)
    return s
# Pergament mit gerissenem Rand, wird im Spiel als Neun-Felder-Bild gestreckt
n=512; yy,xx=np.mgrid[0:n,0:n].astype(np.float32); rand=np.minimum(np.minimum(xx,n-1-xx),np.minimum(yy,n-1-yy))
riss=14+rausch(n,n,[(46,4),(14,3),(5,1.6)],3); a=np.clip((rand-riss)*.9,0,1); d=np.clip((rand-riss)/60,0,1)
f=np.array([150,196,226],np.float32)*(1+.05*rausch(n,n,[(120,1),(40,.6),(6,.35),(2,.3)],5))[...,None]; f=f*(.62+.38*d**.6)[...,None]
f=f*(1-np.exp(-((rand-riss)/3.2)**2)[...,None]*.45); innen_=np.clip(rand-riss,0,99)<3.2; f[innen_]=f[innen_]*.25
for i in range(26):
    r=random.Random(i); x,y=r.randint(30,480),r.randint(30,480); cv2.line(f,(x,y),(x+r.randint(-26,26),y+r.randint(-10,10)),(118,160,190),1,cv2.LINE_AA)
schatten=cv2.GaussianBlur(np.roll(a,(9,4),(0,1)),(0,0),7)*.6*np.clip(rand/12,0,1); A=a+(1-a)*schatten; C=(f*a[...,None])/np.maximum(A,1e-3)[...,None]
cv2.imwrite('../f_pergament.png',np.dstack([np.clip(C,0,255),A*255]).astype(np.uint8))
r=random.Random(2)
def eck(x,y,sx,sy): return f'<g transform="translate({x} {y}) scale({sx} {sy})">'+P('M0 0 H54 q-4 12 -18 13 q-14 1 -17 12 q-1 9 -9 12 q-8 5 -10 17 Z','url(#mv)',2.6)+P('M7 7 H36 M7 7 V36',w=1.6,s='#6b421a')+N(12,12,4.4)+'</g>'
def holz(w,h,dunkel=0): return Q(3,3,w-6,h-6,'#33201f' if not dunkel else '#1d1318',5,10)+''.join(F(f'M6 {y} H{w-6} v{2} H6 Z','#120a0e',.7)+F(f'M6 {y+2.4} H{w-6} v1.4 H6 Z','#8a5a48',.25) for y in range(46,int(h)-10,46))+maserung(r,8,8,w-16,h-16,40,'#0e070b',.45)+maserung(r,8,8,w-16,h-16,20,'#8a5a48',.18)
rend('f_tafel',256,256,holz(256,256)+Q(8,8,240,240,'none',6,8)+Q(8,8,240,240,'none',2.6,8,M)+eck(3,3,1,1)+eck(253,3,-1,1)+eck(3,253,1,-1)+eck(253,253,-1,-1),1)
for name,o,u,k in(('f_knopf','#ffe9ae','#b9772c','#7a4617'),('f_knopf2','#8a5b48','#4a2b29','#2a1719')):
    rend(name,256,112,f'<defs><linearGradient id="kk" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{o}"/><stop offset=".42" stop-color="{u}"/><stop offset=".9" stop-color="{k}"/></linearGradient></defs>'+P('M22 6 H234 q2 12 16 16 V84 q-14 4 -16 18 H22 q-2 -14 -16 -18 V22 q14 -4 16 -16 Z',k,5,e='transform="translate(0 4)"')+P('M22 6 H234 q2 12 16 16 V80 q-14 4 -16 18 H22 q-2 -14 -16 -18 V22 q14 -4 16 -16 Z','url(#kk)',4)+P('M29 14 H227 q4 10 15 14 V74 q-11 4 -15 14 H29 q-4 -10 -15 -14 V28 q11 -4 15 -14 Z',w=2,s='#5a3312' if name=='f_knopf' else M)+F('M30 15 H226 l3 4 H27 Z','#ffffff',.45 if name=='f_knopf' else .15)+N(24,52,4)+N(232,52,4),1)
s=Q(-5,20,1930,250,'#2a1a1c',0)
for x in range(0,1920,96): c=r.choice(['#3a2424','#33201f','#402827','#2f1c1e']); s+=Q(x,34,96,240,c,2.4)+maserung(r,x+4,40,88,190,12)+F(f'M{x+3} 36 h2 v230 h-2 Z','#8a5a48',.25)
s+=Q(-6,2,1932,34,'url(#hv)',4)+maserung(r,0,5,1920,28,90)+F('M0 5 H1920 v4 H0 Z','#ffc79a',.4)+Q(-6,34,1932,9,'url(#mv)',3)+''.join(N(48+i*96,38.5,3.6) for i in range(20))
s+='<linearGradient id="sch" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#07030a" stop-opacity=".55"/><stop offset=".3" stop-color="#07030a" stop-opacity="0"/><stop offset="1" stop-color="#07030a" stop-opacity=".75"/></linearGradient><rect x="0" y="43" width="1920" height="200" fill="url(#sch)"/>'
rend('f_theke',1920,240,s,1)
rend('f_fach',180,180,Q(4,4,172,172,'#1a0f14',4,12)+F('M10 14 H170 V166 H10 Z','#2b1a1e')+F('M10 14 H170 V44 H10 Z','#07030a',.6)+F('M10 14 H28 V166 H10 Z','#07030a',.35)+F('M10 150 H170 V166 H10 Z','#6a4033',.7)+Q(4,4,172,172,'none',3,12,M)+N(16,16,4)+N(164,16,4)+N(16,164,4)+N(164,164,4),1)
rend('f_marke',80,80,K(40,40,33,'url(#mv)',4)+K(40,40,25,'#241519',2.4)+''.join(N(40+29*math.cos(a),40+29*math.sin(a),1.8) for a in [i*math.pi/4 for i in range(8)]),1.5)
rend('f_siegel',100,100,P('M50 6 q12 8 24 6 q4 12 16 18 q-4 14 4 24 q-10 10 -10 24 q-14 0 -22 14 q-12 -8 -26 -2 q-6 -12 -20 -16 q2 -14 -8 -24 q8 -10 6 -24 q14 -4 20 -16 q10 2 16 -4 Z','#a52a2e',3)+K(50,50,28,'#8a1f27',2.4)+P('M36 50 l10 12 l20 -24',w=9)+P('M36 50 l10 12 l20 -24',w=5,s='#ffd9a0')+F('M26 26 q14 -14 34 -12 q-20 4 -30 18 Z','#ffffff',.3),1.5)
# Bogenrahmen für das Porträt
rend('f_rahmen',260,250,P('M6 244 V96 q0 -90 124 -90 q124 0 124 90 V244 Z M22 230 V100 q0 -78 108 -78 q108 0 108 78 V230 Z','url(#mv)',3.5,e='fill-rule="evenodd"')+P('M14 236 V98 q0 -84 116 -84 q116 0 116 84 V236 Z',w=1.6,s='#6b421a')+''.join(N(14,y,3.4)+N(246,y,3.4) for y in(120,160,200,236))+N(130,14,5)+Q(2,230,256,17,'url(#mv)',3.5,4),1.5)
g=np.hypot(*(np.mgrid[0:256,0:256].astype(np.float32)-127.5))/127.5; v=np.clip(1-g,0,1)**2.1
cv2.imwrite('../f_schein.png',np.dstack([np.full((256,256,3),255),v*255]).astype(np.uint8))
# Dampfballen: weich, oben hell, unten im Schatten
r=np.random.default_rng(4); a=np.zeros((256,256),np.float32); h=np.zeros((256,256),np.float32); yy,xx=np.mgrid[0:256,0:256].astype(np.float32)
for i in range(16):
    w=r.uniform(0,6.28); q=r.uniform(0,58); x,y,k=128+math.cos(w)*q,128+math.sin(w)*q*.8,r.uniform(26,50); d=np.hypot(xx-x,yy-y)/k
    b=np.clip((1-d)*2.6,0,1); l=np.clip(.62-(yy-y)/k*.34-(xx-x)/k*.10,.3,1); h=h*(1-b)+l*b; a=np.maximum(a,b)
a=cv2.GaussianBlur(a,(0,0),3); h=cv2.GaussianBlur(h,(0,0),2)/np.maximum(cv2.GaussianBlur((a>.02).astype(np.float32),(0,0),2),.2)
v=np.clip(h,0,1)*255; cv2.imwrite('../f_dampf.png',np.dstack([v,v,v,a*235]).astype(np.uint8))
# Funkenstrich und Splitter
yy,xx=np.mgrid[0:128,0:24].astype(np.float32); a=np.exp(-((xx-11.5)/3.6)**2)*np.clip(1-np.abs(yy-46)/np.where(yy<46,46,82),0,1)**1.2
cv2.imwrite('../f_strich.png',np.dstack([np.full((128,24,3),255),a*255]).astype(np.uint8))
