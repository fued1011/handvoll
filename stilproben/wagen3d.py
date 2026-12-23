exec(open('/tmp/stil/szene.py').read())
P=math.pi
# Kasten
for i in range(12): box(.21+i*.417,.98+R.uniform(-.012,.012),1.5,.414,.06,3.1,'holzv',.010)
for z in(0,1,2,3): box(2.5,.47,z-.0,5.1,1.0,.07,'holz',.01)
for z in(0,1,2,3): box(2.5,-.045,z,5.16,.05,.10,'eisen',.012)
for z in(0,1,2,3):
    for x in(.0,1.0,2.0,3.0,4.0,5.0): kug(x,-.075,z,.022,'eisen',sub=2)
for x in(-.09,5.09):
    box(x,.45,1.5,.14,1.12,3.3,'eisen',.015)
    for i in range(12): kug(x,-.13,.05+i*.265,.026,'rost',sub=2)
for (x,z0,z1) in((1,0,3),(2,2,3),(3,1,3),(4,1,3),(3,0,1)): box(x,.05,(z0+z1)/2,.028,.03,z1-z0,'eisen',.004); box(x,.9,(z0+z1)/2,.05,.05,z1-z0,'holzv',.006)
box(2.5,.45,-.16,5.7,1.2,.2,'rost',.02); box(2.5,-.17,-.16,5.8,.05,.26,'eisen',.01)
for i in range(24): kug(-.25+i*.24,-.2,-.16,.024,'messing' if i%4==0 else 'eisen',sub=2)
box(2.5,1.06,1.5,5.1,.04,3.2,'schwarz',0)
# Dach: gewölbte Blechbahnen
RD=5.4; ZM=4.02-RD
def bogen(x): return ZM+math.sqrt(RD*RD-(x-2.5)**2)
for i in range(11):
    x0=-.5+i*6/11; x1=x0+6/11; w_=math.atan2(bogen(x1)-bogen(x0),x1-x0); o=box((x0+x1)/2,.42,(bogen(x0)+bogen(x1))/2+.05,6/11*1.10,1.5,.045,'rost' if i%3 else 'eisen',.008,(0,-w_,0))
    for y in(-.30,.1): kug(x0+.03,y,bogen(x0)+.10,.028,'eisen',sub=2)
    box((x0+x1)/2,-.31,(bogen(x0)+bogen(x1))/2-.02,6/11*1.03,.05,.13,'eisen',.008,(0,-w_,0))
for i in range(16):
    x=-.02+i*.336; h=bogen(x)-3.1
    if h>.05: box(x,-.20,3.08+h/2,.322,.05,h,'holzv',.012)
box(2.5,-.27,3.47,2.5,.05,.42,'holz',.02); box(2.5,-.30,3.70,2.56,.03,.03,'messing',.004); box(2.5,-.30,3.24,2.56,.03,.03,'messing',.004)
bpy.ops.object.text_add(location=(2.5,-.305,3.36),rotation=(P/2,0,0)); t_=bpy.context.object; t_.data.body='LEBENDE  FRACHT'; t_.data.align_x='CENTER'; t_.data.size=.27; t_.data.extrude=.012; t_.data.materials.append(M['messing'])
zyl(.75,-.23,3.42,.16,.06,'messing',(P/2,0,0)); zyl(.75,-.255,3.42,.125,.04,'lampe',(P/2,0,0)); zyl(4.25,-.23,3.42,.16,.06,'messing',(P/2,0,0)); zyl(4.25,-.255,3.42,.125,.04,'lampe',(P/2,0,0))
box(2.5,-.2,3.22,5.6,.07,.17,'eisen',.015)
# Aufbauten
zyl(4.35,.5,4.5,.13,1.6,'eisen'); zyl(4.35,.5,3.86,.24,.10,'rost'); zyl(4.35,.5,5.25,.21,.09,'rost'); zyl(4.35,.5,5.42,.20,.16,'eisen',r2=.02)
for x,z,a,h in((.9,4.12,.62,.42),(1.62,4.30,.55,.5),(2.35,4.30,.7,.36)): box(x,.45,z,a,.6,h,'holz',.02,(0,-.25+.1*x,0)); box(x,.13,z,a*1.02,.03,.06,'eisen',.005,(0,-.25+.1*x,0))
for i,(x,z) in enumerate(((3.05,4.24),(3.4,4.20),(3.23,4.51))): zyl(x,.4,z,.17,.9,'leder',(P/2,0,.1*i))
rohr([(4.1,-.1,4.0),(3.6,-.1,4.5),(3.0,-.08,4.68),(1.9,-.05,4.62),(1.0,-.0,4.42),(.35,-.1,3.75)],.02,'seil')
rohr([(5.0,.2,3.0),(5.45,.15,3.1),(5.75,.1,2.6),(5.95,.1,1.75)],.055,'kupfer')
# Räder
def rad(x,r=.62):
    ring(x,-.36,-.72,r,.055,'eisen',(P/2,0,0)); ring(x,-.36,-.72,r-.075,.035,'holz',(P/2,0,0)); zyl(x,-.40,-.72,.11,.22,'rost',(P/2,0,0)); zyl(x,-.52,-.72,.05,.06,'messing',(P/2,0,0))
    for i in range(10): a=i*P/5+.17; box(x+math.cos(a)*r*.5,-.36,-.72+math.sin(a)*r*.5,r*.9,.05,.06,'holz',.008,(0,-a,0))
