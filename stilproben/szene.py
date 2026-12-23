import bpy, bmesh, math, random, sys
from mathutils import Vector, noise
R=random.Random(7)
bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene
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
 holz=mat('holz',(.20,.095,.045),.62,0,5,.55,.6,(.045,.02,.012),streck=(.35,3,3)), holzv=mat('holzv',(.17,.08,.04),.65,0,5,.55,.6,(.035,.017,.011),streck=(3,3,.35)),
 eisen=mat('eisen',(.16,.15,.155),.38,.95,9,.3,.5,(.03,.022,.02)), rost=mat('rost',(.13,.10,.095),.55,.75,5,.5,.35,(.16,.045,.015)),
 messing=mat('messing',(.50,.27,.08),.33,1,11,.15,.7,(.16,.075,.03)), kupfer=mat('kupfer',(.48,.17,.08),.32,1,6,.18,.6,(.12,.05,.04)),
 stein=mat('stein',(.13,.10,.085),.85,0,4,1,.5,(.035,.028,.028)), ader=mat('ader',(.75,.30,.07),.3,1,8,.4,.5), kohle=mat('kohle',(.035,.033,.04),.24,.2,5,1,.5,(.006,.006,.008)),
 glut=mat('glut',(.05,.02,.01),.6,.4,3.2,.5,.5,glut=((.55,.02,.0),(1,.27,.02),3.4)), glutk=mat('glutk',(.03,.02,.02),.7,0,5,1,.5,glut=((.02,.0,.0),(1,.13,.008),7)),
 feuer=mat('feuer',(1,.4,.1),.9,0,3,0,.5,glut=((1,.09,.0),(1,.33,.03),9)), stahl=mat('stahl',(.62,.66,.72),.2,1,14,.08,.8,(.30,.33,.38),streck=(1,6,6)),
 eis=mat('eis',(.62,.86,1),.13,0,2.6,.7,.5,(.35,.66,.88),trans=.45,ior=1.31), wasser=mat('wasser',(.10,.52,.56),.03,0,4,.25,.5,trans=.8,ior=1.33),
 rinde=mat('rinde',(.13,.075,.045),.9,0,6,1,.5,(.03,.018,.012),streck=(.3,2,2)), schnitt=mat('schnitt',(.55,.33,.15),.7,0,9,.3,.6,(.30,.16,.07)),
 fleisch=mat('fleisch',(.40,.055,.045),.32,0,3.4,.35,.35,(.62,.36,.28)), rauchf=mat('rauchf',(.15,.035,.015),.34,0,6,.7,.5,(.03,.010,.007)), knochen=mat('knochen',(.70,.60,.45),.5,0,7,.3,.6,(.4,.3,.2)),
 kappe=mat('kappe',(.40,.05,.025),.38,0,4,.3,.6,(.16,.02,.015)), stiel=mat('stiel',(.62,.54,.42),.7,0,6,.4,.6,(.3,.24,.17)), ziegel=mat('ziegel',(.16,.055,.035),.85,0,5,.8,.6,(.05,.02,.016)),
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
