# Renders the power dial's movement as photographic layers, one set per clip.
#   Blender -b -P movement.py -- <finish> <layers|all> <out dir> [only frame]
# Needs shapes.json (from shapes.py) beside it. Layers, back to front: base,
# A2, A1, C, B, frame, centre. Every part sits at its true place under one fixed set of
# lights (run one finish at a time: two on one GPU take far longer);
# a layer is the whole scene with only its own parts visible to the
# camera, so the others still shade it and show in its reflections.
import bpy, json, math, os, sys
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:]
FIN, WANT, OUT = argv[0], argv[1], argv[2]
ONLY = int(argv[3]) if len(argv) > 3 else None
PX, HALF = 2, 140                   # pixels per unit; the picture spans +-140
SAMPLES = int(os.environ.get('SAMPLES', '160'))
HERE = os.path.dirname(os.path.abspath(__file__))
S = json.load(open(HERE + '/shapes.json'))
AX = S['axes']
CAM, REF = 620.0, 8.0               # camera height, plane where 1 unit = PX px
# layer: axis, half size of its cell, frames, degrees per frame
WHEELS = {'A2': (AX['A2'], 52, 30, 2.0), 'A1': (AX['A1'], 61, 30, 2.0),
          'C': (AX['C'], 26, 6, 360 / 28 / 6), 'B': (AX['B'], 38, 30, 2.0),
          'centre': ((0, 0), 53, 6, 1.0)}

def lin(h, s=1.0):
    h = h.lstrip('#')
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(s * (v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4) for v in c)

# key: toward the scene's light on screen (x, y down). card = the soft bright
# patch of sky the flats mirror; sky/hor/gnd = the rest of the world.
# patina: what the metal has aged to in the recesses and in patches.
FINISH = {
  'night': dict(wheel=(0.70, 0.485, 0.245), frame=(0.40, 0.345, 0.275), steel=(0.30, 0.305, 0.315), patina=(0.062, 0.040, 0.024),
                key=(-0.75, -0.55), card=('#ffdcae', 19.0), sun=('#ffd2a0', 1.6), sky=('#86796c', 0.60),
                hor=('#b06a34', 0.7), gnd=('#0c0907', 0.5), back=('#ff9a4a', 1.5)),
  'sunny': dict(wheel=(0.78, 0.58, 0.26), frame=(0.46, 0.42, 0.30), steel=(0.36, 0.37, 0.34), patina=(0.060, 0.058, 0.026),
                key=(-0.59, -0.81), card=('#fff0c4', 15.0), sun=('#fff0c8', 2.4), sky=('#a8b070', 0.66),
                hor=('#4c7a30', 0.8), gnd=('#0a1406', 0.5), back=('#9ed070', 1.5)),
  'rainy': dict(wheel=(0.56, 0.59, 0.61), frame=(0.38, 0.41, 0.43), steel=(0.26, 0.28, 0.30), patina=(0.05, 0.062, 0.066),
                key=(-0.32, -0.95), card=('#e4eef2', 13.0), sun=('#e6f0f4', 1.0), sky=('#9fb0b5', 0.66),
                hor=('#5c6e70', 0.7), gnd=('#12181a', 0.5), back=('#b4d8e0', 1.1)),
  'storm': dict(wheel=(0.34, 0.36, 0.39), frame=(0.20, 0.22, 0.245), steel=(0.44, 0.46, 0.50), patina=(0.032, 0.030, 0.030),
                key=(0.62, -0.78), card=('#d4e4ff', 15.0), sun=('#cfe0ff', 2.0), sky=('#75898f', 0.66),
                hor=('#94501f', 0.8), gnd=('#140d06', 0.5), back=('#ff9a50', 2.4)),
}
F = FINISH[FIN]
KEY = Vector((F['key'][0], -F['key'][1], 0)).normalized()

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = 'CYCLES'
pr = bpy.context.preferences.addons['cycles'].preferences
try:
    pr.compute_device_type = 'METAL'; pr.get_devices()
    for d in pr.devices: d.use = True
    sc.cycles.device = 'GPU'
