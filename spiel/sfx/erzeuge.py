#!/usr/bin/env python3
"""Alle Geräusche und zwei Klangflächen, aus Sinus und Rauschen erzeugt. Aufruf: python3 erzeuge.py"""
import wave, numpy as np
from scipy.signal import butter, lfilter
R=44100; rng=np.random.default_rng(3)
t=lambda s: np.arange(int(R*s))/R
ra=lambda s: rng.uniform(-1,1,int(R*s))
def fi(x,a,k): b,c=butter(2,a if np.isscalar(a) else [q/(R/2) for q in a],k) if not np.isscalar(a) else butter(2,a/(R/2),k); return lfilter(b,c,x)
ab=lambda s,k: np.exp(-t(s)*k)
def gl(s,a,b,k=6): return np.sin(2*np.pi*np.cumsum(b+(a-b)*np.exp(-t(s)*k))/R)
def sp(x,s): return np.pad(x,(int(R*s),0))
def mi(*p): n=max(map(len,p)); return sum(np.pad(q,(0,n-len(q))) for q in p)
def gk(s,f,k,m=((1,1),(2.01,.45),(3.02,.25),(4.7,.12))): return sum(g*np.sin(2*np.pi*f*q*t(s))*ab(s,k*(1+i*.7)) for i,(q,g) in enumerate(m))
def w(n,x,l=.7,rand=True):
    x=np.array(x,float)
    if rand: m=min(300,len(x)//4); x[:m]*=np.linspace(0,1,m); x[-m:]*=np.linspace(1,0,m)
    x=x/np.abs(x).max()*l
    with wave.open(n+'.wav','wb') as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); f.writeframes((x*32767).astype('<i2').tobytes())
