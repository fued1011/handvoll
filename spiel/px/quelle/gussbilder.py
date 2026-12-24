"""Gussstücke der Probe "Die Lücke ist die Form": jede Form einmal, aufrecht. Ein Feld = 96 Bildpunkte. Aufruf: python3 gussbilder.py -> ../n_*.png"""
import numpy as np
from tiere import Blatt
from sauber import male, sp, bogen
def griff(b,x,y0,y1,w=.26,f='braun'): b.form([(x-w/2,y0),(x+w/2,y0),(x+w/2,y1-.1),(x+w*.35,y1),(x-w*.35,y1),(x-w/2,y1-.1)],f,eckig=True); [b.zug([(x-w/2,y),(x+w/2,y-.05)],.05,.05,'braund',flach=True) for y in np.arange(y0+.18,y1-.12,.17)]
def klinge(b,x,y1,w,spitz=.45,y0=.05): b.form([(x,y0),(x+w/2,y0+spitz),(x+w/2,y1),(x-w/2,y1),(x-w/2,y0+spitz)],'stahl',eckig=True); b.form([(x-.035,y0+spitz),(x+.035,y0+spitz),(x+.035,y1-.08),(x-.035,y1-.08)],'grau',eckig=True,flach=True)
def messer(b): griff(b,.5,1.15,1.93,.30); b.form([(.30,.10),(.62,.35),(.72,.75),(.70,1.18),(.30,1.18)],'stahl',eckig=True); b.form([(.24,1.10),(.76,1.10),(.76,1.24),(.24,1.24)],'ocker',eckig=True)
def stich(b,h,w=.44): klinge(b,.5,h-.95,w); griff(b,.5,h-.90,h-.16,.24); b.form([(.08,h-1.04),(.92,h-1.04),(.92,h-.86),(.08,h-.86)],'ocker'); b.oval(.5,h-.13,.15,.11,'ocker')
def dolch(b): stich(b,3)
def schwert(b): stich(b,4,.48)
def speer(b): griff(b,.5,1.2,4.95,.17); b.form([(.5,.04),(.84,.72),(.62,1.28),(.38,1.28),(.16,.72)],'stahl',eckig=True); b.form([(.36,1.22),(.64,1.22),(.64,1.52),(.36,1.52)],'ocker',eckig=True); b.zug([(.5,1.5),(.78,1.85),(.70,2.2)],.13,.04,'rot')
def haken(b): b.zug([(.45,.12),(.42,1.0),(.62,1.55),(1.2,1.62),(1.62,1.30)],.42,.16,'stahl',.44); b.oval(.45,.24,.24,.20,'ocker'); b.oval(.45,.24,.09,.08,'ink',flach=True)
def barren(b): b.form([(.42,.42),(1.58,.42),(1.90,1.70),(.10,1.70)],'grau',eckig=True); b.form([(.42,.42),(1.58,.42),(1.42,.92),(.58,.92)],'stahl',eckig=True); b.form([(.62,1.12),(1.38,1.12),(1.44,1.48),(.56,1.48)],'ocker',eckig=True)
def axt(b): griff(b,.5,.06,2.95,.25); b.form([(.36,.18),(.95,.22),(1.62,.03),(1.93,.50),(1.62,.98),(.95,.76),(.36,.82)],'stahl'); b.form([(1.62,.03),(1.93,.50),(1.62,.98),(1.70,.50)],'creme'); b.form([(.28,.24),(.74,.24),(.74,.76),(.28,.76)],'ocker',eckig=True)
def hammer(b): griff(b,1.5,.75,1.95,.30); b.form([(.08,.12),(2.92,.12),(2.92,.88),(.08,.88)],'stahl',eckig=True); [b.form([(x,.06),(x+.30,.06),(x+.30,.94),(x,.94)],'ocker',eckig=True) for x in(.52,2.18)]; b.oval(1.5,.5,.20,.20,'rot')
def blitz(b): b.form([(1.15,.06),(2.95,.10),(1.95,.92),(2.30,1.0),(.05,1.92),(1.05,1.10),(.62,1.02)],'stahl',eckig=True); b.form([(1.45,.28),(2.40,.30),(1.42,1.02),(1.10,.90)],'ocker',eckig=True,flach=True)
def hufeisen(b): t=np.linspace(np.pi,2*np.pi,16); b.zug([(.42,1.92)]+[(1.5+np.cos(a)*1.08,1.28+np.sin(a)*.86) for a in t]+[(2.58,1.92)],.62,.62,'grau'); [b.oval(1.5+np.cos(a)*1.08,1.28+np.sin(a)*.86,.075,.075,'ink',flach=True) for a in np.linspace(np.pi*1.05,np.pi*1.95,6)]
def stern(b):
    p=[]
    for i in range(8): a=-np.pi/2+i*np.pi/4; r=1.44 if i%2==0 else .56; p.append((1.5+np.cos(a)*r,1.5+np.sin(a)*r))
    b.form(p,'stahl',eckig=True); b.oval(1.5,1.5,.46,.46,'ocker'); b.oval(1.5,1.5,.24,.24,'petrolh')
