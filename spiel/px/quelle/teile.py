import bpy, bmesh, math, random, sys
from mathutils import Vector, noise
R=random.Random(7)
bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene; P=math.pi
def mat(name,farbe,rau=.6,metall=0,korn=8,tiefe=.25,flecken=.35,farbe2=None,glut=None,streck=(1,1,1),trans=0,ior=1.45,kratzer=0):
    m=bpy.data.materials.new(name); m.use_nodes=True; n=m.node_tree.nodes; l=m.node_tree.links; b=n['Principled BSDF']
    b.inputs['Metallic'].default_value=metall; b.inputs['Roughness'].default_value=rau; b.inputs['IOR'].default_value=ior
    if trans: b.inputs['Transmission Weight'].default_value=trans
    tc=n.new('ShaderNodeTexCoord'); mp=n.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=streck; l.new(tc.outputs['Object'],mp.inputs['Vector'])
    t=n.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value=korn; t.inputs['Detail'].default_value=9; t.inputs['Roughness'].default_value=.68; l.new(mp.outputs[0],t.inputs['Vector'])
    r=n.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position=.5-flecken*.5; r.color_ramp.elements[1].position=.5+flecken*.5
    f2=farbe2 or [c*.35 for c in farbe]; r.color_ramp.elements[0].color=(*f2,1); r.color_ramp.elements[1].color=(*farbe,1); l.new(t.outputs[0],r.inputs[0]); l.new(r.outputs[0],b.inputs['Base Color'])
    bu=n.new('ShaderNodeBump'); bu.inputs['Strength'].default_value=tiefe; bu.inputs['Distance'].default_value=.04; l.new(t.outputs[0],bu.inputs['Height']); l.new(bu.outputs[0],b.inputs['Normal'])
    if not trans:
        mr=n.new('ShaderNodeMapRange'); mr.inputs['To Min'].default_value=min(1,rau*1.35); mr.inputs['To Max'].default_value=rau*.7; l.new(t.outputs[0],mr.inputs[0]); l.new(mr.outputs[0],b.inputs['Roughness'])
    if glut:
        (c1,c2,k)=glut; e=n.new('ShaderNodeValToRGB'); e.color_ramp.elements[0].position=.36; e.color_ramp.elements[1].position=.62; e.color_ramp.elements[0].color=(*c1,1); e.color_ramp.elements[1].color=(*c2,1); l.new(t.outputs[0],e.inputs[0]); l.new(e.outputs[0],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=k
    return m
M=dict(
 holz=mat('holz',(.34,.17,.085),.62,0,5,.55,.6,(.045,.02,.012),streck=(.35,3,3)), holzv=mat('holzv',(.26,.125,.065),.65,0,5,.55,.6,(.035,.017,.011),streck=(3,3,.35)),
 eisen=mat('eisen',(.30,.29,.31),.45,.55,9,.3,.5,(.03,.022,.02)), rost=mat('rost',(.27,.20,.18),.6,.4,5,.5,.35,(.16,.045,.015)),
 messing=mat('messing',(.80,.46,.14),.38,.55,11,.15,.7,(.16,.075,.03)), kupfer=mat('kupfer',(.70,.27,.13),.36,.55,6,.18,.6,(.12,.05,.04)),
 stein=mat('stein',(.36,.27,.22),.85,0,3,1,.5,(.13,.10,.095)), ader=mat('ader',(.75,.30,.07),.3,1,8,.4,.5), kohle=mat('kohle',(.10,.10,.125),.24,.2,5,1,.5,(.03,.03,.042)),
 glut=mat('glut',(.05,.02,.01),.6,.4,3.2,.5,.5,glut=((.55,.02,.0),(1,.27,.02),3.4)), glutk=mat('glutk',(.03,.02,.02),.7,0,5,1,.5,glut=((.02,.0,.0),(1,.13,.008),7)),
 feuer=mat('feuer',(1,.4,.1),.9,0,3,0,.5,glut=((1,.09,.0),(1,.33,.03),9)), stahl=mat('stahl',(.72,.80,.90),.25,.6,14,.08,.8,(.30,.33,.38),streck=(1,6,6)),
 eis=mat('eis',(.70,.90,1),.16,0,2.4,.6,.5,(.38,.68,.90)), wasser=mat('wasser',(.10,.52,.56),.03,0,4,.25,.5,trans=.8,ior=1.33),
 rinde=mat('rinde',(.36,.21,.12),.9,0,6,1,.5,(.12,.07,.045),streck=(.3,2,2)), schnitt=mat('schnitt',(.55,.33,.15),.7,0,9,.3,.6,(.30,.16,.07)),
 fleisch=mat('fleisch',(.70,.15,.13),.35,0,3,.35,.35,(.85,.52,.44)), rauchf=mat('rauchf',(.34,.095,.045),.34,0,6,.7,.5,(.13,.035,.022)), knochen=mat('knochen',(.70,.60,.45),.5,0,7,.3,.6,(.4,.3,.2)),
 kappe=mat('kappe',(.40,.05,.025),.38,0,4,.3,.6,(.16,.02,.015)), stiel=mat('stiel',(.62,.54,.42),.7,0,6,.4,.6,(.3,.24,.17)), ziegel=mat('ziegel',(.42,.15,.095),.85,0,5,.8,.6,(.20,.075,.06)),
 seil=mat('seil',(.36,.26,.14),.9,0,20,1,.6), leder=mat('leder',(.11,.045,.025),.55,0,8,.5,.6), boden=mat('boden',(.055,.045,.05),.95,0,3,1,.6,(.015,.013,.018)), lampe=mat('lampe',(1,.6,.2),.5,0,3,0,.5,glut=((1,.45,.12),(1,.6,.22),16)), schwarz=mat('schwarz',(.012,.012,.018),.9,0,3,.5,.5))
def ding(o,m,bev=0,glatt=False):
    o.data.materials.append(M[m])
    if bev: q=o.modifiers.new('b','BEVEL'); q.width=bev; q.segments=2; q.limit_method='ANGLE'
    if glatt:
        for p in o.data.polygons: p.use_smooth=True
    return o
def box(x,y,z,a,b,c,m,bev=.012,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z),rotation=rot); o=bpy.context.object; o.scale=(a,b,c); bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); return ding(o,m,bev)
def zyl(x,y,z,r,h,m,rot=(0,0,0),r2=None,v=40,bev=.008):
    bpy.ops.mesh.primitive_cone_add(vertices=v,radius1=r,radius2=r if r2 is None else r2,depth=h,location=(x,y,z),rotation=rot); return ding(bpy.context.object,m,bev,False)
