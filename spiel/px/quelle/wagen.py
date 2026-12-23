"""Wagen je Ladegröße, Lok, Rad, Bäume. Aufruf: python3 wagen.py [namen]"""
import os,sys; os.makedirs('/tmp/px',exist_ok=True); exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'teile.py')).read())
nur=sys.argv[1].split(',') if len(sys.argv)>1 else None
def will(n): return nur is None or n in nur
RL,RR,RO,RU=1.0,1.0,2.25,1.0      # Rand um die Ladefläche in Feldern: links, rechts, oben, unten
def innen(b,h):
    n=b*3
    for i in range(n): box((i+.5)*b/n,.97+R.uniform(-.02,.02),h/2,b/n-.012,.06,h,'holzv',.012)
    box(b/2,1.05,h/2,b,.04,h,'loch',0)
    for z in range(1,h): box(b/2,.50,z-.0,b,.95,.055,'holz',.01); box(b/2,.02,z,b,.05,.085,'eisen',.012); [kug(x,-.02,z,.026,'messing',sub=2) for x in range(1,b)]
    for x in range(1,b): box(x,.90,h/2,.06,.06,h,'holzv',.008); box(x,.0,h/2,.030,.03,h,'rost',.004)
def wand(b,h):   # glatte Rückwand ohne Regale, für das feine Raster
    n=h*3
    for i in range(n): box(b/2,.97+R.uniform(-.02,.02),(i+.5)*h/n,b,.06,h/n-.012,'holz',.012)
    box(b/2,1.05,h/2,b,.04,h,'loch',0); [kug(x*b/3+(.12 if x==0 else -.12 if x==3 else 0),.93,(i+.5)*h/n,.018,'eisen',sub=2) for x in range(4) for i in range(n)]
def aussen(b,h):
    RD=(b/2+.55)**2/1.7+.40; ZM=h+1.12-RD; bogen=lambda x: ZM+math.sqrt(max(.1,RD*RD-(x-b/2)**2)); r=random.Random(b*10+h)
    for x in(-.13,b+.13):
        box(x,.45,h/2,.24,1.1,h+.3,'eisen',.02)
        for i in range(int(h*3)): kug(x,-.13,.17+i/3,.035,'messing' if i%3==1 else 'rost',sub=2)
    box(b/2,-.02,h+.09,b+.5,.12,.18,'eisen',.015); box(b/2,-.05,-.13,b+.9,.16,.25,'rost',.02); box(b/2,.45,-.16,b+.7,1.1,.2,'eisen',.02)
    for i in range(int((b+.8)*3)): kug(-.36+i/3,-.16,-.13,.032,'messing' if i%4==0 else 'eisen',sub=2)
    n=int(b*2.4)+3
    for i in range(n):
        x0=-.62+i*(b+1.24)/n; x1=x0+(b+1.24)/n; w=math.atan2(bogen(x1)-bogen(x0),x1-x0); m=(x0+x1)/2; zz=(bogen(x0)+bogen(x1))/2; l=math.hypot(x1-x0,bogen(x1)-bogen(x0))
        box(m,.40,zz+.03,l*1.04,1.4,.07,r.choice(('rost','eisen','rost','kupfer')),.01,(0,-w,0)); box(m,-.30,zz-.02,l*1.06,.07,.16,'eisen',.01,(0,-w,0)); kug(x0,-.36,bogen(x0)-.02,.036,'messing',sub=2)
    k=int((b+.5)*3)
    for i in range(k):
        x=-.25+(i+.5)*(b+.5)/k; z=bogen(x)-.06
        if z>h+.2: box(x,-.16,(z+h+.12)/2,(b+.5)/k-.012,.05,z-h-.12,'holzv',.01)
    s=min(b-.9,3.2); box(b/2,-.24,h+.50,s,.05,.36,'holz',.02)
    for z in(h+.31,h+.69): box(b/2,-.27,z,s+.06,.03,.035,'messing',.004)
    for x in(b/2-s/2-.0,b/2+s/2): box(x,-.27,h+.50,.05,.04,.42,'messing',.006)
    for i in range(7): box(b/2-s*.34+i*s*.68/6,-.275,h+.50,.05 if i%2 else .12,.02,.15 if i%2 else .05,'messing',0,(0,.5*(i%3-1),0))
    # Gepäck
    x=.1; zf=lambda x:bogen(x)+.06
    while x<b-1.0:
        t=r.randrange(4); q=r.uniform(.45,.75)
        if t==0: box(x+q/2,.35,zf(x+q/2)+.20,q,.6,.38,'holz',.02); box(x+q/2,.04,zf(x+q/2)+.20,q+.02,.04,.07,'eisen',.004); box(x+q/2,.04,zf(x+q/2)+.20,.07,.04,.4,'eisen',.004)
        elif t==1:
            for dx,dz in((-.16,.15),(.16,.15),(0,.42)): zyl(x+q/2+dx,.35,zf(x+q/2)+dz,.155,.8,'leder',(P/2,0,0),v=16); ring(x+q/2+dx,-.06,zf(x+q/2)+dz,.09,.018,'schnitt',(P/2,0,0))
        elif t==2: kug(x+q/2,.35,zf(x+q/2)+.20,.28,'seil',(1,1,.85)); zyl(x+q/2,.35,zf(x+q/2)+.46,.07,.12,'seil',r2=.12)
        else: zyl(x+q/2,.35,zf(x+q/2)+.24,.23,.46,'rinde',v=18); [ring(x+q/2,.35,zf(x+q/2)+a,.235,.02,'eisen') for a in(.12,.36)]
        x+=q+r.uniform(.05,.3)
    xs=b-.62; zyl(xs,.45,bogen(xs)+.42,.13,.95,'eisen'); zyl(xs,.45,bogen(xs)+.1,.21,.09,'rost'); zyl(xs,.45,bogen(xs)+.88,.20,.08,'rost'); zyl(xs,.45,bogen(xs)+1.0,.19,.13,'eisen',r2=.02)
    for i in range(4): box(-.42,-.05,.1+i*.45,.30,.05,.05,'eisen',.008)
    box(-.55,-.05,.75,.05,.05,1.75,'eisen',.01)
    rohr([(b+.2,-.12,h-.12),(b+.55,-.12,h-.1),(b+.72,-.12,h-.5),(b+.74,-.12,h-1.2)],.055,'kupfer')