except Exception as e: print('CPU:', e)
sc.cycles.samples = SAMPLES
sc.cycles.use_denoising = True
try: sc.cycles.denoising_use_gpu = True
except Exception: pass
sc.cycles.max_bounces = 8
sc.render.use_persistent_data = True
sc.render.film_transparent = True
sc.cycles.pixel_filter_type = 'BLACKMAN_HARRIS'
sc.cycles.filter_width = 1.2
sc.render.image_settings.file_format = 'PNG'
sc.render.image_settings.color_mode = 'RGBA'
sc.view_settings.view_transform = os.environ.get('VIEW', 'AgX')
if sc.view_settings.view_transform == 'AgX':
    sc.view_settings.look = os.environ.get('LOOK', 'AgX - Medium High Contrast')
sc.view_settings.exposure = float(os.environ.get('EXPO', '0.0'))

# ---- light ----------------------------------------------------------------
w = bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True
nt = w.node_tree; nt.nodes.clear(); N = nt.nodes.new; L = nt.links.new
tc = N('ShaderNodeTexCoord'); sep = N('ShaderNodeSeparateXYZ'); L(tc.outputs['Generated'], sep.inputs[0])
mr = N('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = -1; L(sep.outputs['Z'], mr.inputs['Value'])
rp = N('ShaderNodeValToRGB'); L(mr.outputs['Result'], rp.inputs['Fac'])
el = rp.color_ramp.elements
el[0].position = 0.44; el[0].color = lin(*F['gnd']) + (1,)
el[1].position = 1.0; el[1].color = lin(*F['sky']) + (1,)
e = el.new(0.52); e.color = lin(*F['hor']) + (1,)
e = el.new(0.72); e.color = tuple(v * 0.5 for v in lin(*F['sky'])) + (1,)
total = rp.outputs['Color']
def card(direction, colour, inner, outer):
    """A soft-edged bright patch of sky round a direction (degrees)."""
    global total
    dot = N('ShaderNodeVectorMath'); dot.operation = 'DOT_PRODUCT'
    nrm = N('ShaderNodeVectorMath'); nrm.operation = 'NORMALIZE'; L(tc.outputs['Generated'], nrm.inputs[0])
    L(nrm.outputs[0], dot.inputs[0]); dot.inputs[1].default_value = Vector(direction).normalized()
    m = N('ShaderNodeMapRange'); m.interpolation_type = 'SMOOTHSTEP'
    m.inputs['From Min'].default_value = math.cos(math.radians(outer))
    m.inputs['From Max'].default_value = math.cos(math.radians(inner))
    L(dot.outputs['Value'], m.inputs['Value'])
    sca = N('ShaderNodeVectorMath'); sca.operation = 'SCALE'; sca.inputs[0].default_value = colour
    L(m.outputs['Result'], sca.inputs['Scale'])
    add = N('ShaderNodeVectorMath'); add.operation = 'ADD'; L(total, add.inputs[0]); L(sca.outputs[0], add.inputs[1])
    total = add.outputs[0]
def toward(v, elev):
    e = math.radians(elev); return (v.x * math.cos(e), v.y * math.cos(e), math.sin(e))
UP = Vector((0, 1, 0))
card(toward(UP, 47), lin(*F['card']), 2, 13)                    # over the traces: streaks the centre ring top and foot
card(toward(KEY, 58), lin(F['card'][0], F['card'][1] * 0.24), 4, 24)   # the scene's own light
card(toward(-KEY, 22), lin(*F['back']), 6, 24)                  # the scene behind, low: rims the edges
bg = N('ShaderNodeBackground'); L(total, bg.inputs['Color'])
wo = N('ShaderNodeOutputWorld'); L(bg.outputs[0], wo.inputs[0])
ld = bpy.data.lights.new('Sun', 'SUN'); ld.energy = F['sun'][1]; ld.color = lin(F['sun'][0]); ld.angle = math.radians(16)
lo = bpy.data.objects.new('Sun', ld); sc.collection.objects.link(lo)
lo.rotation_mode = 'QUATERNION'; lo.rotation_quaternion = Vector(toward(KEY, 48)).to_track_quat('Z', 'Y')

cd = bpy.data.cameras.new('Cam'); cd.clip_end = 2000; cd.sensor_fit = 'HORIZONTAL'
cd.angle = 2 * math.atan(HALF / (CAM - REF))
co = bpy.data.objects.new('Cam', cd); co.location = (0, 0, CAM); sc.collection.objects.link(co); sc.camera = co
sc.render.resolution_x = sc.render.resolution_y = 2 * HALF * PX

# ---- metal ----------------------------------------------------------------
def metal(name, colour, rough, grain='round', aniso=0.8, groove=0.05, wear=0.06, age=0.6, swell=2.2):
    """Turned ('round', about the part's own axis), straight-brushed or
    polished metal, with the small unevenness real metal has."""
    m = bpy.data.materials.new(name); m.use_nodes = True
    t = m.node_tree; n = t.nodes.new; l = t.links.new; b = t.nodes['Principled BSDF']
    b.inputs['Metallic'].default_value = 1
    geo = n('ShaderNodeNewGeometry'); info = n('ShaderNodeObjectInfo')
    rel = n('ShaderNodeVectorMath'); rel.operation = 'SUBTRACT'
    l(geo.outputs['Position'], rel.inputs[0]); l(info.outputs['Location'], rel.inputs[1])
    # smudges: slow variation of the polish and the tone
    sm = n('ShaderNodeTexNoise'); sm.inputs['Scale'].default_value = 0.09; sm.inputs['Detail'].default_value = 5
    l(geo.outputs['Position'], sm.inputs['Vector'])
    rr = n('ShaderNodeMapRange'); rr.inputs['To Min'].default_value = max(0.02, rough - wear); rr.inputs['To Max'].default_value = rough + wear
    rr.inputs['From Min'].default_value = 0.3; rr.inputs['From Max'].default_value = 0.7
    l(sm.outputs['Fac'], rr.inputs['Value'])
    # grain: fine lines, round the axis or straight
    if grain == 'round':
        flat = n('ShaderNodeVectorMath'); flat.operation = 'MULTIPLY'; flat.inputs[1].default_value = (1, 1, 0); l(rel.outputs[0], flat.inputs[0])
        ln = n('ShaderNodeVectorMath'); ln.operation = 'LENGTH'; l(flat.outputs[0], ln.inputs[0])
        coord, dim = ln.outputs['Value'], '1D'
        cr = n('ShaderNodeVectorMath'); cr.operation = 'CROSS_PRODUCT'; cr.inputs[1].default_value = (0, 0, 1); l(rel.outputs[0], cr.inputs[0])
        nn = n('ShaderNodeVectorMath'); nn.operation = 'NORMALIZE'; l(cr.outputs[0], nn.inputs[0]); tangent = nn.outputs[0]
    else:
        d = n('ShaderNodeVectorMath'); d.operation = 'DOT_PRODUCT'; d.inputs[1].default_value = (0.42, 0.91, 0); l(geo.outputs['Position'], d.inputs[0])
        coord, dim = d.outputs['Value'], '1D'
        cx = n('ShaderNodeCombineXYZ'); cx.inputs[0].default_value = 0.91; cx.inputs[1].default_value = -0.42; tangent = cx.outputs[0]
    gn = n('ShaderNodeTexNoise'); gn.noise_dimensions = dim; gn.inputs['Scale'].default_value = 1.7; gn.inputs['Detail'].default_value = 6; gn.inputs['Roughness'].default_value = 0.8
    l(coord, gn.inputs['W'])
    if aniso:
        b.inputs['Anisotropic'].default_value = aniso; l(tangent, b.inputs['Tangent'])
        b.inputs['Anisotropic Rotation'].default_value = 0.25  # rough across the lines, as brushing leaves it
    if groove:
        bp = n('ShaderNodeBump'); bp.inputs['Strength'].default_value = 1; bp.inputs['Distance'].default_value = groove
        l(gn.outputs['Fac'], bp.inputs['Height']); l(bp.outputs['Normal'], b.inputs['Normal'])
        # Never dead flat: slow swells from hand finishing, and pits.
        sw = n('ShaderNodeTexNoise'); sw.inputs['Scale'].default_value = 0.055; sw.inputs['Detail'].default_value = 2; l(geo.outputs['Position'], sw.inputs['Vector'])
        b1 = n('ShaderNodeBump'); b1.inputs['Strength'].default_value = 1; b1.inputs['Distance'].default_value = swell; l(sw.outputs['Fac'], b1.inputs['Height'])
        pt = n('ShaderNodeTexNoise'); pt.inputs['Scale'].default_value = 0.75; pt.inputs['Detail'].default_value = 8; pt.inputs['Roughness'].default_value = 0.75; l(geo.outputs['Position'], pt.inputs['Vector'])
        b2 = n('ShaderNodeBump'); b2.inputs['Strength'].default_value = 1; b2.inputs['Distance'].default_value = 0.16 * age; l(pt.outputs['Fac'], b2.inputs['Height'])
        l(b1.outputs['Normal'], b2.inputs['Normal']); l(b2.outputs['Normal'], bp.inputs['Normal'])
    # patina: patches and grime. Dark, dull oxide gathers in the corners
    # (occlusion) and in cloudy patches; edges are rubbed back to metal.
    ao = n('ShaderNodeAmbientOcclusion'); ao.samples = 8; ao.inputs['Distance'].default_value = 3.2
    gr = n('ShaderNodeMapRange'); gr.inputs['From Min'].default_value = 0.45; gr.inputs['From Max'].default_value = 0.98
    gr.inputs['To Min'].default_value = 1; gr.inputs['To Max'].default_value = 0; l(ao.outputs['AO'], gr.inputs['Value'])
    cl = n('ShaderNodeTexNoise'); cl.inputs['Scale'].default_value = 0.17; cl.inputs['Detail'].default_value = 9; cl.inputs['Roughness'].default_value = 0.68
    l(geo.outputs['Position'], cl.inputs['Vector'])
    cm = n('ShaderNodeMapRange'); cm.inputs['From Min'].default_value = 0.38; cm.inputs['From Max'].default_value = 0.68; cm.inputs['To Max'].default_value = age
    l(cl.outputs['Fac'], cm.inputs['Value'])
    sp = n('ShaderNodeTexNoise'); sp.inputs['Scale'].default_value = 1.1; sp.inputs['Detail'].default_value = 3
    l(geo.outputs['Position'], sp.inputs['Vector'])
    sm2 = n('ShaderNodeMapRange'); sm2.inputs['From Min'].default_value = 0.62; sm2.inputs['From Max'].default_value = 0.72; sm2.inputs['To Max'].default_value = age * 0.6
    l(sp.outputs['Fac'], sm2.inputs['Value'])
    mx1 = n('ShaderNodeMath'); mx1.operation = 'MAXIMUM'; l(cm.outputs['Result'], mx1.inputs[0]); l(sm2.outputs['Result'], mx1.inputs[1])
    mx2 = n('ShaderNodeMath'); mx2.operation = 'ADD'; mx2.use_clamp = True; l(mx1.outputs[0], mx2.inputs[0])
    gs = n('ShaderNodeMath'); gs.operation = 'MULTIPLY'; gs.inputs[1].default_value = 0.9; l(gr.outputs['Result'], gs.inputs[0]); l(gs.outputs[0], mx2.inputs[1])
    # worn edges: where a rounded normal leaves the true one
    bv = n('ShaderNodeBevel'); bv.samples = 6; bv.inputs['Radius'].default_value = 0.42
    dt = n('ShaderNodeVectorMath'); dt.operation = 'DOT_PRODUCT'; l(bv.outputs[0], dt.inputs[0]); l(geo.outputs['Normal'], dt.inputs[1])
    ed = n('ShaderNodeMapRange'); ed.inputs['From Min'].default_value = 0.995; ed.inputs['From Max'].default_value = 0.90; l(dt.outputs['Value'], ed.inputs['Value'])
    er = n('ShaderNodeMath'); er.operation = 'MULTIPLY'; er.inputs[1].default_value = 0.75; l(ed.outputs['Result'], er.inputs[0])
    keep = n('ShaderNodeMath'); keep.operation = 'SUBTRACT'; keep.use_clamp = True; l(mx2.outputs[0], keep.inputs[0]); l(er.outputs[0], keep.inputs[1])
    tone = n('ShaderNodeMath'); tone.operation = 'MULTIPLY_ADD'; tone.inputs[1].default_value = 0.55; tone.inputs[2].default_value = 0.58; l(gn.outputs['Fac'], tone.inputs[0])
    bc = n('ShaderNodeVectorMath'); bc.operation = 'SCALE'; bc.inputs[0].default_value = colour; l(tone.outputs[0], bc.inputs['Scale'])
    mix = n('ShaderNodeMix'); mix.data_type = 'RGBA'; l(keep.outputs[0], mix.inputs['Factor']); l(bc.outputs[0], mix.inputs[6]); mix.inputs[7].default_value = tuple(F['patina']) + (1,)
    l(mix.outputs[2], b.inputs['Base Color'])
    ra = n('ShaderNodeMath'); ra.operation = 'MULTIPLY_ADD'; ra.use_clamp = True; ra.inputs[1].default_value = 0.26
    l(keep.outputs[0], ra.inputs[0]); l(rr.outputs['Result'], ra.inputs[2]); l(ra.outputs[0], b.inputs['Roughness'])
    return m
def plain(name, colour, metallic, rough, **k):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = tuple(colour) + (1,); b.inputs['Metallic'].default_value = metallic; b.inputs['Roughness'].default_value = rough
    for a, v in k.items(): b.inputs[a.replace('_', ' ')].default_value = v
    return m
dim = lambda c, k: tuple(v * k for v in c)
CENTRE = metal('Centre', F['wheel'], 0.27, 'round', 0.92, 0.10, 0.05, 0.50, 0.45)
WHEEL = metal('Wheel', dim(F['wheel'], 0.86), 0.32, 'round', 0.75, 0.05, 0.08, 0.85)
DEEP = metal('Deep', dim(F['wheel'], 0.60), 0.38, 'round', 0.7, 0.05, 0.08, 0.95)   # the wheels behind
STEEL = metal('Steel', F['steel'], 0.30, 'round', 0.75, 0.05, 0.06, 0.7)
FRAME = metal('Frame', F['frame'], 0.36, 'straight', 0.7, 0.05, 0.08, 0.9)
POLISH = metal('Polish', dim(tuple((a + 2 * b) / 3 for a, b in zip(F['frame'], F['wheel'])), 0.95), 0.18, 'round', 0, 0.02, 0.06, 0.7)
BLUED = plain('Blued', (0.035, 0.07, 0.30), 1, 0.2)
SLOT = plain('Slot', (0.01, 0.01, 0.012), 0.5, 0.5)
RUBY = plain('Ruby', (0.060, 0.003, 0.009), 0, 0.06, Coat_Weight=1.0, Specular_IOR_Level=0.9)
PIT = plain('Pit', (0.02, 0.008, 0.01), 0, 0.2)

# ---- parts ----------------------------------------------------------------
GROUP = {}
def solid(group, polys, z0, z1, mat, bevel=0.22, at=(0, 0), res=2):
    """Extruded outline(s), the edges chamfered inward. Input y is down."""
    cu = bpy.data.curves.new(group, 'CURVE'); cu.dimensions = '2D'; cu.fill_mode = 'BOTH'
    th = z1 - z0; b = min(bevel, th * 0.45)
    cu.extrude = th / 2 - b; cu.bevel_depth = b; cu.bevel_resolution = res; cu.offset = -b
    for poly in polys:
        for loop in poly:
            sp = cu.splines.new('POLY'); sp.points.add(len(loop) - 1)
            for i, (x, y) in enumerate(loop): sp.points[i].co = (x, -y, 0, 1)
            sp.use_cyclic_u = True; sp.use_smooth = True
    cu.materials.append(mat)
    o = bpy.data.objects.new(group, cu); o.location = (at[0], -at[1], (z0 + z1) / 2)
    sc.collection.objects.link(o); GROUP.setdefault(group, []).append(o)
    return o
def disc(r, n=96, hole=0):
    c = lambda q: [(q * math.cos(2 * math.pi * i / n), q * math.sin(2 * math.pi * i / n)) for i in range(n)]
    return [[c(r)] + ([c(hole)] if hole else [])]
def dome(group, r, z, at, mat, flat=0.5):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=48, ring_count=24, location=(at[0], -at[1], z))
    o = bpy.context.active_object; o.scale.z = flat; bpy.ops.object.shade_smooth(); o.data.materials.append(mat)
    GROUP.setdefault(group, []).append(o); return o
