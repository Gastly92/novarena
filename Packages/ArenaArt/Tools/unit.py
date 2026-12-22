"""Work outside the shipping asset tree."""
import argparse
import json
import math
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
from tempfile import TemporaryDirectory

from PIL import Image

TOOLS = Path(__file__).resolve().parent
ROOT = Path("Sources/ArenaArt/Assets")
ASSETS = ROOT / "gerald"
LIVE = TOOLS.parent / ASSETS
SIZE = (768, 384)
EXTRA = ("hilt", "thrust", "down")
CLIPS = (
  "idle", "trot", "swing", "recoil",
  *EXTRA,
)


def require(ok, message):
  if not ok:
    raise ValueError(message)


def blender(*args, source=None):
  cmd = [
    "blender", "-b", "--factory-startup",
    "--disable-autoexec", "-t", "2",
  ]
  if source:
    cmd.append(source.resolve())
  subprocess.run([
    *cmd, "--python-exit-code", "1",
    "-P", TOOLS / "model.py", "--", *args,
  ], check=True, env={
    **os.environ,
    "PYTHONDONTWRITEBYTECODE": "1",
  })


def key(name):
  require(
    re.fullmatch("[a-z][a-z0-9-]*", name),
    "use a lowercase unit key"
  )
  return name


def save(path, data):
  path.write_text(
    json.dumps(data, indent=2) + "\n"
  )


def create(folder, name=None):
  folder = folder.resolve()
  folder.mkdir()
  model = folder / "source.blend"
  if name is None:
    name = "gerald"
    mesh = LIVE / "oak.bin"
    blender("unpack", mesh, model)
    data = (LIVE / "paint.rgba").read_bytes()
    image = Image.frombytes(
      "RGBA", SIZE, data
    )
    data = LIVE / "manifest.json"
    info = json.loads(data.read_text())
    del info["vertices"], info["triangles"]
    copy_portrait(LIVE, folder)
  else:
    blender("new", model)
    image = Image.new("RGBA", SIZE)
    info = {
      "rig": 1, "unit": name,
      "skills": {name + ".bash": "hilt"},
      "passives": {},
    }
  image.save(folder / "paint.png")
  shutil.copytree(
    TOOLS / "Source", folder / "Source"
  )
  save(folder / "unit.json", info)


def copy_portrait(folder, out):
  path = folder / "portrait.png"
  if path.exists():
    with Image.open(path) as image:
      require(
        image.format == "PNG"
        and image.mode == "RGBA"
        and image.width == image.height * 2,
        "need two square RGBA cells"
      )
      image.load()
    shutil.copyfile(path, out / path.name)


def unique(pairs):
  obj = dict(pairs)
  require(len(obj) == len(pairs),
          "duplicate manifest field")
  return obj


def manifest(folder):
  path = folder / "unit.json"
  info = json.loads(
    path.read_text(),
    object_pairs_hook=unique
  )
  require(
    type(info["rig"]) is int
    and info["rig"] == 1, "rig version"
  )
  for field in ("skills", "passives"):
    require(isinstance(info[field], dict),
            "expected map: " + field)
  prefix = key(info["unit"]) + "."
  for name, clip in info["skills"].items():
    require(name.startswith(prefix),
            "foreign skill")
    key(name[len(prefix):])
    require(
      clip in ("swing", "thrust", "hilt",
               "token"),
      "unknown skill clip"
    )
  for name, action in (
    info["passives"].items()
  ):
    key(name)
    require(action in ("shared", "silent"),
            "unknown passive treatment")
  if "paladin" in info:
    for part in ("tip", "grip", "pommel"):
      point = info["paladin"][part]
      require(
        isinstance(point, list)
        and len(point) == 3
        and all(type(v) in (int, float)
                and math.isfinite(v)
                and abs(v) < 1e10
                for v in point),
        "invalid attachment"
      )
  return info


def motions(folder, out):
  # Use the actual app exporter with the
  # unit's scripts in a private work tree.
  with TemporaryDirectory() as tmp:
    root = Path(tmp)
    target = root / ASSETS
    target.mkdir(parents=True)
    shutil.copytree(
      folder / "Source",
      root / "Tools/Source"
    )
    subprocess.run(
      ["node", TOOLS / "export.cjs"],
      cwd=root, check=True
    )
    for name in ("motion", *EXTRA):
      file = name + ".bin"
      data = (target / file).read_bytes()
      validate(data, name)
      (out / file).write_bytes(data)


