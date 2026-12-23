"""Tafeln, Knöpfe, Fächer, Theke, Marken aus demselben Holz und Messing wie der Wagen. Aufruf: python3 rahmen.py"""
import os,sys; os.makedirs('/tmp/px',exist_ok=True); exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'teile.py')).read())
E=1/32   # eine Einheit im Spiel
M.update(dunkel=mat('dunkel',(.10,.052,.034),.6,0,4,.4,.6,(.03,.014,.010),streck=(.3,3,3)),messingd=mat('messingd',(.52,.30,.11),.42,.6,9,.12,.6,(.20,.09,.035)),email=mat('email',(.86,.28,.045),.28,.15,6,.10,.5,(.60,.13,.02)),emaild=mat('emaild',(.20,.095,.06),.45,.05,5,.25,.6,(.085,.035,.025),streck=(.3,3,3)),wachs=mat('wachs',(.42,.035,.03),.32,0,5,.4,.5,(.24,.015,.015)),hell=mat('hell',(.88,.74,.48),.7,0,6,.2,.4,(.75,.58,.34)))
def leiste(b,h,d,m,y=-.05,t=.10,bev=.012):
    box(b/2,y,h-d/2,b,t,d,m,bev); box(b/2,y,d/2,b,t,d,m,bev); box(d/2,y,h/2,d,t,h-2*d,m,bev); box(b-d/2,y,h/2,d,t,h-2*d,m,bev)
def tafel():
    b=36*E; [box(b/2,.02,(i+.5)*b/3,b-.02,.06,b/3-.006,'dunkel',.01) for i in range(3)]; leiste(b,b,.055,'messingd'); [kug(x,-.11,z,.030,'messing',sub=3) for x in(.075,b-.075) for z in(.075,b-.075)]
def fach(m):
    b=38*E; box(b/2,.12,b/2,b,.04,b,'dunkel',0); box(b/2,.02,.10,b-.1,.22,.09,'holz',.012); leiste(b,b,.045,m,-.05,.16,.014)
def knopf(m,r):
    b,h=32*E,24*E; box(b/2,0,h/2,b-.02,.10,h-.02,r,.06); box(b/2,-.06,h/2+.005,b-.12,.07,h-.13,m,.05); [kug(x,-.10,h/2,.022,'messing',sub=2) for x in(.10,b-.10)]
def theke():
    box(1,.25,.9,4,.02,2.2,"loch",0)
    for i in range(-1,5): box((i+.5)*.5,.10,.72,.488,.05,1.5,'dunkel',.012)
    box(1,-.10,60*E-.10,4,.30,.17,'holz',.03); box(1,-.02,60*E-.235,4,.20,.05,'messingd',.012); [kug(.25+i*.5,-.13,60*E-.235,.022,'messing',sub=2) for i in range(-1,5)]
def marke(hell):
    b=23*E; zyl(b/2,.02,b/2,b/2-.03,.06,'hell' if hell else 'dunkel',(P/2,0,0),v=64); ring(b/2,-.03,b/2,b/2-.05,.035,'messing',(P/2,0,0))
def siegel():
    b=19*E; r=random.Random(4); zyl(b/2,.03,b/2,b/2-.07,.07,'wachs',(P/2,0,0),v=48,bev=.02); [kug(b/2+math.cos(a)*(b/2-.075),.03,b/2+math.sin(a)*(b/2-.075),.05+r.uniform(-.01,.012),'wachs',(1,.8,1)) for a in[i*P/7 for i in range(14)]]; ring(b/2,-.01,b/2,b/2-.13,.018,'wachs',(P/2,0,0)); rohr([(b*.32,-.03,b*.50),(b*.45,-.03,b*.36),(b*.70,-.03,b*.66)],.022,'hell')
for n,f,b,h in(('u_tafel',tafel,36,36),('u_fach',lambda:fach('messingd'),38,38),('u_fach_an',lambda:fach('messing'),38,38),('u_knopf',lambda:knopf('email','messing'),32,24),('u_knopf2',lambda:knopf('emaild','messingd'),32,24),('u_marke',lambda:marke(0),23,23),('u_marke_hell',lambda:marke(1),23,23),('u_siegel',siegel,19,19),('u_theke',theke,64,60)):
    if len(sys.argv)>1 and n not in sys.argv[1].split(','): continue
    raeume(); f(); rendere(n,0,0,b*E,h*E,64,128,False)