def screw(group, at, z, r, a, mat=None):
    solid(group, disc(r + 0.7), z - 0.35, z + 0.08, POLISH, 0.12, at)
    solid(group, disc(r, 64), z, z + 1.0, mat or BLUED, 0.38, at, 3)
    w_, l_ = 0.28, r * 0.98
    c, s = math.cos(a), math.sin(a)
    solid(group, [[[(x * c - y * s, x * s + y * c) for x, y in ((-l_, -w_), (l_, -w_), (l_, w_), (-l_, w_))]]], z + 0.8, z + 1.04, SLOT, 0.02, at)
def jewel(group, at, z, r=5.0, wide=8.2):
    """A garnet in a stepped setting, the stone domed and dark."""
    solid(group, disc(wide, 128, r + 0.9), z - 0.6, z + 1.3, POLISH, 0.75, at, 5)
    solid(group, disc(r + 1.2, 128, r - 0.25), z - 0.6, z + 0.7, POLISH, 0.4, at, 4)
    solid(group, disc(r + 0.6, 96), z - 0.7, z - 0.1, SLOT, 0.05, at)
    dome(group, r, z - 0.2, at, RUBY, 0.46)
    solid(group, disc(r * 0.46, 64, r * 0.36), z + 1.75, z + 2.06, RUBY, 0.1, at)
