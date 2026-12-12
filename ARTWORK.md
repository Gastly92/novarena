# Novarena artwork plan

This is a proposed art track that can run
alongside battle development.
[Iteration](ITERATION.md) still sets the
order of battle changes and records how
each TestFlight build felt. Art studies
can start now. The battle can keep using
placeholders until the art is ready.

## Art per unit

- **Turn portrait.** An expressive head
  and shoulders crop for the active turn
  card, like Final Fantasy Tactics
  Advance. Keep enough space around the
  face for the card to crop it.
- **Turn order portrait.** Start with a
  tighter crop from the same portrait.
  Draw a separate icon only if the crop
  is hard to read at its actual size.
- **Enemy treatment.** Reuse the same
  unit art when the same unit can appear
  on both sides. Use a distinct frame
  or badge as well as color. Check a
  mirrored matchup with two Geralds.
- **Arena sprite.** Start with a still
  ready pose seen from the arena view.
  Add a short idle loop only if it
  helps the arena feel alive without
  making positions harder to read.
- **Movement and actions.** Plan for a
  walk or appropriate move loop, a
  readable attack with a windup and
  impact, a hit reaction, and a downed
  pose or effect. Try shared recoil and
  impact effects before drawing a new
  reaction for every unit or skill.
- **Directions.** Panning doesn't need
  new camera angles. Review what unit
  facings are readable from the current
  arena view. Pick the fewest facings
  that work before making whole sheets.
  Mirror only where asymmetric gear
  still looks right.
- **Unit info.** A full-body illustration
  can show the whole silhouette and
  equipment. It can share the portrait's
  design, but defer final crops until
  the info screen has a layout.

## Effects we can reuse

Make layer hits, layer breaks, heals,
blocks and status effects separate from
the base sprite. A shield flicker, bits
of armor, or a sputtering exhaust can
show what happened without needing a
new pose for each layer or pool state.
Use the same distinction in the UI so
color or an animation is never the only
way to tell what happened. Effects show
the result from the battle rules; they
don't change timing, reach or damage.

## First pass: Gerald

1. Make one portrait and try both crops.
2. Make one ready sprite at the current
   arena angle. Composite it into a
   recent iPhone battle screenshot with
   the turn card up. Check that the ears
   and shield still read at battle size.
3. Try one sword swing in one direction.
   Check the loop or clip on the phone:
   feet stay planted when intended,
   the shield keeps its shape, and the
   impact reads without moving the unit
   from where it stands. Skip the walk
   cycle and more facings until this
   reads well.

A clean still is the reference for later
frames. Image generation can help with
style studies and poses. Check each frame
by eye for palette, equipment and scale.
For handoff, keep the source reference
and export transparent PNGs with a fixed
canvas and foot position for each clip.
Show a preview at actual phone size.
After Gerald, try one unit with a very
different silhouette before making art
for every unit.

## Where the two tracks meet

- **Start now:** reference art, portrait
  crops, silhouettes, and one attack
  study against screenshots. Keep these
  separate from shipping app changes.
- **Decide after the sample:** render
  scale, direction count and frame
  budget. Use the current arena and turn
  UI as references, not fixed specs.
- **Integrate separately:** once the
  sample reads well, land a small visual
  PR with a placeholder for units that
  have no art yet. Test in the actual
  arena on the owner's iPhone, including
  a mirrored matchup. Record feedback
  in the battle iteration doc. Keep
  rules changes and the battle's
  TestFlight cadence independent.
