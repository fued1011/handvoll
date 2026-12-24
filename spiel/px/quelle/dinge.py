"""Waren und Geräte des fahrenden Ladens, jedes in seinem Umriss aus kleinen Feldern. Eine Einheit = ein Feld = 96 Bildpunkte.
Aufruf: python3 dinge.py [name,name]  -> /tmp/px/i_*.png, danach packen_dinge.py"""
import os,sys
hier=os.path.dirname(os.path.abspath(__file__)); wahl=sys.argv[1].split(',') if len(sys.argv)>1 else None; sys.argv=sys.argv[:1]
NUR_MODELLE=True; exec(open(os.path.join(hier,'waren.py')).read())
ALT=Z; I={}; schere=scheren
M.update(teig=mat('teig',(.72,.40,.15),.7,0,6,.5,.6,(.42,.19,.06)),krume=mat('krume',(.90,.72,.42),.9,0,9,.4,.5,(.75,.52,.25)),sack=mat('sack',(.66,.55,.38),.95,0,26,.5,.5,(.46,.36,.23)),mehlw=mat('mehlw',(.95,.91,.82),.95,0,8,.4,.4,(.82,.76,.66)),
 blatt=mat('blatt',(.22,.52,.16),.55,0,4,.4,.6,(.07,.24,.07)),bluete=mat('bluete',(.95,.80,.88),.6,0,5,.2,.5,(.80,.45,.62)),haut=mat('haut',(.50,.27,.13),.55,0,7,.5,.6,(.28,.13,.06)),honigm=mat('honigm',(1,.55,.05),.10,0,3,.1,.5,(.85,.33,.02),glut=((.45,.13,0),(.9,.38,.02),.6)),
 stroh=mat('stroh',(.78,.55,.20),.9,0,14,.7,.5,(.48,.30,.09)),bier=mat('bier',(.85,.50,.10),.2,0,4,.1,.5,(.65,.30,.05)),schaum=mat('schaum',(.97,.93,.82),.8,0,9,.4,.4,(.85,.78,.62)),brueh=mat('brueh',(.80,.42,.12),.15,0,4,.2,.5,(.60,.25,.06)),rot=mat('rot',(.52,.07,.05),.5,0,5,.3,.5,(.28,.03,.03)),
 rune=mat('rune',(.3,.6,1),.3,0,3,0,.5,glut=((.15,.45,1),(.5,.85,1),4)),zauber=mat('zauber',(.5,.2,.9),.1,0,3,.1,.5,glut=((.28,.06,.75),(.62,.28,1),1.5)),moos=mat('moos',(.20,.30,.10),.95,0,8,.8,.5,(.08,.14,.05)),tafelm=mat('tafelm',(.40,.23,.12),.8,0,5,.4,.5,(.24,.125,.06),streck=(.3,3,3)),papier=mat('papier',(.85,.74,.52),.9,0,7,.2,.5,(.70,.56,.34)))
def ding_(n,b,h,rand=.06,dehn=1.18):
    def d(f): I[n]=(f,b,h,rand,dehn); return f
    return d
def flasche(m,b=.42,hals=.18,kork='schnitt'):
    kug(.5,.4,.62,b,m,(1,1,1.12),4); zyl(.5,.4,1.22,hals,.50,'glas'); ring(.5,.4,1.42,hals+.02,.05,'messing'); zyl(.5,.4,1.60,hals*.85,.26,kork); kug(.36,.02,.86,.07,'schaum',(1,.4,1.6)); ring(.5,.4,.14,.24,.04,'messing')
def klinge(l,m,z0=1.35,w=.20):
    if 'HOLZSCHNITT' in globals(): w*=1.35
    for s,ww in((m,w),):
        bpy.ops.mesh.primitive_cone_add(vertices=4,radius1=ww,radius2=ww*.8,depth=l,location=(.5,.4,z0+l/2),rotation=(0,0,0)); o=bpy.context.object; o.scale=(1,.35,1); ding(o,s,.01)
        bpy.ops.mesh.primitive_cone_add(vertices=4,radius1=ww*.8,radius2=0,depth=.45,location=(.5,.4,z0+l+.225)); o=bpy.context.object; o.scale=(1,.35,1); ding(o,s,0)
    box(.5,.30,z0+l*.45,.035,.06,l*.8,'eisen',0)
