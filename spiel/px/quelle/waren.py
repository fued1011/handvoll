"""Alle Waren als kleine 3D-Modelle. Aufruf: python3 waren.py  -> /tmp/px/*.png, danach packen.py"""
import os,sys; os.makedirs('/tmp/px',exist_ok=True); exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'teile.py')).read())
nur=sys.argv[1].split(',') if len(sys.argv)>1 else None
Z={}
def ware(n,b=1,h=1):
    def d(f): Z[n]=(f,b,h); return f
    return d
def barren(m,rand=None):
    """Trapezbarren, leicht zum Betrachter gekippt: helle Oberseite, dunklere Front."""
    for (x,y,z,k,r) in((.5,.50,.30,1.0,.16),):
        bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z),rotation=(.62,0,r)); o=bpy.context.object
        for v in o.data.vertices: t=v.co.z>0; v.co=Vector((v.co.x*(.70 if t else .92),v.co.y*(.36 if t else .56),v.co.z*.34))
        ding(o,m,.025); 
        bpy.ops.mesh.primitive_cube_add(size=1,location=(x+.012,y-.135,z+.148),rotation=(.62,0,r)); o=bpy.context.object; o.scale=(.42,.16,.03); ding(o,rand or m,.01)
@ware('stahl')
def _(): barren('stahl','eisen')
@ware('roheisen')
def _(): barren('roh','rost')
@ware('glut')
def _(): barren('glut')
@ware('erz')
def _():
    fels(.5,.45,.42,.43,'stein',4,.90,5)
    for i in range(16): a,b_=R.uniform(-2.7,-.4),R.uniform(-.4,1.0); fels(.5+math.cos(a)*.36*math.cos(b_),.45+math.sin(a)*.36*math.cos(b_),.42+math.sin(b_)*.33,R.uniform(.05,.10),'ader',i,1,2)
@ware('kohle')
def _():
    for i,(x,y,z,r) in enumerate(((.28,.45,.21,.23),(.72,.5,.20,.22),(.5,.3,.18,.18),(.50,.55,.48,.24),(.80,.28,.12,.13),(.20,.24,.10,.11))): fels(x,y,z,r,'kohle',i+20,.95,3)
@ware('brand')
def _():
    for i,(x,y,z,r) in enumerate(((.28,.45,.19,.22),(.72,.5,.18,.21),(.5,.3,.17,.18),(.50,.55,.36,.22),(.80,.28,.12,.13))): fels(x,y,z,r,'brand',i+20,.95,3)
@ware('eis')
def _():
    bpy.ops.mesh.primitive_cube_add(size=1,location=(.5,.5,.40),rotation=(0,0,.62)); o=bpy.context.object
    for v in o.data.vertices: v.co=Vector((v.co.x*.62,v.co.y*.62,v.co.z*.70))
    ding(o,'eis',.045)
    for (x,z,l,w) in((.33,.50,.20,.5),(.30,.30,.12,-.4),(.70,.42,.22,-.5),(.62,.22,.10,.6)): box(x,.085+abs(x-.5)*.55,z,.022,.02,l,'stahl',0,(0,w,0))
def haufen(m,saat,h=.4):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48,ring_count=24,radius=1,location=(.5,.45,0)); o=bpy.context.object
    for v in o.data.vertices: n=1+.28*noise.noise(v.co*2.2+Vector((saat,0,0))); v.co=Vector((v.co.x*.46*n,v.co.y*.36*n,max(0,v.co.z)**1.25*h*n))
    ding(o,m,0,True)
@ware('asche')
def _():
    haufen('asche',2)
    for i in range(7): fels(.5+R.uniform(-.34,.34),.2+R.uniform(0,.2),R.uniform(.04,.2),R.uniform(.03,.06),'kohle',i,1,2)
@ware('schlamm')
def _():
    haufen('schlamm',5,.30)
    for i in range(8): kug(.5+R.uniform(-.34,.34),.2+R.uniform(0,.2),R.uniform(.05,.2),R.uniform(.025,.06),'schlamm')
