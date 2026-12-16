import bpy


def node(tree, kind, **values):
    n = tree.nodes.new(kind)
    for key, value in values.items():
        setattr(n, key, value)
    return n


def math_node(tree, op, a, b=None):
    n = node(tree, "ShaderNodeMath", operation=op)
    for i, value in enumerate((a, b)):
        if value is None:
            continue
        if isinstance(value, (int, float)):
            n.inputs[i].default_value = value
        else:
            tree.links.new(value, n.inputs[i])
    return n.outputs[0]


def ramp(tree, source, stops):
    n = node(tree, "ShaderNodeValToRGB")
    elements = n.color_ramp.elements
    while len(elements) < len(stops):
        elements.new(0.5)
    for element, (pos, color) in zip(elements, stops):
        element.position = pos
        element.color = [(c / 255) ** 2.2 for c in color] + [1]
    tree.links.new(source, n.inputs[0])
    return n.outputs["Color"]


def noise_node(tree, coords, scale, detail=8, rough=0.65):
    mapping = node(tree, "ShaderNodeMapping")
    mapping.inputs["Scale"].default_value = scale
    tree.links.new(coords, mapping.inputs["Vector"])
    n = node(tree, "ShaderNodeTexNoise")
    n.inputs["Scale"].default_value = 1
    n.inputs["Detail"].default_value = detail
    n.inputs["Roughness"].default_value = rough
    tree.links.new(mapping.outputs["Vector"], n.inputs["Vector"])
    return n.outputs["Fac"]


def multiply(tree, a, factor):
    n = node(tree, "ShaderNodeMixRGB", blend_type="MULTIPLY")
    n.inputs[0].default_value = 1
    tree.links.new(a, n.inputs[1])
    tree.links.new(factor, n.inputs[2])
    return n.outputs[0]


def wood(name, seed, char_from=None, tint=1.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    t = m.node_tree
    bsdf = t.nodes["Principled BSDF"]
    coords = node(t, "ShaderNodeTexCoord").outputs["Object"]
    shift = node(t, "ShaderNodeVectorMath", operation="ADD")
    shift.inputs[1].default_value = (seed * 3.1, seed * 1.7, seed * 5.9)
    t.links.new(coords, shift.inputs[0])
    p = shift.outputs[0]
    grain = noise_node(t, p, (26, 26, 3.0), 10, 0.72)
    color = ramp(t, grain, [(0.32, (92, 52, 38)), (0.46, (172, 104, 70)), (0.57, (206, 138, 98)), (0.70, (244, 208, 172))])
    mottle = noise_node(t, p, (10, 10, 6), 11, 0.8)
    color = multiply(t, color, ramp(t, mottle, [(0.36, (122, 100, 92)), (0.46, (222, 206, 196)), (0.55, (255, 250, 244))]))
    knots = noise_node(t, p, (6, 6, 3.2), 5, 0.6)
    color = multiply(t, color, ramp(t, knots, [(0.34, (120, 92, 80)), (0.44, (255, 255, 255))]))
    pits = noise_node(t, p, (34, 34, 20), 6, 0.7)
    color = multiply(t, color, ramp(t, pits, [(0.32, (96, 72, 62)), (0.41, (255, 255, 255))]))
    worn = node(t, "ShaderNodeMixRGB", blend_type="MIX")
    patches = noise_node(t, p, (21, 21, 11), 9, 0.82)
    fade_in = node(t, "ShaderNodeMapRange")
    fade_in.inputs["From Min"].default_value = 0.57
    fade_in.inputs["From Max"].default_value = 0.66
    fade_in.inputs["To Max"].default_value = 0.85
    t.links.new(patches, fade_in.inputs["Value"])
    t.links.new(fade_in.outputs[0], worn.inputs[0])
    t.links.new(color, worn.inputs[1])
    worn.inputs[2].default_value = (0.58, 0.42, 0.30, 1)
    color = worn.outputs[0]
    if char_from is not None:
        z = node(t, "ShaderNodeSeparateXYZ")
        t.links.new(coords, z.inputs[0])
        ragged = noise_node(t, p, (9, 9, 6), 7, 0.75)
        amount = math_node(t, "ADD", z.outputs["Z"], math_node(t, "MULTIPLY", math_node(t, "SUBTRACT", ragged, 0.5), 1.5))
        fade = node(t, "ShaderNodeMapRange")
        fade.inputs["From Min"].default_value = char_from - 0.25
        fade.inputs["From Max"].default_value = char_from + 0.25
        t.links.new(amount, fade.inputs["Value"])
        color = multiply(t, color, ramp(t, fade.outputs[0], [(0.0, (255, 255, 255)), (1.0, (42, 30, 26))]))
    for size, low, high, tone, amount in ((34, 0.57, 0.64, (0.80, 0.66, 0.52, 1), 0.95), (27, 0.60, 0.66, (0.022, 0.012, 0.010, 1), 0.95), (11, 0.56, 0.66, (0.24, 0.20, 0.18, 1), 0.65)):
        speck = noise_node(t, p, (size, size, size * 0.42), 4, 0.7)
        gate = node(t, "ShaderNodeMapRange")
        gate.inputs["From Min"].default_value = low
        gate.inputs["From Max"].default_value = high
        gate.inputs["To Max"].default_value = amount
        t.links.new(speck, gate.inputs["Value"])
        over = node(t, "ShaderNodeMixRGB", blend_type="MIX")
        t.links.new(gate.outputs[0], over.inputs[0])
        t.links.new(color, over.inputs[1])
        over.inputs[2].default_value = tone
        color = over.outputs[0]
    if char_from is not None:
        z2 = node(t, "ShaderNodeSeparateXYZ")
        t.links.new(coords, z2.inputs[0])
        torn = noise_node(t, p, (13, 13, 9), 8, 0.8)
        level = math_node(t, "ADD", z2.outputs["Z"], math_node(t, "MULTIPLY", math_node(t, "SUBTRACT", torn, 0.5), 0.9))
        top = node(t, "ShaderNodeMapRange")
        top.inputs["From Min"].default_value = char_from + 0.05
        top.inputs["From Max"].default_value = char_from + 0.35
        t.links.new(level, top.inputs["Value"])
        color = multiply(t, color, ramp(t, top.outputs[0], [(0.0, (255, 255, 255)), (1.0, (56, 46, 44))]))
    scale = node(t, "ShaderNodeVectorMath", operation="SCALE")
    scale.inputs["Scale"].default_value = tint
    t.links.new(color, scale.inputs[0])
    t.links.new(scale.outputs[0], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.82
    bsdf.inputs["Specular IOR Level"].default_value = 0.2
    bump = node(t, "ShaderNodeBump")
    bump.inputs["Strength"].default_value = 1.0
    bump.inputs["Distance"].default_value = 0.05
    height = math_node(t, "ADD", grain, math_node(t, "ADD", math_node(t, "MULTIPLY", pits, 1.2), math_node(t, "MULTIPLY", mottle, 1.4)))
    t.links.new(height, bump.inputs["Height"])
    t.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return m
