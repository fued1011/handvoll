#!/usr/bin/env python3
"""Alle Klänge aus nachgebauten Instrumenten: gezupfte Saiten (Karplus-Strong), Drehleier, Rahmentrommel, Holz, Metall, Münzen.
Aufruf: python3 erzeuge.py [nur-musik|nur-klang]"""
import wave, sys, os, subprocess, numpy as np
from scipy.signal import butter, sosfilt, lfilter, fftconvolve
R=44100; rng=np.random.default_rng(11)
t=lambda s: np.arange(int(R*s))/R
ra=lambda s: rng.uniform(-1,1,int(R*s))
ab=lambda s,k: np.exp(-t(s)*k)
def fi(x,f,k,o=2): return sosfilt(butter(o,np.array(f)/(R/2),k,output='sos'),x)
def mi(*p): n=max(map(len,p)); return sum(np.pad(q,(0,n-len(q))) for q in p)
def sp(x,s): return np.pad(x,(int(R*s),0))
def raum(x,s=.5,nass=.18,hell=3500):
    """Kurzer Holzraum, damit nichts trocken im Ohr klebt."""
    r=np.random.default_rng(5); h=fi(r.normal(size=int(R*s)),hell,'low')*np.exp(-np.arange(int(R*s))/R*7/s); h/=np.sqrt((h**2).sum()); return mi(x,fftconvolve(x,h)*nass)
