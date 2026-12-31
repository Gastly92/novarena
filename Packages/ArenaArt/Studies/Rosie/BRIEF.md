# Rosie

Rosie is a fire spirit. Keep the warmth
and character of Gerald's portrait.
Give her a feminine silhouette and an
expressive face. Avoid demonic features
and a human figure covered in flames.

Rules and tools at
`35e92ae62ca87164ce95ddebd7fdb250bb9ad618`.
Branch `codex/rosie`. Keep the original
pack key `ashka` across the rename.

## First study

A swept flame crest, golden eyes and
ember freckles frame a crooked smile.
A teal quilted jacket and brass cuffs
keep her readable against the fire.
Try Gerald's eye height. Keep her boots
planted as she tosses a tiny comet.
Let the crest settle after the catch.

For rig 1, try the two ear joints on
the crest and loose curl. Attach the
comet to the open palm until release.
Check the arc clears her face at both
ends of her range and from behind.

## Actions

- Molten Uppercut (`ashka.hellclaw`) is
  the close unarmed attack. Keep the
  existing slash mechanics.
- Fire Bob is the new skill for the
  little companion in Rosie's palm.
  The proposed balance values remain
  provisional. The face study below
  covers idle only.
- Falling Star (`ashka.brimstone-comet`)
  is the heavy cast. Check target,
  splash and burning.
- Ember Hide becomes Fireheart.
  Keep its regeneration and immunity.
  Stokes adds two intensity.

## Fire Bob study 5

Use the approved idle v5 and glide v6.
Sweep the round body into the curved
flame tip as one continuous surface.
Keep the two sparks. Give the open
grin a small flash of tongue.
Echo Rosie's crooked smile, warm amber
eyes and tiny ember freckles. Keep the
surprised expression during the toss.
After the high catch Bob blinks ten
samples after Rosie, then tips his
face toward her. Keep idle v5 timing.
Keep the face on the comet surface.
The offline shader uses the comet's
unused paint channels for blink and
gaze. Bob disappears with the comet
during the glide. Bob v5 is approved.
The battle shader paints Bob in place.

Build the pack and shader as below.
Run from this folder for the close-up.

```sh
OPENBLAS_NUM_THREADS=1 python3 bob_preview.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 960x960 -r 30 -i - -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Fire-Bob-v5.mp4"
```

## Fire Bob attack study 7

Keep the approved attack timing.
Shape the sleeve along the posed bones
with a rounded bend at the elbow.
Roll the cuff and hand together about
the forearm. Keep both faces in view
as they hold eye contact through the
charge, hit and return. Keep the
lids fixed while shifting the irises.
Set the cuff back and turn the palm
beyond the rim so the thumb clears it.
Rosie holds her open palm toward a
floating practice ward. Bob draws in
embers, brightens and launches with a
tapered trail. Contact at sample 77
triggers the flash and recoil. He arcs
back to her hand, then grins at her.
The target and camera are preview only.
Show the 60 Hz clip at normal speed and
replay at half speed with a closer camera.

```sh
OPENBLAS_NUM_THREADS=1 python3 bob_attack.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1080x648 -r 30 -i - -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Fire-Bob-Attack-v7.mp4"
```

## Molten Uppercut study 14

Fire Bob attack v7 is approved. For the
uppercut, Rosie turns toward screen right,
Bob vanishes in a puff and she closes her
free hand into a fist. Tuck it beside the
belt while the other fist charges.
Draw the fist back over 39 samples with
a shoulder turn. Hold for 18 samples
while the flames build. Dip below the guard
and drive upward into contact. Bob returns
when the palm is up again.
Her brows lower and her smile softens
as she sights the practice ward. The
fist passes through contact at sample
90 and the trail follows the knuckles.
Step out with the rear boot, push off and
lift the lead knee. Pivot the rear boot
forward, raise the rear knee and fold
the heel behind the
knee. Draw the heel under the hip on
descent as the boot levels out
and keep a soft knee. Let both feet clear
the floor and bend on touchdown. Keep the
boots in view for the half-speed replay.
Start the spinning glide at contact and flow
back to the starting mark. Let the head
lead and the crest follow. Finish the turn
before reopening the palm and smiling.
Show normal speed and a half-speed replay.
This is an offline study for the existing
close attack. It changes no battle rules.