for x in(.55,4.25,6.75): rad(x)
# Kessel
zyl(6.35,.35,.85,.72,2.0,'eisen',(0,P/2,0),v=64)
for x in(5.42,5.95,6.6,7.3): ring(x,.35,.85,.73,.035,'messing' if x in(5.42,7.3) else 'rost',(0,P/2,0))
kug(7.35,.35,.85,.70,'rost',(.32,1,1)); zyl(7.6,.35,.85,.2,.1,'messing',(0,P/2,0))
zyl(7.0,.35,1.95,.17,.95,'eisen'); zyl(7.0,.35,2.52,.19,.28,'eisen',r2=.33); ring(7.0,.35,2.66,.32,.03,'messing')
zyl(6.2,.35,1.62,.2,.28,'messing'); kug(6.2,.35,1.78,.2,'messing'); zyl(5.75,-.38,1.15,.17,.07,'messing',(P/2,0,0)); zyl(5.75,-.42,1.15,.14,.02,'knochen',(P/2,0,0)); box(5.78,-.44,1.19,.014,.01,.15,'schwarz',0,(0,.6,0))
box(6.45,.35,-.05,2.5,1.15,.16,'rost',.02); box(6.2,-.38,.42,.62,.06,.34,'schwarz',.01)
for i in range(6): box(5.96+i*.1,-.42,.42,.03,.03,.36,'eisen',.004)
box(6.2,-.35,.42,.55,.02,.28,'glutk',0)
zyl(7.62,.1,1.72,.19,.3,'messing',(0,P/2,0),r2=.24); zyl(7.78,.1,1.72,.2,.03,'lampe',(0,P/2,0)); rohr([(7.3,.1,1.3),(7.5,.1,1.4),(7.6,.1,1.55)],.03,'eisen')
for i in range(7): box(7.75+.05*i,-.35+i*.23,-.78,.05,.05,.62,'eisen',.006,(0,-.55,0))
# Laternen
def laterne(x,z):
    rohr([(x,-.3,z+.35),(x+.02,-.3,z+.2),(x,-.3,z+.12)],.012,'eisen'); zyl(x,-.3,z+.1,.10,.08,'eisen',r2=.02); kug(x,-.3,z-.03,.05,'lampe',(1,1,1.5),2); zyl(x,-.3,z-.15,.09,.05,'eisen')
    for i in range(4): a=i*P/2+.78; box(x+math.cos(a)*.075,-.3+math.sin(a)*.075,z-.03,.01,.01,.24,'eisen',0)