def polar(r, d): return (r * math.cos(math.radians(d)), r * math.sin(math.radians(d)))
P = S['parts']

X = S['extra']
# behind everything: the outer wire and the hour marks
solid('base', disc(124.4, 420, 122.9), 0, 2.4, POLISH, 0.68, res=5)
for i in range(60):
    big = i % 5 == 0
    if i in (45,): continue                                      # the middle stud sits here
    a = math.radians(i * 6); r0, r1, h = (109.8, 121.0, 1.05) if big else (113.6, 119.4, 0.34)
    c, s = math.cos(a), math.sin(a)
    solid('base', [[[(x * c - y * s, x * s + y * c) for x, y in ((r0, -h), (r1, -h), (r1, h), (r0, h))]]], 0.6, 2.0, POLISH, 0.24 if big else 0.12)

# the wheels, deepest first; B and C share a level and mesh
solid('A2', P['A2'], -8.4, -6.8, DEEP, 0.2, AX['A2']); solid('A2', disc(6, 64), -7.2, -5.6, DEEP, 0.4, AX['A2'])
solid('A1', P['A1'], -5.4, -3.8, DEEP, 0.2, AX['A1']); solid('A1', disc(6, 64), -4.2, -2.8, DEEP, 0.4, AX['A1'])
solid('B', P['B'], -2.4, -0.4, WHEEL, 0.26, AX['B'])
solid('B', disc(11.0, 128, 7.6), -1.2, 1.5, WHEEL, 0.8, AX['B'], 4)
solid('B', disc(8.4, 96), -1.4, 0.4, DEEP, 0.2, AX['B'])
solid('C', P['C'], -2.4, -0.4, STEEL, 0.26, AX['C'])