```sh
OPENBLAS_NUM_THREADS=1 python3 uppercut.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1080x648 -r 30 -i - -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Molten-Uppercut-v14.mp4"
```

## Falling Star study 9

Molten Uppercut v14 is approved. For
Falling Star, dismiss Bob in a puff.
Rise into the glide pose, turn her head
and shoulders toward the ward. Lift
both hands in one gentle arc, keeping
the elbows close. Use the painted closed
eyes while the twinkle builds. Let it
fade as she swings both arms down and
forward together. Keep fingers upright
and palms facing the ward from charge
through release. Mark the ward. Bring
the star diagonally from above the frame
on Rosie's side. At sample 148, burst into
a bright star surrounded by rounded orange
puffs. Scatter small glints as they fade.
Open the stance and turn the torso back
together before Bob returns.
Its size and duration are for preview
only. Keep the existing battle rules.

Rebuild the preview shader before rendering.

```sh
g++ -O3 -shared -fPIC shade.cpp star_fx.cpp -o "$work/shade.so"
OPENBLAS_NUM_THREADS=1 python3 falling_star.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1080x648 -r 30 -i - -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Falling-Star-v9.mp4"
```

## Fireheart study 2

Falling Star v9 is approved. Fireheart
is the regenerating layer. On the quiet
part of the idle, keep Bob in hand and
pulse a heart twice at the spiral clasp.
Sweep warm light along the armor and let
small heart-shaped flames curl across
the shoulders and
hem. Leave the boots and face clear.
Preview at normal speed and then at
half speed. No battle rules change.

```sh
OPENBLAS_NUM_THREADS=1 python3 fireheart.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1080x648 -r 30 -i - -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Fireheart-v2.mp4"
```

## Hit study 1

Fireheart v2 is approved. For the hit,
use a quiet idle breath and keep the
boots planted. Contact is at sample 31.
Hold for four samples, then let Rosie's
shoulders recoil and her crest follow.
Bob pops up and lands back over the
open hand. The blue strike and flash
show contact in the preview only.

```sh
g++ -O3 -shared -fPIC shade.cpp -o "$work/shade.so"
OPENBLAS_NUM_THREADS=1 python3 hit.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1080x648 -r 30 -i - -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Hit-v1.mp4"
```

## Downed study 3

Hit v1 is accepted for now. Reuse its
opening through the recoil at sample 43.
Rosie sinks into a seated pose and bows
her head as her crest droops and dims.
Bob vanishes in a puff at the top of
his bounce and stays gone. Close the
empty hand and fold both arms inward
together as Rosie slumps.
Hold the final pose for the battle board.
The strike is only a preview cue.

```sh
OPENBLAS_NUM_THREADS=1 python3 downed.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1080x648 -r 30 -i - -c:v libx264 -crf 14 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Downed-v3.mp4"
```

## Idle study

- [x] ROSIE-01. The maintainer approved
  the illustrated design and comet toss
  for a 3D study.
- [x] The maintainer approved v12 as
  the character model. Use it as the
  reference for future animation.
  See the native bake below.

## Painted face

Preserve the illustrated eyes, freckles
and smile in the 2D face painting. Keep
the rounded jaw on the curved 3D head
and the recessed neck on the torso.
The head mesh carries the expression
as Rosie turns. Keep the features in
the painting. Sculpting
separate eyes or a mouth can double
the features when the paint is on.

- Edit both halves of `paint.png` together.
  The left shows open eyes and the right
  shows the blink. Keep the landmarks
  aligned so the smile stays still.
- `sculpt.py` maps the front of the head
  to the left half and fades the paint
  at the temples and chin. `build.py`
  runs `skin.cjs` on both expressions
  to match the skin on the hands.
