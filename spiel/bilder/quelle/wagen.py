#!/usr/bin/env python3
"""Der Dampfwagen, für jede Ladefläche eigens gebaut: Rückwand, Aufbau mit Dach und Gepäck, Dampfmaschine, Rad. Aufruf: python3 wagen.py"""
import math, random, subprocess
T='#120b10'; M='#e2b25a'; MD='#8f5f24'; MH='#ffe6a0'
GR=[(4,3),(5,3),(5,4),(6,5),(5,5),(6,4),(4,5),(7,3)]
L,R_,O,U=90,90,250,110         # Rand um die Ladefläche im Bild
def zelle(h): return 124.0 if h<=3 else min(100.0,420.0/h)
def P(d,f='none',w=3.5,s=T,e=''): return f'<path d="{d}" fill="{f}" stroke="{s}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round" {e}/>'
def F(d,f,o=1): return f'<path d="{d}" fill="{f}" opacity="{o}"/>'
def K(x,y,r,f,w=3.5,s=T): return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{f}" stroke="{s}" stroke-width="{w}"/>'
def Q(x,y,w,h,f,sw=3.5,rx=0,s=T,o=1): return f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx}" fill="{f}" stroke="{s}" stroke-width="{sw}" opacity="{o}"/>'
def N(x,y,r=4): return K(x,y,r,'url(#mk)',1.8)
DEF=f'''<defs><linearGradient id="mv" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{MH}"/><stop offset=".35" stop-color="{M}"/><stop offset="1" stop-color="{MD}"/></linearGradient>
<linearGradient id="mh" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="{MD}"/><stop offset=".4" stop-color="{MH}"/><stop offset="1" stop-color="{MD}"/></linearGradient>
<radialGradient id="mk" cx=".35" cy=".3"><stop offset="0" stop-color="#fff2c4"/><stop offset=".5" stop-color="{M}"/><stop offset="1" stop-color="#6b421a"/></radialGradient>
<linearGradient id="hv" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8a5636"/><stop offset=".25" stop-color="#6a3d28"/><stop offset="1" stop-color="#3d2220"/></linearGradient>
<linearGradient id="hh" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#3f2320"/><stop offset=".45" stop-color="#85523a"/><stop offset="1" stop-color="#42251f"/></linearGradient>
<linearGradient id="kv" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7a3a2a"/><stop offset=".16" stop-color="#e9925a"/><stop offset=".3" stop-color="#ffc48d"/><stop offset=".45" stop-color="#c8683a"/><stop offset=".8" stop-color="#70301f"/><stop offset="1" stop-color="#4a2020"/></linearGradient>
<linearGradient id="ev" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#26222c"/><stop offset=".35" stop-color="#6e6a78"/><stop offset=".55" stop-color="#4a4653"/><stop offset="1" stop-color="#1f1b24"/></linearGradient>
<linearGradient id="dv" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#b8443a"/><stop offset="1" stop-color="#5a1f2b"/></linearGradient>
<radialGradient id="glut"><stop offset="0" stop-color="#fff0a8"/><stop offset=".5" stop-color="#ffa12e"/><stop offset="1" stop-color="#d8420f"/></radialGradient>
<radialGradient id="licht"><stop offset="0" stop-color="#fffbe0"/><stop offset=".6" stop-color="#ffd772"/><stop offset="1" stop-color="#e79a35"/></radialGradient></defs>'''
def rend(n,w,h,s,z=1.5):
    open(n+'.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h:.0f}" width="{w:.0f}" height="{h:.0f}">{DEF}{s}</svg>'); subprocess.run(['rsvg-convert','-z',str(z),n+'.svg','-o',f'../{n}.png'],check=True)
def maserung(r,x,y,w,h,n,f='#1d1012',o=.35):
    s=''
    for _ in range(n):
        yy=y+r.uniform(3,h-3); a=x+r.uniform(0,w*.7); l=r.uniform(w*.08,w*.3); s+=f'<path d="M{a:.0f} {yy:.1f} q{l/2:.0f} {r.uniform(-3,3):.1f} {l:.0f} 0" stroke="{f}" stroke-width="{r.uniform(1,2.2):.1f}" fill="none" opacity="{o}" stroke-linecap="round"/>'
    return s