def griff(z0=1.35):      # Griff und Parierstange kräftig, sonst bleibt im Druck nur ein Stab
    if 'HOLZSCHNITT' in globals(): zyl(.5,.4,z0-.55,.15,.95,'schnitt'); kug(.5,.4,z0-1.08,.21,'messing'); box(.5,.36,z0-.05,.96,.26,.26,'messing',.05); return
    zyl(.5,.4,z0-.55,.09,.85,'leder'); [ring(.5,.4,z0-.85+i*.15,.10,.022,'messing') for i in range(5)]; kug(.5,.4,z0-1.08,.16,'messing'); box(.5,.38,z0-.05,.92,.22,.16,'messing',.05); kug(.06,.38,z0-.05,.10,'messing'); kug(.94,.38,z0-.05,.10,'messing')
def aus_alt(n): return lambda: ALT[n][0]()
for n,a,b,h in(('erz','erz',2,2),('kohle','kohle',1,1),('sand','sand',2,2),('pilz','pilz',1,1),('fleisch','fleisch',2,3),('braten','braten',2,3),('drachenei','drachenei',4,4),('nimmersatt','nimmersatt',5,5)): I[n]=(aus_alt(a),b,h,.04 if b>3 else .06,1.3)
@ding_('eisen',3,1,.05,1.5)
def _():
    for i in range(1):
        box(1.5,.4,.32,2.7,.75,.52,'eisen',.12); box(1.5,.02,.34,1.5,.05,.22,'rost',.03)
@ding_('stahl',3,1,.05,1.5)
def _(): box(1.5,.4,.32,2.7,.75,.52,'stahl',.12); box(1.5,.02,.34,1.5,.05,.22,'eisen',.03); box(.55,.02,.34,.10,.05,.36,'eisen',.01); box(2.45,.02,.34,.10,.05,.36,'eisen',.01)
@ding_('holz',4,1,.04,1.3)
def _():
    zyl(2,.45,.45,.42,3.7,'rinde',(0,P/2,0),v=22); zyl(3.86,.45,.45,.36,.06,'schnitt',(0,P/2,0)); zyl(.14,.45,.45,.36,.06,'schnitt',(0,P/2,0)); zyl(1.3,.1,.62,.09,.30,'rinde',(.9,0,.2)); [ring(x,.45,.45,.43,.035,'seil',(0,P/2,0)) for x in(.8,3.1)]
@ding_('mehl',2,2)
def _():
    kug(1,.6,.66,.80,'sack',(1,.75,.88),5); kug(1,.55,1.30,.50,'sack',(1,.8,.55),4); ring(1,.55,1.36,.42,.06,'seil'); kug(1,.5,1.55,.42,'mehlw',(1.05,.8,.38),4); box(1,-.02,.68,.62,.04,.44,'papier',.02,(-.1,0,.0)); [box(1+(i-1)*.14,-.07,.68+abs(i-1)*-.05,.05,.03,.26,'teig',.01,(0,(i-1)*.5,0)) for i in range(3)]
@ding_('kraut',1,2)
def _():
    r=random.Random(3)
    for i in range(26):
        a=r.uniform(-.42,.42); h_=r.uniform(1.1,1.85); x=.5+a*.95; y=.4+r.uniform(-.2,.2); rohr([(.5+a*.15,.4,.05),(.5+a*.35,y,h_*.5),(x,y,h_)],.025,'blatt'); kug(x,y-.05,h_,.13,'blatt' if i%4 else 'bluete',(.75,.35,1.35),2); kug((.5+x)/2,y-.05,h_*.66,.12,'blatt',(1.2,.3,.7),2)
    [ring(.5,.4,.55+i*.06,.16,.035,'seil') for i in range(3)]