# the frame, its jewels, screw and the links the studs hang from
solid('frame', P['frame'], 0.4, 3.6, FRAME, 0.62, res=4)
solid('frame', disc(100.7, 360, 98.3), 0.2, 4.8, POLISH, 0.75, res=5)
solid('frame', disc(96.6, 360, 95.2), 0.6, 4.1, POLISH, 0.45, res=4)
jewel('frame', X['J1'], 3.8, 5.0, 8.2); jewel('frame', X['J2'], 3.8, 4.9, 7.9)
jewel('frame', AX['C'], 3.8, 4.8, 7.7); jewel('frame', AX['B'], 1.7, 4.9, 7.8)
screw('frame', X['J3'], 3.6, 4.2, 1.25, WHEEL)
screw('frame', (55.5, 25.5), 3.6, 1.6, 1.5, WHEEL)
for (x, y) in X['studs']:
    top_ = y - 19
    solid('frame', [[[(x - 1.15, top_), (x + 1.15, top_), (x + 1.15, y), (x - 1.15, y)]]], 4.6, 6.6, WHEEL, 0.7, res=5)
    solid('frame', disc(6.6, 96, 5.0), 3.0, 6.2, POLISH, 0.7, (x, top_), 5)
    dome('frame', 4.7, 4.4, (x, top_), WHEEL, 0.72)
    solid('frame', disc(5.4, 96, 2.6), 3.4, 5.6, WHEEL, 0.9, (x, y), 5)
    dome('frame', 2.5, 3.6, (x, y), WHEEL, 0.6)