def ecke(x,y,sx,sy):
    return f'<g transform="translate({x:.1f} {y:.1f}) scale({sx} {sy})">'+P('M-30 -30 H34 q4 14 -12 18 q-12 2 -14 14 q-2 14 -10 20 q-8 6 -4 12 H-30 Z','url(#mv)',3)+P('M-20 -20 H16 M-20 -20 V16 M-14 -8 q10 0 12 -10',w=2,s='#6b421a')+N(-19,-19,4.5)+N(18,-20,3.5)+N(-20,18,3.5)+'</g>'
def innen(b,h,z,r):
    w,hh=b*z,h*z; s=Q(0,0,w,hh,'#2c1a1f',0)
    n=round(w/ (z/3)); bw=w/n
    for i in range(n):
        c=r.choice(['#5a3a34','#533530','#62413a','#4d302d']); s+=Q(i*bw,0,bw,hh,c,0)+F(f'M{i*bw:.1f} 0 h2.4 V{hh:.0f} h-2.4 Z','#1a0e13',.75)+F(f'M{i*bw+2.6:.1f} 0 h1.6 V{hh:.0f} h-1.6 Z','#9a6a55',.35)
        for _ in range(int(h*2)):
            yy=r.uniform(0,hh-60); l=r.uniform(20,60); xx=i*bw+r.uniform(6,bw-6); s+=f'<path d="M{xx:.1f} {yy:.0f} q{r.uniform(-3,3):.1f} {l/2:.0f} 0 {l:.0f}" stroke="#24141a" stroke-width="1.5" fill="none" opacity=".5"/>'
        if r.random()<.4: xx,yy=i*bw+bw*.5,r.uniform(20,hh-20); s+=f'<ellipse cx="{xx:.0f}" cy="{yy:.0f}" rx="4" ry="6.5" fill="#24141a" opacity=".7"/><ellipse cx="{xx:.0f}" cy="{yy:.0f}" rx="7.5" ry="11" fill="none" stroke="#24141a" stroke-width="1.4" opacity=".45"/>'
    for y in range(h):
        for x in range(b):                       # Fächer: innen dunkel, unten eine helle Brettkante
            a,c=x*z,y*z
            s+=F(f'M{a:.1f} {c:.1f} h{z:.1f} v{z*.16:.1f} h{-z:.1f} Z','#0c060b',.42)+F(f'M{a:.1f} {c:.1f} h{z*.10:.1f} v{z:.1f} h{-z*.10:.1f} Z','#0c060b',.26)+F(f'M{a+z*.92:.1f} {c:.1f} h{z*.08:.1f} v{z:.1f} h{-z*.08:.1f} Z','#0c060b',.18)
    for y in range(1,h): c=y*z; s+=Q(0,c-4,w,8,'#7c4d3a',0)+F(f'M0 {c-4:.1f} h{w:.0f} v2 h{-w:.0f} Z','#c98a62',.8)+F(f'M0 {c+3:.1f} h{w:.0f} v3 h{-w:.0f} Z','#12090d',.8)
    for x in range(1,b): a=x*z; s+=Q(a-3,0,6,hh,'#6a4033',0)+F(f'M{a-3:.1f} 0 h1.6 V{hh:.0f} h-1.6 Z','#b27a58',.6)+F(f'M{a+2:.1f} 0 h2.4 V{hh:.0f} h-2.4 Z','#12090d',.7)
    for y in range(1,h):
        for x in range(1,b): s+=N(x*z,y*z,4.6)
    s+=F(f'M0 0 H{w:.0f} V26 H0 Z','#07030a',.5)+F(f'M0 0 H{w:.0f} V10 H0 Z','#07030a',.5)
    return s
