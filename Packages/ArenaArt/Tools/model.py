"""Blender bridge for rigid arena meshes."""
import hashlib
import json
from pathlib import Path
import struct
import sys

import bpy
from mathutils import Matrix

COUNT = struct.Struct("<I")
POINT = struct.Struct("<3h3b4BB2H")
FACE = struct.Struct("<3H")
JOINTS = (
  "body", "head", "ear-", "ear+",
  "foot-", "foot+", "blade", "shield",
)


def check(ok, message):
  if not ok:
    raise ValueError(message)


def read(path):
  raw = path.read_bytes()
  n, = COUNT.unpack_from(raw)
  check(0 < n <= 65536, "vertex count")
  end = COUNT.size + n * POINT.size
  check(len(raw) > end, "empty mesh")
  data = raw[COUNT.size:end]
  rows = list(POINT.iter_unpack(data))
  faces = FACE.iter_unpack(raw[end:])
  triangles, skips = [], []
  for index, tri in enumerate(faces):
    check(max(tri) < n, "bad index")
    if len(set(tri)) < 3:
      skips.append((index, tri))
    else:
      triangles.append(tri)
  return rows, triangles, skips


def shape(mesh):
  # Ignore harmless float roundoff.
  digest = hashlib.sha256()
  for v in mesh.vertices:
    xyz = quantize(
      v.co, 6000, -32768, 32767
    )
    digest.update(struct.pack("<3h", *xyz))
  for poly in mesh.polygons:
    digest.update(FACE.pack(*poly.vertices))
  return digest.hexdigest()


def build(rows, faces, skips):
  mesh = bpy.data.meshes.new("Rest")
  vertices = [
    tuple(v / 6000 for v in row[:3])
    for row in rows
  ]
  mesh.from_pydata(vertices, [], faces)
  mesh.update()
  check(not mesh.validate(), "topology")
  obj = bpy.data.objects.new("Rig", mesh)
  scene = bpy.context.scene
  scene.collection.objects.link(obj)
  bpy.context.view_layer.objects.active = obj
  obj.select_set(True)
  mesh.shade_smooth()
  mesh.attributes.new(
    "joint", "INT", "POINT"
  )
  mesh.attributes.new(
    "packed", "FLOAT_VECTOR", "POINT"
  )
  mesh.color_attributes.new(
    "tint", "FLOAT_COLOR", "POINT"
  )
  mesh.uv_layers.new(name="paint")
  tint = mesh.attributes["tint"].data
  normals = mesh.attributes["packed"].data
  bones = mesh.attributes["joint"].data
  for i, row in enumerate(rows):
    bones[i].value = row[10]
    normals[i].vector = row[3:6]
    tint[i].color = [
      x / 255 for x in row[6:10]
    ]
  uv = mesh.uv_layers.active.data
  for loop in mesh.loops:
    u, v = rows[loop.vertex_index][-2:]
    uv[loop.index].uv = (
      u / 65535, 1 - v / 65535
    )
  # Keep zero-area padding out of Blender.
  obj["rest"] = shape(mesh)
  obj["padding"] = json.dumps(skips)
  return obj


def quantize(values, scale, low, high):
  result = []
  for value in values:
    code = round(value * scale)
    check(low <= code <= high, "range")
    result.append(code)
  return result


def joints(obj):
  layer = obj.data.attributes.get("joint")
  check(
    layer and layer.domain == "POINT"
    and layer.data_type == "INT",
    "joint must be vertex integer"
  )
  ids = [v.value for v in layer.data]
  check(
    all(0 <= j < len(JOINTS) for j in ids),
    "unknown joint"
  )
  return ids


def coordinates(mesh):
  # One UV per vertex in the Metal buffer.
  layer = mesh.uv_layers.active
  check(layer is not None, "missing UV")
  pairs = {}
  for loop in mesh.loops:
    u, v = layer.data[loop.index].uv
    pair = quantize(
      (u, 1 - v), 65535, 0, 65535
    )
    i = loop.vertex_index
    check(
      pairs.setdefault(i, pair) == pair,
      f"split UV seam at vertex {i}"
    )
  check(
    len(pairs) == len(mesh.vertices),
    "remove loose vertices"
  )
  return pairs