# the centre wheel, on top of all of it
solid('centre', P['centre'], 5.2, 8.4, CENTRE, 0.34)
solid('centre', disc(36.2, 260, 34.4), 5.6, 8.9, POLISH, 0.55, res=5)

# As meshes the parts keep their built geometry between frames; only the
# turning wheel's transform changes.
bpy.ops.object.select_all(action='DESELECT')
for o in list(sc.objects):
    if o.type == 'CURVE':
        o.select_set(True); bpy.context.view_layer.objects.active = o
bpy.ops.object.convert(target='MESH')

# ---- pictures -------------------------------------------------------------
os.makedirs(OUT, exist_ok=True)
FULL = 2 * HALF * PX
def show(layer):
    for g, objs in GROUP.items():
        for o in objs:
            o.visible_camera = g == layer
            # a moving wheel must not leave a still shadow of its spokes
            o.hide_render = g != layer and g in ('A1', 'A2', 'B', 'C')
def lit(path):
    """Mean brightness of what's solid in a picture. The GPU denoiser now and
    then hands back a black one (at random, on this Mac's Metal)."""
    import numpy as np
    im = bpy.data.images.load(path, check_existing=False)
    a = np.empty(len(im.pixels), dtype=np.float32); im.pixels.foreach_get(a); a = a.reshape(-1, 4)
    bpy.data.images.remove(im)
    solid_ = a[a[:, 3] > 0.98]
    return float(solid_[:, :3].mean()) if len(solid_) else 0.0