laterne(-.42,2.55); laterne(5.35,2.62); laterne(2.5,-.62)
# Ofen (2x2): schwerer Gusseisenofen in Ziegeln
for r_ in range(8):
    for c_ in range(5):
        x=1.12+c_*.40+(.2 if r_%2 else 0)-.02; w=.375
        if x>2.93: continue
        if x+w/2>2.95: w=(2.95-x)*2*.9
        if abs(x-2)<.62 and .28<.14+r_*.237<1.42: continue
        box(x,.32+R.uniform(-.02,.02),.15+r_*.237,w,.5,.215,'ziegel',.022,(0,R.uniform(-.01,.01),0))
box(2,.62,.95,1.85,.4,1.8,'schwarz',0)
o=ring(2,.02,.86,.60,.075,'eisen',(P/2,0,0)); 
for i in range(16): a=i*P/8; kug(2+math.cos(a)*.60,-.07,.86+math.sin(a)*.60,.03,'rost',sub=2)
for i in range(5): box(2-.36+i*.18,.0,.86,.035,.035,1.05-abs(i-2)*.12,'eisen',.006)
for i in range(34): fels(2+R.gauss(0,.22),.28+R.uniform(-.1,.12),.48+abs(R.gauss(0,.13)),R.uniform(.06,.12),'glutk',i,1,2)
def flamme(x,y,z,h,b,saat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=20,radius=1,location=(x,y,z)); o=bpy.context.object
    for v in o.data.vertices:
        t=(v.co.z+1)/2; w=(1-t)**.75*min(1,t*5+.15); s=noise.noise(Vector((saat,t*2.2,1)))*t*.9
        v.co=Vector((v.co.x*w*b*1.4+s*b,v.co.y*w*b,t*h))
    return ding(o,'feuer',0,True)
for i in range(13): flamme(2+R.gauss(0,.2),.3+R.uniform(-.08,.1),.52,R.uniform(.28,.66),R.uniform(.04,.085),i*3.1)
zyl(2.0,.55,2.0,.0001,.01,'eisen')
# Waren
def keule(x,z,k,haut,quer=False,saat=1):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40,ring_count=28,radius=1); o=bpy.context.object
    for v in o.data.vertices:
        t=(v.co.z+1)/2; w=(.36*math.sin(P*min(1,t*1.0)**.62)**.8)*(1-.45*t)+.02; n_=1+.13*noise.noise(Vector((v.co.x*2+saat,v.co.y*2,t*4)))
        v.co=Vector((v.co.x/max(.05,math.hypot(v.co.x,v.co.y))*w*n_,v.co.y/max(.05,math.hypot(v.co.x,v.co.y))*w*.8*n_,-t*-1.05*k if 0 else t*1.15))
    ding(o,haut,0,True); kn=[zyl(0,0,1.28,.045,.42,'knochen'),kug(-.045,0,1.5,.07,'knochen'),kug(.05,0,1.5,.065,'knochen')]
    seil=[ring(0,0,1.2,.07,.02,'seil'),ring(0,0,1.16,.075,.02,'seil')]
    e=bpy.data.objects.new('e',None); S.collection.objects.link(e)
    for q in[o]+kn+seil: q.parent=e
    e.location=(x,.42,z); e.scale=(k,k,k); e.rotation_euler=(0,P/2 if quer else R.uniform(-.06,.06),R.uniform(0,2)); return e
keule(.5,.16,1.12,'fleisch',saat=3); rohr([(.5,.42,1.93),(.5,.42,1.8),(.54,.36,1.74),(.5,.36,1.7)],.016,'eisen')
keule(.22,2.36,.52,'rauchf',True,5).location=(.14,.4,2.32); keule(0,0,.5,'rauchf',True,9).location=(.2,.62,2.30)
def barren(x,y,z,m,rot=0,k=1):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z),rotation=(0,0,rot)); o=bpy.context.object
    for v in o.data.vertices:
        s=.80 if v.co.z>0 else 1; v.co=Vector((v.co.x*.66*s*k,v.co.y*.30*(s-.06 if v.co.z>0 else 1)*k,v.co.z*.19*k))
    return ding(o,m,.016)