@ding_('wasser',1,2)
def _():
    kug(.5,.4,.62,.46,'haut',(1,.7,1.25),4); zyl(.5,.4,1.35,.15,.4,'haut'); ring(.5,.4,1.30,.17,.045,'seil'); zyl(.5,.4,1.62,.12,.22,'schnitt'); rohr([(.2,.3,1.1),(.05,.2,1.6),(.5,.2,1.95),(.95,.2,1.6),(.8,.3,1.1)],.035,'seil'); 
@ding_('leder',3,2)
def _():
    for i,(z,rr) in enumerate(((.42,.42),(1.20,.38))):
        zyl(1.5,.5,z,rr,2.6-.3*i,'haut' if i==0 else 'leder',(0,P/2,0),v=36); 
        for x in(.9,2.1): ring(x,.5,z,rr+.015,.04,'seil',(0,P/2,0))
        for q in(.14,.24,.33): ring(2.81-.15*i,.5,z,q*rr/.42,.018,'schnitt',(0,P/2,0))
@ding_('honig',1,1)
def _(): zyl(.5,.45,.38,.38,.66,'honigm',bev=.08); zyl(.5,.45,.80,.42,.16,'sack',bev=.04); ring(.5,.45,.70,.39,.035,'seil'); kug(.36,.06,.42,.06,'schaum',(1,.4,2.2))
@ding_('kristall',1,2)
def _():
    for x,z,h_,r_,n_ in((.5,.05,1.75,.30,0),(.22,.05,.95,.18,-.28),(.80,.05,1.1,.19,.25)):
        for u,v,r1,r2 in((0,.72,.8,1),(.72,1,1,0)):
            c=(u+v)/2*h_; bpy.ops.mesh.primitive_cone_add(vertices=6,radius1=r_*r1,radius2=r_*r2,depth=(v-u)*h_,location=(x+math.sin(n_)*c,.4,z+math.cos(n_)*c),rotation=(0,n_,0)); ding(bpy.context.object,'kristall',.01)
    [fels(.2+i*.2,.2,.10,.14,'stein',i,.8,2) for i in range(4)]
@ding_('brot',2,1,.04,1.3)
def _(): kug(1,.45,.40,.92,'teig',(1,.45,.46),5); [box(.52+i*.32,.16,.70,.10,.34,.05,'krume',.03,(-.7,.35,0)) for i in range(4)]
@ding_('hufeisen',2,2,.12)
def _():
    pts=[(1+math.cos(a)*.62*(1-.10*math.sin(a)),.4,.95+math.sin(a)*.72) for a in[P*1.36-i*P*1.72/18 for i in range(19)]]
    for dy in(0,.1): rohr([(x,y+dy,z) for x,y,z in pts],.17,'eisen')
    for i in(2,4,6,12,14,16): x,y,z=pts[i]; kug(x,.22,z,.05,'loch',(1,.4,1),2)
@ding_('axt',2,4,.05,1.25)
def _():
    zyl(.50,.45,1.95,.13,3.8,'schnitt',(0,.0,0),v=14); [ring(.5,.45,.25+i*.11,.145,.035,'leder') for i in range(6)]
    c=bpy.data.curves.new('k','CURVE'); c.dimensions='2D'; c.fill_mode='BOTH'; c.extrude=.09; c.bevel_depth=.03; s=c.splines.new('POLY'); p=[(.15,3.05),(.15,3.55),(.75,3.60),(1.30,3.92),(1.72,3.70),(1.86,3.15),(1.72,2.55),(1.30,2.28),(.75,2.98)]; s.points.add(len(p)-1); s.use_cyclic_u=True
    for q,(x,z) in zip(s.points,p): q.co=(x,z,0,1)
    o=bpy.data.objects.new('k',c); o.rotation_euler=(P/2,0,0); o.location=(0,.35,0); S.collection.objects.link(o); c.materials.append(M['eisen']); rohr([(1.42,.30,3.92),(1.90,.30,3.50),(1.92,.30,2.85),(1.42,.30,2.28)],.07,'stahl')