def sense(b): griff(b,.5,.30,2.95,.22); b.form([(.18,.20),(.9,.05),(1.9,.10),(2.95,.88),(1.9,.55),(.9,.62),(.20,.72)],'stahl'); b.form([(.24,.22),(.76,.22),(.76,.74),(.24,.74)],'ocker',eckig=True)
def schild(b): b.form([(1,.05),(1.92,.32),(1.88,1.6),(1.45,2.5),(1,2.95),(.55,2.5),(.12,1.6),(.08,.32)],'stahl'); b.form([(1,.32),(1.66,.52),(1.62,1.55),(1.3,2.25),(1,2.58),(.7,2.25),(.38,1.55),(.34,.52)],'rot'); b.form([(.88,.36),(1.12,.36),(1.12,2.5),(.88,2.5)],'ocker',eckig=True); b.form([(.36,1.05),(1.64,1.05),(1.63,1.29),(.37,1.29)],'ocker',eckig=True)
def ring(b): b.oval(1.5,1.5,1.42,1.42,'ocker'); [b.oval(1.5+np.cos(a)*.98,1.5+np.sin(a)*.98,.15,.15,f) for a,f in zip(np.arange(8)*np.pi/4,('rot','petrolh')*4)]
def tor(b): b.oval(1.5,1.5,1.44,1.44,'stahl'); b.oval(1.5,1.5,1.12,1.12,'braun'); [b.zug([(1.5+x,.45+abs(x)*.25),(1.5+x,2.55-abs(x)*.25)],.04,.04,'braund',flach=True) for x in(-.7,-.35,.35,.7)]; b.zug([(.5,1.5),(2.5,1.5)],.22,.22,'grau'); b.zug([(1.5,.5),(1.5,2.5)],.22,.22,'grau'); b.oval(1.5,1.5,.40,.40,'ocker')
def tiegel(b): b.form([(.10,.55),(1.90,.55),(1.72,1.35),(1.25,1.62),(1.12,1.95),(.88,1.95),(.75,1.62),(.28,1.35)],'graud',eckig=True); b.oval(1,.55,.92,.26,'grau'); b.oval(1,.55,.74,.17,'orange',flach=True); b.oval(.9,.52,.40,.08,'gelb',flach=True); b.form([(.06,.78),(1.94,.78),(1.90,.96),(.10,.96)],'ocker',eckig=True)
def stein(b): b.form([(.5,.06),(.90,.30),(.90,.68),(.5,.95),(.10,.68),(.10,.30)],'rot',eckig=True); b.form([(.5,.24),(.70,.38),(.70,.62),(.5,.76),(.30,.62),(.30,.38)],'rosa',eckig=True)
M=dict(messer=(1,2),dolch=(1,3),schwert=(1,4),speer=(1,5),haken=(2,2),barren=(2,2),axt=(2,3),hammer=(3,2),blitz=(3,2),hufeisen=(3,2),stern=(3,3),sense=(3,3),schild=(2,3),ring=(3,3),tor=(3,3),tiegel=(2,2),stein=(1,1))
if __name__=='__main__':
    ims=[]
    for n,(w,h) in M.items(): b=Blatt(w,h); globals()[n](b); F=b.fertig(); y,x=np.mgrid[0:h*96,0:w*96]/96.; F[np.hypot(x-1.5,y-1.5)<.60 if n=='ring' else np.zeros(x.shape,bool)]=0; d=male(F,1.5,1.05,saat=len(n)*7+w); sp('n_'+n,d); ims.append(d)
    bogen(ims,'/tmp/guss.png',mass=(1100,1500))