- Review the textured turntable with
  `turn.py`. Blender shows only tint.
  Check the cheeks against the collar,
  both profiles, the upward gaze at
  frame 64 and the blink on the catch.
  The preview shifts U by half the atlas
  width for the blink. Metal uses the
  same offset on the painted vertices.
  The two 384 px cells occupy one
  768 × 384 RGBA atlas. In sculpt.py,
  the front cap starts with
  u = .503 + (x − .276) / 1.26 and
  v = .481 + (2.612 − z) / 1.21.
  A local adjustment aims the far eye.
  Clamp within the cell before halving
  U. Fade over the last .155 units
  of depth and near all four UV edges.
  The face stops at the hair marker.
  Keep the brow and jaw on joint 1.

From Packages/ArenaArt, use Blender
4.3.2, Node, FFmpeg, Python 3.10+ and Pillow.

```sh
work=$(mktemp -d)
python3 -B Studies/Rosie/build.py "$work/rosie"
blender "$work/rosie/idle.blend"
```

Edit sculpt.py and idle.js. The script
writes source/source.blend, an offline
pack and the baked idle. The geometry
uses vertex tint and painted face UVs.
There are 57,374 vertices and 112,308
triangles. The loop takes 132 samples
at 60 Hz. The origin is between the
boots, with -Y forward and Z up.

Rig 1 uses torso, head, crest, comet,
two feet, fist and open hand in order.
The crest pivots at (.16, .23, 3.14).
The comet pivots about its bright core
at (1.48454, -.60, 2.658). Its orientation
is independent of the hand. Loose curls
ride the head.

## Glide study 6

When the comet fades, curl the fingers
and tuck the elbow in. Match the other
arm’s segment lengths in flight and
mirror the closed fist across the body.
Keep the pose change local to travel.
On landing, open the hand before the
comet reappears. Check the reach from
both shoulders in the front view.

Keep the knees close together in flight.
Leave a sliver of space between the boots.
Turn the upper arm from the shoulder and
let the forearm follow on a single elbow
hinge. Keep a soft forward bend at full
extension. Check both profiles as the
arms sweep back and return to idle.


Keep the long leg silhouette from v3.
During travel, hold both legs slightly
behind the hips with minimal ankle motion.
As Rosie slows, move the feet beneath her
and ease them apart into the standing pose.
Level the soles before touchdown.
Both arms trail during travel. The comet
shrinks into the palm before departure
and returns after landing. Fade the local
light with the comet. Check clearance
throughout the glide and compare the
start and finish to the idle stance.

This is a preview using the leg helpers
from the earlier run study. Use the same
pack and shader as the idle below.

```sh
OPENBLAS_NUM_THREADS=1 python3 glide_preview.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 864x864 -r 30 -i - -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Glide-v6.mp4"
```

## Run study 1

Use the approved v12 mesh and idle v5 as
the starting point. The tracking view
moves from three-quarter to side and
then to a 30° battle view. One stride
covers 3.6 model units in 0.6 seconds.
Keep the planted boot fixed in world
space and the cuff aligned to the shin.

The knee and ankle transforms in
`run_preview.py` are preview-only. The
ring indices depend on this exact mesh.
Use the shader and pack described below.

```sh
OPENBLAS_NUM_THREADS=1 python3 run_preview.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 864x864 -r 30 -i - -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Run-v1.mp4"
```

## Idle animation study 5

The maintainer accepted idle v5.

Keep the v4 breathing and toss timing.
In the first pause the eyes lead a small
head turn toward the arena. After the
higher catch Rosie tilts toward the spark.
A ripple travels out to the crest tips.
These accents use the four-breath preview.

Use the approved v12 mesh. Keep both boots
planted. Keep the belt steady and let the
chest rise slightly with each breath.
Move the flame tips more than the roots.
The hand dips, releases the comet
and cushions the catch. The flight follows
a parabola between those two hand poses.
Use the same gravity for both tosses.
The smaller one lands sooner. Raise the
palm before contact and blend the core
back into its hover as the arm lowers.