@ding_('schild',3,3,.05)
def _():
    zyl(1.5,.5,1.5,1.40,.14,'tafelm',(P/2,0,0),v=64); [box(.42+i*.36,.40,1.5,.03,.05,2.4*math.sqrt(max(.05,1-((.42+i*.36-1.5)/1.4)**2)),'loch',0) for i in range(7)]; ring(1.5,.42,1.5,1.36,.11,'eisen',(P/2,0,0)); kug(1.5,.40,1.5,.42,'eisen',(1,.6,1),4); ring(1.5,.36,1.5,.44,.05,'messing',(P/2,0,0)); [kug(1.5+math.cos(a)*1.36,.28,1.5+math.sin(a)*1.36,.075,'messing',sub=2) for a in[i*P/6 for i in range(12)]]
    for a in(P/4,3*P/4): box(1.5,.36,1.5,2.5,.05,.16,'rot',.01,(0,a,0))
@ding_('schwert',1,5,.05,1.6)
def _(): klinge(3.1,'stahl'); griff()
@ding_('runenschwert',1,5,.05,1.6)
def _():
    klinge(3.1,'stahl',w=.22); griff(); kug(.5,.24,1.30,.11,'zauber')
    for i in range(6): z=1.75+i*.44; box(.5,.20,z,.13,.06,.05,'rune',0,(0,.7*(-1)**i,0)); box(.5,.20,z+.13,.05,.06,.18,'rune',0,(0,-.4*(-1)**i,0))
@ding_('laterne',2,3,.06)
def _():
    box(1,.5,.14,1.4,1,.24,'messing',.06); box(1,.5,1.95,1.4,1,.16,'messing',.05); bpy.ops.mesh.primitive_cone_add(vertices=4,radius1=1.0,radius2=.25,depth=.5,location=(1,.5,2.28),rotation=(0,0,P/4)); ding(bpy.context.object,'messing',.02); ring(1,.5,2.72,.24,.05,'eisen',(P/2,0,0))
    for x in(.38,1.62): box(x,.08,1.04,.12,.12,1.7,'messing',.02)
    box(1,.6,1.04,1.2,.5,1.6,'glas',0); zyl(1,.2,.55,.16,.55,'schaum'); kug(1,.12,1.12,.17,'lampe',(1,.8,2.1),3)
@ding_('suppe',2,2,.05)
def _():
    kug(1,.6,.72,.92,'tafelm',(1,.9,.72),4); ring(1,.6,1.02,.88,.09,'holz',(.0,0,0)); zyl(1,.6,1.05,.84,.08,'brueh',v=48); [kug(x,.35+y,1.14,.17,'stiel',(1,1,.55)) for x,y in((.65,.0),(1.1,.2),(1.42,-.05),(.95,-.15))]; [kug(x,.3,1.17,.05,'blatt') for x in(.5,.85,1.25,1.55)]; rohr([(1.45,.4,1.1),(1.7,.35,1.6),(1.85,.3,1.95)],.07,'schnitt'); box(1,.6,.12,.9,.7,.16,'tafelm',.05)
@ding_('met',1,2)
def _():
    zyl(.45,.45,.75,.36,1.25,'tafelm',v=18,bev=.03); [ring(.45,.45,z,.375,.05,'messing') for z in(.32,1.12)]; rohr([(.78,.4,1.15),(1.08,.4,1.05),(1.08,.4,.55),(.78,.4,.42)],.075,'eisen'); kug(.45,.42,1.42,.36,'schaum',(1,.9,.55),3); [kug(.45+x,.2,1.5+z,.16,'schaum') for x,z in((-.2,.05),(.05,.14),(.22,.02))]