def keule(haut,h=2,lieg=False,saat=1,netz=False):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48,ring_count=32,radius=1); o=bpy.context.object
    for v in o.data.vertices:
        t=(v.co.z+1)/2; w=.42*math.sin(P*min(1,t)**.60)**.75*(1-.42*t)+.03; q=max(.05,math.hypot(v.co.x,v.co.y)); n=1+.16*noise.noise(Vector((v.co.x*2+saat,v.co.y*2,t*4)))
        v.co=Vector((v.co.x/q*w*n,v.co.y/q*w*.8*n,t*1.32))
    ding(o,haut,0,True); L=[o,zyl(0,0,1.46,.055,.48,'knochen'),kug(-.062,0,1.73,.095,'knochen'),kug(.062,0,1.73,.088,'knochen'),ring(0,0,1.33,.085,.028,'seil'),ring(0,0,1.28,.095,.028,'seil')]
    if netz:
        for i in range(5): z=.22+i*.2; w=.42*math.sin(P*(z/1.32)**.60)**.75*(1-.42*z/1.32)+.045; L.append(ring(0,0,z,w,.016,'seil',(0,.18*(-1)**i,0)))
    e=bpy.data.objects.new('e',None); S.collection.objects.link(e)
    for q in L: q.parent=e
    if lieg: e.location=(.08,.45,.42); e.rotation_euler=(0,P/2,0)
    else: e.location=(.5,.45,.06)
    bpy.context.view_layer.update()
for a_,m_,s_,n_ in(('fleisch','fleisch',3,0),('rauchfleisch','rauchf',5,1),('braten','braten',7,0),('faul','faul',11,0)):
    def f(lieg,m_=m_,s_=s_,n_=n_): 
        keule(m_,2,lieg,s_,n_)
    Z[a_]=(lambda f=f:f(False),1,2); Z[a_+'_1']=(lambda f=f:f(True),2,1)
def scheite(hoch=False):
    for i,(z,y,r) in enumerate(((.20,.30,.185),(.20,.70,.18),(.55,.48,.20))):
        zyl(1.0,y,z,r,1.80,'rinde',(0,P/2,0),v=16,bev=.012); zyl(.095,y,z,r*.86,.02,'schnitt',(0,P/2,0),v=16); zyl(1.905,y,z,r*.86,.02,'schnitt',(0,P/2,0),v=16); ring(.082,y,z,r*.45,.012,'rinde',(0,P/2,0))
    for x in(.62,1.38): rohr([(x,.08,.08),(x,.06,.32),(x,.22,.70),(x,.50,.80),(x,.8,.5)],.030,'seil')
Z['holz']=(scheite,2,1)
def h1():
    scheite(); from mathutils import Matrix
    bpy.context.view_layer.update()
    for o in list(S.objects): o.matrix_world=Matrix.Translation((.10,0,2.0))@Matrix.Rotation(P/2,4,'Y')@o.matrix_world
    bpy.context.view_layer.update()
Z['holz_1']=(h1,1,2)
def pilzig(kappe,stiel,krumm=0):
    for x,y,k,h in((.36,.40,.30,.50),(.74,.55,.20,.32),(.62,.22,.13,.20)):
        zyl(x,y,h*.45,k*.30,h*.95,stiel,r2=k*.22,v=20); o=kug(x,y,h,k,kappe,(1,1,.62)); 
        if not krumm:
            for i in range(9): a,b_=R.uniform(0,2*P),R.uniform(.25,1.2); kug(x+math.cos(a)*math.cos(b_)*k*.98,y+math.sin(a)*math.cos(b_)*k*.98,h+math.sin(b_)*k*.61,k*.13,'knochen',(1,1,.6),2)
Z['pilz']=(lambda:pilzig('kappe','stiel'),1,1); Z['trockenpilz']=(lambda:pilzig('trocken','schnitt',1),1,1)
@ware('pulver')
def _():
    bpy.ops.mesh.primitive_cylinder_add(vertices=20,radius=1,depth=1,location=(.5,.45,.42)); o=bpy.context.object; bpy.ops.object.mode_set(mode='EDIT'); bm=bmesh.from_edit_mesh(o.data); bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if abs(e.verts[0].co.z-e.verts[1].co.z)>.5],cuts=6); bmesh.update_edit_mesh(o.data); bpy.ops.object.mode_set(mode='OBJECT')
    for v in o.data.vertices: r_=.30+.075*(1-(v.co.z*2)**2); v.co=Vector((v.co.x*r_,v.co.y*r_,v.co.z*.78))
    ding(o,'holz',.008)
    for z,r_ in((.14,.325),(.30,.372),(.54,.372),(.70,.325)): ring(.5,.45,z,r_,.020,'eisen')
    box(.5,.075,.42,.24,.02,.20,'knochen',.004,(.0,P/4,0)); box(.5,.058,.44,.055,.02,.17,'rot',0); 
    rohr([(.5,.45,.80),(.52,.40,.90),(.62,.36,.93),(.66,.34,.88)],.022,'seil'); kug(.665,.33,.87,.035,'glutk',sub=2)
