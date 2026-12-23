#!/usr/bin/env python3
"""Zeichnet alle Waren und Zeichen als SVG (Tusche-Stil: dicke Kontur, flache Farben, Schraffur) und rendert PNG.
Aufruf: python3 zeichne.py   (braucht rsvg-convert)"""
import subprocess, os
T='#130b0f'
def p(d,f='none',w=5.5,s=T,e=''): return f'<path d="{d}" fill="{f}" stroke="{s}" stroke-width="{w*.68:.2f}" stroke-linejoin="round" stroke-linecap="round" {e}/>'
def fl(d,f,o=1): return f'<path d="{d}" fill="{f}" opacity="{o}"/>'
def st(d,s=T,w=3,o=1): return f'<path d="{d}" fill="none" stroke="{s}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" opacity="{o}"/>'
def kr(x,y,r,f,w=5,s=T): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{f}" stroke="{s}" stroke-width="{w}"/>'
B={}
def neu(n,b,h,*teile): B[n]=(b,h,''.join(teile))

def klumpen(basis,schatten,licht,extra=''):
    return (p('M14 62 L24 34 L46 18 L70 22 L88 46 L84 74 L60 88 L28 84 Z',basis,6)+fl('M28 82 L22 62 L44 66 L62 86 Z',schatten)+fl('M62 86 L44 66 L66 54 L82 72 Z',schatten,.6)
      +fl('M27 36 L46 21 L52 36 L38 48 Z',licht)+st('M24 60 L44 66 L66 54 L70 24',T,3.5)+st('M44 66 L62 86 M52 36 L66 54',T,3.5)+extra)