@ding_('glas',1,2)
def _(): flasche('glas')
@ding_('heiltrank',1,2)
def _(): flasche('trank'); box(.5,-.06,.62,.12,.05,.36,'schaum',.01); box(.5,-.06,.62,.36,.05,.12,'schaum',.01)
@ding_('zaubertrank',1,2)
def _(): flasche('zauber',.44,.15,'messing'); [kug(.5+x,-.02,.6+z,.045,'schaum') for x,z in((-.15,.1),(.12,-.12),(.05,.25),(.2,.12))]
@ding_('brandflasche',1,2)
def _(): flasche('honigm',.40,.16,'sack'); rohr([(.5,.4,1.6),(.62,.3,1.85),(.80,.25,1.80)],.05,'seil'); kug(.82,.2,1.80,.09,'feuer'); [ring(.5,.4,z,.40,.03,'seil',(0,.25,0)) for z in(.5,.72)]
@ding_('festmahl',4,2,.05,1.2)
def _():
    zyl(2,.7,.16,1.9,.14,'messing',v=64,bev=.05); kug(1.7,.7,.85,.85,'rauchf',(1.15,.85,.75),4); zyl(2.75,.5,1.25,.09,.7,'knochen',(0,1.0,0)); kug(3.03,.5,1.45,.13,'knochen'); kug(3.1,.5,1.32,.12,'knochen'); kug(2.95,.3,.55,.42,'teig',(1.1,.7,.7),4)
    for x,m in((.45,'rot'),(.75,'blatt'),(3.5,'rot'),(2.35,'bluete'),(1.2,'blatt'),(3.25,'blatt'),(.98,'kappe')): kug(x,.05,.40,.20,m,(1,1,.95),3)
@ding_('kiste',4,3,.04)
def _():
    [box(2,.5,.35+i*.72,3.8,1.2,.68,'tafelm',.03) for i in range(4)]; [box(x,-.14,1.45,.42,.10,2.85,'holzv',.03) for x in(.28,3.72)]; box(2,-.14,1.45,.3,.1,3.9,'holz',.03,(0,1.02,0)); [kug(x,-.22,z,.07,'eisen',sub=2) for x in(.28,3.72) for z in(.3,1.1,1.9,2.6)]; box(2,-.24,1.5,1.1,.06,.85,'papier',.02,(0,.08,0)); box(2,-.29,1.62,.12,.03,.40,'rot',0); kug(2,-.29,1.28,.08,'rot',(1,.3,1),2)
@ding_('blasebalg',2,2,.05)
def _():
    box(1,.5,.18,1.8,.9,.2,'holz',.05); box(.95,.5,1.35,1.7,.9,.2,'holz',.05,(0,-.22,0)); [box(.9-.02*i,.5,.42+i*.17,1.5+.06*(i%2),.8,.11,'leder' if i%2 else 'rot',.04,(0,-.04*i,0)) for i in range(5)]; zyl(1.88,.5,.40,.16,.5,'messing',(0,P/2,0),r2=.09); zyl(.18,.4,1.68,.09,.5,'schnitt',(0,-.4,0)); [kug(x,.0,.2,.05,'messing',sub=2) for x in(.25,1,1.7)]
@ding_('greifer',2,2,.04)
def _():
    box(.62,.5,1,1.1,.9,1.7,'holz',.07); zyl(.62,.0,1,.46,.12,'messing',(P/2,0,0),v=36); [box(.62+math.cos(a)*.48,.0,1+math.sin(a)*.48,.17,.1,.17,'messing',.02,(0,-a,0)) for a in[i*P/5 for i in range(10)]]; zyl(.62,-.08,1,.16,.1,'eisen',(P/2,0,0)); zyl(1.25,.3,1,.12,.5,'eisen',(0,P/2,0)); kug(1.45,.3,1,.18,'messing')
    for s in(-1,1): rohr([(1.45,.3,1),(1.55,.3,1+s*.55),(1.80,.3,1+s*.62),(1.95,.3,1+s*.25)],.085,'stahl')
