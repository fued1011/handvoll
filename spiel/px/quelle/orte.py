"""Gebäude für die Orte und der Räuber. Aufruf: python3 orte.py"""
import os,sys; os.makedirs('/tmp/px',exist_ok=True); exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'teile.py')).read())
nur=sys.argv[1].split(',') if len(sys.argv)>1 else None
def fenster(x,z,b=.36,h=.5,y=-.03): box(x,y,z,b+.12,.08,h+.12,'holzv',.01); box(x,y-.04,z,b,.05,h,'fenster',0); box(x,y-.08,z,.05,.03,h,'holzv',0); box(x,y-.08,z,b,.03,.05,'holzv',0)
def tuer(x,b=.62,h=1.15): box(x,-.03,h/2,b+.14,.08,h+.1,'mauer',.01); box(x,-.08,h/2,b,.05,h,'holz',.01); box(x,-.12,h*.75,b,.03,.06,'eisen',0); box(x,-.12,h*.3,b,.03,.06,'eisen',0); kug(x+b*.33,-.14,h*.5,.04,'messing',sub=2)
def giebel(x,z,b,h,m='dach'):   # Dach mit Schindelreihen, von vorn als Trapez
    n=max(3,int(h/.20))
    for i in range(n): t=i/n; w=b*(1-t*.55); k=max(3,int(w/.26)); [box(x-w/2+(j+.5)*w/k,-.12+t*.5,z+h*(t+.5/n),w/k*.96,.10,h/n*1.35,m,.012,(-.25,R.uniform(-.03,.03),0)) for j in range(k)]
    box(x,.42,z+h+.03,b*.47,.14,.10,'holzv',.015)
def fach(x0,b,z0,h):
    box(x0+b/2,.4,z0+h/2,b,.8,h,'putz',.01)
    for x in(x0+.05,x0+b-.05,x0+b*.5): box(x,-.02,z0+h/2,.12,.08,h,'holzv',.01)
    for z in(z0+.06,z0+h-.06): box(x0+b/2,-.02,z,b,.08,.12,'holzv',.01)
def schlot(x,z,h=.9): box(x,.4,z+h/2,.34,.34,h,'ziegel',.02); box(x,.4,z+h,.42,.42,.08,'mauer',.01)
def zinnen(x0,b,z): [box(x0+.16+i*.42,.1,z+.14,.24,.3,.30,'mauer',.02) for i in range(int(b/.42))]
def mauer(x0,b,z0,h):
    for j in range(int(h/.26)):
        x=x0-(.2 if j%2 else 0)
        while x<x0+b:
            w=R.uniform(.34,.52); a,e=max(x,x0),min(x+w,x0+b)
            if e-a>.05: box((a+e)/2,.3+R.uniform(-.02,.02),z0+.13+j*.26,e-a-.02,.6,.24,'mauer',.02)
            x+=w
    box(x0+b/2,.5,z0+h/2,b-.04,.6,h,'mauer',0)
B={}
def haus(): fach(.3,3.4,0,1.55); giebel(2,1.5,4.0,1.35); schlot(3.0,2.2,1.0); tuer(1.1); fenster(2.15,.85); fenster(3.05,.85); box(3.5,-.3,.25,.5,.4,.5,'holz',.02); zyl(.5,-.3,.3,.22,.6,'rinde',v=16)
def gasthaus(): fach(.2,4.4,0,1.5); fach(.05,4.7,1.5,1.25); giebel(2.4,2.7,5.2,1.3); schlot(3.9,3.4,1.0); tuer(2.35,.7,1.2); [fenster(x,.85) for x in(.8,1.5,3.3,4.0)]; [fenster(x,2.12,.32,.46) for x in(.7,1.55,3.2,4.05)]; box(2.4,-.35,1.95,.9,.06,.5,'holz',.02); kug(2.4,-.42,1.95,.14,'messing',(1,.4,1.1),2); box(2.4,-.2,2.3,.06,.3,.06,'eisen',0)
def schmiede(): mauer(.2,3.6,0,1.7); giebel(2,1.65,4.2,1.1,'mauer'); box(1.2,-.02,.72,1.5,.10,1.4,'loch',0); box(1.2,-.05,.45,.9,.05,.5,'glutk',0); box(1.2,-.08,1.45,1.8,.12,.16,'holzv',.02); schlot(1.2,2.2,1.5); fenster(2.9,.95); box(2.5,-.45,.35,.30,.3,.40,'rinde',.02); box(2.5,-.45,.62,.62,.22,.16,'eisen',.02)
def burg(): mauer(1.0,3.2,0,2.2); zinnen(1.0,3.2,2.15); mauer(.1,1.15,0,3.5); zinnen(.02,1.3,3.45); mauer(3.95,1.15,0,3.0); zinnen(3.88,1.3,2.95); box(2.6,-.05,.75,1.15,.1,1.5,'loch',0); [box(2.6-.48+i*.19,-.12,.8,.06,.05,1.5,'eisen',0) for i in range(6)]; zyl(2.6,-.02,1.5,.62,.12,'mauer',(P/2,0,0)); [box(x,-.03,z,.13,.06,.42,'fenster',0) for x,z in((.67,2.5),(.67,1.4),(4.52,2.1),(1.7,1.7),(3.5,1.7))]; box(.67,.2,4.3,.05,.05,1.2,'holzv',0); box(1.0,.2,4.6,.62,.03,.42,'rot',.01)
def mine():
    for i,(x,z,r_) in enumerate(((.6,.5,1.0),(1.7,1.4,1.3),(3.2,1.2,1.35),(4.3,.4,1.0),(2.4,2.2,1.0),(1.0,1.5,.8),(3.7,2.0,.7))): fels(x,1.0,z,r_,'stein',i+5,.95,4)
    box(2.4,-.25,.8,1.3,.2,1.6,'loch',0)
    for x in(1.7,3.1): box(x,-.42,.85,.20,.2,1.7,'rinde',.03)
    box(2.4,-.42,1.75,1.8,.24,.22,'rinde',.03); laternen(2.4,1.4); [box(2.4+i*.3,-.9,.02,.10,.7,.06,'rinde',0) for i in(-3,-2,-1,0,1,2,3)]; box(3.75,-.6,.42,.8,.5,.5,'rost',.03); [zyl(x,-.88,.14,.14,.06,'eisen',(P/2,0,0)) for x in(3.5,4.0)]; [fels(3.75+R.uniform(-.28,.28),-.6,.72,.13,'ader',i,1,2) for i in range(6)]
