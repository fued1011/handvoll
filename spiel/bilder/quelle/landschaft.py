#!/usr/bin/env python3
"""Landschaften (vier Gegenden, je drei nahtlos kachelnde Ebenen) und Wagenteile. Aufruf: python3 landschaft.py"""
import math, random, subprocess
T='#17120e'; W=1920
def rend(n,w,h,s,z=1):
    open(n+'.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">{s}</svg>')
    subprocess.run(['rsvg-convert','-z',str(z),n+'.svg','-o','../'+n+'.png'],check=True)
def welle(r,basis,hub,n):
    ph=[(r.randint(1,n),r.uniform(0,6.28),r.uniform(.4,1)) for _ in range(4)]
    return lambda x: basis+hub*sum(a*math.sin(2*math.pi*k*x/W+p) for k,p,a in ph)/2.4
def huegel(f,h,farbe,kontur=5,schritt=16,zack=False):
    pts=' '.join(f'L{x} {f(x):.1f}' for x in range(-32,W+33,schritt))
    return f'<path d="M-40 {h+20} {pts} L{W+40} {h+20} Z" fill="{farbe}" stroke="{T}" stroke-width="{kontur}" stroke-linejoin="round"/>'
def tanne(x,y,k,a,b): return f'<g transform="translate({x} {y}) scale({k})"><path d="M-6 0 V-20 H6 V0 Z" fill="#4a3322" stroke="{T}" stroke-width="{4/k}"/><path d="M0 -150 L22 -108 L14 -108 L34 -66 L24 -66 L46 -18 L-46 -18 L-24 -66 L-34 -66 L-14 -108 L-22 -108 Z" fill="{a}" stroke="{T}" stroke-width="{5/k}" stroke-linejoin="round"/><path d="M4 -140 L20 -108 L12 -106 L31 -66 L21 -64 L42 -21 L8 -21 Z" fill="{b}"/></g>'
def laub(x,y,k,a,b): return f'<g transform="translate({x} {y}) scale({k})"><path d="M-8 0 L-6 -50 H7 L9 0 Z" fill="#5a3d28" stroke="{T}" stroke-width="{4/k}"/><path d="M-50 -52 q-26 -32 8 -52 q-2 -40 42 -38 q42 -8 46 34 q32 20 6 54 q-20 24 -50 10 q-32 14 -52 -8 Z" fill="{a}" stroke="{T}" stroke-width="{5/k}"/><path d="M-44 -58 q30 20 60 -4 q26 4 42 -22 q8 14 -6 30 q-20 20 -46 8 q-32 12 -50 -12 Z" fill="{b}"/></g>'
def kaktus(x,y,k,a,b): return f'<g transform="translate({x} {y}) scale({k})"><path d="M-13 0 V-110 q13 -18 26 0 V-60 h14 v-26 q9 -11 18 0 V-42 H13 V0 Z M-13 -30 H-44 V-74 q9 -11 18 0 V-48 H-13" fill="{a}" stroke="{T}" stroke-width="{5/k}" stroke-linejoin="round"/><path d="M4 -4 V-112 M-34 -40 V-70 M34 -52 V-84" stroke="{b}" stroke-width="5" fill="none"/></g>'
def fels(x,y,k,a,b): return f'<g transform="translate({x} {y}) scale({k})"><path d="M-60 0 L-44 -40 L-10 -62 L30 -46 L58 0 Z" fill="{a}" stroke="{T}" stroke-width="{5/k}" stroke-linejoin="round"/><path d="M-10 -60 L30 -45 L56 -2 L8 -2 Z" fill="{b}"/><path d="M-36 -30 l14 -8 M-30 -16 l10 -5" stroke="{T}" stroke-width="3"/></g>'
def haus(x,y,k): return f'<g transform="translate({x} {y}) scale({k})"><path d="M-46 0 V-54 H46 V0 Z" fill="#cdb58a" stroke="{T}" stroke-width="{5/k}"/><path d="M-60 -50 L0 -104 L60 -50 Z" fill="#8c3f2c" stroke="{T}" stroke-width="{5/k}" stroke-linejoin="round"/><path d="M-8 0 V-30 H12 V0 Z" fill="#4a3322"/><path d="M-34 -36 h14 v14 h-14 Z M24 -36 h12 v14 h-12 Z" fill="#ffc95e" stroke="{T}" stroke-width="3"/></g>'
G={'wiese':dict(fern='#7f9a8a',mitte='#6d8c4e',boden='#7a6a3e',gras='#58743a',ding=[(laub,'#6f9440','#4f7030'),(laub,'#86a04a','#5f7a34'),(haus,)],n=7),
'wald':dict(fern='#4c6a66',mitte='#3d5a45',boden='#54472f',gras='#3a5230',ding=[(tanne,'#3f6b4a','#2a4b35'),(tanne,'#4c7a50','#33553a')],n=16),
'pass':dict(fern='#7c8ea3',mitte='#8c98a6',boden='#6d665e',gras='#c8d3da',ding=[(fels,'#8d8a88','#625f5e'),(tanne,'#5b7a72','#3f5852')],n=9),
'wueste':dict(fern='#c98d5a',mitte='#d9a868',boden='#b8824a',gras='#8f7a3a',ding=[(kaktus,'#6f8f4a','#4e6b34'),(fels,'#b06f42','#824a2a')],n=7)}
for i,(n,g) in enumerate(G.items()):
    r=random.Random(40+i)
    f=welle(r,150,90 if n!='pass' else 150,5 if n!='pass' else 9)
    s=huegel(f,420,g['fern'],4,16 if n!='pass' else 60)
    if n=='pass': s+=''.join(f'<path d="M{x-26} {f(x)+34:.0f} L{x} {f(x):.0f} L{x+26} {f(x)+30:.0f} l-14 -8 l-10 12 l-12 -10 Z" fill="#eef4f7"/>' for x in range(60,W,60) if f(x)<120)
    rend(f'l_{n}_fern',W,420,s)
    r=random.Random(80+i); f=welle(r,215,34,4); s=''
    teile=[]
    for k in range(g['n']):
        x=(k+.5+r.uniform(-.3,.3))*W/g['n']; d=r.choice(g['ding']); teile.append((x,r.uniform(.75,1.25),d))
    for x,k,d in teile:
        for off in(-W,0,W): s+=d[0](x+off,f(x)+14,k,*d[1:])
    s+=huegel(f,420,g['mitte'],5)
    rr=random.Random(3+i); s+=''.join(f'<path d="M{x} {f(x)+rr.randint(28,120)} q8 -12 16 0" stroke="{T}" stroke-opacity=".35" stroke-width="3" fill="none"/>' for x in range(20,W,70))
    rend(f'l_{n}_mitte',W,420,s)
    r=random.Random(120+i); s=f'<rect x="-10" y="26" width="{W+20}" height="400" fill="{g["boden"]}" stroke="{T}" stroke-width="6"/><rect x="0" y="92" width="{W}" height="340" fill="#000" opacity=".16"/>'
    for _ in range(46):
        x,y=r.uniform(20,W-40),r.uniform(48,300); b=r.uniform(8,22); s+=f'<path d="M{x:.0f} {y:.0f} q{b/2:.0f} {-b*.7:.0f} {b:.0f} 0 Z" fill="#000" opacity=".22"/>'
    for x in range(14,W-10,38):
        s+=f'<path d="M{x} 30 l-5 {-r.randint(10,24)} l8 12 l4 {-r.randint(12,26)} l5 24 l8 -12 l-3 18 Z" fill="{g["gras"]}" stroke="{T}" stroke-width="3" stroke-linejoin="round"/>'
    rend(f'l_{n}_boden',W,400,s)