@ding_('bienen',3,3,.05)
def _():
    for i in range(9): z=.35+i*.27; r_=1.28*math.sqrt(max(.03,1-(i/9.2)**2)); ring(1.5,.6,z,r_*.90,.20,'stroh')
    kug(1.5,.6,1.3,1.18,'stroh',(1,.9,1.15),4); kug(1.5,-.45,.72,.26,'loch',(1,.35,1),3); box(1.5,.4,.10,2.8,1.6,.2,'holz',.04)
    for x,z in((.7,1.5),(2.2,1.2),(1.9,2.1),(1.15,.75),(2.55,1.9)): kug(x,-.62,z,.10,'honigm',(1.5,.8,1)); box(x+.02,-.68,z,.05,.1,.17,'loch',0); kug(x-.02,-.6,z+.12,.09,'schaum',(.7,.4,1.1),2)
@ding_('pilzkiste',4,2,.04,1.2)
def _():
    box(2,.5,.42,3.9,1.1,.8,'tafelm',.05); [box(x,-.08,.42,.14,.08,.84,'eisen',.01) for x in(.3,2,3.7)]; kug(2,.5,.82,1.85,'moos',(1,.28,.10),4); r=random.Random(5)
    for i in range(11): x=.35+i*.33; h_=r.uniform(.35,.80); y=r.uniform(.1,.6); zyl(x,y,.85+h_/2,.06,h_,'stiel',r2=.045,v=12); kug(x,y,.88+h_,r.uniform(.16,.27),'kappe' if i%3 else 'stiel',(1,1,.62),3)
@ding_('quelle',2,2,.04)
def _():
    fels(1,.6,.95,.95,'stein',12,1,5); [rohr([(1+x,-.22,1.5),(1+x*1.3,-.34,1.0),(1+x*1.2,-.30,.35)],.07,'rune') for x in(-.12,.02,.14)]; zyl(1,-.2,.24,.55,.12,'rune',bev=.03,v=30); kug(1,-.12,1.52,.20,'loch',(1.3,.5,.6),3); [kug(x,0,z,.22,'moos',(1.3,.5,.6),3) for x,z in((.4,1.5),(1.6,1.4),(1.0,1.85),(.25,.4),(1.75,.35))]
# Geräte: die Kammer bleibt offen, dahinter liegt eine Rückwand
@ding_('ofen',6,5,0,1)
def _():
    r=random.Random(2)
    for z in range(12):
        for x in range(-1,8):
            X=x*.86+(z%2)*.43; Zz=z*.42+.21
            if X<-.1 or X>6.1: continue
            if 1.0<X+.38 and X-.38<5.0 and 1.0<Zz+.05 and Zz-.05<4.0: 
                if 1.25<X<4.75: continue
            o=box(max(.4,min(5.6,X)),.5+r.uniform(-.03,.03),Zz,.80,.8,.37,'ziegel',.05)
    box(3,.75,2.5,6,.4,5,'stein',0) if False else None
    for x,z,a,c in((3,.93,4.36,.20),(3,4.07,4.36,.20),(.93,2.5,.20,3.3),(5.07,2.5,.20,3.3)): box(x,-.02,z,a,.5,c,'eisen',.05)
    for x in(.93,5.07):
        for z in(.93,2.5,4.07): kug(x,-.30,z,.085,'messing',sub=2)
    for x in(2,3,4):
        for z in(.93,4.07): kug(x,-.30,z,.07,'messing',sub=2)
    box(3,.3,4.86,6,1.1,.26,'eisen',.05); box(3,.3,.14,6,1.1,.26,'eisen',.05); [kug(.4+i*1.04,-.27,4.86,.07,'messing',sub=2) for i in range(6)]