neu('erz',100,100,klumpen('#8a6f5c','#5c463a','#b3947b',fl('M56 34 L66 30 L70 40 L60 44 Z','#e08a3c')+fl('M30 66 L40 68 L38 77 L30 75 Z','#e08a3c')+fl('M68 60 L77 58 L75 68 Z','#e08a3c')+st('M56 34 L66 30 L70 40 L60 44 Z M30 66 L40 68 L38 77 L30 75 Z',T,2.5)))
barren=lambda a,bb,c,x='':(p('M10 66 L26 40 L78 34 L92 56 L78 78 L22 84 Z',a,6)+fl('M13 66 L27 43 L77 37 L64 58 Z',c)+fl('M22 82 L15 67 L64 60 L76 76 Z',bb)+st('M12 66 L64 59 L78 76 M64 59 L77 36',T,4)+x)
neu('glut',100,100,'<defs><radialGradient id="g"><stop offset="0" stop-color="#ffb03a" stop-opacity=".9"/><stop offset="1" stop-color="#ff5a1a" stop-opacity="0"/></radialGradient></defs><circle cx="50" cy="56" r="50" fill="url(#g)"/>',barren('#ff7a1f','#e0400f','#ffd45e',st('M32 48 L46 46 M36 74 L52 71','#fff3b0',4)+st('M34 26 q-5 -7 1 -13 M54 23 q-6 -8 1 -15 M72 24 q-5 -7 1 -12','#ff8a2a',4.5)))
neu('roheisen',100,100,barren('#6d6a68','#45423f','#8f8b86',st('M30 74 l9 -9 M40 75 l8 -9 M50 73 l8 -9',T,2.5)+fl('M34 46 l8 -2 l3 5 l-9 3 Z','#a5562c')+fl('M70 64 l8 1 l-2 7 l-7 -1 Z','#a5562c')))
neu('stahl',100,100,barren('#9fc3dc','#5d87a6','#e3f3fb',st('M34 50 L58 46','#ffffff',5)+st('M30 76 l7 -8 M40 76 l7 -8 M50 74 l7 -8','#2f526b',2.5)+p('M78 12 L82 22 L92 26 L82 30 L78 40 L74 30 L64 26 L74 22 Z','#ffffff',3)))
neu('eis',100,100,p('M16 34 L50 16 L84 32 L86 70 L52 88 L16 72 Z','#bfe6f5',6)+fl('M19 36 L50 20 L81 33 L51 48 Z','#f1fbff')+fl('M52 85 L51 50 L83 36 L84 69 Z','#7fbddb')+st('M17 35 L51 49 L84 33 M51 49 L52 87',T,4)+st('M26 48 L26 62 M33 52 L33 58','#ffffff',4.5)+st('M62 60 l10 -5 M62 70 l14 -7','#e7f8ff',3.5)+p('M30 73 q-5 9 0 12 q6 -2 0 -12','#e7f8ff',3))
neu('wasser',100,100,p('M6 60 q10 -12 22 0 t22 0 t22 0 t22 0 L94 92 L6 92 Z','#3f8fc4',6)+fl('M10 78 L90 78 L90 89 L10 89 Z','#2a6b9a')+st('M18 71 q8 -6 14 0 M58 70 q8 -6 14 0','#d7f1ff',4.5)+p('M50 12 q-17 23 -10 32 q10 10 20 0 q7 -9 -10 -32 Z','#6fb9e4',5)+st('M45 34 q1 7 7 7','#eafaff',3.5))
def stamm(x,y,l): return (p(f'M{x} {y} L{x+l} {y} q12 16 0 32 L{x} {y+32} Z','#9a6a3c',5.5)+fl(f'M{x+4} {y+20} L{x+l+3} {y+20} L{x+l} {y+29} L{x+4} {y+29} Z','#6e4726')+st(f'M{x+24} {y+9} L{x+58} {y+9} M{x+70} {y+13} L{x+l-14} {y+13} M{x+38} {y+17} L{x+52} {y+17}','#5a3a1f',3)+f'<ellipse cx="{x}" cy="{y+16}" rx="11" ry="16" fill="#e3b877" stroke="{T}" stroke-width="5"/>'+f'<ellipse cx="{x}" cy="{y+16}" rx="4.5" ry="7.5" fill="none" stroke="#9a6a3c" stroke-width="3"/>')
neu('holz',200,100,stamm(38,14,132),stamm(24,50,146),p('M96 8 q10 40 0 80 M108 8 q10 40 0 80','none',5,'#d9b26a'),st('M92 8 q10 40 0 80 M113 8 q10 40 0 80',T,3))
neu('kohle',100,100,klumpen('#35333a','#1c1b20','#5d5b66',st('M34 74 l8 -9 M70 34 l8 9','#7d7b88',3)))
flamme=lambda x,y,k:f'<g transform="translate({x} {y}) scale({k})">'+p('M0 0 q-24 -6 -20 -32 q3 -14 13 -24 q0 12 7 15 q0 -20 -5 -31 q26 14 28 42 q1 24 -23 30 Z','#ff7a1f',5)+fl('M2 -4 q-13 -4 -10 -19 q2 -8 9 -14 q1 10 7 12 q4 -4 3 -10 q9 24 -9 31 Z','#ffd45e')+'</g>'
neu('brand',100,100,klumpen('#3a2a28','#1c1416','#6b3a2a',st('M30 62 L44 66 L62 60 M48 70 L60 82','#ff8a2a',5)),flamme(50,68,.8))
neu('asche',100,100,p('M8 84 q8 -26 26 -30 q14 -16 28 -2 q22 4 30 32 Z','#a29c95',6)+fl('M14 81 q20 -13 72 0 Z','#77716b')+st('M30 66 h4 M46 58 h5 M60 68 h5 M42 74 h3 M70 74 h4',T,4)+st('M38 48 q-5 -10 2 -18 M58 44 q-6 -10 2 -18','#c9c4bd',4))
neu('rauch',100,100,'<g opacity=".93">'+p('M18 74 q-14 -14 2 -26 q-2 -20 18 -20 q10 -16 28 -6 q18 0 16 20 q14 12 0 26 q-6 14 -22 8 q-12 12 -24 2 q-14 6 -18 -4 Z','#b9b3ab',5.5)+fl('M22 72 q-8 -10 2 -18 q8 14 26 12 q18 4 30 -10 q6 8 -2 14 q-6 8 -18 4 q-12 10 -22 1 q-10 4 -16 -3 Z','#8d867f')+st('M36 44 q8 -10 18 -2 M58 52 q8 -6 14 2',T,3.5)+'</g>')
def keule(a,b,c,extra=''): return p('M50 14 q-9 -10 -16 -1 q-5 9 5 14 L44 62 q-34 16 -30 64 q4 50 38 54 q36 -4 36 -56 q0 -46 -32 -62 L57 28 q12 -4 7 -14 q-7 -9 -14 0 Z',a,6)+fl('M20 128 q4 44 32 47 q26 -4 31 -40 q-28 26 -63 -7 Z',b)+st('M30 98 q6 -16 18 -20',c,7)+fl('M48 60 L45 29 q-9 -4 -7 -11 q5 -6 12 2 q7 -8 11 -2 q2 7 -7 9 L54 60 Z','#f3ead6')+st('M44 62 L43 30 M57 62 L57 29',T,4)+extra
neu('fleisch',100,200,keule('#d9615a','#a93a3d','#f6a79a',st('M36 128 q14 -10 30 0 M34 144 q16 -9 34 1','#f6c3b5',4)))
neu('rauchfleisch',100,200,keule('#8e3a22','#5a2114','#c9693a',st('M26 104 L72 150 M40 92 L80 132 M20 124 L58 166',T,3.5)+st('M74 102 L28 152 M80 126 L46 168',T,3.5)+p('M78 40 L82 50 L92 54 L82 58 L78 68 L74 58 L64 54 L74 50 Z','#fff',3)))
neu('braten',100,200,keule('#c07a35','#8a4f1e','#efb765',st('M34 122 q16 -8 32 0 M32 140 q18 -8 38 1 M40 158 q12 -5 24 0','#7a4418',4)))
neu('faul',100,200,keule('#7e8a4a','#56602f','#a9b56a',kr(38,124,6,'#46502a',3)+kr(62,146,8,'#46502a',3)+kr(56,108,5,'#46502a',3)+st('M20 70 q-8 -10 2 -18 M80 72 q-6 -12 4 -20','#a9b56a',4.5)))
def pilz(x,y,k,h,hd,f): return f'<g transform="translate({x} {y}) scale({k})">'+p('M-9 0 q3 -18 -2 -32 L13 -32 q-5 14 -1 32 Z','#efe3c8',5/k)+fl('M4 -3 q-2 -14 2 -27 L11 -30 q-5 13 -1 27 Z','#c9b78f')+p('M-32 -30 q2 -34 33 -35 q32 1 34 35 q-33 12 -67 0 Z',h,5.5/k)+fl('M-27 -31 q28 9 57 0 q0 -9 -3 -14 q-26 12 -54 14 Z',hd)+''.join(f'<ellipse cx="{a}" cy="{b}" rx="{r}" ry="{r*.8}" fill="{f}"/>' for a,b,r in((-12,-45,6),(8,-54,5),(20,-41,5.5)))+'</g>'
neu('pilz',100,100,pilz(70,90,.62,'#c9534a','#93302f','#f8e9d2'),pilz(40,90,.98,'#d8584b','#9c3230','#fbeed9'))
neu('trockenpilz',100,100,pilz(70,90,.58,'#b98548','#855728','#e8cf9e'),pilz(40,90,.92,'#c99654','#8f622f','#f0dcb2'),st('M22 26 L34 40 M46 20 L50 36',T,3))
neu('pulver',100,100,p('M22 24 q28 -12 56 0 q14 28 0 58 q-28 12 -56 0 q-14 -30 0 -58 Z','#8c4a2c',6)+fl('M23 80 q-7 -16 -7 -27 q34 8 68 0 q0 14 -7 27 q-26 10 -54 0 Z','#66311c')+st('M18 38 q32 10 64 0 M18 68 q32 10 64 0','#d6b46b',6)+st('M18 34 q32 10 64 0 M18 72 q32 10 64 0',T,3)+p('M38 44 q12 -14 24 0 q3 10 -5 13 l0 6 l-14 0 l0 -6 q-8 -3 -5 -13 Z','#f3ead6',4)+kr(45,49,2.6,T,1)+kr(55,49,2.6,T,1)+st('M50 18 q2 -12 14 -10','#d6b46b',5)+kr(67,8,4,'#ffb03a',3))
neu('schlamm',100,100,p('M6 86 q4 -20 20 -20 q8 -16 24 -10 q16 -8 24 8 q18 2 20 22 Z','#5b4a3a',6)+fl('M12 83 q30 -10 76 0 Z','#3d3026')+kr(38,68,5,'#7c6853',3)+kr(60,64,7,'#7c6853',3)+kr(76,76,4,'#7c6853',3))
ziegel=''.join(st(f'M12 {y} H188',"#3a221b",4) for y in(52,86,150,172))+''.join(st(f'M{x} {y} v{h}',"#3a221b",4) for x,y,h in((60,20,32),(130,20,32),(34,52,34),(166,52,34),(24,86,60),(176,86,60),(60,172,18),(130,172,18)))
neu('ofen',200,200,p('M12 24 q88 -16 176 0 L190 190 L10 190 Z','#a4553c',8)+fl('M150 22 L186 26 L186 186 L150 186 Z','#7c3a2a')+ziegel+p('M12 24 q88 -16 176 0 L190 190 L10 190 Z','none',8)+p('M44 158 L44 112 q0 -42 56 -42 q56 0 56 42 L156 158 Z','#2a1410',8)+f'<path d="M50 154 L50 114 q0 -36 50 -36 q50 0 50 36 L150 154 Z" fill="#ff7a1f"/>'+fl('M58 154 q-2 -34 14 -50 q2 18 12 20 q-2 -26 14 -42 q0 24 16 32 q6 -8 4 -18 q22 26 20 58 Z','#ffc43a')+fl('M76 154 q0 -18 12 -28 q4 10 12 10 q2 -8 6 -12 q14 14 12 30 Z','#fff3b0')+st('M66 154 V96 M100 154 V80 M134 154 V96',T,6)+p('M36 158 H164 V172 H36 Z','#5a5552',6))
neu('becken',100,100,p('M16 48 L84 48 L74 80 L26 80 Z','#5f5a58',6)+fl('M58 50 L80 50 L71 77 L56 77 Z','#3f3b3a')+st('M30 80 L22 94 M70 80 L78 94',T,6)+p('M10 40 H90 V52 H10 Z','#7d7672',5.5)+flamme(34,42,.5)+flamme(66,42,.5)+flamme(50,42,.5))
neu('greifer',100,100,p('M8 34 H46 V66 H8 Z','#7d6a4a',6)+fl('M11 52 H43 V63 H11 Z','#59492f')+kr(27,50,11,'#d9b26a',5)+kr(27,50,3.5,T,1)+p('M46 42 H60 V58 H46 Z','#a9a29b',5)+p('M58 50 q0 -30 34 -30 l-4 13 q-16 0 -17 13 Z','#c9c4bd',5.5)+p('M58 50 q0 30 34 30 l-4 -13 q-16 0 -17 -13 Z','#8f8a84',5.5))
neu('knall',300,300,p('M150 10 L178 78 L240 34 L220 104 L292 110 L232 152 L286 212 L208 200 L204 280 L156 220 L104 286 L98 206 L18 218 L70 156 L8 112 L82 102 L58 36 L122 78 Z','#ff7a1f',10)+p('M150 62 L168 110 L208 86 L194 128 L236 136 L200 160 L226 198 L180 188 L172 230 L148 194 L114 228 L112 184 L68 188 L98 158 L64 132 L110 126 L98 84 L134 108 Z','#ffd45e',6)+kr(150,148,26,'#fff8dc',0))
# Zeichen
neu('z_hitze',100,100,flamme(50,92,1.12)); neu('z_glut',100,100,flamme(50,82,.68))
neu('z_naesse',100,100,p('M50 6 q-34 44 -22 66 q18 24 44 0 q12 -22 -22 -66 Z','#4f9fd6',7)+st('M38 56 q2 16 15 17','#e3f6ff',6))
fl_=''.join(f'<g transform="rotate({a} 50 50)">'+st('M50 50 V10 M50 22 L40 12 M50 22 L60 12',T,14)+'</g>' for a in range(0,360,60))+''.join(f'<g transform="rotate({a} 50 50)">'+st('M50 50 V10 M50 22 L40 12 M50 22 L60 12','#dff5ff',7)+'</g>' for a in range(0,360,60))
neu('z_kaelte',100,100,fl_)
neu('z_rauch',100,100,B['rauch'][2])
neu('z_zeit',100,100,p('M22 10 H78 M22 90 H78','none',9)+p('M28 12 H72 q0 26 -18 38 q18 12 18 38 H28 q0 -26 18 -38 q-18 -12 -18 -38 Z','#f3ead6',6)+fl('M36 84 q2 -18 14 -22 q12 4 14 22 Z','#e0a03a')+fl('M36 28 H64 q-4 12 -14 18 q-10 -6 -14 -18 Z','#e0a03a'))
neu('z_kalt',100,100,fl_)
neu('z_regen',100,100,p('M20 52 q-14 -18 6 -26 q6 -20 28 -14 q20 -4 24 14 q18 6 6 26 Z','#8fa3b3',6)+''.join(st(f'M{x} 62 l-8 24','#4f9fd6',7) for x in(32,54,76)))
neu('z_sonne',100,100,''.join(f'<g transform="rotate({a} 50 50)">'+p('M50 4 L57 20 L43 20 Z','#ffc43a',4)+'</g>' for a in range(0,360,45))+kr(50,50,24,'#ffc43a',6))
neu('z_schlagloch',100,100,p('M4 58 H28 L36 80 L62 82 L72 58 H96 V94 H4 Z','#6b5a48',6)+kr(50,40,24,'#9a6a3c',7)+kr(50,40,7,T,1)+st('M50 18 V62 M28 40 H72',T,4))
neu('z_raeuber',100,100,p('M14 40 q36 -40 72 0 L80 88 q-30 12 -60 0 Z','#5d4a3a',6)+p('M20 42 q30 -14 60 0 L76 58 q-26 8 -52 0 Z','#211812',4)+kr(38,49,5,'#ffd45e',2)+kr(62,49,5,'#ffd45e',2)+p('M26 62 q24 10 48 0 L66 86 q-16 6 -32 0 Z','#a8392c',5))
neu('z_hand',100,100,p('M30 92 L24 62 L10 46 q-2 -10 9 -8 L30 48 L28 18 q2 -9 11 -1 L44 42 L46 12 q4 -9 12 0 L58 42 L64 17 q6 -7 11 2 L71 46 L78 32 q8 -5 10 4 L78 72 L72 92 Z','#e9b98e',6)+st('M38 62 q14 -8 28 0','#a56f48',4))
neu('z_muenze',100,100,kr(50,50,40,'#f0b545',7)+kr(50,50,27,'#ffd77a',4)+st('M50 36 V64 M42 42 H58 M42 58 H58',T,5))
neu('z_ton',100,100,p('M14 38 H32 L56 18 V82 L32 62 H14 Z','#efe6d2',6)+st('M68 36 q10 14 0 28 M80 26 q18 24 0 48','#efe6d2',7))
neu('z_medaille',100,100,p('M30 6 L50 44 L70 6 L88 6 L62 54 L38 54 L12 6 Z','#a8392c',5)+kr(50,66,28,'#ffffff',6))
# Körper ohne Beiwerk ("_k"): so liegen die Waren im Wagen. Feuer, Dampf, Augen und Glanz macht dort das Spiel selbst.
K=dict(B)
def ohne(n,*teile):
    t=B[n][2]
    for q in teile: assert q in t,(n,q[:60]); t=t.replace(q,'')
    K[n]=(B[n][0],B[n][1],t)