w('nimm',mi(fi(ra(.07),[500,3000],'band')*ab(.07,50),gl(.08,300,520,30)*ab(.08,35)*.5),.4)
w('lege',mi(gl(.16,190,85,30)*ab(.16,24),fi(ra(.06),1600,'low')*ab(.06,60)*.8),.65)
w('dreh',mi(fi(ra(.05),[900,4000],'band')*ab(.05,70),sp(fi(ra(.04),[1200,5000],'band')*ab(.04,80),.045)),.35)
w('nein',mi(gl(.12,170,120,8)*ab(.12,14),sp(gl(.14,140,95,8)*ab(.14,14),.1)),.45)
w('klick',gk(.09,900,45),.3)
w('tick',mi(gk(.06,1500,70)*.6,fi(ra(.02),3000,'high')*ab(.02,200)),.22)
w('stunde',mi(fi(ra(.3),[180,1100],'band')*ab(.3,13),gl(.3,90,55,10)*ab(.3,12)*.8),.36)
w('zisch',fi(ra(.75),2600,'high')*(1-np.exp(-t(.75)*60))*ab(.75,5.2),.5)
w('glut',mi(gl(.4,150,420,4)*ab(.4,7)*.5,fi(ra(.4),[300,1800],'band')*ab(.4,8)),.5)
w('stahl',mi(gk(.9,1046,5),gk(.9,1568,6)*.6,fi(ra(.03),4000,'high')*ab(.03,120)*.6),.55)
w('schmelz',mi(gl(.18,900,520,14)*ab(.18,16),sp(gl(.2,1200,600,14)*ab(.2,15)*.8,.11)),.4)
kn=np.zeros(int(R*.5))
for i in range(16): a=rng.integers(0,int(R*.4)); q=fi(ra(.02),1500,'high')*ab(.02,220)*rng.uniform(.3,1); kn[a:a+len(q)]+=q
w('knister',kn,.5)
w('puff',fi(ra(.4),700,'low')*np.sin(np.pi*t(.4)/.4)**2,.4)
w('lecker',mi(gk(.5,660,8),sp(gk(.5,880,8),.08)),.45)
w('pilz',mi(gl(.14,260,700,12)*ab(.14,14),sp(gl(.12,380,900,12)*ab(.12,16)*.7,.09)),.42)
w('bah',mi(gl(.4,180,90,5)*ab(.4,6),fi(ra(.35),500,'low')*ab(.35,9)*.8),.45)
w('knall',mi(gl(1.2,130,32,9)*ab(1.2,3.5),fi(ra(1.2),900,'low')*ab(1.2,4)*1.3,fi(ra(.12),2000,'high')*ab(.12,40)*.8),1)
w('greifer',mi(fi(ra(.05),[1500,6000],'band')*ab(.05,60),sp(gk(.14,520,28),.05),sp(fi(ra(.05),[1500,6000],'band')*ab(.05,60)*.7,.12)),.42)
w('rumpel',mi(gl(.5,95,45,10)*ab(.5,8),sp(gl(.4,85,40,10)*ab(.4,9),.13),fi(ra(.5),600,'low')*ab(.5,8)),.85)
w('raeuber',mi(gl(.5,330,220,4)*ab(.5,5),sp(gl(.5,311,196,4)*ab(.5,5),.16)),.5)
w('regen',fi(ra(1.3),[1500,7000],'band')*np.sin(np.pi*t(1.3)/1.3),.35)
w('sonne',mi(gk(1.1,523,3),sp(gk(1,659,3),.09),sp(gk(1,784,3),.18)),.4)
w('ausguck',mi(gk(.7,784,5),sp(gk(.7,784,5),.17)),.5)
w('halt',mi(fi(ra(.6),[2000,6000],'band')*ab(.6,6)*.7,gl(.3,120,60,8)*ab(.3,10)),.45)
w('pfiff',mi(*[g*np.sin(2*np.pi*f*t(.8)+3*np.sin(2*np.pi*6*t(.8)))*np.minimum(1,t(.8)*14)*np.minimum(1,(.8-t(.8))*7) for f,g in((587,1),(740,.8),(880,.6))],fi(ra(.8),3000,'high')*.12),.4)
w('muenze',mi(gk(.3,1318,14),sp(gk(.35,1760,13),.05)),.34)
w('medaille',mi(*[sp(gk(1.2,f,3.2),i*.11) for i,f in enumerate((523,659,784,1046))]),.55)
w('geplatzt',mi(*[sp(gk(.8,f,4),i*.17) for i,f in enumerate((392,349,294))]),.5)
def flaeche(n,akk,tempo,schnauf,l):
    s=len(akk)*tempo; N=int(R*s); x=np.zeros(N); tt=np.arange(N)/R
    for i,a in enumerate(akk):
        for f in a:
            f=round(f*s)/s; h=np.clip(1-np.abs(((tt-(i+.5)*tempo+s/2)%s)-s/2)/(tempo*.72),0,1)**1.3
            x+=h*(np.sin(2*np.pi*f*tt)+.35*np.sin(4*np.pi*f*tt)*np.sin(2*np.pi*round(.2*s)/s*tt)**2)
    r=np.random.default_rng(9); sk=[261.6,293.7,329.6,392,440,523.3,587.3]
    for k in range(int(s/ (tempo/4))):
        if r.random()<.55:
            q=gk(1.6,r.choice(sk)*(1 if r.random()<.7 else 2),3)*.42; a=int(k*tempo/4*R)
            for j in range(0,len(q),1): 
                pass
            idx=(a+np.arange(len(q)))%N; x[idx]+=q
    if schnauf:
        for k in range(int(s*2)):
            q=fi(r.uniform(-1,1,int(R*.16)),[200,1500],'band')*np.exp(-np.arange(int(R*.16))/R*22)*(1.5 if k%4==0 else .8); idx=(int(k*.5*R)+np.arange(len(q)))%N; x[idx]+=q
    w(n,x,l,False)
flaeche('musik_packen',[(130.8,196,329.6),(110,164.8,261.6),(87.3,174.6,261.6),(98,196,293.7)],4,False,.34)
flaeche('musik_fahrt',[(130.8,196,392),(146.8,220,349.2),(110,220,329.6),(98,196,293.7)],3,True,.42)