@ding_('kessel',5,5,0,1)
def _():
    for x,z,a,c in((2.5,.5,4.8,.98),(2.5,4.42,4.5,.84),(.5,2.5,.96,3.3),(4.5,2.5,.96,3.3)): box(x,.45,z,a,.9,c,'kupfer',.16)
    for x,z,a,c in((2.5,.94,3.32,.17),(2.5,4.06,3.32,.17),(.94,2.5,.17,3.2),(4.06,2.5,.17,3.2)): box(x,-.05,z,a,.4,c,'messing',.05)
    for i in range(9): [kug(.42+i*.52,-.03,z,.06,'messing',sub=2) for z in(.30,4.62)]
    for i in range(6): [kug(x,-.03,.95+i*.62,.06,'messing',sub=2) for x in(.38,4.62)]
    zyl(.55,.0,4.45,.34,.12,'messing',(P/2,0,0)); zyl(.55,-.07,4.45,.27,.06,'papier',(P/2,0,0)); box(.60,-.12,4.52,.05,.03,.24,'rot',0,(0,.7,0)); rohr([(4.4,.0,4.3),(4.75,-.1,4.75),(4.75,-.1,3.4),(4.5,-.05,3.1)],.10,'messing'); box(2.5,.0,.30,1.5,.3,.34,'loch',.02); [box(1.95+i*.28,-.16,.30,.07,.08,.36,'eisen',.01) for i in range(5)]; box(2.5,-.02,.28,1.4,.02,.26,'feuer',0)
@ding_('werkbank',5,4,0,1)
def _():
    box(2.5,.3,.80,5,1.5,.36,'holz',.06); box(2.5,.1,.33,4.6,.5,.42,'tafelm',.04); [box(x,-.0,.33,.5,.7,.62,'holzv',.05) for x in(.35,4.65)]; box(1.7,-.18,.34,1.0,.08,.30,'holz',.03); kug(1.7,-.26,.34,.07,'messing'); box(3.3,-.18,.34,1.0,.08,.30,'holz',.03); kug(3.3,-.26,.34,.07,'messing'); box(4.55,-.35,.92,.5,.4,.32,'eisen',.05); zyl(4.55,-.6,.95,.06,.6,'stahl',(0,P/2,0))
def rueck(m):
    def f():
        if m=='bank': [box(2.5,.6,.375+i*.75,5,.1,.73,'tafelm',.02) for i in range(4)]; [box(x,.5,1.5,.10,.1,3,'holzv',.01) for x in(.05,4.95)]
        elif m=='ofen': [box((i%5)*.9+.2+(i//5%2)*.4,.6,(i//5)*.45+.2,.84,.2,.40,'ziegel',.04) for i in range(40)]
        else: box(1.5,.6,1.5,3,.1,3,'kupfer',0); [box(1.5,.5,.5+i,3,.03,.04,'messing',0) for i in range(3)]
    return f
I['rueck_werkbank']=(rueck('bank'),5,3,0,1); I['rueck_ofen']=(rueck('ofen'),4,3,0,1); I['rueck_kessel']=(rueck('kessel'),3,3,0,1)
def einpassen(b,h,rand,dehn):
    """Umriss des Modells auf den Umriss im Raster bringen, höchstens leicht gestreckt."""
    if rand==0: return
    ps=[v.co for o in S.objects if o.type=='MESH' for v in o.data.vertices]; x0,x1=min(p.x for p in ps),max(p.x for p in ps); z0,z1=min(p.z for p in ps),max(p.z for p in ps); fx=(b-2*rand)/(x1-x0); fz=(h-2*rand)/(z1-z0); f=min(fx,fz); fx=min(fx,f*dehn); fz=min(fz,f*dehn); ox=b/2-(x0+x1)/2*fx; oz=h/2-(z0+z1)/2*fz
    for o in S.objects:
        if o.type=='MESH':
            for v in o.data.vertices: v.co=Vector((v.co.x*fx+ox,v.co.y*f,v.co.z*fz+oz))
for n,(f,b,h,rand,dehn) in I.items():
    if wahl and n not in wahl: continue
    raeume(); R.seed(7); f(); schere(.17 if rand else .04); einpassen(b,h,rand,dehn); scheren=lambda k=0:None; rendere('i_'+n,0,0,b,h,48,96,False); scheren=schere