def laternen(x,z): kug(x,-.55,z,.09,'lampe',(1,1,1.4),2); zyl(x,-.55,z+.17,.12,.08,'eisen',r2=.03)
def muehle(): mauer(1.1,1.9,0,1.0); zyl(2.05,.5,1.9,.92,2.1,'putz',r2=.66,v=24); zyl(2.05,.5,3.25,.82,.7,'dach',r2=.05,v=24); tuer(2.05,.55,1.0); fenster(2.05,2.1,.3,.42,-.32); zyl(2.05,-.45,2.95,.10,.5,'eisen',(P/2,0,0)); \
    [ (box(2.05+math.cos(a)*.95,-.72,2.95+math.sin(a)*.95,1.9,.05,.07,'holzv',0,(0,-a,0)),[box(2.05+math.cos(a)*d_-math.sin(a)*.17,-.72,2.95+math.sin(a)*d_+math.cos(a)*.17,.05,.04,.36,'schnitt',0,(0,-a,0)) for d_ in(.5,.75,1.0,1.25,1.5,1.75)],[box(2.05+math.cos(a)*1.15-math.sin(a)*q,-.72,2.95+math.sin(a)*1.15+math.cos(a)*q,1.4,.03,.035,'schnitt',0,(0,-a,0)) for q in(.17,.34)]) for a in(.5,.5+P/2,.5+P,.5+1.5*P)]
def kapelle(): mauer(.9,2.6,0,1.7); giebel(2.2,1.65,3.0,1.3,'mauer'); mauer(.1,1.1,0,2.7); zyl(.65,.4,3.3,.80,1.3,'dach',r2=.02,v=4,rot=(0,0,P/4)); box(.65,-.02,2.2,.42,.1,.55,'loch',0); kug(.65,-.08,2.12,.17,'messing',(1,1,1.1),2); tuer(.65,.5,1.0); [box(x,-.03,.95,.26,.06,.85,'fenster',0) for x in(1.6,2.25,2.9)]; box(.65,.4,4.15,.05,.05,.5,'messing',0); box(.65,.4,4.2,.26,.05,.05,'messing',0)
def turm():
    zyl(1.4,.5,1.8,.95,3.6,'mauer',r2=.68,v=20); zyl(1.4,.5,3.7,.95,.16,'mauer',v=20); zyl(1.4,.5,4.1,.52,.7,'glutk',v=12); [box(1.4+math.cos(a)*.6,.5+math.sin(a)*.6,4.1,.08,.08,.75,'eisen',0) for a in[i*P/4 for i in range(8)]]; zyl(1.4,.5,4.7,.85,.55,'dach',r2=.03,v=20); tuer(1.4,.55,1.05); box(1.4,-.34,2.3,.2,.1,.45,'fenster',0); box(1.4,-.22,3.1,.18,.1,.38,'fenster',0)
def raeuber():
    zyl(.72,.4,.62,.42,1.25,'tuch',r2=.24,v=14); kug(.74,.38,1.42,.30,'tuch',(1,1,1.05),4); kug(.84,.17,1.38,.19,'loch',(1,.6,1),3); [kug(x,.03,1.42,.032,'lampe',sub=2) for x in(.80,.93)]; zyl(.74,.4,1.70,.17,.30,'tuch',(0,-.7,0),r2=.02,v=12); box(.84,.1,1.22,.34,.12,.12,'rot',.03)
    rohr([(.85,.15,1.05),(1.15,.05,1.0),(1.42,.05,1.12)],.10,'tuch'); kug(1.52,.05,1.15,.10,'haut',sub=2); [rohr([(1.55,.05,1.15+q),(1.66,.05,1.17+q*1.5),(1.70,.05,1.12+q*1.4)],.026,'haut') for q in(-.05,0,.05)]
    for x in(.52,.92): zyl(x,.35,.05,.12,.2,'leder',v=12)
for n,f,b,h in(('haus',haus,4,4),('gasthaus',gasthaus,5,5),('schmiede',schmiede,4,4.5),('burg',burg,5.25,5),('mine',mine,5,3.5),('muehle',muehle,4,5.5),('kapelle',kapelle,3.75,4.75),('turm',turm,2.75,5.25),('raeuber',raeuber,1.875,2)):
    if nur and n not in nur: continue
    raeume(); R.seed(5); f(); rendere(('o_' if n!='raeuber' else '')+n,0,0,b,h,20,64,nrm=n!='raeuber')
