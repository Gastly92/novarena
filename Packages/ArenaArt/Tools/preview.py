"""Bake the exported rigid transforms."""
from pathlib import Path
import struct

import bpy
from mathutils import Matrix

from model import JOINTS, check

MAIN = ("idle", "trot", "swing", "recoil")
EXTRA = ("hilt", "thrust", "down")


def frames(root, clip):
  if clip in EXTRA:
    raw = root / (clip + ".bin")
    data = raw.read_bytes()
    layout = struct.Struct("<129f")
    check(len(data) == 132 * 516, clip)
    yield from layout.iter_unpack(data)
    return
  slot = MAIN.index(clip)
  data = (root / "motion.bin").read_bytes()
  head = struct.unpack_from("<4I", data)
  check(head == (1, 60, 132, 516), clip)
  rows = struct.iter_unpack(
    "<516f", data[16:]
  )
  for row in rows:
    drive = (0, 0, row[512], -row[513])
    start = slot * 128
    yield (*row[start:start + 128],
           drive[slot])


def piece(key, rows, faces):
  name = JOINTS[key]
  mesh = bpy.data.meshes.new(name)
  points, colors, mapping = [], [], {}
  for i, row in enumerate(rows):
    if row[10] == key:
      mapping[i] = len(points)
      points.append([
        x / 6000 for x in row[:3]
      ])
      colors.append([
        v / 255 for v in row[6:9]
      ] + [1])
  part = [
    [mapping[i] for i in tri]
    for tri in faces if tri[0] in mapping
  ]
  mesh.from_pydata(points, [], part)
  mesh.shade_smooth()
  color = mesh.color_attributes.new(
    "tint", "FLOAT_COLOR", "POINT"
  )
  for i, rgba in enumerate(colors):
    color.data[i].color = rgba
  obj = bpy.data.objects.new(name, mesh)
  scene = bpy.context.scene
  scene.collection.objects.link(obj)
  return obj


def preview(data, path, clip):
  rows, faces, _ = data
  root = Path(path).parent
  scene = bpy.context.scene
  scene.render.fps = 60
  scene.frame_start = 0
  scene.frame_end = (
    119 if clip == "trot" else 131
  )
  parts = [
    piece(i, rows, faces)
    for i in range(len(JOINTS))
  ]
  samples = frames(root, clip)
  for frame, row in enumerate(samples):
    for i, obj in enumerate(parts):
      base = i * 16
      cols = [
        row[j:j + 4]
        for j in range(base, base + 16, 4)
      ]
      m = Matrix(cols).transposed()
      m.translation.y -= row[128]
      obj.rotation_mode = "QUATERNION"
      obj.matrix_world = m
      for key in (
        "location", "rotation_quaternion"
      ):
        obj.keyframe_insert(key, frame=frame)
  scene.frame_set(0)