def lok():
    zyl(1.55,.35,1.35,.88,2.3,'eisen',(0,P/2,0),v=48)
    for x in(.42,1.0,1.75,2.65): ring(x,.35,1.35,.885,.05,'messing' if x in(.42,2.65) else 'rost',(0,P/2,0))
    for x in(.42,2.65):
        for i in range(14): a=i*P/7; kug(x,.35+math.cos(a)*.9,1.35+math.sin(a)*.9,.035,'messing',sub=2)
    kug(2.68,.35,1.35,.84,'rost',(.36,1,1)); zyl(3.0,.35,1.35,.24,.12,'messing',(0,P/2,0))
    zyl(2.25,.35,2.55,.20,.85,'eisen'); zyl(2.25,.35,3.10,.22,.36,'rost',r2=.42); ring(2.25,.35,3.29,.41,.045,'messing')
    zyl(1.35,.35,2.28,.25,.26,'messing'); kug(1.35,.35,2.44,.25,'messing'); zyl(.72,.35,2.3,.07,.35,'kupfer'); kug(.72,.35,2.5,.09,'messing')
    zyl(.78,-.56,1.78,.24,.08,'messing',(P/2,0,0)); zyl(.78,-.61,1.78,.19,.03,'knochen',(P/2,0,0)); box(.82,-.64,1.83,.028,.01,.20,'rot',0,(0,.7,0))
    box(1.35,-.52,.88,1.0,.10,.52,'eisen',.03); box(1.35,-.575,.88,.82,.03,.36,'loch',0)
    for i in range(6): box(1.35-.35+i*.14,-.60,.88,.055,.04,.40,'rost',.004)
    box(1.55,.35,.30,3.3,1.2,.16,'rost',.02); box(1.55,-.27,.22,3.35,.06,.24,'eisen',.015); [kug(.05+i*.3,-.32,.22,.03,'messing',sub=2) for i in range(11)]
    for x in(.6,2.4): box(x,.35,.52,.22,.9,.36,'eisen',.02)
    zyl(2.98,.05,2.42,.24,.38,'messing',(0,P/2,0),r2=.31); ring(3.17,.05,2.42,.30,.035,'eisen',(0,P/2,0)); rohr([(2.5,.05,2.05),(2.75,.05,2.12),(2.9,.05,2.3)],.045,'eisen')
    rohr([(1.7,-.54,1.9),(2.1,-.56,1.7),(2.4,-.5,1.1),(2.5,-.42,.5)],.045,'kupfer')
    for i in range(7): box(3.15+.09*i,-.45+i*.2,-.18,.07,.07,1.0,'eisen',.01,(0,-.62,0))
    box(3.25,.2,.12,.10,1.4,.12,'rost',.01)