def kiste(x,y,w,h,f='#8a5a3a',g='#5b3528'):
    return Q(x,y-h,w,h,f)+F(f'M{x+w*.62} {y-h+2} h{w*.36} v{h-4} h{-w*.36} Z',g)+P(f'M{x} {y-h*.66} h{w} M{x} {y-h*.33} h{w}',w=2)+Q(x-3,y-h-3,w+6,8,g,3)+P(f'M{x+5} {y-3} L{x+w-5} {y-h+8}','none',7,T)+P(f'M{x+5} {y-3} L{x+w-5} {y-h+8}','none',3.5,'#a87348')
def fass(x,y,w,h): return P(f'M{x} {y} q-7 {-h/2} 0 {-h} h{w} q7 {h/2} 0 {h} Z','#7a4a34')+F(f'M{x+w*.6} {y-2} h{w*.4} q6 {-h/2} 0 {-h+4} h{-w*.4} Z','#4b2b26')+P(f'M{x-4} {y-h*.28} h{w+8} M{x-4} {y-h*.72} h{w+8}',w=7)+P(f'M{x-4} {y-h*.28} h{w+8} M{x-4} {y-h*.72} h{w+8}',w=3.6,s=M)+P(f'M{x+w*.33} {y} v{-h} M{x+w*.66} {y} v{-h}',w=1.5)
def sack(x,y,w,h,f='#b09a72',g='#7c6950'): return P(f'M{x} {y} q{-w*.18} {-h*.6} {w*.3} {-h*.84} l{-w*.08} {-h*.18} q{w*.28} {h*.1} {w*.56} 0 l{-w*.08} {h*.18} q{w*.5} {h*.26} {w*.3} {h*.84} Z',f)+F(f'M{x+w*.6} {y-2} q{w*.3} {-h*.4} 0 {-h*.8} q{w*.5} {h*.3} {w*.36} {h*.8} Z',g)+P(f'M{x+w*.3} {y-h*.83} h{w*.4}',w=5)+P(f'M{x+w*.3} {y-h*.83} h{w*.4}',w=2.4,s='#c9503f')
def teppich(x,y,l,f,g): return P(f'M{x} {y-26} h{l} q12 13 0 26 h{-l} Z',f)+P(f'M{x+l*.25} {y-26} v26 M{x+l*.32} {y-26} v26 M{x+l*.7} {y-26} v26 M{x+l*.77} {y-26} v26',w=4,s=g)+f'<ellipse cx="{x}" cy="{y-13}" rx="9" ry="13" fill="{g}" stroke="{T}" stroke-width="3.5"/>'+P(f'M{x-3} {y-13} q0 -7 4 -6 q4 4 0 10',w=2)
def laterne(x,y,k=1): return f'<g transform="translate({x} {y}) scale({k})">'+P('M0 -22 q0 -10 0 -12',w=3)+P('M-12 -8 L0 -24 L12 -8 Z','url(#mv)',3)+Q(-11,-8,22,26,'url(#licht)',3,2)+P('M0 -8 V18 M-11 5 H11',w=2)+Q(-14,18,28,7,'url(#mv)',3,2)+'</g>'
def aufbau(b,h,z,r):
    w,hh=b*z,h*z; s=''
    dy=lambda u: -62-math.sin(u*math.pi)*46                          # Dachlinie, u 0..1 über Breite + Überstand
    X=lambda u: -66+u*(w+132)
    # Gepäck auf dem Dach
    u=lambda x: (x+66)/(w+132)
    g=[]
    x=26
    teile=[lambda x:(kiste(x,dy(u(x+36))+16,74,58),82),lambda x:(teppich(x+10,dy(u(x+50))+12,100,'#2f6a72','#e0b45c')+teppich(x+22,dy(u(x+50))-14,78,'#8c3a4c','#e8cf9a'),130),lambda x:(fass(x+4,dy(u(x+26))+14,48,64),66),lambda x:(sack(x+6,dy(u(x+30))+16,56,64),74),lambda x:(kiste(x,dy(u(x+30))+14,58,42,'#6f5a78','#463a52')+sack(x+10,dy(u(x+30))-32,38,38,'#c7a56a','#8a6c42'),68),lambda x:(P(f'M{x+12} {dy(u(x+30))+10} l44 -86','none',16)+P(f'M{x+12} {dy(u(x+30))+10} l44 -86','none',10,'#c9914a')+P(f'M{x+36} {dy(u(x+30))-37} l24 -48','none',20)+P(f'M{x+36} {dy(u(x+30))-37} l24 -48','none',13,'#e8bd6a'),66)]
    r.shuffle(teile); i=0
    while x<w-150 and i<len(teile): q,bw=teile[i](x); g.append(q); x+=bw; i+=1
    s+=''.join(g)
    x0,x1=20,x; m=(x0+x1)/2
    s+=P(f'M{x0} {dy(u(x0))+10:.0f} Q{m} {dy(.5)-88:.0f} {x1} {dy(u(x1))+8:.0f}',w=5)+P(f'M{x0} {dy(u(x0))+10:.0f} Q{m} {dy(.5)-88:.0f} {x1} {dy(u(x1))+8:.0f}',w=2.2,s='#d8c08a')
    # Ofenrohr mit Hut
    rx=w-84; ry=dy(u(rx)); s+=Q(rx-13,ry-78,26,96,'url(#ev)')+Q(rx-17,ry-34,34,9,'url(#mv)',3)+P(f'M{rx-26} {ry-78} L{rx} {ry-102} L{rx+26} {ry-78} Z','#3a3542')+F(f'M{rx+2} {ry-98} L{rx+22} {ry-80} H{rx+4} Z','#6b6677',.8)
    # Wetterfahne
    s+=P(f'M-22 {dy(u(-22))+8:.0f} v-74',w=5)+P(f'M-22 {dy(u(-22))+8:.0f} v-74',w=2.4,s=M)+P(f'M-48 {dy(u(-22))-52:.0f} h40 l-10 -9 m10 9 l-10 9 M-48 {dy(u(-22))-52:.0f} l-10 -9 v18 Z',M,3)+K(-22,dy(u(-22))-70,5,'url(#mk)',2.5)
    # Dach: Schindeln
    n=60; d='M'+' L'.join(f'{X(i/n):.1f} {dy(i/n):.1f}' for i in range(n+1))+f' L{X(1):.1f} -20 L{X(0):.1f} -20 Z'
    s+=P(d,'url(#dv)',4)+f'<clipPath id="dach"><path d="{d}"/></clipPath><g clip-path="url(#dach)">'
    for k in range(5):
        yy=-104+k*20
        for i in range(-1,int((w+132)/30)+2):
            xx=-66+i*30+(15 if k%2 else 0); c=r.choice(['#a83c37','#97333a','#b94a3c','#862c36','#74283a']); s+=P(f'M{xx} {yy-8} h30 v18 q-15 14 -30 0 Z',c,2.2)+F(f'M{xx+2} {yy-6} h26 v3 h-26 Z','#ffb48a',.22)
    s+='</g>'+P('M'+' L'.join(f'{X(i/n):.1f} {dy(i/n):.1f}' for i in range(n+1)),w=11)+P('M'+' L'.join(f'{X(i/n):.1f} {dy(i/n):.1f}' for i in range(n+1)),w=5.5,s=M)
    # Traufe mit Zierkante
    s+=Q(-72,-30,w+144,13,'url(#mv)',3.5,4)
    k=int((w+130)/26); 
    for i in range(k): xx=-65+(i+.5)*(w+130)/k; s+=P(f'M{xx-11:.1f} -17 h22 q0 17 -11 17 q-11 0 -11 -17 Z','#5d2230' if i%2 else '#b9873f',2.4)
    # Rahmen: Pfosten, Balken, Beschläge
    s+=P(f'M-40 -14 H{w+40} V{hh+44} H-40 Z M0 0 V{hh} H{w} V0 Z','url(#hh)',3.5,e='fill-rule="evenodd"')
    s+=maserung(r,-38,-12,w+76,12,int(b*6))+maserung(r,-38,hh+4,w+76,38,int(b*12))
    for xx in(-20,w+20): s+=P(f'M{xx} 34 V{hh-34}',w=12)+P(f'M{xx} 34 V{hh-34}',w=6,s='#a9693f')+''.join(K(xx,yy,9,'#8a5236',3)+K(xx,yy,3.4,M,1.4) for yy in [hh*q for q in(.25,.5,.75)])
    s+=P(f'M0 0 H{w} V{hh} H0 Z',w=9)+P(f'M0 0 H{w} V{hh} H0 Z',w=4,s=M)
    s+=ecke(-10,-0,1,1)+ecke(w+10,0,-1,1)+ecke(-10,hh+14,1,-1)+ecke(w+10,hh+14,-1,-1)
    # Messingleiste unten mit Schnitzwerk
    s+=Q(-46,hh+38,w+92,15,'url(#mv)',3.5,4)+''.join(N(xx,hh+45.5,3.6) for xx in [ -30+i*(w+60)/(b*3) for i in range(b*3+1)])
    m=w/2; s+=P(f'M{m-70} {hh+24} q22 -18 44 0 q10 8 26 -4 q16 12 26 4 q22 -18 44 0',w=5)+P(f'M{m-70} {hh+24} q22 -18 44 0 q10 8 26 -4 q16 12 26 4 q22 -18 44 0',w=2.4,s=M)+K(m,hh+20,9,'url(#mk)',3)
    # Fahrwerk: Federn und Achsträger
    for xx in(70,w-60): s+=P(f'M{xx-54} {hh+54} q54 26 108 0',w=10)+P(f'M{xx-54} {hh+54} q54 26 108 0',w=5,s='#6e6a78')+P(f'M{xx-36} {hh+54} q36 18 72 0',w=6)+P(f'M{xx-36} {hh+54} q36 18 72 0',w=2.4,s='#8f8b9a')+Q(xx-9,hh+52,18,30,'url(#ev)',3)
    # Hinten: Trittbrett, Leiter, Geländer
    s+=Q(-84,hh+26,46,11,'url(#hv)',3)+P(f'M-78 {hh+26} V{hh*.52:.0f} q0 -14 14 -14 H-40',w=8)+P(f'M-78 {hh+26} V{hh*.52:.0f} q0 -14 14 -14 H-40',w=3.6,s=M)+''.join(P(f'M-78 {yy:.0f} H-42',w=6)+P(f'M-78 {yy:.0f} H-42',w=2.6,s='#b9873f') for yy in [hh*.66,hh*.8,hh*.94])
    return s