def write_points(mesh, ids):
  n = len(mesh.vertices)
  check(0 < n <= 65536, "vertex count")
  raw = bytearray(COUNT.pack(n))
  uv = coordinates(mesh)
  tint = mesh.attributes.get("tint")
  check(
    tint and tint.domain == "POINT"
    and tint.data_type == "FLOAT_COLOR",
    "tint must be vertex float color"
  )
  old = mesh.attributes.get("packed")
  for i, v in enumerate(mesh.vertices):
    normal = (
      old.data[i].vector / 127
      if old else v.normal
    )
    check(normal.length > 0, "zero normal")
    xyz = quantize(
      v.co, 6000, -32768, 32767
    )
    norm = quantize(normal, 127, -127, 127)
    rgba = quantize(
      tint.data[i].color, 255, 0, 255
    )
    raw.extend(POINT.pack(
      *xyz, *norm, *rgba, ids[i], *uv[i]
    ))
  return raw


def pack(obj):
  check(
    obj and obj.type == "MESH"
    and obj.mode == "OBJECT",
    "select mesh in Object Mode"
  )
  scene = bpy.context.scene
  check(
    len([o for o in scene.objects
         if o.type == "MESH"]) == 1,
    "join all mesh objects first"
  )
  check(
    obj.matrix_world == Matrix.Identity(4)
    and not obj.modifiers,
    "apply transforms and modifiers"
  )
  mesh = obj.data
  ids = joints(obj)
  check(
    set(ids) == set(range(len(JOINTS))),
    "expected all eight rigid parts"
  )
  faces = []
  for poly in mesh.polygons:
    tri = tuple(poly.vertices)
    check(len(tri) == 3, "triangulate")
    check(
      len({ids[i] for i in tri}) == 1,
      "face spans multiple joints"
    )
    faces.append(tri)
  check(faces, "no triangles")
  if mesh.attributes.get("packed"):
    check(
      obj.get("rest") == shape(mesh),
      "geometry changed: remove packed "
      "attribute to rebuild normals"
    )
  raw = write_points(mesh, ids)
  for i, tri in json.loads(
    obj.get("padding", "[]")
  ):
    check(
      0 <= i <= len(faces)
      and min(tri) >= 0
      and max(tri) < len(ids)
      and len(set(tri)) < 3,
      "invalid padding"
    )
    faces.insert(i, tri)
  for tri in faces:
    raw.extend(FACE.pack(*tri))
  return raw


def main(args):
  op, *inputs, target = args
  out = Path(target).resolve()
  check(not out.exists(), "output exists")
  if op in ("unpack", "new", "preview"):
    check(out.suffix == ".blend",
          "output must end in .blend")
    bpy.ops.wm.read_factory_settings(
      use_empty=True
    )
    if op == "new":
      from starter import starter
      obj = build(*starter())
      attrs = obj.data.attributes
      attrs.remove(attrs["packed"])
      del obj["rest"]
    elif op == "unpack":
      build(*read(Path(inputs[0])))
    else:
      from preview import preview
      data = read(Path(inputs[0]))
      preview(data, *inputs)

    for area in bpy.context.screen.areas:
      if area.type == "VIEW_3D":
        view = area.spaces.active
        view.shading.color_type = "VERTEX"
    bpy.ops.wm.save_as_mainfile(
      filepath=str(out), compress=False
    )
  elif op == "pack":
    raw = pack(bpy.context.active_object)
    with out.open("xb") as stream:
      stream.write(raw)
  else:
    raise ValueError(op)


if __name__ == "__main__":
  here = Path(__file__).resolve().parent
  sys.path.insert(0, str(here))
  main(sys.argv[sys.argv.index("--") + 1:])
