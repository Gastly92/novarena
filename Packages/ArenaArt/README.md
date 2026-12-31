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

**Parallel work.** One agent per key,
one branch and PR per unit. The app
discovers [native packs](#native-integration)
by folder. Gerald and Rosie use them.
[package ideas][packs] are a roadmap.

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
Compare against the gerald folder under
`Sources/ArenaArt/Assets`. Keep counts in
the manifest in sync with the mesh.
Port any edited scripts to `Tools/Source`.
Update Gerald’s reference counts in
`Tools/check.cjs` if topology changed.
Run both tests again before pushing.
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

#### Illustrated faces

For a face like Gerald’s or Rosie’s, use
the approved 2D art to place the eyes,
brows, freckles and smile. Paint them on
a texture mapped to the curved 3D head.
The mesh defines the cheeks, jaw and
profile. The paint turns with the head.

Fade the paint into the base tint at the
temples and chin. Check the textured
render from the front, both profiles and
above at battle scale. Watch a head turn
for stretched eyes or a visible seam.
Blender’s tint preview omits the paint.

1. Start with the approved illustration.
   Match its height, eye line, cheek
   width and jaw before adding detail.
   Borrow the rig conventions only.
   Put the chin over the collar. Recess
   the neck and test a deep head bow.
2. Make a face-only painting. Remove
   hair, collar and background. Leave
   those silhouettes to geometry. Keep
   one set of features. Separate eyeballs
   under a painted eye can show through
   as the head turns.
3. Map in head-local rest coordinates.
   Project the front cap onto the atlas
   once. Parent every painted vertex to
   the head. Check the V flip at export
   with an asymmetric mark. Never project
   again from the camera each frame.
4. Fade with vertex alpha, then compare
   cheek and arm under identical light.
   A dark jaw seam usually means the
   paint reaches too far round the chin
   or the base skin has a different tint.
5. For two expression cells, align chin,
   freckles and mouth pixel for pixel.
   Switch cells only on the face. Mask
   gaze changes to the iris, keeping
   lashes, brows and smile anchored.
   A blink that moves the jaw indicates
   mismatched crops or weights.
6. Scrub the textured render both ways
   through a blink, extreme turn, cast
   and slump. Check the far eye, hair
   roots and cuff clearance at portrait
   and arena sizes. Save the cell order,
   mapping formula and known good frames
   in the brief. See [Rosie][face].

[face]: Studies/Rosie/BRIEF.md#painted-face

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
counts in `manifest.json`. The app reads
that file. PackTests checks all active IDs.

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
the first four cases in `Rig.Clip`.

## Native integration

1. Start from the same main revision.
   Use the unit's existing `contentID`
   from RuleSteward as the key. See
   Units, UnitsMore, Android and Rogue.
   Keep source, brief and proof under
   `Units/<key>/` in this package.
   Work on a private copy of Source.
   Reserve Tools/Source for Gerald.
2. Complete the skill map in unit.json.
   Use token for an unanimated action.
   Reactions still use the real recipient.
   Passive declarations are notes.
   New rig layouts, effects and passive
   choreography need a separate shared PR.
3. Optionally add portrait.png beside
   unit.json. Supply two square RGBA cells
   side by side, bust then full pose.
   Gerald uses 288 px per cell.
   His optional paladin object enables
   gold effects. It gives tip, grip and
   pommel as XYZ arrays local to joint 6.
   Omit it to skip both seal and trail.
4. Export outside the package, then
   install the entire approved result
   under `Sources/ArenaArt/Assets/<key>/`.
   For a first install from this package,
   with key and work set in your shell

   ```sh
   dest="Sources/ArenaArt/Assets/$key"
   python3 Tools/unit.py export "Units/$key/source" "$work/pack" &&
     test ! -e "$dest" && cp -R "$work/pack" "$dest"
   ```

   SwiftPM copies that tree. ArtCatalog
   reads each folder once on demand.
   Folder and unit must agree. Missing
   or invalid packs leave tokens in play.
   The playground still studies Gerald.
5. Keep other folders and shared code
   untouched. Coordinate the build number,
   iteration notes and shared snapshots
   at integration. Rebase each PR after
   the preceding merge and check both
   units together.
6. **Verify.** Start with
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