import sys
if __name__!="__main__": GR=[]
r0=random.Random(5)
for b,h in GR:
    z=zelle(h); w,hh=b*z,h*z; r=random.Random(b*10+h)
    rend(f'w_{b}_{h}_innen',w,hh,innen(b,h,z,r)); rend(f'w_{b}_{h}',w+L+R_,hh+O+U,f'<g transform="translate({L} {O})">{aufbau(b,h,z,r)}</g>')
# Dampfmaschine: Ursprung oben links, Kessel ab x=0
kn=lambda *p:''.join(N(x,y,4) for x,y in p)
s=P('M212 150 L220 44 H268 L276 150 Z','url(#ev)')+P('M196 44 q-6 -26 -18 -38 q66 18 132 0 q-12 12 -18 38 Z','url(#mv)')+P('M204 32 q40 10 80 0',w=2,s='#6b421a')+Q(208,96,72,9,'url(#mv)',3,3)+Q(214,138,60,16,'url(#mv)',3,4)
s+=P('M96 156 q0 -46 34 -46 q34 0 34 46 Z','url(#mv)')+P('M108 122 q20 -14 44 0',w=2,s='#fff2c4')+Q(120,92,20,18,'url(#mv)',3,3)+K(130,84,9,'url(#mk)')
s+=P('M0 156 H250 q58 14 58 98 q0 84 -58 98 H0 Z','url(#kv)',4)
for i in range(16): s+=f'<path d="M{8+i*15} {330+ (i%3)*4} l{9} -{14+(i%2)*8}" stroke="{T}" stroke-width="2" opacity=".5"/>'
for x in(28,196): s+=Q(x-11,154,22,200,'url(#mv)',3.5,3)+kn((x,166),(x,196),(x,226),(x,286),(x,316),(x,342))
s+=P('M250 156 q26 98 0 196',w=3)+K(282,254,38,'#3a3542',4)+K(282,254,27,'url(#mv)',3)+K(282,254,11,'#3a3542',3)+''.join(N(282+33*math.cos(a),254+33*math.sin(a),3) for a in [i*math.pi/4 for i in range(8)])
s+=K(112,236,42,'url(#mv)',4)+K(112,236,32,'#fbf0d0',3)+''.join(P(f'M{112+25*math.cos(a):.1f} {236+25*math.sin(a):.1f} L{112+30*math.cos(a):.1f} {236+30*math.sin(a):.1f}',w=2.4) for a in [math.pi*.8+i*math.pi*1.4/7 for i in range(8)])+P('M112 236 L130 216',w=5,s='#b8342c')+K(112,236,5,T,0)+F('M88 222 q12 -20 34 -16 q-18 4 -28 22 Z','#ffffff',.55)
s+=Q(62,292,100,48,'#2a1716',4,8)+''.join(Q(70+i*18,299,11,34,'url(#glut)',2.5,3) for i in range(5))
s+=P('M196 176 q-10 -52 -40 -52 q-26 0 -26 30',w=13)+P('M196 176 q-10 -52 -40 -52 q-26 0 -26 30',w=7,s='#c8683a')+P('M194 172 q-10 -44 -36 -45',w=2,s='#ffc48d')
s+=Q(-6,352,296,20,'url(#hv)',4,3)+Q(-6,370,300,11,'url(#mv)',3.5,3)+kn(*[(12+i*30,375) for i in range(10)])
s+=P('M276 381 L352 440 H262 L250 381 Z','#3a3542',4)+''.join(P(f'M{262+i*18} 440 L{256+i*7} 384',w=5)+P(f'M{262+i*18} 440 L{256+i*7} 384',w=2.2,s='#8f8b9a') for i in range(5))+P('M258 440 H354',w=8)+P('M258 440 H354',w=3.6,s=M)
s+=P('M250 150 q34 -14 50 -30',w=8)+P('M250 150 q34 -14 50 -30',w=3.6,s=M)+P('M280 84 h36 l14 -9 v56 l-14 -9 h-36 q-10 -19 0 -38 Z','url(#mv)',3.5)+f'<ellipse cx="331" cy="103" rx="9" ry="29" fill="url(#licht)" stroke="{T}" stroke-width="3.5"/>'+P('M288 90 h24',w=2,s='#fff2c4')
rend('maschine',362,452,s)
sp=''.join(P(f'M100 100 L{100+80*math.cos(a):.1f} {100+80*math.sin(a):.1f}',w=13)+P(f'M100 100 L{100+80*math.cos(a):.1f} {100+80*math.sin(a):.1f}',w=7.5,s='#a35c3c') for a in [i*math.pi/5 for i in range(10)])
rend('rad',200,200,K(100,100,93,'none',12)+K(100,100,93,'none',6,'#7d7888')+K(100,100,83,'none',15)+K(100,100,83,'none',10,'#7a4030')+K(100,100,83,'none',2,'#b0694a')+K(100,100,75,'none',3)+sp+''.join(N(100+83*math.cos(a),100+83*math.sin(a),3) for a in [i*math.pi/5 for i in range(10)])+K(100,100,23,'url(#mv)',4)+K(100,100,14,'#6b421a',2.5)+K(100,100,8,'url(#mk)',2.5))
rend('laterne',60,80,laterne(30,40,1.05))