speichen=''.join(f'<path d="M100 100 L{100+80*math.cos(a):.1f} {100+80*math.sin(a):.1f}" stroke="{T}" stroke-width="17"/><path d="M100 100 L{100+80*math.cos(a):.1f} {100+80*math.sin(a):.1f}" stroke="#a87542" stroke-width="8"/>' for a in [i*math.pi/4 for i in range(8)])
rend('rad',200,200,f'<circle cx="100" cy="100" r="92" fill="none" stroke="{T}" stroke-width="16"/><circle cx="100" cy="100" r="83" fill="none" stroke="#8a5a30" stroke-width="17"/><circle cx="100" cy="100" r="92" fill="none" stroke="#6a6662" stroke-width="7"/><circle cx="100" cy="100" r="73" fill="none" stroke="{T}" stroke-width="5"/>{speichen}<circle cx="100" cy="100" r="21" fill="#d9b26a" stroke="{T}" stroke-width="7"/><circle cx="100" cy="100" r="7" fill="{T}"/>')
niet=lambda *p:''.join(f'<circle cx="{x}" cy="{y}" r="5" fill="#f0cf86" stroke="{T}" stroke-width="2.5"/>' for x,y in p)
rend('kessel',340,460,f'''<path d="M208 176 L214 40 H266 L272 176 Z" fill="#5f5a58" stroke="{T}" stroke-width="8"/><path d="M244 42 H264 L269 174 H246 Z" fill="#3f3b3a"/><path d="M196 20 H284 L272 52 H208 Z" fill="#7d7672" stroke="{T}" stroke-width="8" stroke-linejoin="round"/>
<path d="M0 170 H236 q84 8 84 100 q0 92 -84 100 H0 Z" fill="#b5673a" stroke="{T}" stroke-width="9"/><path d="M0 300 H308 q-20 60 -72 66 H0 Z" fill="#7f4224"/><path d="M8 196 H230 q30 4 46 24" stroke="#e8a36c" stroke-width="12" fill="none" stroke-linecap="round"/>
<path d="M58 170 V370 M176 170 V370" stroke="{T}" stroke-width="22"/><path d="M58 172 V368 M176 172 V368" stroke="#d9b26a" stroke-width="11"/>{niet((58,190),(58,230),(58,310),(58,350),(176,190),(176,230),(176,310),(176,350))}
<circle cx="117" cy="262" r="40" fill="#f3ead6" stroke="{T}" stroke-width="8"/><path d="M117 262 L138 238" stroke="#a8392c" stroke-width="7" stroke-linecap="round"/><path d="M90 262 h8 M117 234 v8 M144 262 h-8" stroke="{T}" stroke-width="4"/><circle cx="117" cy="262" r="6" fill="{T}"/>
<path d="M300 250 h20 v44 h-20 Z" fill="#ffd45e" stroke="{T}" stroke-width="7"/><path d="M0 368 H300 V398 H0 Z" fill="#6e4726" stroke="{T}" stroke-width="8"/><path d="M100 170 v-26 h34 v26" fill="#d9b26a" stroke="{T}" stroke-width="7"/><circle cx="117" cy="134" r="11" fill="#d9b26a" stroke="{T}" stroke-width="6"/>''')