for (x,y,z,r) in((4.42,.33,2.14,.08),(4.55,.62,2.14,-.05),(4.47,.45,2.335,.3)): barren(x,y,z,'stahl',r)
def bruch(o,m): return o
for i,(x,y,z,r) in enumerate(((1.3,.4,2.2,.2),(1.68,.45,2.17,.17),(1.5,.3,2.13,.12),(1.45,.55,2.38,.17),(1.74,.25,2.1,.1),(1.2,.22,2.1,.09))): fels(x,y,z,r,'kohle',i+20,.9,3)
def eisblock(x,y,z,a,saat):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z),rotation=(0,0,.32)); o=bpy.context.object; o.scale=(a,a,a*.95); bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    ding(o,'eis',.05); 
    for i in range(14): kug(x+R.uniform(-.2,.2),y+R.uniform(-.16,.16),z+R.uniform(-.2,.22),R.uniform(.008,.028),'eis',(1,1,1.6),2)
eisblock(2.48,.45,2.36,.60,1)
kisten=0
# Greifer: Messingarm mit glühendem Barren
zyl(3.5,.5,2.91,.17,.12,'eisen'); rohr([(3.5,.5,2.86),(3.5,.5,2.75)],.06,'messing'); kug(3.5,.45,2.73,.09,'eisen')
box(3.38,.45,2.60,.07,.09,.32,'messing',.012,(0,.7,0)); kug(3.27,.45,2.48,.075,'eisen')
for s in(-1,1): rohr([(3.27+s*.02,.40,2.47),(3.27+s*.26,.38,2.42),(3.30+s*.33,.38,2.26),(3.32+s*.24,.38,2.14)],.03,'messing')
barren(3.45,.42,2.19,'glut',.12,1.05)
# Erz, halb angeglüht
fels(3.48,.42,1.38,.36,'stein',4,.92,5)
for i in range(16): a,b_=R.uniform(-2.6,-.4),R.uniform(-.5,.9); fels(3.48+math.cos(a)*.30*math.cos(b_),.42+math.sin(a)*.30*math.cos(b_),1.38+math.sin(b_)*.27,R.uniform(.03,.065),'ader',i,1,2)
for i in range(9): fels(3.17+R.uniform(0,.10),.22+R.uniform(0,.3),1.2+R.uniform(0,.3),R.uniform(.04,.075),'glutk',i+60,1,2)
# Wasser im Glasballon mit Messingfassung
kug(4.5,.45,1.43,.33,'wasser',(1,1,.95),4); zyl(4.5,.45,1.82,.075,.16,'messing'); ring(4.5,.45,1.13,.21,.03,'messing'); ring(4.5,.45,1.43,.345,.014,'messing',(0,0,0))
for i in range(3): a=i*2.09+.4; rohr([(4.5+math.cos(a)*.21,.45+math.sin(a)*.21,1.13),(4.5+math.cos(a)*.28,.45+math.sin(a)*.28,1.05)],.02,'messing')
# Holz
for i,(z,y,r) in enumerate(((.20,.30,.155),(.20,.64,.15),(.47,.46,.16))):
    zyl(4.0,y,z,r,1.62,'rinde',(0,P/2,0),v=18,bev=.01); zyl(3.185,y,z,r*.93,.02,'schnitt',(0,P/2,0),v=18)
rohr([(4.0+.0,.12,.05),(4,.1,.3),(4,.3,.63),(4,.6,.62),(4,.82,.3)],.018,'seil')
# Pilze auf dem Holz
for (x,z,k) in((4.62,.62,.13),(4.44,.60,.09)): zyl(x,.4,z+k*.4,k*.32,k*1.3,'stiel',v=16); kug(x,.4,z+k*1.2,k,'kappe',(1,1,.62))
# Landschaft
bpy.ops.mesh.primitive_grid_add(x_subdivisions=220,y_subdivisions=120,size=1,location=(3,12,-1.38)); g=bpy.context.object; g.scale=(46,36,1); bpy.ops.object.transform_apply(scale=True)
for v in g.data.vertices:
    p=v.co; h=.5*noise.noise(p*.16)+.10*noise.noise(p*1.1); w=min(1,max(0,(p.y-1.8)/7)); f=noise.noise(p*3)*.05
    v.co.z=-1.36+h*(.10+w*2.6)+w*.5+f-(.11 if abs(p.y+.40)<.20 or abs(p.y-1.15)<.20 else 0)