Let the chest lead and the head and crest
settle after the catch. In the preview,
an extra shoulder transform lets the
elbow bend while each armor piece stays
rigid. Blend only the sleeve rings around
the elbow. Rebuild the feature indices
with the model if the sleeve changes.

The exported idle is one 132-sample toss.
Its eight joints move the arm as one
piece. The separate elbow bend still
needs runtime support.
The fixed-camera preview runs four breaths
over 8.8 seconds with a small toss, rest,
high toss and rest. The longer sequence,
eye tracking, blinks and flame ripples
are preview features. For the same pack
and shader as the turntable below, run
from this directory with Bash.

```sh
set -o pipefail
OPENBLAS_NUM_THREADS=1 python3 idle_preview.py "$work/rosie" "$work/shade.so" |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 960x960 -r 30 -i - -vf scale=864:864 -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-Idle-v5.mp4"
```

## Twelfth 3D pass

Pose the arm centerline first, then fit
the shoulder and bracer rings around it
so the trim stays circular during the toss.
Continue the greave blue up both legs
and beneath the split tunic.

## Eleventh 3D pass

Taper the open thumb along a shallow arc.
Cover the midriff, arms and legs with a
padded layer beneath the overlapping chest
plates, shoulder guards and greaves. Keep
the spiral clasp and quilted teal cloth.
The preview shades blue metal separately
from the quilting. Retain the v10 motion.

## Tenth 3D pass

End the forearm under the cuff. Fuse each
wrist, palm and all five digits with a
voxel remesh before baking skin color.
Smooth the fist less to keep the knuckles
visible. Shorten the open fingers slightly
and check clearance through the toss.

## Ninth 3D pass

Build each hand in its own wrist frame.
The open left thumb sits on the far edge
of the upturned palm. The right thumb
wraps across the curled fingers. Check
both hands from above, below, in front
and behind at the peak of the toss.
Keep the v8 paint and motion.

## Eighth 3D pass

Match the original illustration’s skin
across the head and body. V7 had a
darker face and lighter arms. Keep the
mesh and joint transforms unchanged.
Bake both painted expressions with
skin.cjs and shade the exposed limbs
with the same plum-brown palette.
Check the cheek, upper arm, elbow,
thigh and palm in the resting pose.
Preserve the orange fingertip light.

## Seventh 3D pass

The sixth sculpt pinched the lower
cheeks into a long point. Check the
upward glance at frame 64. Round the
jaw and seat it over a recessed neck
on the torso. The head turns at Z 2.39.
Keep the painted face. The raised arm
now pivots at its lower socket. Check
both profiles through the catch.

## Sixth 3D pass

Gerald uses the paint overlay in
Gerald.metal. His atlas has front
and back art. His head, ears and
shield arm have painted vertices.
The original paint layers are lost.

After the fifth pass lost the look
of the face, switch Rosie to a new
front painting based on her portrait.
Keep the curved head, remove the
separate facial features and assign
UVs in sculpt.py. The blend fades at
the temples and chin. The left half
of paint.png is the open face. Only
the study renderer switches to the
right half to blink. View the result
in turn.py since the Blender preview
only shows tint.

## Fifth 3D pass

Match the face in the full-body art.
The cheeks taper straight into the
collar. Check the lid angle, iris
position and the curls beside both
cheeks in profile and on the catch.
The preview moves the tips of those
curls independently of the head.

## Fourth 3D pass

The third study lost some warmth and
expression. Keep its proportions.
Use chestnut ember skin, lit freckles
and a warmer teal. Watch Rosie track
the toss and dip into a quick blink
as she catches the comet.

The sculpt writes source/features.json
with vertex ranges for this exact mesh.
Rebuild the source and pack together.
The preview adds facial motion, flame
ripples and rising embers in turn.py.
These need runtime support beyond the
eight rigid joints.