@ware('ofen',2,2)
def _():
    for r_ in range(8):
        for c_ in range(6):
            x=.03+c_*.40-(.2 if r_%2 else 0); a,b_=max(.04,x),min(1.96,x+.375)
            if b_-a<.08: continue
            m=(a+b_)/2; z=.13+r_*.243
            if math.hypot(m-1,z-.90)<.62: continue
            box(m,.42+R.uniform(-.025,.025),z,b_-a,.62,.215,'ziegel',.028,(0,R.uniform(-.012,.012),0))
    box(1,.70,.98,1.88,.3,1.86,'loch',0); ring(1,.06,.90,.60,.085,'eisen',(P/2,0,0)); box(1,.35,1.95,1.98,.8,.07,'eisen',.02); box(1,.35,.03,1.98,.8,.07,'eisen',.02)
    for i in range(12): a=i*P/6; kug(1+math.cos(a)*.60,-.04,.90+math.sin(a)*.60,.036,'messing',sub=2)
@ware('gitter',2,2)
def _():
    for i in range(5): d_=abs(i-2); box(1-.36+i*.18,-.0,.90,.072,.05,2*math.sqrt(max(.02,.56**2-(.18*d_)**2)),'eisen',.006)
@ware('becken')
def _():
    zyl(.5,.45,.38,.22,.30,'eisen',r2=.46,v=24); ring(.5,.45,.53,.45,.05,'rost'); box(.5,.02,.40,.10,.05,.14,'messing',.01)
    for a in(-.6,-2.5,1.57): rohr([(.5+math.cos(a)*.26,.45+math.sin(a)*.26,.36),(.5+math.cos(a)*.30,.45+math.sin(a)*.30,.15),(.5+math.cos(a)*.40,.45+math.sin(a)*.36,.02)],.034,'eisen')
    for i in range(26): a,r_=R.uniform(0,2*P),R.uniform(0,.36); fels(.5+math.cos(a)*r_,.45+math.sin(a)*r_,.56,R.uniform(.05,.09),'glutk',i,1,2)
def greifer(k):
    from mathutils import Matrix
    box(.24,.5,.5,.42,.34,.50,'rost',.03); zyl(.24,.30,.5,.17,.08,'messing',(P/2,0,0)); zyl(.24,.25,.5,.07,.06,'eisen',(P/2,0,0))
    for i in range(8): a=i*P/4; box(.24+math.cos(a)*.18,.30,.5+math.sin(a)*.18,.07,.08,.07,'messing',.006,(0,-a,0))
    box(.52,.45,.5,.20,.13,.16,'eisen',.012); zyl(.62,.40,.5,.10,.2,'messing',(P/2,0,0))
    for s in(-1,1): rohr([(.62,.40,.5+s*.05),(.68,.40,.5+s*.34),(.86,.40,.5+s*.40),(.95,.40,.5+s*.20)],.052,'stahl')
    bpy.context.view_layer.update()
    T=Matrix.Translation((.5,0,.5))@Matrix.Rotation(k*P/2,4,'Y')@Matrix.Translation((-.5,0,-.5))
    for o in list(S.objects): o.matrix_world=T@o.matrix_world
    bpy.context.view_layer.update()
for k_ in range(4): Z['greifer'+('_%d'%k_ if k_ else '')]=(lambda k_=k_:greifer(k_),1,1)
def flasche(): pass
for n,(f,b,h) in Z.items():
    if nur and n not in nur: continue
    raeume(); R.seed(7); f(); rendere(n,0,0,b,h)