ding(g,'boden',0,True)
def baum(x,y,h,saat):
    r=random.Random(saat); sp=[]
    def ast(p,d,l,w,t):
        q=p; pts=[tuple(p)]
        for i in range(4): d=(d+Vector((r.gauss(0,.16),r.gauss(0,.1),r.gauss(.03,.12)))).normalized(); q=q+d*l/4; pts.append(tuple(q))
        sp.append((pts,w))
        if t<4:
            for i in range(r.choice((2,2,3))): ast(q if i else Vector(pts[3]),(d+Vector((r.gauss(0,.6),r.gauss(0,.4),r.gauss(.1,.35)))).normalized(),l*r.uniform(.6,.82),w*.58,t+1)
    ast(Vector((x,y,-1.5)),Vector((0,0,1)),h*.36,h*.030,0)
    c=bpy.data.curves.new('b','CURVE'); c.dimensions='3D'; c.bevel_depth=1; c.bevel_resolution=1
    for pts,w in sp:
        s=c.splines.new('POLY'); s.points.add(len(pts)-1)
        for i,(a,b_) in enumerate(zip(s.points,pts)): a.co=(*b_,1); a.radius=w*(1-i*.09)
    o=bpy.data.objects.new('b',c); S.collection.objects.link(o); c.materials.append(M['schwarz'])
for i,(x,y,h) in enumerate(((-3.6,3.2,6.5),(-1.6,8,7.5),(9.6,3.4,7.2),(11.5,9,9),(1.5,13,8),(6.5,12,8.5),(-6,11,9),(8.6,16,10),(4,18,9),(-3.5,17,10),(-2.6,-3.4,3.2))): baum(x,y,h,i+3)
for i in range(260):
    x,y=R.uniform(-6,13),R.choice((R.uniform(-3.2,-1.0),R.uniform(1.9,5)));
    c=[]; 
    if i<150: rohr([(x,y,-1.5),(x+R.gauss(0,.05),y,-1.3),(x+R.gauss(0,.18),y,-1.42+R.uniform(.25,.6))],.008,'schwarz')
    else: fels(x,y,-1.42,R.uniform(.03,.13),'stein',i,.7,2)
# Licht
def punkt(x,y,z,f,e,r=.1):
    d=bpy.data.lights.new('p','POINT'); d.color=f; d.energy=e; d.shadow_soft_size=r; o=bpy.data.objects.new('p',d); o.location=(x,y,z); S.collection.objects.link(o)