def shoot(path):
    if os.path.exists(path) and lit(path) > 0.03: return   # carries on a run that was stopped
    sc.render.filepath = path
    for attempt in range(5):
        try: sc.cycles.denoising_use_gpu = attempt < 2
        except Exception: pass
        bpy.ops.render.render(write_still=True)
        if lit(path) > 0.03: return
        print('BLACK', os.path.basename(path), 'attempt', attempt + 1)
    raise SystemExit('gave up on ' + path)
layers = ['base', 'A2', 'A1', 'C', 'B', 'frame', 'centre'] if WANT == 'all' else WANT.split(',')
for layer in layers:
    show(layer)
    if layer in ('base', 'frame'):
        sc.render.use_border = False; shoot(f'{OUT}/{layer}.png'); continue
    at, half, frames, step = WHEELS[layer]
    cx, cy = round(at[0] * PX) + FULL // 2, round(at[1] * PX) + FULL // 2
    h = half * PX
    sc.render.use_border = True; sc.render.use_crop_to_border = True
    e_ = 0.01 / FULL
    sc.render.border_min_x = (cx - h) / FULL + e_; sc.render.border_max_x = (cx + h) / FULL + e_
    sc.render.border_min_y = 1 - (cy + h) / FULL + e_; sc.render.border_max_y = 1 - (cy - h) / FULL + e_
    spin = GROUP[layer]
    for k in range(frames):
        if ONLY is not None and k != ONLY: continue
        for o in spin: o.rotation_euler.z = -math.radians(k * step)
        shoot(f'{OUT}/{layer}_{k:02d}.png')
print('DONE', FIN)