def kug(x,y,z,r,m,s=(1,1,1),sub=3):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub,radius=r,location=(x,y,z)); o=bpy.context.object; o.scale=s; return ding(o,m,0,True)
def ring(x,y,z,r,d,m,rot=(0,0,0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=d,location=(x,y,z),rotation=rot,major_segments=48,minor_segments=10); return ding(bpy.context.object,m,0,True)
def rohr(pts,r,m):
    c=bpy.data.curves.new('c','CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=4; s=c.splines.new('NURBS'); s.points.add(len(pts)-1); s.use_endpoint_u=True; s.order_u=3
    for p,q in zip(s.points,pts): p.co=(*q,1)
    o=bpy.data.objects.new('r',c); S.collection.objects.link(o); c.materials.append(M[m]); return o
def fels(x,y,z,r,m,saat,platt=.8,sub=4,rau=.35):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub,radius=r,location=(x,y,z)); o=bpy.context.object; rr=random.Random(saat); eb=[(Vector((rr.gauss(0,1),rr.gauss(0,1),rr.gauss(0,1))).normalized(),r*rr.uniform(.66,.95)) for _ in range(16)]
    for v in o.data.vertices:
        for n_,d in eb:
            k=v.co.dot(n_)-d
            if k>0: v.co-=n_*k
        v.co*=1+rau*.12*noise.noise(v.co*7/r*.3+Vector((saat,0,0))); v.co.z*=platt
    return ding(o,m,0,False)

M.update(sand=mat('sand',(.80,.62,.34),.95,0,14,.7,.5,(.55,.38,.18)),glas=mat('glas',(.55,.85,.80),.08,0,3,.15,.6,(.35,.65,.66),trans=.35),kristall=mat('kristall',(.72,.48,.95),.10,0,3,.2,.6,(.40,.20,.72)),kglut=mat('kglut',(.3,.05,.02),.2,0,3,.2,.5,glut=((.75,.06,.0),(1,.42,.05),3.2)),kfrost=mat('kfrost',(.3,.6,.9),.15,0,3,.2,.5,glut=((.05,.25,.7),(.45,.85,1),1.7)),trank=mat('trank',(.85,.10,.16),.12,0,4,.1,.5,glut=((.35,.0,.02),(.8,.05,.08),.9)),brandfl=mat('brandfl',(.9,.4,.05),.12,0,4,.1,.5,glut=((.8,.12,.0),(1,.45,.05),2.4)),rune=mat('rune',(.5,.2,.9),.3,0,4,.1,.5,glut=((.45,.12,1),(.75,.45,1),5)),schuppe=mat('schuppe',(.55,.12,.06),.35,0,7,.8,.5,(.20,.03,.03)),schuppet=mat('schuppet',(.28,.30,.34),.6,0,7,.8,.5,(.12,.13,.16)),fell=mat('fell',(.20,.24,.16),.9,0,11,1,.6,(.07,.09,.07)),putz=mat('putz',(.52,.44,.36),.9,0,3,.6,.5,(.32,.26,.23)),mauer=mat('mauer',(.34,.34,.38),.9,0,3,.9,.5,(.17,.17,.21)),dach=mat('dach',(.36,.14,.11),.8,0,6,.8,.5,(.16,.06,.06)),fenster=mat('fenster',(1,.6,.2),.5,0,3,0,.5,glut=((1,.36,.06),(1,.55,.16),3.5)),tuch=mat('tuch',(.16,.17,.24),.95,0,6,.6,.5,(.06,.06,.10)),haut=mat('haut',(.55,.32,.22),.7),blitz=mat('blitz',(.5,.8,1),.3,0,3,0,.5,glut=((.3,.6,1),(.9,.97,1),9)),braten=mat('braten',(.66,.34,.12),.35,0,5,.5,.5,(.36,.15,.05)),faul=mat('faul',(.38,.42,.16),.5,0,4,.8,.4,(.14,.18,.08)),asche=mat('asche',(.50,.48,.48),.95,0,7,1,.6,(.24,.22,.24)),schlamm=mat('schlamm',(.24,.18,.12),.3,0,4,.9,.6,(.10,.075,.055)),roh=mat('roh',(.38,.36,.38),.5,.4,5,.6,.5,(.30,.14,.08)),trocken=mat('trocken',(.66,.44,.20),.6,0,4,.7,.6,(.36,.21,.09)),rot=mat('rot',(.62,.07,.05),.5,0,8,.3,.6),loch=mat('loch',(.02,.012,.014),.9),brand=mat('brand',(.05,.03,.03),.8,0,3.2,1,.5,glut=((.0,.0,.0),(1,.16,.01),5)),nadel=mat('nadel',(.05,.065,.07),.95,0,5,.8,.6))
def raeume():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o,do_unlink=True)
def scheren(k=.17):
    """Alles in echte Netze verwandeln und leicht von oben zeigen, ohne dass das Raster schrumpft: Tiefe schiebt nach oben."""
    from mathutils import Matrix
    dg=bpy.context.evaluated_depsgraph_get(); neu=[]
    for o in list(S.objects):
        if o.type in('MESH','CURVE','FONT'):
            me=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); w=o.matrix_world.copy(); me.transform(w); A=Matrix.Identity(4); A[2][1]=k; me.transform(A)
            if not me.materials and o.data.materials: me.materials.append(o.data.materials[0])
            neu.append(bpy.data.objects.new('n',me)); bpy.data.objects.remove(o,do_unlink=True)
        elif o.type=='EMPTY': pass
    for o in list(S.objects): bpy.data.objects.remove(o,do_unlink=True)
    for o in neu: S.collection.objects.link(o)