K['glut']=(100,100,barren('#ff7a1f','#e0400f','#ffd45e',st('M32 48 L46 46','#fff3b0',4)))
K['stahl']=(100,100,barren('#9fc3dc','#5d87a6','#e3f3fb',st('M34 50 L58 46','#ffffff',5)))
K['roheisen']=(100,100,barren('#6d6a68','#45423f','#8f8b86',fl('M34 46 l8 -2 l3 5 l-9 3 Z','#a5562c')+fl('M70 64 l8 1 l-2 7 l-7 -1 Z','#a5562c')))
ohne('eis',st('M26 48 L26 62 M33 52 L33 58','#ffffff',4.5),st('M62 60 l10 -5 M62 70 l14 -7','#e7f8ff',3.5),p('M30 73 q-5 9 0 12 q6 -2 0 -12','#e7f8ff',3))
K['kohle']=(100,100,klumpen('#35333a','#1c1b20','#5d5b66'))
K['brand']=(100,100,klumpen('#3a2a28','#1c1416','#6b3a2a',st('M26 60 L44 66 L66 54 L70 30 M44 66 L62 84','#ff8a2a',5)))
ohne('asche',st('M38 48 q-5 -10 2 -18 M58 44 q-6 -10 2 -18','#c9c4bd',4),st('M30 66 h4 M46 58 h5 M60 68 h5 M42 74 h3 M70 74 h4',T,4))
ohne('fleisch',st('M36 128 q14 -10 30 0 M34 144 q16 -9 34 1','#f6c3b5',4))
ohne('braten',st('M34 122 q16 -8 32 0 M32 140 q18 -8 38 1 M40 158 q12 -5 24 0','#7a4418',4))
ohne('rauchfleisch',p('M78 40 L82 50 L92 54 L82 58 L78 68 L74 58 L64 54 L74 50 Z','#fff',3))
ohne('faul',st('M20 70 q-8 -10 2 -18 M80 72 q-6 -12 4 -20','#a9b56a',4.5))
schaedel=p('M38 44 q12 -14 24 0 q3 10 -5 13 l0 6 l-14 0 l0 -6 q-8 -3 -5 -13 Z','#f3ead6',4)+kr(45,49,2.6,T,1)+kr(55,49,2.6,T,1)
ohne('pulver',schaedel)
gitter=st('M66 154 V96 M100 154 V80 M134 154 V96',T,6)+p('M36 158 H164 V172 H36 Z','#5a5552',6)
t=B['ofen'][2]; a=t.index('<path d="M50 154 L50 114'); K['ofen']=(200,200,t[:a]); K['gitter']=(200,200,gitter)
ohne('becken',flamme(34,42,.5),flamme(66,42,.5),flamme(50,42,.5))
ohne('greifer',kr(27,50,3.5,T,1))
# Augen in den Bildern für Theke und Auftrag, an denselben Stellen wie im Spiel (ui/gesicht.gd)
AUGEN={'ofen':(100,44,30,12.5),'becken':(50,65,13,6.5),'erz':(48,55,15,8),'glut':(43,71,12,6),'roheisen':(43,71,12,6),'stahl':(43,71,12,6),'eis':(50,57,17,8),'holz':(142,40,13,8),'kohle':(48,55,15,8),
 'fleisch':(50,122,15,8.5),'rauchfleisch':(50,122,15,8.5),'braten':(50,122,15,8.5),'pilz':(41,74,7.5,4.8),'trockenpilz':(41,74,7.5,4.8)}