def rad(w):
    ring(.65,.1,.65,.56,.075,'eisen',(P/2,0,0)); ring(.65,.1,.65,.47,.05,'holz',(P/2,0,0)); zyl(.65,.0,.65,.15,.24,'rost',(P/2,0,0)); zyl(.65,-.14,.65,.08,.08,'messing',(P/2,0,0))
    for i in range(8): a=i*P/4-w; box(.65+math.cos(a)*.29,.1,.65+math.sin(a)*.29,.46,.07,.075,'holz',.008,(0,-a,0))
def laterne():
    rohr([(.25,.1,.95),(.25,.1,.80)],.022,'eisen'); zyl(.25,.1,.70,.17,.14,'eisen',r2=.04); kug(.25,.1,.44,.09,'lampe',(1,1,1.5),2); zyl(.25,.1,.20,.16,.09,'eisen')
    for i in range(4): a=i*P/2+.78; box(.25+math.cos(a)*.13,.1+math.sin(a)*.13,.45,.025,.025,.42,'eisen',0)
def kahl(h,saat,b=5):
    r=random.Random(saat); sp=[]
    def ast(p,d,l,w,t):
        q=p; pts=[tuple(p)]
        for i in range(5): d=(d+Vector((r.gauss(0,.20),r.gauss(0,.1),r.gauss(.03,.12)))).normalized(); q=q+d*l/5; pts.append(tuple(q))
        sp.append((pts,w))
        if t<5:
            for i in range(r.choice((2,2,3))): ast(Vector(pts[-1 if i==0 else r.randrange(2,5)]),(d+Vector((r.gauss(0,.65),r.gauss(0,.3),r.gauss(.08,.35)))).normalized(),l*r.uniform(.62,.84),w*.60,t+1)
    ast(Vector((b/2,0,-.1)),Vector((0,0,1)),h*.30,h*.036,0)
    c=bpy.data.curves.new('b','CURVE'); c.dimensions='3D'; c.bevel_depth=1; c.bevel_resolution=2
    for pts,w in sp:
        s=c.splines.new('POLY'); s.points.add(len(pts)-1)
        for i,(a,b_) in enumerate(zip(s.points,pts)): a.co=(*b_,1); a.radius=w*(1-i*.08)+.012
    o=bpy.data.objects.new('b',c); S.collection.objects.link(o); c.materials.append(M['rinde'])
    for i in range(5): a=r.uniform(0,6.28); rohr([(b/2,0,.35),(b/2+math.cos(a)*h*.05,math.sin(a)*.2,.1),(b/2+math.cos(a)*h*.11,math.sin(a)*.4,-.15)],h*.014,'rinde')
