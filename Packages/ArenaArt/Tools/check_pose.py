"""Blender side of test_unit.py."""
from pathlib import Path
import struct
import sys

import bpy

tools = Path(__file__).resolve().parent
sys.path.insert(0, str(tools))
from model import JOINTS, check, pack


def inspect(root, source):
  scene = bpy.context.scene
  check(len(scene.objects) == 8, "parts")
  raw = (root / "hilt.bin").read_bytes()
  for frame in (0, 19, 31, 50, 131):
    scene.frame_set(frame)
    row = struct.unpack_from(
      "<129f", raw, frame * 516
    )
    for i, part in enumerate(JOINTS):
      mat = scene.objects[part].matrix_world
      for j in range(16):
        expected = row[16 * i + j]
        if j == 13:
          expected -= row[128]
        actual = mat[j % 4][j // 4]
        check(
          abs(expected - actual) < 1e-5,
          f"{part} frame {frame} field {j}"
        )
  bpy.ops.wm.open_mainfile(
    filepath=str(source / "source.blend"),
    use_scripts=False
  )
  obj = bpy.context.active_object
  joint = obj.data.attributes["joint"]
  for invalid in (8, 1):
    joint.data[0].value = invalid
    try:
      pack(obj)
    except ValueError as error:
      print("Rejected:", error)
    else:
      raise AssertionError("invalid joint")


args = sys.argv[sys.argv.index("--") + 1:]
inspect(*map(Path, args))