def augen(n):
    if n not in AUGEN: return ''
    x,y,ab,r=AUGEN[n]; aus=''
    for s_ in(-1,1):
        cx=x+s_*ab
        if n in('stahl','rauchfleisch','braten','trockenpilz'): aus+=st(f'M{cx-r} {y+r*.4} q{r} {-r*1.5} {2*r} 0',T,r*.62)
        else: aus+=f'<ellipse cx="{cx}" cy="{y}" rx="{r}" ry="{r*1.12}" fill="#fff6e0" stroke="{T}" stroke-width="{r*.42}"/><circle cx="{cx+r*.12}" cy="{y+r*.1}" r="{r*.5}" fill="{T}"/><circle cx="{cx-r*.12}" cy="{y-r*.2}" r="{r*.2}" fill="#fff"/>'
        if n in('ofen','becken'): aus+=st(f'M{cx-s_*r*1.4} {y-r*.35} L{cx+s_*r*1.4} {y-r*1.55}',T,r*.75)
    return aus
for n in AUGEN: B[n]=(B[n][0],B[n][1],K[n][2]+augen(n)) if n not in('ofen','becken','glut') else (B[n][0],B[n][1],B[n][2]+augen(n))
for n,q in list(K.items()):
    if not n.startswith('z_') and n not in('knall','wasser','rauch'): B[n+'_k']=q
