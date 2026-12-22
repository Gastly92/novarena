# Unit animation handoff

Start here for production work. See the
[art plan](../../ARTWORK.md) for visual
direction, approval and phone checks.

**What works today.** Recover Gerald,
edit or build an eight-part figure,
export the mesh, texture and seven clips,
and scrub them in Blender. These tools
run on a development machine. The iPhone
app uses Swift, Metal and SpriteKit.

**Where integration starts.** Gerald is
the one native model. A pack on disk
does not register a new unit. Follow
[the native steps](#native-integration)
before enabling a second one. The
[larger package proposal][packs]
is a roadmap.

## First ten minutes

Use a clean checkout. Run from
`Packages/ArenaArt` unless shown otherwise.
Tested with Blender 4.3.2, Node 24.24.0
and Pillow 13.0.0. Use Python 3.10+ with
a compatible Pillow build. Blender uses
its own Python. Only run trusted motion
sources. The Node exporter executes JS.

```sh
cd Packages/ArenaArt
blender --version
node --version
python3 -c 'import PIL; print(PIL.__version__)'
node Tools/check.cjs
python3 -B Tools/test_unit.py
```

If Pillow is missing, use a virtual
environment outside the checkout.

```sh
python3 -m venv /tmp/arena-venv
. /tmp/arena-venv/bin/activate
python3 -m pip install Pillow
```

The Python suite uses temporary folders.
It recovers and re-exports Gerald, compares
all six files byte for byte and runs the
Node checker against that export. Then
it builds a separate model, changes its
lunge, opens the baked preview and checks
all eight matrices on five frames. Bad
joints, mixed faces, duplicate keys,
corrupt motion and overwrites must fail.
This suite runs locally. The iOS workflow
does not install Blender.

## Recover Gerald

```sh
work=$(mktemp -d)
python3 Tools/unit.py recover "$work/gerald"
python3 Tools/unit.py export "$work/gerald" "$work/pack"
python3 Tools/unit.py preview "$work/pack" swing "$work/swing.blend"
blender "$work/swing.blend"
```

Use a fresh output path at each step.
The source folder holds `source.blend`,
`paint.png`, `unit.json` and `Source/`.
The Blender file reconstructs the final
triangles, UVs, vertex tint, normals and
joint assignments. The original sculpt,
paint layers and modifier history cannot
be recovered from these files.

For motion-only work on Gerald, edit
`Tools/Source` in this repository and run
the two commands below. The exporter
writes to the bundled Assets folder.

```sh
node Tools/export.cjs
node Tools/check.cjs
git diff --stat
```

For model work, edit the recovered
source folder and export to a new folder.
Compare it to `Sources/ArenaArt/Assets`.
Copy back only the intended binaries.
Port any edited scripts to `Tools/Source`.
If topology changed, update the mesh
counts in `Gerald.swift` and
`Tools/check.cjs` together. Run both
test commands again before pushing.
Keep the original editable work and its
revision with the unit brief.

## Start another unit

```sh
work=$(mktemp -d)
python3 Tools/unit.py new dummy "$work/dummy"
python3 Tools/unit.py export "$work/dummy" "$work/out"
python3 Tools/unit.py preview "$work/out" hilt "$work/hilt.blend"
blender "$work/dummy/source.blend"
```

Replace `dummy` with a lowercase key.
The starter is a fitting model of eight
octahedra on Gerald's rig. It borrows
the motion scripts for an immediate test.
The sample bash binding is provisional.
Replace it and the geometry. Keep source,
runtime export and review evidence in
separate folders. Copy the
[brief](BRIEF.md) into your unit folder.
Record the exact revision used for tools,
rules and art before handoff.

### Build the mesh

In Blender, use one active mesh in
Object Mode. Apply modifiers and object
transforms. Join the parts, keeping
vertices separate between moving pieces.
Triangulate. Ground is Z = 0. Put the
origin between the feet. Forward is
negative Y and up is positive Z.

Use Mesh Data → Attributes. The integer
Point attribute `joint` selects exactly
one rigid transform per vertex. Select a
whole part in Edit Mode, make `joint`
active, then use Set Attribute to assign
the index. The sign is the rest X side.

| Index | Part | Example pivot from the source scripts |
|---|---|---|
| 0 | torso | (0, 0, 0.84) |
| 1 | head | (0, 0, 2.31) |
| 2, 3 | ears, − then + | (±0.61, 0.12, 3.04) |
| 4, 5 | feet, − then + | (±0.64, ∓0.1, 0.13) |
| 6 | sword arm | (−0.86, −0.13, 1.82) |
| 7 | shield arm | (0.86, −0.13, 1.82) |

All eight indices must occur. A triangle
cannot span two joints. Keep vertices
within ±5.46 units, with no loose points.
Split hard edges and UV seams physically.
Use at most 65,536 vertices. A figure
needing skin weights, more parts or
moving attachments needs a rig change.

For recovered meshes, `packed` preserves
the original quantized normals. Delete
this attribute after changing the shape
to use Blender's vertex normals. Delete
the object's `padding` custom property
when changing topology. It stores the 66
repeated-index triangles omitted from
Gerald's editable mesh for a clean import.

### Paint

Use a Point-domain Float Color attribute
named `tint`. RGB supplies the base color.
The active UV map samples `paint.png`.
Unwrap the starter before painting. Keep
UVs in [0, 1]. The bridge flips V.
Use 768 × 384, 8-bit RGBA. Texture alpha
times tint alpha controls the painted
overlay. Tint alpha zero leaves the base
color visible. The shader draws an opaque
surface. See `Gerald.metal` for lighting.
The preview shows vertex colors and
motion, without Metal paint or effects.

### Animate

Change the unit's own `Source/` files.
The exporter samples procedural poses.
Keys on the preview timeline are outputs.
Each joint matrix maps rest space to
posed space. Compose parent and child via
`chain(parent, child)`. Adjust the pivots
in every clip using that body part.

Use rotation and translation only.
Export and preview check unit length,
orthogonality and right-handedness
within 1e-5. A non-rigid matrix error
names the file, frame and matrix slot.
Fix the source transform before export.
Blender keys location and rotation.

| Preview key | File | Edit |
|---|---|---|
| idle, trot | rig.js | pose, stride, foot lift, ear lag |
| swing | swing.js | windup, sword path, follow-through |
| recoil | reaction.js | hit hold, reaction and shared clock |
| thrust, hilt, down | finish.js | arm, shield, drive and fall |

Preview any listed key with `preview`.
Scrub 0, 19, 31, 38, 50 and 131. Trot
loops at 120. The preview plays source
samples at 60 Hz with local forward
drive. The app applies clip speed, reach,
camera and battle pace separately.
Check frame 31 at both ranges. At 50
the hand may return while the impact
effect must stay at the hit.

### Pack contract

`unit.json` is a tooling record.
Use rig 1 and a stable unit key. Map
each active ID under `skills` to swing,
thrust, hilt or token. Keys use
`unit-key.skill-key`. Map passive names
under `passives` to shared or silent.
These record intended behavior. Check
the list against RuleSteward manually.
The exporter checks syntax and writes
counts in `manifest.json`. The native app
does not parse this file.

Each unit has its own output directory.
Keep the legacy filenames inside it.
All packed numbers are little-endian.

| File | Layout |
|---|---|
| oak.bin | UInt32 vertex count, 18 bytes per vertex, then triangles of three UInt16 indices |
| paint.rgba | 768 × 384 straight RGBA8, top row first |
| motion.bin | Four UInt32 values (1, 60, 132, 516), then 132 rows of 516 floats |
| thrust.bin, hilt.bin, down.bin | No header. 132 rows of 128 joint floats and one drive float |

Vertex offsets match `knight` in Metal.

| Byte | Field |
|---|---|
| 0 | xyz, three Int16 divided by 6000 |
| 6 | normal, three Int8 divided by 127 |
| 9 | RGBA tint, four UInt8 |
| 13 | joint, UInt8 |
| 14 | uv, two UInt16 divided by 65535 |

The main row holds idle, trot, swing and
recoil, each eight column-major 4 × 4
Float32 matrices. The last four floats
are forward drive, recoil distance,
action time and padding. Never reorder
the first four cases in `Gerald.Clip`.

## Native integration

Use a separate integration PR after the
first motion proof. The following is the
current code map and the work a second
native unit requires.

1. **Rules.** Assign stable unit and
   ability `contentID` values in
   `Packages/RuleSteward`. Compare the
   exported manifest to those keys.
   Preserve unit instance IDs for target
   selection. Run the rule tests if the
   definitions change.
2. **Resources.** Stage the six binaries
   under a distinct folder in
   `Sources/ArenaArt/Assets`. SwiftPM
   copies that tree. Keep Gerald's root
   files intact. Make `Gerald.read`,
   `ExtraMotion` and `Painter` accept a
   per-unit asset descriptor. Use the
   exported vertex and triangle counts
   for that unit. Expected byte count is
   4 + 18 × vertices + 6 × triangles.
   Check the header, bounds and buffer
   sizes before uploading to Metal.
3. **Selection.** Replace the Gerald-only
   set from `BattleMotion.knights` with
   instance ID → art key. Pass it through
   `ArenaDrawing`, `ArenaPaint` and
   `BattlePlayer.Piece`. Cache immutable
   painter resources per art key. Keep
   `PortraitBuffer`, pose clocks and
   facing separate per battle instance.
   Fall back to the token for unknown
   or unavailable art.
4. **Actions.** In `BattleMotion.perform`
   and `strike`, resolve the unit key
   together with its ability ID. See
   `Gerald.Clip.bindings` in
   `ExtraMotion.swift`. Token skills keep
   the resolved hit and reaction. Never
   select a clip by display name or slot.
   Queue the actual recipient after
   interception. Keep all gameplay and
   damage decisions in RuleSteward.
5. **Effects.** Record blade tip, grip
   and pommel in rest space. Replace
   Gerald's joint 6 points in `Ribbon`
   with per-unit attachments when gear
   differs. Select effects explicitly.
   Preserve the impact camera in
   `Playback.Actor` and the sprite offset
   in `PortraitBuffer`. Test late recovery
   at maximum reach on both render paths.
6. **Portraits.** See `OakArt.swift`,
   `TurnHead`, `TurnRow` and
   `UnitCardView` in the app. Use a
   typed image set. GeraldOak has two
   288 px square cells. The left bust
   supplies the header and order, the
   right pose the card. Keep labels,
   team marks, tap and Inspect. Record
   snapshots and inspect the real pixels.
7. **Verify.** Start with
   `NovarenaTests/GeraldTests.swift`.
   Test renamed and reordered skills,
   missing keys, two identical units,
   reversed attacks, contact, return,
   push, held KO and redraw. Compare
   results with Skip. Update the
   playground controls and UI tests.
   Snapshots omit the Metal stage.
   Record a TestFlight battle separately
   using the [acceptance checklist][qa].

[packs]: https://github.com/Gastly92/novarena/blob/main/ARTWORK.md#proposed-unit-packages
[qa]: https://github.com/Gastly92/novarena/blob/main/ARTWORK.md#acceptance-checklist