def w(n,x,l=.7,rand=True):
    x=np.array(x,float)
    if x.ndim==1 and rand: m=min(80,len(x)//4); e=min(1500,len(x)//4); x[:m]*=np.linspace(0,1,m); x[-e:]*=np.linspace(1,0,e)
    x=x/np.abs(x).max()*l
    with wave.open(n+'.wav','wb') as f: f.setnchannels(1 if x.ndim==1 else 2); f.setsampwidth(2); f.setframerate(R); f.writeframes((x*32767).astype('<i2').tobytes())
# --- Instrumente ---
def saite(f,s,hell=.5,daempf=.996,anschlag=.18):
    """Karplus-Strong über Filterrückführung: klingt nach Darmsaite."""
    n=int(R*s); P=R/f; N=int(P-.5); fr=P-.5-N; x=np.zeros(n); q=rng.uniform(-1,1,N); q=lfilter([1-hell],[1,-hell],q); k=max(1,int(N*anschlag)); q=q-np.roll(q,k); x[:N]=q/np.abs(q).max()
    c=(1-fr)/(1+fr); g=daempf**(110/f*.6+.4)       # y[i]=x[i]+g*mittel(allpass(y[i-N]))
    a=np.zeros(N+3); a[0]=1; a[1]=c; a[N]-=g*.5*c; a[N+1]-=g*.5*(1+c); a[N+2]-=g*.5
    return lfilter([1,c],a,x)*np.minimum(1,(s-t(s)[:n])*12)
def laute(f,s=1.6,l=1.): return fi(mi(saite(f,s,.45),saite(f*1.003,s,.55)*.6),[70,6500],'band',1)*l
def bass(f,s=1.8): return fi(mi(saite(f,s,.75,.997,.3),np.sin(2*np.pi*f*t(s))*ab(s,3)*.5),900,'low')
def leier(f,s,l=1.):
    """Drehleier: geriebene Saite, schnarrend, mit leisem Kurbelschwung."""
    tt=t(s); v=1+.0025*np.sin(2*np.pi*5.1*tt); ph=2*np.pi*np.cumsum(f*v)/R; x=sum(np.sin(ph*k+k*k)/k**1.05 for k in range(1,18) if f*k<9000); x+=fi(ra(s),[1500,5000],'band')[:len(x)]*.12; x=fi(x,[250,3400],'band',1)*(1+.16*np.sin(2*np.pi*2.6*tt)); return x*np.minimum(1,tt*14)*np.minimum(1,(s-tt)*9)*l
def trommel(tief=True):
    s=.55 if tief else .22; f0=82 if tief else 210; f=f0*(1+.5*np.exp(-t(s)*40)); x=np.sin(2*np.pi*np.cumsum(f)/R)*ab(s,9 if tief else 24); x+=np.sin(2*np.pi*np.cumsum(f*1.59)/R)*ab(s,18)*.4; return mi(x,fi(ra(.05),[400,3800] if tief else [900,6000],'band')*ab(.05,90)*(.5 if tief else .9))
def schelle(s=.16): return fi(ra(s),6500,'high')*ab(s,30)*.5
def holz(f,k=45,s=.14): return sum(g*np.sin(2*np.pi*f*q*t(s)+i)*ab(s,k*(1+i*.5)) for i,(q,g) in enumerate(((1,1),(2.76,.5),(5.4,.25))))+fi(ra(s),[f,min(9000,f*8)],'band')*ab(s,k*3)*.5
def metall(f,s=.9,k=5,v=((1,1),(1.52,.6),(2.76,.55),(3.9,.3),(5.4,.35),(6.8,.18),(8.9,.12))): return sum(g*np.sin(2*np.pi*f*q*t(s)+i*1.7)*ab(s,k*(1+i*.45)) for i,(q,g) in enumerate(v) if f*q<16000)
def muenze(f,s=.28): return mi(metall(f,s,16,((1,1),(1.34,.8),(2.2,.5),(3.1,.4))),fi(ra(.006),5000,'high')*.6)
def klaenge():
    w('nimm',raum(mi(holz(520,60)*.7,fi(ra(.05),[1200,5000],'band')*ab(.05,70)*.5),.2,.1),.38)
    w('lege',raum(mi(holz(165,28,.2),holz(310,50)*.5,fi(ra(.05),900,'low')*ab(.05,60)*.6),.25,.14),.62)
    w('dreh',mi(holz(700,80,.07),sp(holz(880,90,.07),.045)),.3)
    w('nein',raum(mi(holz(130,26,.2),sp(holz(105,24,.22),.1)),.3,.15),.5)
    w('klick',raum(holz(640,55,.1),.2,.12),.36)
    w('tick',mi(laute(659,.35)*ab(.35,9),holz(1300,120,.03)*.3),.36)
    z=fi(ra(.9),[1800,9000],'band')*(1-np.exp(-t(.9)*50))*ab(.9,4.2)*(1+.4*fi(ra(.9),30,'low')/.02*.1); w('zisch',raum(mi(z,*[sp(np.sin(2*np.pi*np.cumsum(260+rng.uniform(100,500)*t(.07)/.07)/R)*ab(.07,40)*.35,rng.uniform(.05,.6)) for _ in range(9)]),.4,.2),.5)
    kn=np.zeros(int(R*.55))
    for i in range(26): a=rng.integers(0,int(R*.45)); q=fi(ra(.02),[1200,8000],'band')*ab(.02,260)*rng.uniform(.2,1); kn[a:a+len(q)]+=q
    w('knister',kn,.45); w('glut',raum(mi(fi(ra(.55),[120,900],'band')*np.sin(np.pi*np.minimum(1,t(.55)*3.2)/1.02)*ab(.55,5),kn*.5,metall(330,.5,9)*.12),.4,.2),.55)
    w('stahl',raum(mi(metall(870,1.1,6),sp(metall(880,.9,8)*.55,.17),fi(ra(.02),3000,'high')*ab(.02,200)*.8,holz(200,40)*.6),.7,.25,6000),.55)
    w('schmelz',raum(mi(laute(784,.5),sp(laute(587,.6),.1)),.4,.2),.4)
    w('puff',raum(fi(ra(.45),650,'low')*np.sin(np.pi*t(.45)/.45)**2,.3,.2),.4)
    w('lecker',raum(mi(*[sp(laute(f,.9),i*.075) for i,f in enumerate((392,523.3,659.3,784))]),.6,.25),.55)
    w('pilz',raum(mi(np.sin(2*np.pi*np.cumsum(240+420*t(.09)/.09)/R)*ab(.09,22),sp(holz(700,70,.08)*.3,.05)),.2,.14),.42)
    w('bah',raum(mi(*[leier(f,.45)*ab(.45,4) for f in(110,116.5)],trommel()*.8),.4,.2),.5)
    w('greifer',mi(holz(420,60,.08),sp(metall(1500,.12,40)*.4,.05),sp(holz(300,50,.1),.12)),.42)
    w('rumpel',raum(mi(trommel(),sp(trommel()*.8,.13),sp(holz(140,20,.25),.22),fi(ra(.6),400,'low')*ab(.6,7)*.7),.5,.2),.85)
    w('raeuber',raum(mi(leier(146.8,.9)*.7,leier(155.6,.9)*.7,trommel(),sp(trommel(),.28)),.6,.25),.55)
    w('halt',raum(mi(fi(ra(.7),[1600,5200],'band')*ab(.7,6)*.35,metall(523,1.4,3.2),sp(metall(523,1.2,3.4)*.8,.34),holz(120,18,.3)*.7),.7,.25),.5)
    s=1.1; tt=t(s); hk=np.minimum(1,tt*10)*np.minimum(1,(s-tt)*5); w('pfiff',raum(mi(sum(g*np.sin(2*np.pi*np.cumsum(f*(1-.03*np.exp(-tt*9)))/R+2*np.sin(2*np.pi*5.5*tt)*.25)*hk for f,g in((466,1),(587,.8),(698,.7),(932,.25))),fi(ra(s),[900,5000],'band')*hk*.35),.8,.3),.42)
    w('muenze',mi(muenze(2093),sp(muenze(2637)*.8,.045)),.36)
    w('medaille',raum(mi(*[sp(laute(f,1.8),i*.09) for i,f in enumerate((293.7,370,440,587.3,740,880))],sp(mi(*[leier(f,1.0)*.16 for f in(293.7,440,587.3)]),.3),trommel(),sp(trommel(),.18),sp(schelle(.3),.36)),1.,.3),.62)
    w('geplatzt',raum(mi(*[sp(laute(f,1.5),i*.2) for i,f in enumerate((349.2,293.7,277.2,220))],sp(trommel(),.6)),.9,.3),.55)
    for n,f in(('stunde',196),('sonne',392),('ausguck',587)): w(n,raum(laute(f,.9),.5,.2),.4)
    w('knall',mi(trommel(),fi(ra(1.),900,'low')*ab(1.,5)),.9); w('regen',fi(ra(1.3),[1500,7000],'band')*np.sin(np.pi*t(1.3)/1.3),.3)
# --- Musik: d-dorisch. Erst ein Reiselied im 6/8, dann ein ruhiges Stück für den Laden. ---
N=dict(zip('C Cis D Es E F Fis G Gis A B H'.split(),range(12)))
def hz(n): i=-1 if n[-1].isdigit() else None; return 440*2**((N[n[:-1]]+12*(int(n[-1])+1)-69)/12)
class Spur:
    def __init__(s,laenge): s.n=int(R*laenge); s.x=np.zeros((s.n,2))
    def an(s,x,wann,l=1.,pan=0.):
        i=(int(wann*R)+np.arange(len(x)))%s.n; np.add.at(s.x,(i,0),x*l*np.sqrt(.5*(1-pan))); np.add.at(s.x,(i,1),x*l*np.sqrt(.5*(1+pan)))     # was über das Ende klingt, beginnt vorn: die Schleife hat keine Naht
def hall(x,s=1.5,nass=.22):
    r=np.random.default_rng(8); o=x.copy()
    for c in(0,1): h=fi(r.normal(size=int(R*s)),3000,'low')*np.exp(-np.arange(int(R*s))/R*5/s); h/=np.sqrt((h**2).sum()); H=np.fft.rfft(np.pad(h,(0,len(x)-len(h)))); o[:,c]+=np.fft.irfft(np.fft.rfft(x[:,c])*H,len(x))*nass
    return o
def lied(n,schlag,takte,melodie,gegen,akk,puls,laut,trom,leier_l,saat):
    """schlag = Sekunden je Achtel, puls = Achtel je Takt, melodie = Liste je Takt [(Achtel, Ton, Länge)]"""
    g=np.random.default_rng(saat); D=schlag*puls*takte; S=Spur(D); T=schlag*puls
    for k in range(takte):
        a=akk[k%len(akk)]; o=k*T; teil=k//8
        S.an(bass(hz(a[0]),2.2),o,.55,-.05)
        if puls==6: S.an(bass(hz(a[1]),1.2),o+3*schlag,.36,-.05)
        muster=[0,2,3,1,2,3] if puls==6 else [0,1,2,3,1,2,3,2]
        for i in range(puls): S.an(laute(hz(a[1+muster[i%len(muster)]%4]),1.3),o+i*schlag+g.normal(0,.006),(.20 if i%3 else .27)*g.uniform(.8,1.1),-.45)
        for i,ton,l in (melodie[k%len(melodie)] if teil!=0 or puls!=8 or k%8>=0 else []):
            if teil in laut['lau']: S.an(laute(hz(ton),1.9),o+i*schlag+g.normal(0,.005),.46*g.uniform(.9,1.05),.30)
            if teil in laut['lei']: S.an(leier(hz(ton),l*schlag*.96),o+i*schlag,leier_l,.15)
        if teil in laut['geg']:
            for i,ton,l in gegen[k%len(gegen)]: S.an(laute(hz(ton),1.6),o+i*schlag+g.normal(0,.006),.30,.6)
        if teil in laut['bor']: S.an(mi(leier(hz('D3'),T+.12),leier(hz('A3'),T+.12)*.7),o-.05,leier_l*.42,-.2)
        if teil in laut['tro']:
            for i,art_,l in trom: S.an(trommel(art_=='t') if art_!='s' else schelle(),o+i*schlag+g.normal(0,.004),l*g.uniform(.85,1.1),.05 if art_=='t' else .4)
    x=hall(S.x); x=np.tanh(x/np.percentile(np.abs(x),99.7)*.8); w(n,x,.72); subprocess.run(['ffmpeg','-v','error','-y','-i',n+'.wav','-c:a','libvorbis','-q:a','5',n+'.ogg'],check=True); os.remove(n+'.wav')
def musik():
    A=['D2 D4 F4 A4','D2 D4 F4 A4','C2 C4 E4 G4','C2 C4 E4 G4','B1 B3 D4 F4','C2 C4 E4 G4','D2 D4 F4 A4','A1 A3 Cis4 E4']; A=[a.split() for a in A]; A=[[a[0],a[1],a[1],a[2],a[3]] for a in A]
    m1=[[(0,'D5',2),(2,'E5',1),(3,'F5',2),(5,'E5',1)],[(0,'D5',2),(2,'A4',1),(3,'D5',3)],[(0,'E5',2),(2,'F5',1),(3,'G5',2),(5,'F5',1)],[(0,'E5',2),(2,'C5',1),(3,'E5',3)],[(0,'F5',2),(2,'E5',1),(3,'D5',2),(5,'F5',1)],[(0,'E5',2),(2,'D5',1),(3,'C5',2),(5,'E5',1)],[(0,'D5',1),(1,'E5',1),(2,'F5',1),(3,'A5',3)],[(0,'G5',1),(1,'F5',1),(2,'E5',1),(3,'Cis5',3)]]
    m2=[[(0,'A5',3),(3,'G5',2),(5,'F5',1)],[(0,'A5',2),(2,'G5',1),(3,'F5',2),(5,'D5',1)],[(0,'G5',3),(3,'F5',2),(5,'E5',1)],[(0,'G5',2),(2,'E5',1),(3,'C5',3)],[(0,'F5',2),(2,'G5',1),(3,'F5',1),(4,'E5',1),(5,'D5',1)],[(0,'E5',2),(2,'F5',1),(3,'E5',1),(4,'D5',1),(5,'C5',1)],[(0,'D5',2),(2,'C5',1),(3,'H4',2),(5,'C5',1)],[(0,'D5',5)]]
    g=[[(1,'A4',1),(4,'F4',1)],[(1,'F4',1),(4,'A4',1)],[(1,'G4',1),(4,'E4',1)],[(1,'E4',1),(4,'G4',1)]]
    lied('musik_fahrt',.205,40,m1+m1+m2+m1+m2,g,A,6,dict(lau={0,1,2,3,4},lei={1,2,4},geg={2,3,4},bor={1,2,4},tro={1,2,3,4}),[(0,'t',.62),(2,'h',.18),(3,'h',.34),(5,'h',.2),(1,'s',.05),(4,'s',.06)],.075,3)
    B=['D2 A3 D4 F4','D2 A3 D4 F4','F2 A3 C4 F4','C2 G3 C4 E4','G2 B3 D4 G4','D2 A3 D4 F4','B1 F3 B3 D4','A1 A3 Cis4 E4']; B=[b.split() for b in B]; B=[[b[0],b[1],b[1],b[2],b[3]] for b in B]
    n1=[[(0,'F5',3),(3,'E5',1),(4,'D5',4)],[(2,'A4',2),(4,'D5',2),(6,'E5',2)],[(0,'F5',3),(3,'G5',1),(4,'A5',4)],[(0,'G5',4),(4,'E5',4)],[(0,'D5',3),(3,'E5',1),(4,'F5',2),(6,'G5',2)],[(0,'A5',2),(2,'F5',2),(4,'D5',4)],[(0,'F5',2),(2,'E5',2),(4,'D5',2),(6,'C5',2)],[(0,'Cis5',6)]]
    n2=[[(0,'A5',2),(2,'A5',2),(4,'G5',2),(6,'F5',2)],[(0,'E5',2),(2,'F5',2),(4,'D5',4)],[(0,'C5',2),(2,'F5',2),(4,'A5',2),(6,'G5',2)],[(0,'E5',6)],[(0,'G5',2),(2,'F5',2),(4,'E5',2),(6,'D5',2)],[(0,'F5',2),(2,'E5',2),(4,'D5',2),(6,'A4',2)],[(0,'B4',3),(3,'C5',1),(4,'D5',2),(6,'E5',2)],[(0,'D5',2),(2,'Cis5',2),(4,'D5',4)]]
    lied('musik_packen',.29,32,n1+n1+n2+n1,[[(1,'D4',1),(5,'A4',1)],[(3,'F4',1),(7,'A4',1)]],B,8,dict(lau={0,1,2,3},lei={2},geg={1,3},bor={2},tro={1,2,3}),[(0,'t',.34),(4,'h',.14),(6,'h',.1)],.05,4)
if __name__=='__main__':
    if 'nur-musik' not in sys.argv: klaenge()
    if 'nur-klang' not in sys.argv: musik()