import numpy as np, cv2
def plastisch(n):
    """Aus flacher Zeichnung ein Körper: Wölbung aus dem Umriss, Licht von oben links eingebacken, Normalen und Eigenleuchten als eigene Bilder."""
    im=cv2.imread(f'../{n}.png',-1).astype(np.float32); a=im[...,3]/255; h,w=a.shape
    pad=cv2.copyMakeBorder((a>.4).astype(np.uint8),2,2,2,2,cv2.BORDER_CONSTANT); d=cv2.distanceTransform(pad,cv2.DIST_L2,5)[2:-2,2:-2]
    R=min(h,w)*.24; u=np.clip(d/R,0,1); z=np.sqrt(np.clip(1-(1-u)**2,0,1))*R*.55; lum=cv2.GaussianBlur(im[...,:3].mean(2)*a,(0,0),2.2)
    z=cv2.GaussianBlur(z,(0,0),3)+lum*(.05 if not n.startswith('ofen') else .09); gx,gy=cv2.Sobel(z,cv2.CV_32F,1,0,ksize=3)/8,cv2.Sobel(z,cv2.CV_32F,0,1,ksize=3)/8
    N=np.dstack([-gx,-gy,np.full_like(z,.55)]); N/=np.linalg.norm(N,axis=2,keepdims=True)
    L=np.array([-.45,-.65,.62]); L/=np.linalg.norm(L); l=(N*L).sum(2)
    rgb=im[...,2::-1]; heiss=np.clip((rgb[...,0]-190)/50,0,1)*np.clip((rgb[...,0]-rgb[...,2]-90)/60,0,1)*np.clip((rgb[...,1]-70)/50,0,1)
    n0=n.replace('_k','')
    if n0 not in('glut','brand','becken','ofen'): heiss*=0
    y=np.linspace(0,1,h)[:,None]; s_=(.62+.62*l)*(1.06-.2*y); s_=s_*(1-heiss)+heiss*1.05
    r=np.random.default_rng(len(n)); korn=cv2.GaussianBlur(r.normal(0,1,(h,w)).astype(np.float32),(0,0),1.1); korn/=korn.std(); s_*=1+.035*korn*(1-heiss)
    c=im[...,:3]*s_[...,None]; glanz=np.clip(l-.86,0,1)*5*(1-heiss); c+=glanz[...,None]*np.array([215,235,255])*.22
    schatt=np.clip(.62-l,0,1)[...,None]; c=c*(1-schatt*.5)+np.array([70,30,45])*schatt*.5          # Schatten ziehen ins Violette
    cv2.imwrite(f'../{n}.png',np.dstack([np.clip(c,0,255),im[...,3]]).astype(np.uint8))
    nn=np.dstack([N[...,2],-N[...,1],N[...,0]])*127.5+127.5
    if n.endswith('_k'): cv2.imwrite(f'../{n}_n.png',np.dstack([np.clip(nn,0,255),im[...,3]]).astype(np.uint8))
    if heiss.max()>.1 and n.endswith('_k'): e=cv2.GaussianBlur(heiss*a,(0,0),1.2); cv2.imwrite(f'../{n}_e.png',np.dstack([im[...,:3],np.clip(e*255,0,255)]).astype(np.uint8))
for n,(b,h,s) in B.items():
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {b} {h}" width="{b}" height="{h}">{s}</svg>'
    open(n+'.svg','w').write(svg)
    subprocess.run(['rsvg-convert','-z','2',n+'.svg','-o','../'+n+'.png'],check=True)
    if not n.startswith('z_') and n!='knall': plastisch(n)
open('.gdignore','w').close()
