"""Run with python3 Tools/test_unit.py."""
import json
from pathlib import Path
import shutil
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

import unit


def run(*args):
  subprocess.run([
    sys.executable, unit.TOOLS / "unit.py",
    *args
  ], check=True)


class Pipeline(unittest.TestCase):
  def setUp(self):
    temp = TemporaryDirectory()
    self.addCleanup(temp.cleanup)
    self.root = Path(temp.name)

  def test_gerald(self):
    source = self.root / "gerald"
    out = self.root / "export"
    run("recover", source)
    run("export", source, out)
    for name in (
      "oak.bin", "paint.rgba", "motion.bin",
      "thrust.bin", "hilt.bin", "down.bin",
      "manifest.json", "portrait.png",
    ):
      self.assertTrue(
        (out / name).read_bytes()
        == (unit.LIVE / name).read_bytes(),
        name
      )
    # Run the app's own checks in isolation.
    stage = self.root / unit.ASSETS
    shutil.copytree(out, stage)
    subprocess.run([
      "node", unit.TOOLS / "check.cjs"
    ], cwd=self.root, check=True)

  def test_second_model(self):
    source = self.root / "dummy"
    out = self.root / "export"
    run("new", "dummy", source)
    path = source / "unit.json"
    info = unit.manifest(source)
    info["skills"]["dummy.wait"] = "token"
    unit.save(path, info)
    # Change one motion in this unit only.
    script = source / "Source/finish.js"
    with script.open("a") as tail:
      tail.write("""
const original = finish
finish = (frame, kind) => {
  const row = original(frame, kind)
  if (kind === 'hilt') row[128] *= .5
  return row
}
""")
    run("export", source, out)
    self.assertFalse(
      (out / "portrait.png").exists()
    )
    data = (out / "manifest.json")
    generated = json.loads(data.read_text())
    self.assertEqual(
      generated["skills"], info["skills"]
    )
    self.assertEqual(
      generated["vertices"], 48
    )
    self.assertEqual(
      generated["triangles"], 64
    )
    data = (out / "hilt.bin").read_bytes()
    drive, = struct.unpack_from(
      "<f", data, 4 * (31 * 129 + 128)
    )
    original = unit.LIVE / "hilt.bin"
    expected, = struct.unpack_from(
      "<f", original.read_bytes(),
      4 * (31 * 129 + 128)
    )
    self.assertGreater(expected, 0)
    self.assertAlmostEqual(
      drive, expected / 2
    )
    preview = self.root / "pose.blend"
    run("preview", out, "hilt", preview)
    subprocess.run([
      "blender", "-b", "--factory-startup",
      "--disable-autoexec", preview,
      "--python-exit-code", "1",
      "-P", unit.TOOLS / "check_pose.py",
      "--", out, source
    ], check=True)
    with self.assertRaises(ValueError):
      unit.export(source, out)

  def test_rigid_motion(self):
    # Alter a single joint at contact.
    # The main file has 32 matrices per
    # frame, an extra clip has eight.
    for name, width, header in (
      ("motion", 516, 16), ("down", 129, 0)
    ):
      file = unit.LIVE / (name + ".bin")
      raw = file.read_bytes()
      last = width // 16 - 1
      start = 31 * width + last * 16
      offset = header + 4 * start
      for case, axis in (
        ("scale", (2, 0, 0)),
        ("shear", (.8, .6, 0)),
        ("reflection", (-1, 0, 0)),
        ("singular", (0, 0, 0)),
      ):
        with self.subTest(name, bad=case):
          data = bytearray(raw)
          struct.pack_into(
            "<16f", data, offset,
            *axis, 0, 0, 1, 0, 0,
            0, 0, 1, 0, 2, 3, 4, 1
          )
          with self.assertRaisesRegex(
            ValueError, "non-rigid matrix"
          ):
            unit.validate(data, name)

  def test_bad_inputs(self):
    with self.assertRaises(ValueError):
      unit.safe(unit.LIVE / "trial")
    with self.assertRaises(ValueError):
      unit.safe(unit.LIVE.parent / "dummy")
    with self.assertRaises(ValueError):
      unit.key("../other")
    path = self.root / "unit.json"
    for skills in (
      '{"a.hit":"hilt","a.hit":"swing"}',
      '{"a.hit":"missing"}',
      '{"b.hit":"hilt"}',
    ):
      path.write_text(
        '{"unit":"a","rig":1,"skills":'
        + skills + ',"passives":{}}'
      )
      with self.assertRaises(ValueError):
        unit.manifest(self.root)
    data = (unit.LIVE / "down.bin")
    raw = bytearray(data.read_bytes())
    with self.assertRaises(ValueError):
      unit.validate(raw[:-4], "down")
    for offset, value in (
      (3, 1), (128, float("nan"))
    ):
      changed = raw.copy()
      struct.pack_into(
        "<f", changed, 4 * offset, value
      )
      with self.assertRaises(ValueError):
        unit.validate(changed, "down")


if __name__ == "__main__":
  unittest.main()
