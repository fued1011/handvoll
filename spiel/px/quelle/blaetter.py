"""Zerlegt die 3D-Modelle in vier Blätter je Bild: Farbe (flach, aus der Palette), Kennung (welches Teil), Richtung, Normale. sauber.py malt daraus die Bilder.
Aufruf: python3 blaetter.py dinge|wagen|orte|rahmen [name,name] -> /tmp/hs/*.npy"""
import os,sys,re,colorsys
HOLZSCHNITT=True; hier=os.path.dirname(os.path.abspath(__file__)); art=sys.argv[1]; auswahl=sys.argv[2] if len(sys.argv)>2 else None
quelle=open(os.path.join(hier,art+'.py')).read().replace("1.1,'mauer')","1.1,'eisen')").replace("1.3,'mauer')","1.3,'eisen')")
from palette import P0
F=dict(holz='braun',holzv='braund',eisen='grau',rost='graud',messing='ocker',kupfer='ziegel',stein='grau',ader='gelb',kohle='schiefer',glut='orange',glutk='orange',feuer='gelb',stahl='stahl',rinde='braun',schnitt='ocker',fleisch='rosa',rauchf='ziegel',knochen='creme',kappe='rot',stiel='creme',ziegel='ziegel',seil='ocker',leder='braun',lampe='gelb',schwarz='ink',sand='ocker',glas='tuerkis',kristall='lila',trank='rot',brandfl='orange',rune='tuerkis',schuppe='rot',schuppet='graud',fell='oliv',putz='putz',mauer='grau',dach='rot',fenster='gelb',tuch='petrol',haut='ocker',braten='orange',rot='rot',loch='ink',nadel='petrol',teig='orange',krume='creme',sack='creme',mehlw='creme',blatt='laub',bluete='rosa',honigm='gelb',stroh='gelb',bier='orange',schaum='creme',brueh='orange',zauber='lila',moos='laub',tafelm='braun',papier='creme',boden='braund',dunkel='braund',messingd='ocker',email='orange',emaild='petrol',wachs='rot',hell='creme',kglut='orange',blitz='creme')
LEUCHT={'glutk','feuer','lampe','fenster','kglut','rune','glut'}
def rgb(n): h=P0[n]; return [int(h[i:i+2],16)/255 for i in(0,2,4)]
NEU='''
import numpy as np
os.makedirs('/tmp/hs',exist_ok=True)
FL=bpy.data.materials.new('fl'); FL.use_nodes=True; _t=FL.node_tree; _t.nodes.clear(); _a=_t.nodes.new('ShaderNodeOutputMaterial'); _e=_t.nodes.new('ShaderNodeEmission'); _g=_t.nodes.new('ShaderNodeObjectInfo'); _t.links.new(_g.outputs['Color'],_e.inputs[0]); _t.links.new(_e.outputs[0],_a.inputs['Surface'])
def blatt(name,p,nn):
    S.view_layers[0].material_override=p; S.cycles.samples=nn; S.render.filepath='/tmp/hs/_t.exr'; bpy.ops.render.render(write_still=True)
    im=bpy.data.images.load('/tmp/hs/_t.exr',check_existing=False); w,h=im.size; a=np.empty(w*h*4,np.float32); im.pixels.foreach_get(a); bpy.data.images.remove(im); return a.reshape(h,w,4)[::-1].astype(np.float16)
def rendere(name,x0,z0,b,h,proben=40,fein=128,nrm=True):
    scheren()
    if name.startswith('i_'): fein=96
    else: fein=256 if not name.startswith('o_') else 256
    klein_=.13 if name.startswith('i_') else .055
    for o in list(S.objects):
        me=o.data; vs=np.array([v.co for v in me.vertices]) if o.type=='MESH' and len(me.vertices) else None
        if vs is None: bpy.data.objects.remove(o,do_unlink=True); continue
        g=vs.max(0)-vs.min(0); m=me.materials[0].name.split('.')[0] if me.materials else 'holz'
        if max(g[0],g[2])<klein_*1.0 and m in('messing','eisen','rost','loch'): bpy.data.objects.remove(o,do_unlink=True); continue
        m_=F.get(m,'braun')
        if name.startswith(('w_','lok','rad','laterne')): m_={'eisen':'petrol','rost':'petrold','grau':'petrol','stein':'petrol','kupfer':'rot','holzv':'braund'}.get(m,m_)
        if name.startswith('wr_'): m_={'holz':'wand','holzv':'wandd','boden':'wandd','eisen':'wandd','rost':'wandd','messing':'wandd'}.get(m,'wand')
        if name.startswith('o_'): m_={'stein':'mauer','mauer':'mauer','rost':'dachblau','eisen':'dachblau','holz':'braund','holzv':'braund'}.get(m,m_)
        if name=='i_runenschwert' and m in('stahl','eisen'): m_='tuerkis' if m=='stahl' else 'creme'
        o['m']=m; o['f']=rgb(m_)
        c=vs-vs.mean(0); q=c[:,[0,2]]; w,v=np.linalg.eigh(q.T@q/len(q)); d=v[:,1]; s=min(1,max(0,(math.sqrt(max(w[1],1e-9)/max(w[0],1e-9))-1.6)/1.2)); d=d if d[0]+d[1]*.01>0 else -d; o['d']=[float(d[0]*.5+.5),float(d[1]*.5+.5),float(s)]
    c=bpy.data.cameras.new('c'); c.type='ORTHO'; c.ortho_scale=max(b,h); o=bpy.data.objects.new('c',c); o.location=(x0+b/2,-30,z0+h/2); o.rotation_euler=(P/2,0,0); c.clip_end=200; S.collection.objects.link(o); S.camera=o
    S.render.engine='CYCLES'; S.cycles.use_denoising=False; S.cycles.max_bounces=0; S.render.film_transparent=True; S.render.resolution_x=round(b*fein); S.render.resolution_y=round(h*fein); S.view_settings.view_transform='Raw'
    S.render.image_settings.file_format='OPEN_EXR'; S.render.image_settings.color_mode='RGBA'
    L=[o for o in S.objects if o.type=='MESH']; r=random.Random(1); A=[]
    for o in L: o.color=(*o['f'],1)
    A.append(blatt(name,FL,12))
    if name=='i_kraut':
        for o in L: o['e']=1 if o['m']=='seil' else 0
    for i,o in enumerate(L): o.color=(.3,.3,0,1) if name=='i_kraut' and o['m']=='blatt' and i%4 else (r.random(),r.random(),1.0 if o['m'] in LEUCHT else 0.0,1)
    S.render.filter_size=.01; A.append(blatt(name,FL,1))
    for o in L: o.color=(*o['d'],1)
    A.append(blatt(name,FL,1)); A.append(blatt(name,NRM,4)); S.render.filter_size=1.5
    np.save(f'/tmp/hs/{name}.npy',np.concatenate(A,2)); print('BLATT',name,flush=True); raeume()
'''
sys.argv=[art+'.py']+([auswahl] if auswahl else [])
_open=open
def open(p,*a,**k):
    f=_open(p,*a,**k)
    if str(p).endswith('teile.py'):
        import io; return io.StringIO(f.read()+NEU)
    return f
__file__=os.path.join(hier,art+'.py'); os.makedirs('/tmp/hs',exist_ok=True)
exec(quelle)