NRM=bpy.data.materials.new('nrm'); NRM.use_nodes=True; _t=NRM.node_tree; _t.nodes.clear(); _a=_t.nodes.new('ShaderNodeOutputMaterial'); _e=_t.nodes.new('ShaderNodeEmission'); _g=_t.nodes.new('ShaderNodeNewGeometry'); _q=_t.nodes.new('ShaderNodeVectorMath'); _q.operation='MULTIPLY_ADD'; _q.inputs[1].default_value=(.5,.5,.5); _q.inputs[2].default_value=(.5,.5,.5); _t.links.new(_g.outputs['Normal'],_q.inputs[0]); _t.links.new(_q.outputs[0],_e.inputs[0]); _t.links.new(_e.outputs[0],_a.inputs['Surface'])
def rendere(name,x0,z0,b,h,proben=40,fein=128,nrm=True):
    """Orthogonal von vorn; ein Feld = 1 Einheit = fein Pixel."""
    scheren()
    W=bpy.data.worlds.get('u') or bpy.data.worlds.new('u'); S.world=W; W.use_nodes=True; W.node_tree.nodes['Background'].inputs[0].default_value=(.62,.70,.92,1); W.node_tree.nodes['Background'].inputs[1].default_value=.55
    for r_,f_,e_ in(((.62,.60,-.95),(1,.93,.82),3.1),((-.9,.5,-.1),(.55,.70,1),1.0)):
        su=bpy.data.lights.new('m','SUN'); su.color=f_; su.energy=e_; su.angle=.12; o=bpy.data.objects.new('m',su); o.rotation_euler=Vector(r_).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o)
    c=bpy.data.cameras.new('c'); c.type='ORTHO'; c.ortho_scale=max(b,h); o=bpy.data.objects.new('c',c); o.location=(x0+b/2,-30,z0+h/2); o.rotation_euler=(P/2,0,0); c.clip_end=200; S.collection.objects.link(o); S.camera=o
    S.render.engine='CYCLES'; C=S.cycles; C.samples=proben; C.use_denoising=True; C.max_bounces=4; S.render.film_transparent=True; S.render.resolution_x=round(b*fein); S.render.resolution_y=round(h*fein); S.render.filter_size=.8 if hasattr(S.render,'filter_size') else 1
    S.render.image_settings.file_format='PNG'; S.render.image_settings.color_mode='RGBA'; S.view_settings.view_transform='Standard'; S.view_settings.look='None'; S.view_layers[0].material_override=None
    S.render.filepath=f'/tmp/px/{name}.png'; bpy.ops.render.render(write_still=True)
    if nrm:
        S.view_layers[0].material_override=NRM; S.view_settings.view_transform='Raw'; C.samples=6; C.use_denoising=False; S.render.filepath=f'/tmp/px/{name}_n.png'; bpy.ops.render.render(write_still=True); S.view_layers[0].material_override=None
    raeume()