def rigid(matrix):
  # Float32 rotation columns must be
  # orthonormal and right-handed.
  eps = 1e-5
  axes = (
    matrix[:3], matrix[4:7], matrix[8:11]
  )
  for i, axis in enumerate(axes):
    if abs(math.hypot(*axis) - 1) > eps:
      return False
    for other in axes[:i]:
      dot = sum(
        a * b for a, b in zip(axis, other)
      )
      if abs(dot) > eps:
        return False
  x, y, z = axes
  cross = (
    x[1] * y[2] - x[2] * y[1],
    x[2] * y[0] - x[0] * y[2],
    x[0] * y[1] - x[1] * y[0],
  )
  return math.dist(cross, z) <= eps


def validate(data, name):
  main = name == "motion"
  if main:
    header = struct.unpack_from("<4I", data)
    require(header == (1, 60, 132, 516),
            "bad motion header")
    data = data[16:]
  width = 516 if main else 129
  require(len(data) == 132 * width * 4,
          "bad frame count")
  rows = struct.iter_unpack(
    f"<{width}f", data
  )
  for frame, row in enumerate(rows):
    require(all(map(math.isfinite, row)),
            "nonfinite motion")
    for j in range(0, width // 16 * 16, 16):
      require(
        row[j+3:j+16:4] == (0, 0, 0, 1),
        "bad joint matrix"
      )
      require(
        rigid(row[j:j + 16]),
        f"{name} frame {frame}: "
        f"non-rigid matrix {j // 16}"
      )


def preview(args):
  folder = args.folder.resolve()
  clip = args.clip
  name = clip if clip in EXTRA else "motion"
  data = folder / (name + ".bin")
  validate(data.read_bytes(), name)
  blender(
    "preview", folder / "oak.bin",
    clip, args.target.resolve()
  )


def export(folder, target):
  target = target.resolve()
  info = manifest(folder)
  paint = folder / "paint.png"
  with Image.open(paint) as im:
    require(
      im.mode == "RGBA" and im.size == SIZE,
      "need 768x384 RGBA"
    )
    atlas = im.tobytes()
  require(not target.exists(), "exists")
  with TemporaryDirectory(
    dir=target.parent
  ) as tmp:
    out = Path(tmp) / "assets"
    out.mkdir()
    mesh = out / "oak.bin"
    blender(
      "pack", mesh,
      source=folder / "source.blend"
    )
    (out / "paint.rgba").write_bytes(atlas)
    copy_portrait(folder, out)
    motions(folder, out)
    raw = mesh.read_bytes()
    n, = struct.unpack_from("<I", raw)
    info["vertices"] = n
    info["triangles"] = (
      len(raw) - 4 - n * 18
    ) // 6
    save(out / "manifest.json", info)
    out.rename(target)


def safe(path):
  require(
    not path.resolve().is_relative_to(
      TOOLS.parent / ROOT
    ),
    "use a separate work folder"
  )


def cli():
  parser = argparse.ArgumentParser()
  sub = parser.add_subparsers(required=True)
  new = sub.add_parser("new")
  new.add_argument("unit", type=key)
  new.set_defaults(
    run=lambda a: create(a.folder, a.unit)
  )
  recover = sub.add_parser("recover")
  recover.set_defaults(
    run=lambda a: create(a.folder)
  )
  pack = sub.add_parser("export")
  pack.set_defaults(
    run=lambda a: export(a.folder, a.target)
  )
  view = sub.add_parser("preview")
  view.set_defaults(run=preview)
  for cmd in (new, recover, pack, view):
    cmd.add_argument("folder", type=Path)
  view.add_argument("clip", choices=CLIPS)
  for cmd in (pack, view):
    cmd.add_argument("target", type=Path)
  args = parser.parse_args()
  if hasattr(args, "target"):
    # Never stage an experiment in the
    # resources automatically bundled
    # with the app.
    safe(args.target)
  safe(args.folder)
  args.run(args)


if __name__ == "__main__":
  cli()