punkt(2,.05,.85,(1,.36,.08),46,.25); punkt(3.45,.1,2.35,(1,.35,.07),13,.12); punkt(-.42,-.45,2.5,(1,.62,.28),16,.05); punkt(5.35,-.45,2.57,(1,.62,.28),16,.05); punkt(2.5,-.6,-.7,(1,.6,.26),12,.05)
punkt(2.5,.45,2.93,(1,.7,.42),5,.05)
sp=bpy.data.lights.new('s','SPOT'); sp.color=(1,.74,.42); sp.energy=1500; sp.spot_size=.62; sp.spot_blend=.6; sp.shadow_soft_size=.1; o=bpy.data.objects.new('s',sp); o.location=(7.85,.1,1.72); o.rotation_euler=(0,-P/2+.12+P,0); o.rotation_euler=Vector((1,.05,-.17)).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o)
su=bpy.data.lights.new('m','SUN'); su.color=(.42,.60,1); su.energy=3.2; su.angle=.02; o=bpy.data.objects.new('m',su); o.rotation_euler=Vector((-.62,-.52,-.62)).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o)
ar=bpy.data.lights.new('f','AREA'); ar.color=(.5,.62,1); ar.energy=170; ar.size=9; o=bpy.data.objects.new('f',ar); o.location=(0,-9,7); o.rotation_euler=(Vector((3,0,1))-o.location).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o)
W=bpy.data.worlds.new('w'); S.world=W; W.use_nodes=True; W.node_tree.nodes['Background'].inputs[0].default_value=(.012,.022,.042,1); W.node_tree.nodes['Background'].inputs[1].default_value=1
for x in(.5,1.5,2.5,3.5,4.5): punkt(x,-.28,2.96,(1,.66,.36),2.6,.04)
for x,z in((.5,1.75),(3.5,1.93),(4.5,1.93),(4.1,.93)): punkt(x,-.30,z,(1,.66,.36),2.4,.04)
punkt(2.0,-.75,.9,(1,.42,.12),16,.3); punkt(6.2,-.8,.35,(1,.4,.1),7,.1)
punkt(2.62,.86,2.40,(.45,.78,1),7,.05); punkt(4.62,.86,1.45,(.3,.9,.85),6,.05); punkt(.5,-.35,1.2,(1,.7,.45),4,.05); punkt(4,-.35,.75,(1,.66,.36),4,.05)
# Nebel
bpy.ops.mesh.primitive_cube_add(size=1,location=(3,13,4)); n=bpy.context.object; n.scale=(60,33,14); m=bpy.data.materials.new('nebel'); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); a=t.nodes.new('ShaderNodeOutputMaterial'); v=t.nodes.new('ShaderNodeVolumeScatter'); v.inputs['Color'].default_value=(.75,.85,1,1); v.inputs['Density'].default_value=.032; v.inputs['Anisotropy'].default_value=.45; t.links.new(v.outputs[0],a.inputs['Volume']); n.data.materials.append(m); n.hide_viewport=False
c=bpy.data.cameras.new('c'); c.lens=62; c.sensor_width=36; o=bpy.data.objects.new('c',c); o.location=(3.35,-21.5,2.6); o.rotation_euler=(Vector((3.35,0,1.72))-o.location).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o); S.camera=o
S.render.engine='CYCLES'; C=S.cycles; C.device='CPU'; C.max_bounces=7; C.volume_bounces=0; C.transmission_bounces=6; C.use_denoising=True; C.caustics_refractive=False; C.caustics_reflective=False; C.use_adaptive_sampling=True; C.adaptive_threshold=.03; C.sample_clamp_indirect=4
S.view_settings.view_transform='AgX'; S.view_settings.look='AgX - Medium High Contrast'; S.view_settings.exposure=.55
aus=sys.argv[-1]; br=int(sys.argv[-3]); C.samples=int(sys.argv[-2]); S.render.resolution_x=br; S.render.resolution_y=br*9//16; S.render.threads_mode='AUTO'
S.render.image_settings.file_format='PNG'; S.render.filepath=aus; bpy.ops.wm.save_as_mainfile(filepath='/tmp/stil/w.blend'); 
if '--nur' not in sys.argv: bpy.ops.render.render(write_still=True)
# Zusatzbilder: Licht auf hellem Ton (ohne Nebel) und Normalen
n.hide_render=True; C.use_denoising=True; C.samples=32
sp.energy=0
VL=S.view_layers[0]; k=bpy.data.materials.new('ton'); k.use_nodes=True; k.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.6,.6,.6,1); VL.material_override=k
S.view_settings.view_transform='Standard'; S.view_settings.look='None'; S.view_settings.exposure=.2; S.render.filepath='/tmp/stil/ton.png'; bpy.ops.render.render(write_still=True)
k=bpy.data.materials.new('nrm'); k.use_nodes=True; t=k.node_tree; t.nodes.clear(); a=t.nodes.new('ShaderNodeOutputMaterial'); e=t.nodes.new('ShaderNodeEmission'); g_=t.nodes.new('ShaderNodeNewGeometry'); q=t.nodes.new('ShaderNodeVectorMath'); q.operation='MULTIPLY_ADD'; q.inputs[1].default_value=(.5,.5,.5); q.inputs[2].default_value=(.5,.5,.5); t.links.new(g_.outputs['Normal'],q.inputs[0]); t.links.new(q.outputs[0],e.inputs[0]); t.links.new(e.outputs[0],a.inputs['Surface']); VL.material_override=k
S.view_settings.view_transform='Raw'; S.view_settings.exposure=0; C.samples=4; C.use_denoising=False; S.render.filepath='/tmp/stil/nrm.png'; bpy.ops.render.render(write_still=True)