## Third 3D pass

The second model looked too close to
Gerald in head shape and build. Fit
Rosie to the original full figure. At
200 px per unit, the 840 px from sole
to crest gives 4.2 units. In frame 0,
check at -23° azimuth and 3° elevation.
The eyes, brooch and belt sit about
60%, 44% and 34% of the way up. Keep
the outward toes and bent elbows.
The art gives relative proportions.
Height beside other heroes still needs
a battle check.

## Second 3D pass

The first sculpt lost the expression
and material detail of the approved
illustration. Keep that illustration
as the reference. Round the cheeks,
fit the eyes to the face, and check
the cuffs and tunic from behind.

The offline preview uses NumPy on
Linux and a local C++ shader. Quilting,
grain, contact shade and bloom are
preview effects. They still need an
equivalent in the app. From the same
shell after building the pack, run

```sh
cd Studies/Rosie
g++ -O3 -shared -fPIC shade.cpp -o "$work/shade.so"
OPENBLAS_NUM_THREADS=1 python3 turn.py "$work/rosie" "$work/shade.so" video |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 960x960 -r 30 -i - -vf scale=864:864 -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart "$work/Rosie-3D-v12.mp4"
```

## Native bake

The approved studies are idle v5, glide
v6, Fire Bob v7, uppercut v14, Falling
Star v9, Fireheart v2, hit v1 and
downed v3. The intermediate build is
for previews. Run bake.py once on a
fresh build to generate the battle pack.
Keep the separate portrait.png when
refreshing the animation. Its two cells
are 288 px square, bust then full pose.

From this folder with NumPy installed,
use the following commands.

```sh
work=$(mktemp -d)
export OPENBLAS_NUM_THREADS=1
python3 -B build.py "$work/rosie"
g++ -O3 -shared -fPIC shade.cpp star_fx.cpp -o "$work/shade.so"
python3 -B bake.py "$work/rosie" "$work/shade.so"
dest=../../Sources/ArenaArt/Assets/ashka
diff -rq --exclude=portrait.png "$work/rosie/pack" "$dest"
```

Keep the stable ashka key. The base rig
carries idle. SpiritSkin binds the extra
poses instead for all seven clips, in
Rig.Clip order. groups.bin is one byte
per vertex. Each pose file has 132 rows
of 104 half matrices. Slots 100 and 101
hold mirrored hands. Slot 102 carries
blink, gaze, clip and Bob controls.
Regenerate the groups after a remesh.
Verify ring offsets and the two palm
ranges against source/features.json.

| Slot | Action | Study contact → arena |
|---|---|---|
| swing | Molten Uppercut | 90 → 61 |
| thrust | Fire Bob | 77 → 61 |
| hilt | Falling Star | 148 → 61 |
| recoil and down | hit | 31 → 31 |

Delay the recipient by 30 samples on
Rosie's attacks. SpriteKit handles the
long flight and burst outside the body
texture. Regrowth triggers Fireheart.
These effects approximate the studies.
Skip and redraw must keep the same
resolved target and held final pose.

## Lessons for the next unit

- Solve the elbow first. Keep the hand
  and rigid cuff in one forearm frame.
  Blend only the sleeve around the bend.
  Check both thumbs and the inside edge
  of the wrist on release. Mirror about
  the posed elbow when changing grips.
- Keep the knees close and a little
  behind in flight. Track hip, knee and
  ankle during descent. A good apex can
  still hide a backwards foot on landing.
  Settle torso and legs together.
- Show power with a slow draw and brief
  hold before impact. Carry momentum
  straight into the return spin. Avoid
  a second pause after contact.
- Follow the same target with both eyes
  for the whole exchange. When Bob
  disappears, close his hand. Fold both
  arms together during defeat and hold
  the bowed pose without replaying Bob.
- Check both sides, short and long shots,
  duplicate units, fast play and Skip on
  a phone. Verify the portrait crops and
  the heart pulse against bright terrain.
  Native fidelity and timing still need
  that check.
