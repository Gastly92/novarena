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

- `ashka.brimstone-comet` first. Turn
  the idle toss into an overhand cast.
  Recover the hand to the idle pose.
  Check the target, splash and burning.
- `ashka.hellclaw` needs a close swipe
  that reads without a weapon.
- Stokes adds two intensity. Keep the
  rules outcome independent of the idle.

## Idle study

- [x] ROSIE-01. The maintainer approved
  the illustrated design and comet toss
  for a 3D study. The 3D pass still
  needs visual review.

From Packages/ArenaArt, use Blender
4.3.2, Node, Python 3.10+ and Pillow.

```sh
work=$(mktemp -d)
python3 -B Studies/Rosie/build.py "$work/rosie"
blender "$work/rosie/idle.blend"
```

Edit sculpt.py and idle.js. The script
writes source/source.blend, an offline
pack and the baked idle. The geometry
uses vertex tint and a blank overlay.
There are 29,242 vertices and 56,592
triangles. The loop takes 132 samples
at 60 Hz. The origin is between the
boots, with -Y forward and Z up.

Rig 1 uses torso, head, crest, comet,
two feet, fist and open hand in order.
The crest pivots at (0, .23, 3.15).
The comet at (1.42, -.60, 2) inherits
the open hand transform and adds its
own toss. The loose curls ride the head.

## Pending

Keep the token in battle. Other clip
slots repeat idle for the offline
exporter. Do not bundle this pack.

Check scale, mirror match and both
portrait crops on the phone. Next,
test the cast at both reach limits,
then author movement, swipe, reaction
and fall before native integration.