def tanne(h,saat,b=3):
    """Stamm, Astquirle, an jedem Ast hängende Zweige mit feinen Nadeln."""
    r=random.Random(saat); zyl(b/2,0,h/2-.1,h*.020,h,'rinde',r2=.01,v=10); n=int(9+h*2.2); sp=[]
    for i in range(n):
        t=i/n; z=h*(.13+.86*t); w=h*.21*(1-t)**.8+.05
        for k in range(12):
            a=k*P*2/12+r.uniform(-.25,.25); l=w*r.uniform(.7,1.15); o=Vector((b/2,0,z)); e=Vector((math.cos(a)*l,math.sin(a)*l,-h*.05*r.uniform(.7,1.6)*(1-t*.6))); pts=[o+e*u+Vector((0,0,-.10*l*u*u+.05*l*u**4)) for u in(0,.35,.7,1)]; sp.append((pts,.016))
            m=max(5,int(l*22))
            for j in range(m):
                u=.12+.88*j/m; q=o+e*u+Vector((0,0,-.10*l*u*u)); lae=(.24*(1-u)+.10)*r.uniform(.7,1.3)
                for s_ in(-1,1): d=Vector((math.cos(a+s_*r.uniform(.6,1.1)),math.sin(a+s_*r.uniform(.6,1.1)),r.uniform(-1.0,-.35))); sp.append(([q,q+d*lae*.55,q+d*lae],.011))
    c=bpy.data.curves.new('n','CURVE'); c.dimensions='3D'; c.bevel_depth=1; c.bevel_resolution=0
    for pts,w in sp:
        s=c.splines.new('POLY'); s.points.add(len(pts)-1)
        for i,(p_,q) in enumerate(zip(s.points,pts)): p_.co=(*q,1); p_.radius=w*(1-.6*i/(len(pts)-1))
    o=bpy.data.objects.new('n',c); S.collection.objects.link(o); c.materials.append(M['nadel'])
def felsen(saat):
    r=random.Random(saat); [fels(1+r.uniform(-.55,.55),r.uniform(-.2,.4),r.uniform(.0,.25),r.uniform(.25,.55),'stein',saat*9+i,.8,4) for i in range(4)]
def gras(saat):
    r=random.Random(saat)
    for i in range(34): x=.75+r.gauss(0,.26); w=r.gauss((x-.75)*.6,.18); h=r.uniform(.25,.85); rohr([(x,r.uniform(-.2,.2),-.05),(x+w*.3,0,h*.6),(x+w,0,h)],.016,'seil')
def zaun():
    for x in(.3,1.5,2.7): box(x,0,.42,.15,.12,.95,'rinde',.02,(0,R.uniform(-.1,.1),0))
    for z,w in((.35,.03),(.65,-.05)): box(1.5,-.06,z,3.0,.06,.12,'rinde',.02,(0,w,0))
def schild():
    box(.75,0,.7,.12,.12,1.6,'rinde',.02,(0,.05,0)); box(.75,-.1,1.25,1.2,.06,.42,'holz',.02,(0,-.06,0))
GR=[(4,3),(5,3),(5,4),(6,5),(5,5),(6,4),(4,5),(7,3)]
for b,h in GR:
    if will('w_%d_%d'%(b,h)): raeume(); R.seed(3); innen(b,h); rendere('wi_%d_%d'%(b,h),0,0,b,h,32); R.seed(3); aussen(b,h); rendere('w_%d_%d'%(b,h),-RL,-RU,b+RL+RR,h+RU+RO,32)
for b,h in((5,3),(5,4),(6,4),(6,5)):
    if will('wr_%d_%d'%(b,h)): raeume(); R.seed(3); wand(b,h); rendere('wr_%d_%d'%(b,h),0,0,b,h,32)
if will('lok'): raeume(); lok(); rendere('lok',-.25,-.75,4.25,4.25)
if will('rad'):
    for i in range(6): raeume(); rad(i*P/24); rendere('rad_%d'%i,0,0,1.3125,1.3125)
if will('laterne'): raeume(); laterne(); rendere('laterne',0,0,.5,1)
for i,h in enumerate((6,7.2,5,6.5)):
    if will('kahl'): raeume(); kahl(h,i*7+3,7); rendere('k_kahl_%d'%i,0,0,7,8,16,64)
for i,h in enumerate((7,5.5,8,4)):
    if will('tanne'): raeume(); tanne(h,i+2,4); rendere('k_tanne_%d'%i,0,0,4,8.5,16,64)
for i in range(3):
    if will('fels'): raeume(); felsen(i+1); rendere('k_fels_%d'%i,0,0,2,1,24,64); raeume(); gras(i+1); rendere('k_gras_%d'%i,0,0,1.5,1,24,64)
if will('zaun'): raeume(); zaun(); rendere('k_zaun',0,0,3,1,24,64); raeume(); schild(); rendere('k_schild',0,0,1.5,2,24,64)
