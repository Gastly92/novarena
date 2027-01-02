# Iteration

The goal: iterate on the battle until it's
good, then build the rest of the game up
from there.

The battles are the game. In the fork, what
made the Battle Factory fun was the battles
themselves; the system for spending battle
points never got built, and it didn't need
to be. So menus, the party, drafting,
currency and the rest (roadmap step 5 in
`brainstorm-2.md`) wait until fighting is
fun on its own.

`brainstorm-2.md` is the design as first
written and is left as it is. This doc is
where it changes: what's been tried, what it
felt like, and what's next.

This doc is the battle's only. Ideas beyond
it (facilities, currency, saving) go in
`brainstorm-3.md`; each part of the game
gets its own iteration doc when its work
starts.

## How it works

- **One pull request at a time.** Each one
  that changes the game goes to TestFlight
  once merged and gets played on the phone.
- **How it felt chooses the next.** The
  owner's notes go under
  [Builds](#builds), and the plan below
  changes to match.
- **The art is a placeholder, not the
  feedback.** Sprites and animation can
  wait. Show enough to tell what's
  possible, why a move or skill is blocked,
  and what committing will do. If that's
  unclear, it's hard to tell whether the
  rule or the screen needs fixing.
- **Decisions made while iterating go
  here**, under [Decisions](#decisions).

## Builds

- **0.0.1**: hello world.
- **0.0.2, a battle screen**: the sample
  battle (Gerald and Oswin against Ashka
  and Kestrel-9), played by picking an
  ability then a foe. The rules are in
  `RuleSteward`: the timeline, damage,
  shields, resources, a bodyguard, a
  stand-in AI.
  - Felt like: numbers going down. No
    previews; Lunge vs. Sword Cut not clear
    at all.
- **0.0.3, previews**: each ability's power,
  cost and weight; once one is picked, each
  foe's exact result (`Battle.forecast`),
  and the turn order after the move.
  - Felt like: still numbers going down.
    Without movement and positions, the
    tactics are missing.
  - The choice between moves only matters
    if it shows where in the line you end
    up (see [Decisions](#decisions)).
  - The fork's previews were fun as
    ranges; these are exact numbers.
- **0.0.4, the arena**: units as circles
  on a top-down arena, to scale; tap a
  spot, pick an ability, then a foe in
  reach; the turn order as a row of
  portraits.
  - Felt like: moving looked like part of
    a skill. Tapping the arena to move
    wasn't discoverable; picking a skill
    against a far foe walked toward it.
  - Wanted: hold and drag a ghost to pick
    a spot, then a directional control to
    place it exactly.
  - Wanted: a toggle showing the danger
    zone, how far foes can reach with
    their moves and attacks, ranged ones
    too, from only what they've shown so
    far.
  - Moving, general actions and skills as
    separate things.

- **0.0.5, turns in steps**: move,
  skills and actions apart; drag and
  nudge a ghost, commit the walk.
  - Wanted: waiting should be worth
    something (now: saving pools for a
    later turn, see Pools).
  - Hard to move the full distance in
    one direction: the ghost should snap
    to the edge of the range.
  - Show a skill's reach, not just the
    move's.
  - Centimetres don't read well as a
    unit.
- **0.0.6, layers**: layers, damage
  kinds, materials and expertise.
  - Wanted: a skill picked against a foe
    out of reach should plan the walk
    into reach, to commit then use.
  - Wanted: the turn ending by itself
    once nothing's left, as a setting.
  - Wanted: danger zones per foe, and
    the party's own zones too, by kind
    (heal ranges, a foe's revealed
    heals).
  - Wanted: foe layers and damage
    previews as percentages.
  - Wanted: a battle info sheet
    (intensity, weather and the like).
  - Wanted: more units, and a way to
    try them out.
- **0.0.7, pools**: pools, bonus
  actions, measures, the skill's reach
  ring.
  - After the main action, the skills
    should stay open while a bonus is
    left, not jump to ending the turn
    (fixed in 0.0.8).
- **0.0.8, the danger zone**: a toggle
  shading where foes could hit next
  turn, from what they've shown.
  - The toggle's warning-triangle icon
    reads as something wrong with the
    battle, not a button that shows
    reach: B3b gives it a clearer look.
- **0.0.9, zones and percentages**:
  per-unit zones (tap a unit), the
  party's own, foes in percent, the
  battle info sheet.
  - Felt good; on to the units.
- **0.0.10, healing and the cleric**:
  Maren (mace, Smite, a bonus heal),
  heal zones, the picker.
  - Healing worked well, especially as
    a bonus. Other effects will target
    allies too (boons, not just heals).
  - The arrow pad shifts up as the move
    text above it changes length; it
    should stay in one spot.
  - After only moving, there's no clue
    where "End turn" lands in the turn
    order.
  - Foe turns happen all at once; only
    the log says what happened. Wanted
    in pieces (moves, actions), so they
    can be animated later.
  - Passives (a hide regrowing) happen
    silently at the start of a turn;
    they should be steps of their own
    too.
  - At the edge of the range, or against
    another unit, the arrows should
    follow the curve, and look curved.
  - The party's rows before the foes'.
  - Skills need cooldowns (unusable for
    some turns).
  - Area of effect: a fireball hurting
    those near its target, less the
    further away.
  - Not moving should bring the next
    turn sooner (it doesn't).
  - Knocked-out units stay where they
    fell: good, for a necromancer and
    the like later; targeting should
    allow for them.
  - Screens for a unit's conditions,
    passives and equipment, once those
    exist.
  - Items to pick up on the field, as
    well as terrain.
  - Knocked-out foes' rows could move to
    a collapsed section.
  - A bigger arena, while testing.
- **0.0.11, usability fixes**: a steady
  arrow pad, the turn order for any
  turn, the party first, the fallen
  folded, a bigger arena.
  - The pad stays put; the turn order
    and the bigger arena are better.
  - The arrows don't curve yet, and
    moving round a unit isn't granular
    (a nudge into one is refused).
  - Picking a skill, then a foe in range:
    works (foes in reach are ringed); a
    foe out of reach, planning the walk
    there, is B4.
- **0.0.12, steps, moving and timing**:
  foe turns a step at a time, passives
  as steps, the pace, sliding nudges
  with curved arrows.
  - Stepping through a foe's turn is
    nice: nothing is lost, which matters
    for tactics. Keep it the default;
    playing a whole turn through can be
    a setting once there's animation.
  - Against another unit (still in
    range), extra arrows in the pad's
    diagonals should curve round it, so
    the plan circles an ally or a foe
    smoothly.
  - Wanted: a "walk to": with the move
    open, tap a foe and the ghost takes
    a straight path to it.
  - Smite then a foe out of reach moved
    the ghost to the edge of the range,
    not to the least needed (a tap just
    off the foe planned a move toward
    it).
  - "[236] Kestrel-9" (a turn's start at
    tick 236) didn't say what it meant.
- **0.0.13, aiming and moving**: taps by
  mode, aiming at a foe out of reach, a
  walk to a unit, circling arrows.
  - The walk to a foe feels good.
  - The corner arrows felt laggy: a tap
    often needed a second, and the curve
    felt unpredictable. (Each arrow sat
    in the corner its way round headed
    for, so it jumped corners as the plan
    circled; the arrow under the finger
    went away mid-hold, the hold was
    never let go, its next press was
    ignored, and the orphaned hold kept
    circling.)
  - A foe's turn had a needless step:
    Next, then "turn begins", then Next
    again.
  - A walk to a foe with an ally in the
    way didn't plan anything unless
    nudged by hand. (Wedged between the
    ally and the edge of the range,
    sliding gave up.)
- **0.0.14, circling and steps fixed;
  the archer, golem and ice mage**:
  - The rest looks good, but the corner
    arrows got worse: several directions
    showed at once, which was confusing,
    and the "move around" arrows got
    stuck and did nothing.
  - Owner's ask: a static pad, and moving
    round a different, more reliable way,
    for both cases: at the edge of the
    movement range, and against an ally
    or a foe. A "lollipop" to drag round
    the circle was weighed and dropped;
    stepping one tap at a time stays.
- **0.0.15, orbit arrows and the
  commander**:
  - The pad is in a good spot: at the
    edge of the range, up and down
    slide along it to its top and
    bottom, and that feels good.
  - The orbit arrows on the arena were
    buggy: they moved as you tapped, so
    they were hard to follow, and after
    a few taps the ghost sometimes kept
    moving by itself. (A quick tap could
    press and let go within one frame,
    so the let-go was never seen and the
    hold ran on.)
  - The pad against an ally or a foe
    felt wonky and could get stuck:
    moving down onto the top right of
    another unit, the plan shook back
    and forth on its edge.
  - Owner's idea: no arrows on the
    arena; moving into a unit locks on,
    and a second pad with clockwise and
    counterclockwise goes round it,
    carrying on round the next unit
    where two meet.
  - With the move open, tapping a foe
    walked right up to it, even for the
    archer, whose longbow already
    reached. Wanted: just into the
    skill's range, as far off as
    possible, or backing away to it.
  - Picking a skill and a foe showed the
    move to get there (good), but in
    reach it struck at once: no chance
    to back away first. Owner's call: no
    attacks of opportunity while moving;
    the whole turn (move and skill) is
    planned on the ghost, and the skill
    committed like the move. Both ways
    should be easy, since how far the
    unit moves changes when its next
    turn comes.

- **0.0.16, reactions, the rogue, a
  circling pad and planned skills**:
  - Circling round a unit looks much
    better. Starting it, either way,
    stuttered: a pause before the smooth
    movement picked up. (A held arrow
    waited 400 ms after its first step,
    so a tap moves one step; the
    circling arrows now wait 150 ms.)
  - Why isn't a circling tap 1 cm, like
    the pad's? (It was 5 cm from the
    first design; now 1 cm, a hold
    speeding up as on the pad.)
  - With the longbow there was no way to
    step back from a foe while staying
    in range. (With the move open,
    tapping a foe already stood off, but
    nothing said so; now a "Back away"
    button sits beside Use.)
  - The last step of the foes' turns
    offered both Next and "Skip to your
    turn", doing the same; now only Next.
  - Maren couldn't mend herself. (The
    rules allow it; unhurt, there's
    nothing to mend, and her row went
    grey without saying why. Now an ally
    a heal can't help says "Nothing to
    mend".) She was exposed, every layer
    at 0, and a broken layer couldn't be
    mended. Owner: shouldn't intensity
    end a two-healer loop anyway? (It
    does: heals don't grow with it.)
  - Does the commander passing bring its
    next turn sooner? (It didn't.)

- **0.0.17, settings and fixes**:
  - With the move open, tapping a foe:
    it wasn't clear why the move didn't
    use the full range when a skill
    already reached. Wanted: choices,
    like walking up close or getting in
    range.
  - Back away should be off when the
    plan is already at the edge.
  - There was no way to unpick a skill,
    so taps move again.
  - Turns didn't always end by
    themselves: with skills out of reach
    and no movement left, it waited.
    (It only counted skills it couldn't
    pay for.)
- **0.0.18, walking toward a foe by
  choice**:
  - Tapping a foe should plan one walk
    at once, up close, rather than wait
    for a choice.
  - Moves don't go round units
    (expected: paths come with obstacles
    and pathfinding, C).
  - Turns didn't end by themselves after
    the first. (Each later turn had
    movement left; it waits for that, so
    the unit can still step away after
    acting. Owner's call: keep waiting.)
  - Zones on should show only the foes'.
  - Pushing right at the edge of the
    range, next to Isolde, threw the
    ghost to her top left: pulled back
    into range onto her, then pushed out
    of her far off.
- **0.0.19, tactical foes**:
  - Up close and In range should grey
    out when they'd do nothing (say, the
    planned spot already as far toward a
    far foe as the move goes).
  - On the commander's turn, the foe
    picked on the last turn was still
    picked, and an empty tap didn't
    drop it. (A tap on the commander's
    turn still picked a foe to walk
    toward, for the unit up next.)
  - A foe could stand under the Zones
    button, hard to tap.
  - Does Gerald ever run out of stamina?
    (Yes: 100, 25 back each turn, Lunge
    40, so five Lunges in a row, then
    one about every other turn; the
    plain choice doesn't save it.)
  - Oswin's bodyguard worked from across
    the arena. (The rules never checked
    how far.)
- **0.0.20, fixes**:
  - After walking 6.9 steps toward a
    foe, the move showed 0 steps left,
    yet a tap planned "Moves 0 steps,
    then 0 steps left". (A few
    centimetres were left, under the
    tenth of a step the screen shows;
    the turn didn't end by itself
    either.)
- **0.0.22, the oval**:
  - Choosing who fights should start
    with three a side at random, not
    the sample: quicker testing, and a
    taste of the draft to come. (Now
    six different units, with Shuffle
    for another deal.)
  - After a bonus action on a foe,
    picking the main skill should aim
    at that foe again, without picking
    it again. (Now the next skill
    picked aims at the unit the last
    one this turn was used on, if it
    can.)
  - Back away showed when it would move
    nothing. (It counted a move of a
    centimetre or two, under the tenth
    of a step the screen shows, and a
    unit with no movement left. Now it,
    up close and in range need at least
    that tenth.)
  - Asked: is the screen's logic
    abstracted, so it carries over to
    sprites? Mostly: the rules
    (`RuleSteward`) and the fight on
    screen (`Models/`: taps, plans,
    previews, the turn order, arena
    spots to points) don't use SwiftUI;
    views only draw them and pass taps
    on. Sprites would replace the
    views, likely a SpriteKit scene
    reading the same `Fight`.
- **0.0.24, walls and paths**:
  - Wren's first turn: a foe tapped
    (planned up close, at the edge of
    her movement), then In range (a
    little back), then the move, and
    the turn ended by itself before she
    could use a skill. (From her middle
    or bottom spot, the top right foe
    is out of her dagger's reach this
    turn by about 10 cm: In range only
    went as near as it could, and with
    her movement spent and nothing in
    reach, the turn ended. Now In range
    greys out unless its spot gets the
    foe in reach; a spot a wall would
    hide is looked for round it, along
    the path; and it counts only skills
    still usable this turn, not a bonus
    already spent.)
  - Home's Fight should be three a side
    at random too, like the picker,
    rather than the sample. (Done:
    `Lineup.random()`, among the
    pillars, tactical foes.)
- **0.0.25, sight**:
  - When a foe goes first, a Next came
    before its turn began; it should
    just begin. (Now a fight's first foe
    turn begins at once, as one after
    the party's does.)
  - The damage preview belongs next to
    "Use … on …", not down in the foes'
    list, with the target's layers;
    heals and the commander's restore
    too. (Now the target's row, layers
    and preview, sits under the Use
    button, a wall's preview likewise;
    each ally under the commander says
    what a restore would mend.)
  - How does Wren's dodge work? (The
    first weapon aimed at her each round
    misses, for 40 of her 60 stamina, 10
    back a turn: her one reaction that
    round. Spells aren't dodged.)
  - Reviving fallen units, and using
    corpses, should be planned for (see
    After that).
  - The newest log line should show
    right under the arena, for now: it's
    hard to tell what happened. Later,
    a subtitle to the animation. (Now
    the last foe step's lines, else the
    newest line.)
  - Mace Blow aimed at Tamsin planned a
    walk round Ashka; Back away then
    brought Maren closer, and Cancel
    left the walk planned. (The edge of
    reach is on the straight line from
    Tamsin through where Maren stands,
    which can be nearer than a walk
    round someone. Now Back away only
    goes further off, else greys; and
    Cancel forgets a walk aiming
    planned, keeping one planned by
    hand.)
  - A heal on oneself read "Use Mend
    Wounds on Maren", on Maren's own
    turn. (Now "Use Mend Wounds on
    self".)
  - The skill list should say what each
    skill would do, or a new player
    can't tell what a passive like
    steady aim does (added with steady
    aim, 0.0.27).
  - Breaking walls should come with
    restoring them, and raising new
    ones (conjured or generated), in
    the plan and the code (see After
    that).
- **0.0.26, breaking walls**:
  - Gorrum, walking up to Kestrel-9
    among the pillars, stopped beside
    a pillar with 1.6 steps left; a
    second tap went further. With Wren
    and Oswin in front of Kestrel-9, a
    tap planned nothing at all; Wren
    likewise stuck on a pillar on the
    way to Tamsin. (A plan that can't
    reach its spot slid toward it and
    stopped where a wall or a unit
    caught it. Now, if the move area
    has a spot nearer the target, the
    plan goes there, round whatever is
    in the way.)
  - On the commander's turn, the foe up
    after it was ringed as if on turn.
    (Now nobody is.)
  - The commander's pass logged only
    "[400] Commander", and a restore
    only the layer's line. (Now "The
    commander passes", or "The
    commander restores Gorrum" and the
    layer's line, all under the
    arena.)
  - A restore's preview, "Stone Shell
    +85, now 205", didn't say what 205
    was. (Now "Stone Shell +85: 120 →
    205 of 340", and heals the same.)
- **0.0.27, move area and Axiom**:
  - The skill list opened already
    "Against Gorrum", as if something
    were picked (he was the foe Isolde
    walked toward); once Frost Bolt was
    planned on him, his row and the
    list both previewed it. (Now the
    line says why: "Previews against
    Gorrum, who you're walking toward",
    or "your last target"; and once a
    skill is planned, only the target's
    row previews it.)
- **0.0.28, terrain**:
  - Once a foe was picked to walk
    toward, nothing dropped it: Undo
    forgot the move, but the foe's row
    (Up close, In range) stayed. (Now
    Undo forgets both, and is there
    while either is.)
  - Moving shouldn't be what a tap does
    by default: it should be a state
    you turn on, clear at a glance, and
    taps elsewhere should later show
    what's there. (Now the Move tab is
    that toggle: taps and drags plan a
    walk only while it's open, and a
    turn opens on the skills. Outside
    it, a tap on a unit, a wall or a
    patch of ground shows what it is
    under the arena. Later, a unit's
    own move button, once sprites come.)
  - Foes close together are hard to
    pick between. (Now tapping a
    portrait in the turn order picks
    that unit, as a tap on it in the
    arena does.)
  - What does the bog do? (Slows: double
    movement to cross. Battle info said
    so; now a tap on it does too.)
  - Swords chipping pillars doesn't make
    sense. (Walls used the layers'
    matchups, where slash and pierce do
    half to stone. Now walls have their
    own: slash and pierce do nothing to
    stone, so a sword can't be aimed at
    a pillar; crush and fire still
    break it.)
  - A planned move left about 0.2 steps,
    and after committing, another tap
    got closer. (The plan round what's
    in the way stopped on the move
    area's 20 cm grid; now it carries on
    toward the target as far as the
    movement goes.)
  - Conjured terrain, not just walls: a
    unit leaving a trail of flowery
    grass that heals (see After that).
  - The commander's restore should
    always be there, and its rows don't
    scale to many actions and units.
    (Now its actions are a list, like a
    unit's skills: pick one, tap an ally
    in the arena or its portrait, then
    give the order. Restore mends the
    most worn layer, not only the outer,
    so it's there whenever any layer is
    worn.)
- **0.0.32, towers** (the owner's notes,
  numbered as given):
  1. The turn is confusing. Wren's turn
     opens on three tabs, Move, Skills
     and Actions, but moving and using a
     skill are both things she does with
     her turn. Picking Shortsword and
     tapping a foe draws the move ghost,
     and then nothing says whether she
     is in reach or not.
  2. Back away sometimes moves the unit
     a little upward rather than away.
     (The edge it goes to lies on the
     line from the target through where
     the unit stood when the turn began,
     not through the planned spot. A
     plan off that line makes it jump
     sideways.)
  3. The move area's edges are steps of
     small squares: the field reads as a
     grid, not free movement. Before
     walls, its edge was curved. (Since
     C5 the area is what walks on the
     20 cm grid reach, drawn cell by
     cell.)
  4. Units should face a direction, and
     damage and skills could change with
     the side a unit is hit from (a
     dagger's backstab).
  5. A skill's power doesn't help. The
     damage preview and the share of the
     foe it takes away should be enough.
     How strong a skill is needs some
     other sign.
  6. Layers shouldn't all be shown all
     the time. Think of a boss with
     several health bars.
  7. Not every unit should be exposed
     when it loses its last layer. That
     should be a passive, where it makes
     sense for the unit.
  8. The arrow pad and the circling
     control feel finicky; moving needs
     a better way.
  9. Units will have many skills and
     passives.
  10. Balance is slow, and checking it
      doesn't make sense yet. Working
      out the battle system matters
      more.
- **0.0.33, one turn, plainly** (D1; the
  owner's notes, numbered as given):
  1. The turn order is cut off: the
     ring round the unit on turn loses
     its top and bottom, and the last
     portrait shows by half. Rather than
     scroll, it should end in a button
     that opens the rest.
  2. The strength dots aren't worth
     having yet. The damage preview's
     range says enough.
  3. The planned skill is too much at
     once: Use, the reach line, the
     target's whole row (its layers,
     passives and a second "Out of
     reach"), Back away and Cancel, a
     row each, before Move.
- **0.0.34, a calmer turn** (D1b; the
  owner's notes, numbered as given):
  1. Move feels apart from the skills.
     Drawn as sprites, the unit on turn
     should have its own card at the
     bottom of the screen: its portrait,
     so it's plain whose turn it is, its
     layers, and its commands, all in
     one place. Move and Skills are both
     top-level choices in a tree, as in
     the command menus of tactics games.
  2. Nothing says Move can walk toward
     a foe by tapping it. A left and
     right picker could choose the
     target (a foe, an ally, even one
     knocked out), which also helps
     accessibility: then pick what to
     get in reach of, walk toward, or
     back away from, even from more
     than one unit at once.
- **0.0.35, the arena in SpriteKit**
  (D1c-1).
- **0.0.36, the turn card** (D1c-2).
  - Felt like (owner): not right. As in
    the FFTA screenshot, the arena
    should take the whole screen, with
    the other pieces drawn on top. The
    game stays portrait; the owner
    asked whether to turn the view a
    quarter turn counter-clockwise.
    Agreed, for the arena only (not the
    text and buttons): it's 15 by 8 m,
    900 by 480 points, so turned it
    nearly fills a portrait phone, and
    counter-clockwise puts the party
    (starting on the left) at the
    bottom, near the thumb. D1c-3.
- **0.0.37, the arena turned and full
  screen** (D1c-3).
  - Felt like (owner): the turn is
    right, and panning is good. Full
    screen is better, but the arena
    feels small. Seen from straight
    above, every sprite would have to
    be drawn from above too: a 2.5D
    look suits this view best. Some
    panels get cut off: the picked
    unit's Info wraps to "Inf" and
    "o". And the iOS look of the menus
    isn't a game's: games style their
    own.
  - Agreed: the arena seen at a slant,
    isometric as in FFTA, with units
    standing upright on it, closer by
    default and pinched to zoom (D1c-4,
    first, owner's call); then the
    game's own look for the panels and
    buttons (D1c-5).
  - Light and dark: games don't follow
    the phone's setting; they set their
    own look, and can change it with
    what's on screen. The game will
    choose each screen's look, not the
    phone, with one snapshot a screen
    (owner, with D1c-5).
- **0.0.38, the arena at a slant**
  (D1c-4).
  - Felt like (owner): the slant looks
    great, and so do the standing
    placeholders; the starting zoom is
    right. Moving could use work, later.
    But using a skill and picking a
    target makes the whole arena jump:
    it should stay put while picking.
    The jump: the camera keeps the unit
    on turn in the middle of what the
    panels leave clear, and the skills
    card grows and the picked unit's
    row appears. Fixed in 0.0.39: the
    arena holds still while the move or
    the skills are open (D1c-4b).
  - Asked: could the arena be seen from
    the other three corners too, turned
    a quarter at a time? Yes, later:
    only the drawing turns, as now
    (the eighth of a turn becomes three,
    five or seven), with the units
    drawn back to front for that corner
    and sprites drawn facing each way.
    Not yet planned in.
- **0.0.39, the arena holds still**
  (D1c-4b).
  - Felt like (owner): the arena no
    longer jumps while picking a skill
    and a target. Next: the game's own
    look (D1c-5).
- **0.0.40, the game's own look**
  (D1c-5).
  - Notes (owner):
    1. Leave, top left, quits mid fight
       at once: it should ask first.
    2. Once a unit is picked, tapping
       elsewhere doesn't drop it: there
       is no way to clear a pick.
    3. The move's card is unclear: its
       bold "Move" heading reads as the
       button that moves, but the move
       happens on Commit move.
  - Agreed: all three fixed alongside
    the next item, the target picker
    (D1d-1, 0.0.41).
- **0.0.41, the target picker** (D1d-1).
  - Felt like (owner): the move card is
    clearer now, and asking before
    leaving is fine. But:
    1. Tapping a unit makes the arena
       jump, and tapping an empty spot
       drops it back (the line a tap
       shows grew the panels over the
       top, and the camera followed
       them on the commands).
    2. The words of Move, Skills, Wait
       and Status don't line up.
    3. The picker in the top bar seems
       out of place: picking a target is
       part of choosing a walk or a
       skill, so it belongs on the card.
    4. Later, maybe: landscape, by
       turning the phone over (After
       that).
  - Agreed: Keep clear (D1d-2) waits
    (owner's call: low priority until
    fights have more units to steer
    round); next is D2, the smooth move
    area, with these three fixes
    (0.0.42), then D4, facing.
- **0.0.42, a smooth move area** (D2).
  - Felt like (owner): the round move
    area looks great, and the commands
    line up now. But:
    1. Next, on a foe's turn, is on the
       left, and a right-handed thumb is
       on the right.
    2. The newest log line, top left
       under the turn order, isn't
       needed: it takes up the screen.
    3. Picking a skill and then a foe
       with the picker, no Use button
       came (a skill picked aimed only
       at the last unit a skill hit this
       turn, never at the one picked).
    4. The arena still jumps, mostly as
       a unit is let go (a plan on the
       card pushed it up, and letting
       the target go dropped it back;
       back on the commands, it
       followed the panels again).
  - Agreed: these four fixed first
    (0.0.43). Then two changes to the
    battle system (owner's call), before
    facing: power around 1000 (D2c) and
    skills over the top (D2d). Then D4,
    facing; D3, D5 and Keep clear after.
- **0.0.43, fixes from 0.0.42** (D2b).
  - Felt like (owner): Next is in a good
    spot, no log line at the top is
    good, and the arena didn't jump.
    But the commander's turn:
    1. No target picker on it.
    2. Its order had no button to press
       (the order's name read as plain
       text).
    3. Picking another ally, the
       preview didn't change (an ally
       the order couldn't go to was
       passed over, and a ward's line
       named nobody).
  - Agreed: those fixed, with power
    round 1000 (D2c), in one pull
    request (0.0.44, owner's call).
- **0.0.44, power ×10 and the
  commander's turn** (D2c, D2e).
  - Felt like (owner):
    1. 1000 should be the pivot, not
       the top: a plain skill at 1000,
       those above it paying for it,
       those below gaining something.
       Scaling by ten made 1000 the
       strongest (Lunge).
    2. The arena still jumped once:
       the commander warded an ally,
       the next unit's turn began with
       that ally still picked, and a
       tap on the arena let it go.
    3. Mend Wounds, with an ally
       picked, previewed against Wren,
       the last unit hit, and showed
       nothing for the ally.
  - Agreed: 2 and 3 fixed, with 1000
    as the pivot and the skills over
    the top (D2d), in one pull request
    (0.0.45, owner's call).
- **0.0.45, 1000 as the pivot, skills
  over the top** (D2c, D2d, D2f).
  - Felt like (owner): the skill names
    are fun. But:
    1. On the commander's turn the
       arena still jumped: an ally
       picked with the arrows, then
       Ward, and the button to give it
       showed and moved the arena.
    2. With no skill left to use, the
       skills stayed open, all greyed
       out: should it go back?
    3. The target picker could show the
       unit picked's portrait and
       health.
    4. Once the battle is won or lost,
       it could go back to the title,
       not only fight again.
  - Agreed: all four in one pull
    request (0.0.46, D2g).
- **0.0.46, a calmer commander's turn,
  Leave once over** (D2g).
  - Felt like (owner):
    1. A battle could open on the
       matchup, three against three,
       with Begin: a foe going first
       is jarring.
    2. In the turn order the commander
       is wider than the units: all
       the same width, portraits only,
       a tap for more. More shouldn't
       open a new row but move the row
       along in place: a battle may
       later have many units.
    3. Skip to your turn isn't needed:
       you want to see what the foes
       do (fast forward, later, once
       there are animations).
    4. The log could give what allies
       have left, in percent, as they
       take damage.
    5. The top row of buttons could
       fold into one menu button, by
       the turn order: Leave, the log,
       the battle's info, and more
       later.
    6. A tap on a unit shows a pop-up
       like the ground's, a little
       lower: maybe not needed, as
       Status says it all.
    7. The turn order doesn't need its
       "Turn order after…" heading
       (arrows and highlights, once
       there are portraits).
    8. Zones could move out of the turn
       order, into that menu: battle
       commands go there (turning the
       camera, later).
    9. One button for a unit's card,
       always Status (a target's said
       Info).
    10. Grace (Maren) can't target
        herself: no button when she
        has nothing to heal.
    11. Should the commander's Restore
        mend the outer layers?
    12. Targeting never picks the unit
        on turn: Grace should, even
        with nothing to heal.
    13. Should allies walk past each
        other?
  - Agreed: all thirteen in one pull
    request (0.0.47, D2h); allies walk
    through each other but can't stop
    on one, Restore mends the outermost
    worn layer, and the unit pop-up
    goes (owner's calls).
- **0.0.47, the matchup, one menu,
  equal portraits** (D2h).
  - Felt like (owner):
    1. A unit picked, tapped again,
       could be unpicked.
    2. Get in reach of, in the move,
       lists every skill: too much
       once a unit has many.
    3. Each unit's pools could show as
       bars too, besides its layers.
    4. After the commander's turn, the
       foe's turn could start with the
       camera on it.
    5. An allied Gorrum in front of a
       foe hides it completely.
    6. The turn order and the menu
       button could be the same
       height.
    7. A unit picked could show its
       layer bars, not a Status
       button; a tap there opens its
       card.
    8. Get in reach would be more use
       on the skill, aiming at a foe.
  - Agreed: all eight in one pull
    request (0.0.48, D2i); a unit in
    front of another turns see-through
    (owner's call).
- **0.0.48, fixes from 0.0.47** (D2i).
  - Felt like (owner):
    1. Doing damage or healing with the
       layer bars up, a blinking range
       could show what it would do,
       breaking and piercing layers and
       knocking out included.
    2. Move, Skills, Wait and Status
       could be four round buttons.
    3. In the skills, "range 6 steps"
       beside "melee, 1 reach" confuses;
       slash and pierce could be part of
       the skill's info.
  - Agreed: all three with D3 in one
    pull request (0.0.49). Layers each
    take damage on their own: a skill
    may hit a layer under the outermost
    directly, and the bars have to show
    it (owner's call).
- **0.0.49, layers like a boss's bars**
  (D3).
  - Felt like (owner):
    1. At the start of a battle the
       matchup could stay centred, then
       the camera move to the first
       unit (later, animations may shift
       the screen instead).
    2. The last bar under a unit's
       layers looked a little thinner
       than the others.
    3. "Weak on" and "Strong on" lines
       clutter the skills; an info
       button by each skill could hold
       them.
    4. Unseen layers show too much. A
       layer could show when the one
       above it breaks, and stay shown
       once repaired.
  - Agreed: all four with D4 in one
    pull request (0.0.53; 0.0.50 to
    0.0.52 went to Gerald's animation).

- **0.0.50, Animation playground**.
  - The owner liked Holy Blade and Trot.
    Twelve animated units in Crowd ran
    smoothly. Idle jumped at the loop.
  - Agreed for 0.0.51: fix idle, bring
    Gerald into battle on both sides,
    and animate movement for the other
    units' placeholders too. Keep the
    playground. See ARTWORK.md for the
    phone checks.

- **0.0.51, Gerald in battle**.
  - On the phone the camera jumped ahead
    of the walk and cut straight to the
    next turn. Holy Blade seemed absent.
- **0.0.52, battle camera**.
  - Keep a player move in the current
    view until it approaches the edge.
    Follow a foe along its path. Finish
    the action before easing across to
    the next unit. Check Holy Blade both
    standing and after a move, including
    with automatic turn ending enabled.

- **0.0.53, facing** (D4, #95).
  - Selecting a target jumps the camera.
    Info expands the list and Use changes
    its height when an action is ready.
    The owner wants range, damage kind
    and discipline in the detail view.
  - Battle animation checks are pending.
    Keep the playground feedback separate
    from the live fight. See
    [phone checks][phone].

- **0.0.54, steady targeting and
  skills** (D5, #99).
  - Felt like (owner):
    1. Commander ally targeting could
       centre the ally targeted.
    2. The commander's targeting card
       changes height with how many
       layers the ally has.
    3. Targeted units could have a clear
       marker on screen, like a Sims
       diamond.
    4. No "Unseen layers" at all (said
       after 0.0.49 too): layers show
       up as they're revealed, and stay.
  - Agreed: all four in one pull
    request, 0.0.55, before long lists.

- **0.0.55, commander targeting and
  layers** (#101).
  - Felt like (owner):
    1. Targeting a foe shows two bars,
       but its card tells of one layer
       only. What's the second?
    2. Tapping to face after Wait only
       takes taps pointing backwards,
       and Gerald's figure doesn't turn
       to the way he faces.
    3. Auto battle should be an option,
       maybe the default. Later, a way
       to "program" units, like
       gambits (in `brainstorm-3.md`).
    4. The party nearly always wins
       against the computer, thanks to
       the commander. The layered
       damage feels about a quarter
       done. Maybe this arena is a
       testing playground, a mode once
       drafting exists, and the real
       game sets the units against
       swarms of weaker foes (in
       `brainstorm-3.md`).
    5. The turn order as in two other
       tactics games (screenshots): the
       unit on turn's portrait, name
       and health are one piece at the
       head of the row, not apart.
  - Found, reading the code:
    1. The second bar is a pool
       (stamina green, mana blue,
       charge orange): since 0.0.53
       drawn like a layer bar, 5 points
       high, unlabelled
       (`PoolBars`), right under the
       layers. The card lists pools as
       text ("stamina 60 of 100"), not
       as a bar.
    2. A tap over a unit's figure
       counts as a tap on that unit
       (`ArenaCamera.hit`), and the
       figure stands up the screen from
       its circle. While facing, a tap
       on the unit's own figure is its
       own spot, which keeps the way it
       faced; so a tap just in front
       (up the screen) changes nothing,
       and one farther up, on a foe,
       faces the nearest foe, as it
       already did. Taps behind miss
       the figure and work. Gerald's
       figure is never told the facing:
       `BattlePlayer.Piece` has no
       facing, only the arrow on the
       floor follows it.
    4. The tactical AI can already play
       either side (the simulator's
       `SIMULATE_PARTY_MIND`), so auto
       battle needs the screen, not new
       rules.
  - The owner, on these:
    1. A unit can have several pools,
       and a foe's aren't known unless
       an ability shows them. So foe
       pools stay hidden, like unseen
       layers, until something reveals
       them; the party's own are
       labelled apart from layers.
    2. The taps were a little in front
       of Gerald, and the arrow stayed
       pointing behind him, shifting a
       little with each tap. The
       figure-tap reading above doesn't
       explain that (it would leave the
       arrow as it was), so the cause is
       still open. One fit: the facing
       is worked out from where a
       planned move ends (`heading`, from
       the ghost), while the arrow is
       drawn on the unit where it
       stands; a tap between the two
       faces back from the move's end.
       0.0.56 pins it with a test first.
    3. Auto battle as the default, and
       a selling point: the arena's free
       ground, with no grid, makes a
       battle feel like watching one
       unfold, turn by turn. The
       granular controls tried (the pad,
       the clockwise arrows) are tedious
       for most players; Get in reach,
       Back away and the like are what
       an auto choice can optimise. Hand
       control stays for those who want
       it (see [Decisions](#decisions)).
  - Agreed: all of it in 0.0.56: auto
    battle on by default, the commander
    still the player's by default
    (owner's call); foe pools hidden
    and the party's labelled; the
    facing fixes; Gerald turned to his
    facing; the turn order headed by
    the unit on turn. Long lists move
    to 0.0.57.

- **0.0.56, auto battle** (#103).
  - Felt like (owner):
    1. The turn order's box is too big.
       It could sit with the unit's
       portrait and bars more smoothly,
       as in the screenshots.
    2. Even with auto on, stepping
       through turns would be nice.
  - Agreed (owner's calls): whose turn
    it is in its own box in the top
    left, and the turn order's smaller
    portraits in a separate box beside
    it, both lined up at the top; a
    Pause / Play button on the turn
    panel, Next stepping while paused.
    In 0.0.57; long lists move to
    0.0.58.

- **0.0.57, boxes and pause** (#104).
  - Felt like (owner):
    1. Auto battle feels great.
    2. On the commander's turn the top
       looked broken: the left box and
       the menu button ran tall. The
       menu button should match the
       turn order's height. (The turn
       order got first claim on the
       width, so the commander's box
       shrank until "Commander" wrapped
       a letter a line; its snapshot
       showed it, missed in review.)
    3. Next has no point while the
       battle plays on.
    4. Speed: today's pace is fast;
       slow, medium and instant would
       be good too.
    5. On auto, mid-turn, Gerald walked
       up to a unit and faced it, but
       his arrow pointed a little off;
       it righted itself as the turn
       ended.
  - Agreed: all of it in 0.0.58; long
    lists go back behind passives and
    more skills. Before that, a look at
    the battle system as it stands
    ([Toward 0.1.0](#toward-010)).

- **0.0.58, speed and fixes** (#105).
  - Felt like (owner):
    1. The commander's target picker
       changed height between no
       target and one; it should hold
       steady however many layers.
    2. Pools don't need their names
       before the bars: a small icon
       for each kind of pool, and each
       layer, would keep the widths
       even.
    3. Restore on a commander with
       every layer gone said nothing to
       restore; it should mend the
       deepest one.
    4. On auto, the screen jumped down
       a little after a unit used a
       skill. (The turn panel grew with
       the skill's log lines, and the
       arena moved to keep clear.)
    5. The commander had a turn after
       every foe looked beaten, and the
       fight was won only after Pass.
       (The rules give no turn after a
       win, so a foe was still up:
       likely a last stand, Oswin or
       Maren, left exposed; to check.)
    6. Fight again went straight to the
       commander's turn, the first unit
       already moved: Instant was on,
       and its button shows only on
       the turn panel.
  - Agreed: all of it in 0.0.59;
    passives move to 0.0.60.

- **0.0.59, steadier panels** (#106).
  - Felt like (owner):
    1. Instant was too abrupt and
       shaky. (It dropped every step's
       motion and snapped the camera to
       each unit on turn, many times a
       second.)
    2. A speed changed to Slow didn't
       reach the next fight: it stayed
       on Instant. (Fight on the home
       screen and the picker built its
       battle as the screen first
       showed, with the settings then.)
  - Agreed: Instant becomes Very fast
    (every walk and swing, at twice the
    pace, no pause to speak of); a fight
    is built as Fight is tapped. With
    them, the exposed ring promised for
    the last stand (0.0.58's note 5).
    Passives move to 0.0.61.

- **0.0.60, very fast** (#107).
  - Felt like (owner): much better. The
    turn order box could go once the
    fight is over.
  - Agreed: start on the way to 0.1.0
    ([the way there][way]), a step a
    build; passives and traits wait
    behind it. First, 0.0.61: expertise
    folds into power.

- **0.0.61, expertise into power**
  (#108).
  - Not tried on the phone (owner's
    call): every hit lands as before.
  - Agreed: skills stay centred on 1000
    (owner: it was working well). A
    layer stays points, set in terms of
    1000. 0.0.62 recentres the powers,
    with a first price list.

- **0.0.62, round 1000 again** (#110).
  - Felt like (owner): feels good.
  - Agreed: statuses next.
- **0.0.64, statuses** (#111).
  - Felt like (owner):
    1. Gerald, his Plate broken and his
       body whole, had nothing to
       restore; the outermost layer
       could be.
    2. Without animation a status is
       hard to even notice: the
       animation plan should say how
       they're animated. Do they show
       on the unit's card? (They do,
       with the turns left.)
    3. The commander's box should look
       and feel much better: with units
       on auto, it's the main thing the
       player touches.
  - Agreed: all three in one pull
    request (0.0.66, D5).
- **0.0.66, fixes from 0.0.64** (#113).
  - Felt like (owner): the menu's
    button, top right, shrinks once the
    battle is won.
  - Agreed: fix it with the next step,
    areas (0.0.67, D5).
- **0.0.67, areas** (#114). Shipped
  to TestFlight; the owner asked for
  the next step, moving others
  (0.0.68, D5).
- **0.0.68, moving others** (#115).
  - Felt like (owner): the menu, top
    right, seems to move, and Leave
    doesn't sit as it usually does
    (seen after Fight again, and after
    leaving and fighting again).
  - Found: the menu itself is the same
    size each time; it opened under the
    whole top row, so it sat lower on a
    unit's turn (a tall box) than on
    the commander's (a short one).
  - Agreed: hang it under its button,
    bundled with the next step, pools
    that differ (0.0.70, D5): not worth
    a Mac runner by itself (owner).
- **0.0.70, pools that differ** (#117).
  Shipped to TestFlight with Gerald's
  animations (0.0.69, #116); the owner
  asked for the next step meanwhile,
  ground that reacts (0.0.71, D5).
- **0.0.71, ground that reacts** (#118).
  Shipped to TestFlight. Each of the
  seven steps [toward 0.1.0][way] now
  has a first version.
  - Asked (owner): is the battle good
    enough to call 0.1.0?
  - Claude: not yet. Three gaps: every
    action picks one unit; statuses
    only harm; the minds don't plan
    with what's new (splash, pushes,
    drains, statuses, burning ground).
  - Agreed (owner): address all three
    and keep iterating, starting with
    skills that pick no target (0.0.72,
    D5). Animation stays with Codex.
- **0.0.72, skills with no target**
  (#120). Sent to TestFlight; the next
  gap, statuses that help (0.0.74, D5),
  was started meanwhile.
- **0.0.74, statuses that help**
  (#122). Sent to TestFlight; the third
  gap, minds that plan (0.0.76, D5),
  was started meanwhile. Not yet said
  how 0.0.67 to 0.0.74 felt.
- **0.0.76, minds that plan** (#124).
  Shipped to TestFlight with Gerald's
  portraits (0.0.75, #123).
  - Felt (owner), with 0.0.67 on:
    1. Gerald's portrait is missing
       from the target picker.
    2. Restore doesn't blink on the
       bars what it would mend, as a
       skill does.
    3. Restore should carry over: what
       the layer doesn't need goes to
       the next.
    4. The camera cutting to a foe's
       attack is abrupt. Say first
       "X targets Y with A"; pan and
       zoom smoothly to fit both; play
       the attack; then return to
       where the view was, as the unit
       may have more to do.
    5. Big damage numbers over a unit
       as it's hit.
    6. Gerald's hilt and thrust
       animations still look bad.
    7. The title's artwork: who works
       on it?
    8. The arena is a prototype to
       settle the battle system; game
       modes and many more kinds of
       unit can follow. The commander
       could use items, bought with
       currency won in the Novarena
       (`brainstorm-3.md`).
  - Plan (Claude): 1 to 3 in 0.0.79; 4
    and 5 next, as one step on how a foe's
    action is shown; 6 and 7 stay with
    Codex (animation and art, owner's
    call from 0.0.71's notes).
- **0.0.79, fixes from 0.0.76.**
  - Restore gives back a quarter of
    the outermost layer that isn't
    whole, as before, and what that
    layer doesn't need goes on to the
    next layer in, and the next. A log
    line for each layer.
  - What the order aimed would mend
    blinks on the ally's bars, as a
    heal does, and its line lists
    every layer reached.
  - A unit's portrait shows wherever
    its initial did: the picked row,
    the target picker and the matchup.
  - Felt (owner): "It's fine". On to
    4 and 5.
- **0.0.80, a played action shown.**
  From 0.0.76's notes, 4 and 5.
  - A foe's action (with auto battle,
    a party unit's too) is said over
    the arena's top as it's taken:
    "Ashka targets Oswin with Brimstone
    Comet", or "Axiom uses Seismic
    Slam" for a skill on no one else.
    It stays until the next step.
  - The view first eases, over about
    half a second, to hold the unit and
    its target, zooming out (up to
    three times as wide) if they don't
    both fit. The attack waits for it.
    Then the view goes back to the
    unit on turn, at the player's
    zoom, before its next step. A
    player's own action isn't said or
    framed: they just aimed it.
  - Numbers over units: what a hit
    took, white, as it lands, and what
    a skill mended, green with a plus.
    They rise and fade in under a
    second. One number a unit a step
    (a hit through three layers is one
    sum). What fire or a burn costs at
    a turn's end shows too, and what
    the commander's Restore mends.
    Nothing over a
    foe's layer the party hasn't seen,
    as the log gives no figure there.
  - Not done: the bars and the step's
    log lines still change as the step
    is taken, before the swing lands;
    a walk isn't said.
  - Dot's review: a turn ended by
    hand showed no number for fire or
    a burn; a touch while the view was
    wide landed where things stood at
    the player's zoom; a heal after a
    walk showed its number during the
    walk. Numbers now wait for what
    was last queued (`cue`), and a
    touch reads the width drawn.
  - On the phone as build 79. How it
    felt isn't recorded yet: ask the
    owner, and let that choose the
    next pull request.
  - Next, proposed: the balance pass
    with the balance check back on,
    tuning the tactical mind's weights
    (step 10 of [the way there][way]).

- **0.0.81, Gerald's reach.**
  The owner saw awkward thrusts in a
  Very Fast mirror match. The preview
  looked right. Battle scaled the extra
  distance by Holy Blade's step even
  for Thrust and Dawn, carrying Gerald
  into the target. Use each skill's own
  step at contact. Check both teams at
  full reach on Fast and Very Fast.
  - Felt a bit better on build 80.
    The owner found Very Fast too close
    to Fast. Targets turned into hits
    and the holy effects were hard to
    spot.

- **0.0.82, readable attacks.**
  - Keep Slow, Medium and Fast. A saved
    Very Fast falls back to Fast.
  - Keep the target's facing as the hit
    lands, through recoil, a shove or
    defeat. The push still follows the
    blow. Damage rules stay the same.
  - Cast the gold light above the units
    for half a second after contact.
    Check the fan of rays, sword beam
    and rising sun in a crowded fight
    on Fast, especially from behind.

  - On the phone Gerald's attacks looked
    great. Fast still felt slow between
    attacks, especially walking. The
    title art looked warped.

- **0.0.83, quicker turns.**
  - Double walk and camera speed on Fast.
    Cut the gap from 0.7 to 0.2 seconds.
    Keep attacks and reactions intact.
  - Retouch the arena and gold orbits.
    Give the planet its wide rings.
    Check the spires on entry and in
    the menu, then watch a long walk
    into a holy attack on Fast.
  - Felt (owner): the latest builds are
    in a pretty good state. Visuals and
    the camera (a bit shaky) can be
    iterated on later.
  - Agreed: before the balance pass,
    review the battle system and its
    formulas a piece at a time, starting
    with intensity; build what a piece
    turns up before the next.

- **0.0.84, intensity that's stoked.**
  From the review of intensity (owner:
  the mechanic is in a good spot; it
  isn't meant to shape fights, but
  skills will play with it).
  - Intensity is the rounds' share (92,
    1 more a round) plus what's been
    added (`Battle.stoked`; from 0.0.88
    `Battle.intensity.skills`), a number
    the battle keeps. Hits, walls,
    burns and burning ground all read
    the one value; heals still don't.
  - A passive, Stoke: as each of its
    unit's turns ends, with it still
    up, intensity rises by 2 for good.
    The log says so ("Ashka stokes:
    intensity +2 (95%)"). Ashka has it
    (Claude's pick: a fire demon heats
    the fight; easy to move). Knocking
    Ashka out stops the rise; what was
    added stays.
  - Nothing lowers intensity yet. What
    does will need a floor or a limit,
    so fights still end (owner).
  - The minds. The plain estimate (the
    basic mind, and both minds' pick of
    a bonus action's target) took every
    hit at 100%: now as it would land on
    the unit's turn, by the intensity
    then, its might, a steady aim if it
    stays put and the target's shelter.
    So a knockout it counts is one. The
    tactical mind weighs a burn and
    burning ground by intensity too.
  - The sample battle plays the same
    turns to the same end, each hit
    after Ashka's first turn a little
    harder.
  - Numbers, basic minds, open arena,
    before → after: one on one, nobody
    moved (Ashka 44%). In pairs, by a
    point or two: Gerald 42 → 41, Ashka
    47 → 48, Oswin 40 → 42, Tamsin 57 →
    59, Isolde 47 → 48, Wren 51 → 49;
    the rest the same. Threes not run.
  - To check on the phone: Ashka's row
    shows Stoke; the battle info's
    intensity climbs faster with Ashka
    up; her turn's log ends with the
    stoke line.

- **0.0.85, unit cards and title**.
  - The owner missed a resource bar and
    found passives hard to pick out.
    Teal bars show the same pools as the
    numbers. Each passive gets its own
    inset below the gold layer bars.
  - The bottom strip changed from black
    to purple on entry and the art
    shifted. Keep one full-screen crop
    and fade the shade over it.
  - On phone, check Oswin after spending
    stamina and enter and leave the menu
    with an eye on the bottom edge.

- **0.0.88, intensity reviewed again.**
  The second pass over intensity, from
  the top (owner). The rules stand; two
  small things came of it.
  - `Battle.stoked` is gone (owner:
    stoked reads wrong once it can be
    negative). Intensity is its own
    small type, `Intensity`: `rounds`
    (the rounds' share, kept with the
    tick), `skills` (what skills and
    passives have added or taken, which
    may go below 0) and `percent` (the
    two together, what damage scales
    by). Owner's pick, over a single
    word (shift, swing, tide) and over
    `fromSkills`, which other things
    could be too. It matches what the
    battle info says, and the floor has
    a home. Stoke stays the name of the
    passive that raises it. No rule
    changed. The formula for the
    rounds' share is `Rules.rounds(at:)`
    (was `Rules.intensity(at:)`).
  - The battle info shows where the
    number comes from once a skill has
    moved it: "98% (rounds 94, skills
    +4)". Unmoved, it shows "92%" as
    before. Owner: the right direction;
    the sheet will be made better
    looking later anyway.
  - Noted, left alone: 92% is rarely
    seen, as only units faster than 100
    act before tick 100; the minds
    count what skills have added so
    far, not stokes to come, which
    matters only once a big one-off
    stoke exists.
  - Still open: nothing lowers
    intensity. What does needs a floor
    or a limit, kept in `Intensity`.
  - To check on the phone: with Ashka
    up, the battle info's intensity
    shows the rounds and skills apart
    after her first turn.
  - The review goes on a piece at a
    time. Order proposed by Claude, not
    yet agreed: the timeline (speed,
    wait, weight, pace, ties); damage;
    layers and matchups; pools and
    prices; statuses; movement and
    ground; reactions and the
    commander; the minds.
  - Lesson (owner): a question inside a
    long report gets missed, and a
    reply about something else isn't a
    yes (Claude took one about the info
    sheet as approving a rename). How
    to ask is in `CONTINUITY.md`.

- **0.0.90, the battle system reviewed.**
  From the third review of intensity
  (owner: 92% and Stoke stay; see
  [Questions still open][open-0-1]).
  - Burning said "takes 150 burn" and
    the vents "600 fire damage", their
    raw powers. A skill's Info, a unit's
    row, the battle info and a tap on
    the ground now show them at the
    battle's intensity (552 for the
    vents at 92%), before layers. Only
    the text changed.
  - It can still land a point or so
    higher, as intensity may rise
    before the turn ends.
  - The battle info says so too: all
    damage is scaled by intensity,
    healing isn't, and burn numbers
    already count it (before: "every
    hit does this share").
  - Wards no longer soak burns or
    burning ground (ST1 in the open
    questions).
  - Burning ground burns whoever comes
    onto it, walking, crossing or
    pushed, once each time, and again if
    a turn ends there (MG1).
    - Walks go round it if the unit has
      the movement for it, else through.
      A tap on the fire itself still
      walks in.
    - A unit it knocks out falls where
      it came onto the fire, and its
      turn is over: no skill after.
    - In 228 simulated pairs in the fen
      the ground burned 141 times (87
      before); 4 pushes landed on the
      vents, and all 4 burned.
    - A plan that walks through fire the
      unit wouldn't survive says "Fire on
      the way would knock it out", on
      the move and the skill, and Use is
      off (Dot's review: it said "In
      reach"). The walk itself is still
      the player's to make.
    - Ground lit under a unit isn't
      come onto: it burns at the turn's
      end only.
    - A turn begun stays the unit's own:
      tied with another, a burn on the
      way could have cost it the rest.
  - The commander's Restore mends an
    exposed unit's body first, so it's
    no longer exposed (RC1). Its text
    says so, so the commander's pictures
    need recording again too.
  - A turn that does nothing (no move, no
    action, no bonus; turning to face is
    fine) waits 60% of the usual: Oswin
    75 ticks. The next quickest, a light
    action standing still, waits 67%.
    Standing still to act stays at 90%
    (TL1).
  - An enchantment a unit gives itself
    (Axiom's Shrouded) no longer counts
    the turn it's given on, so it covers
    two rounds of the foes' turns. A
    stance (Focused) still does, as it
    helps that turn's hits (ST2). Axiom
    wins 54% of pairs (52% before).
  - To check on the phone: the vents'
    number in the battle info climbs
    with the rounds; in the fen, a push
    onto the vents burns at once, and a
    planned walk bends round them.
  - Every piece of the battle has been
    reviewed. Next: how this build
    feels on the phone, then the balance
    pass, starting with heavy skills.

- **0.0.91, hexes** (PR 1 of
  [the plan][plan]).
  - A hex: a status laid on a foe by a
    skill that does no damage
    (`Status.Kind.hex`, `Kind.hex`,
    `Hex.swift`). Different hexes
    stack; the same one starts afresh.
  - What stops it (H1): a ward soaks
    it, using one of its hits; else
    the outermost layer left, if it's
    of a material the hex names. With
    no layer left, nothing. It isn't a
    hit: no dodge, no bodyguard. A
    spell (in casts) can be countered.
  - On Maren (U1): Condemn, 30 mana,
    range 4 m, a prayer (it shares the
    turn's one with Grace). Condemned:
    the foe takes a quarter more for 2
    of its turns. An energy shield
    stops it.
  - No locks (B1): a unit remembers
    that its turn was pushed back
    since it last acted
    (`BattleUnit.delayed`). No stun
    lands while that's set, whichever
    stun and whether or not the first
    is still on it; the log says "can't
    be Stunned again yet". Nothing
    changes for today's units, with
    one stun among them.
  - The minds: both lay a hex on the
    foe they hit before the hit, not
    after; not on a foe that has it,
    nor one whose outer layer stops
    it; and only if they could still
    pay for their dearest skill after
    (Maren keeps 50 mana for Pillar of
    Light). The tactical mind weighs a
    shelter over 100 at 4 a percent a
    turn (Condemned, 200), as a tax.
  - The screens: the skill's Info
    ("Lays Condemned on a foe for 2
    turns: takes 25% more", "A hex: a
    ward soaks it", "Stopped by
    energy"), the preview ("Condemned
    for 2 turns", the layer that stops
    it, or "Its ward soaks it (2
    left)": a hit on a warded unit
    says that now too; Dot's review)
    and the foe's row.
    Maren's skill list has a fourth
    row, so her pictures need
    recording again.
  - Simulated, plain minds, open
    arena, no commander: every unit's
    win rate is as in 0.0.90 (Maren
    50% one on one, 55% in pairs, 53%
    in threes). The minds seldom lay
    Condemn: only when Maren has 80
    mana and uses her mace. Without
    the rule about mana they laid it
    every turn, she had none left for
    Pillar of Light or Grace, and won
    27% one on one (pairs 54%, threes
    54%); a cheaper Condemn didn't
    mend that (20 mana: 22% and 57%;
    15: 44% and 63%). So how good
    Condemn is in a player's hands
    isn't measured yet; a mind that
    plans its mana is PR 16's. The
    sample battle's log is unchanged.
  - Not in this build: a held-off stun
    isn't in the preview (as before,
    it says nothing); a hex has no
    price yet (PR 12).
  - To check on the phone: Condemn on
    a foe, then a hit on it; on
    Kestrel-9 with its shield up and
    down; that it's gone after the
    foe's second turn; a foe Maren
    laying it on a unit of yours, and
    on one the commander has warded.

- **0.0.92, taking statuses off** (PR
  2 of [the plan][plan]).
  - The owner's call after 0.0.91:
    build the plan's pull requests one
    after another, and give feedback
    on the whole at the end, not a
    TestFlight build and notes between
    each. So "how it felt" is open for
    0.0.91 onward.
  - A skill can take statuses off its
    target (`Ability.strips`,
    `Strip.swift`): the newest one, or
    all. A heal cleanses an ally of
    hexes and conditions; a hit
    dispels a foe's enchantments and
    stances, if it wears a layer and
    leaves the foe up (not through a
    ward, nor if immune, as a drain).
    A heal with a cleanse can go on an
    ally with nothing to mend.
  - Cleansing Stunned takes the status
    off, not the wait already served,
    and the unit still can't be
    stunned again before it acts
    (B1's mark stays).
  - A skill can do more against a
    target with a status of one kind
    (`Ability.preys`, `Prey`); the log
    says "B is Condemned: +25%".
  - On units (U1, as suggested):
    Maren's Grace also takes the
    newest hex or condition off;
    Isolde's Ice Shard takes the
    newest enchantment or stance off
    a foe it wears; Gerald's Judgement
    Thrust does a quarter more to a
    hexed foe (with Condemned's own
    quarter, 56% more).
  - Prices: a strip is 90% of the
    power, a prey 95% (it needs a hex
    there first). So Grace is 705
    (750), Ice Shard 405 (450) and
    Judgement Thrust 1530 (1600). The
    sample battle's log changes only
    in what the thrust takes: the same
    turns, the same end.
  - The minds: both count a prey in
    what a hit would do. A bonus
    strip goes where it's worth most:
    what it wears or mends, and what
    it takes off (`Effect.relief`: a
    might or a shelter 4 a percent a
    turn left, a burn, tax or hobble
    as much as leaving it is worth, a
    stun nothing). A dispel counts
    only on a foe the hit would wear
    and leave up: not through a ward,
    nor on an immune layer (Dot's
    review). A bonus skill that
    would do nothing for anyone isn't
    used. The tactical mind weighs a
    main action's strip the same way.
  - The screens: a skill's Info
    ("Takes the newest hex or
    condition off its target", "Takes
    the newest enchantment or stance
    off a foe it wears down", "25%
    more against a hexed foe"), and
    the preview's last lines ("Takes
    off Shrouded").
  - Simulated, plain minds, open
    arena, no commander: in pairs and
    threes every unit is within 2
    points of 0.0.91 (Gerald 41% and
    37%, Maren 56% and 54%, Isolde 46%
    and 49%). One on one, Maren falls
    to 38% (50%) and Rosie rises to
    55% (44%): Maren now loses to
    Rosie both ways round. Why wasn't
    looked into (a smaller Grace, or
    mana spent cleansing Burning);
    it's inside the 33-66% band, and
    the balance pass is PR 12 to 15.
    The rest one on one as before.
  - Not in this build: the preview
    doesn't say a prey's share of the
    damage (the numbers include it);
    "Nothing to mend" is still what an
    ally with nothing to mend or take
    off says.
  - To check at the end: Ice Shard on
    Axiom under its Nano Shroud, and
    on Tamsin in her Hunter's Focus;
    Grace on a burning ally at full
    health; Condemn, then Judgement
    Thrust on the same foe.

- **0.0.93, effects open up** (PR 3 of
  [the plan][plan]).
  - Damage over time is of any kind
    (`Effect.harm(Int, Kind)`, was
    `burn`): a burn, and now a poison
    (`Kind.poison`: only leather,
    cloth and flesh take it). It lands
    as each of the unit's turns ends,
    by the intensity then, past a
    ward, as the burn did.
  - A tax under 100 is a haste: the
    same case, tested both ways.
  - Mending over time
    (`Effect.mend`): as each turn
    ends, after any harm, as a heal
    (into the outermost layer it can
    mend, not scaled by intensity).
    The log says "B recovers:
    Bandaged".
  - A lock on a pool (`Effect.lock`):
    the unit can't pay from it. One
    check covers every payment it
    chooses (`spendable`): a skill's
    cost, a reaction, a walk (L1:
    movement can be locked, a root;
    no unit has one yet). The pool
    still refills and rests, and can
    still be drained.
  - A status can have more than one
    effect (`Status.effects`), so
    Shocked could take the lock.
  - An enchantment a unit gives
    itself starts with its next turn,
    as before. What counts as a turn
    ends now follows that: the turn
    it's given, it doesn't mend or
    shorten the wait, so it lasts the
    turns it says, on itself as on an
    ally (Dot's review).
  - On units (U1, as suggested).
    Wren's Dagger Throw leaves
    Poisoned: 100 poison a turn for
    three turns, stopped by metal,
    wood, stone, ember and energy; by
    the price list the throw is 405
    (450). Maren's Fervor, a third
    prayer (30 mana, one prayer a
    turn): Fervent, every wait a
    fifth shorter for two turns, on
    herself or an ally within 4 m; an
    enchantment, so Ice Shard takes
    it off. Shocked, which Kestrel-9's
    Arc Lance leaves, also locks
    charge: that is how "a lock on
    Arc Lance" was read, and it bites
    only Kestrel-9 and Axiom.
  - Mending over time wasn't on the
    list of units, so it went to
    Tamsin: Field Dressing, a bonus
    for 30 stamina, on herself or an
    ally beside her: Bandaged, 150 a
    turn for three turns (75 into
    leather, which mends at half). It
    was first tried on Oswin, then
    moved: it changed the sample
    battle, which most of the app's
    sample screens play.
  - The minds. The tactical mind
    counts a poison and a lock in
    what its main action leaves (a
    lock 50 a turn, and nothing on a
    unit without that pool). Both
    send a bonus skill where its
    status would land and is worth
    most, with what it wears: Wren's
    dagger goes to a foe who takes
    the poison (Dot's review). The
    plain mind's main action still
    goes by damage alone. Taking
    a haste or a mend off a foe
    counts for a dispel. The rule
    that kept mana back from Condemn
    (none that would leave less than
    the unit's dearest other skill
    costs) now covers every skill
    that shares its bonus with
    another, so Fervor too. Tried for
    every status a skill gives, it
    changed how Axiom spends charge
    and took Maren to 27% one on one,
    so it stays narrow. A mend isn't
    given to a unit with nothing to
    mend, or one that has it.
  - So the minds rarely pray for
    Fervor: only with 80 mana or more
    after the turn's action, and
    nobody to Condemn or mend. At 15
    mana Maren prayed it on her first
    turn, which changed the healing
    sample stage (seven tests and a
    snapshot), so it's priced like
    her other prayers. The player can
    use it freely; whether the minds
    should use it more is for the
    balance pass.
  - The screens: a skill's Info and a
    unit's row say each effect
    ("waits 20% less", "mends 200 as
    each turn ends", "can't spend
    charge", "takes 100 poison as
    each turn ends, before layers"),
    joined when a status has two. A
    unit's row leaves out what does
    nothing to it: Gerald, Shocked,
    isn't told about charge.
  - The sample battle is unchanged.
    Wren moves first in the dodging,
    countering, crowded and order
    sample stages, so her dagger now
    takes 372 (414) and poisons
    Isolde there: those snapshots
    were recorded again.
  - Simulated, plain minds, open
    arena, no commander, after Dot's
    review. One on one, every pairing
    is as 0.0.92. In pairs and threes
    everyone is within 2 points:
    Tamsin 60% and 58% (59% and 59%),
    Axiom 52% and 54% (54% and 56%),
    Kestrel-9 54% and 50% (53% and
    48%). Before the review's fix
    (the dressing mending the turn it
    was tied, too) Tamsin beat Rosie
    one on one and was 62% in pairs;
    the dressing began free at 200 a
    turn (64% and 62%).
  - Not in this build: no cap on
    stacked statuses (S1); the pools
    on a unit's row don't mark a
    locked one (the status line says
    it); no root on a unit (L1).
  - To check at the end: Wren's
    dagger on Isolde (poisoned) and
    on Gerald (plate stops it);
    Fervor on Gerald, and how the
    turn order moves; Field Dressing
    on a worn Tamsin; Arc Lance on
    Axiom, then its skills greyed.

- **0.0.94, what a spell is, and
  reactions as data** (PR 4 of
  [the plan][plan]).
  - A skill says whether it's a spell
    (`Ability.spell`): a counterspell
    answers it, a dodge doesn't. Every
    skill measured in casts is one;
    Arc Lance isn't (R2), so it can
    still be dodged and not
    countered. With no rule reading
    it, a skill's `Measure` (reaches,
    casts, arcs) was read by nothing:
    no screen showed it (a skill's
    range is said in the unit's own
    steps), and CI's unused-code
    check failed on it, so it's
    gone, with those three measures.
    It comes back when a screen says
    a range in them.
  - A reaction is data (`Reaction`:
    what it answers, its pool and
    cost; a counterspell's range is
    in its trigger). Dodge is 40
    stamina and counterspell 50 mana
    within 3 m, as before, but a unit
    can be given one at another
    price. `dodgeCost`, `counterCost`
    and `counterRange` left `Battle`;
    one check (`reaction(of:to:by:)`)
    says whether a unit would answer
    a skill.
  - A reaction counts as spending its
    pool (R1): paid through
    `BattleUnit.pay(_:from:)`, so the
    pool doesn't rest that turn. No
    unit that reacts has a pool that
    rests yet (Wren's stamina and
    Isolde's mana only refill), so
    nothing plays differently: the
    sample battle's log and every
    simulated win rate are the same
    as 0.0.93.
  - The screens: the counterspell
    question says the reaction's own
    price ("Counter it, for 50
    mana?"): the one the rules would
    pay (`countering`), so a unit
    with two is asked about the
    first it can use.
  - One rule still reads a `Measure`,
    a pool's, not a skill's: a walk
    that ends within a tenth of the
    movement's measure of all it has
    spends all of it, as that's how
    far the screen rounds. Left as
    it is.
  - Not in this build: a skill's Info
    doesn't say it's a spell.
  - To check at the end: Isolde's
    counterspell question on Rosie's
    Falling Star; Wren dodging a
    blade and not a spell.

- **0.0.95, a spot as a target** (PR 5
  of [the plan][plan]).
  - The rules: a skill can be aimed at
    a spot (`Aim.blast(radius:)`):
    any spot in the arena within its
    reach and in sight, anyone there
    or not. It lands on every foe
    within the radius of the spot,
    edge to edge, each a hit of its
    own, whole (as a sweep: no
    bodyguard steps in, a dodge
    each). The ground under the spot
    reacts to its kind even with
    nobody on it, so a burn sets
    empty reeds alight. A
    counterspell still answers a
    spell aimed at a spot.
  - How an action says it: an
    `Action` carries a spot beside
    its target id, and one aimed at
    a spot names the unit using it,
    as a sweep's does. The plan said
    the target would become "a unit,
    a wall or a spot"; it stays an
    id (units, then walls) with the
    spot alongside, so nothing that
    reads a target changed. `use`
    takes an `Action`.
  - Tried on Rosie's Falling Star, in
    place of its splash: a blast of
    75 cm, full to everyone caught
    (the splash was half, to those
    within 1 m of the target).
  - The minds: they try each foe's
    place and the spot halfway
    between each two, pulled into
    reach, and take the one that does
    the most to everyone caught
    (`blastSpot`).
  - The app: with such a skill picked,
    a tap on the ground aims it
    there, and a tap on a unit where
    it stands; out of reach, the walk
    straight into reach is planned,
    as for a unit. Its area is a
    shaded red disc, everyone caught
    previewed ("The blast catches
    Gerald"; "Catches no one" on
    empty ground), and Use says "Use
    Falling Star". A foe's played
    blast frames the spot, and its
    swing flies there. A new screen,
    `battleBlasting` (Rosie in the
    fen, Falling Star on empty
    reeds), and a UI test that aims
    at a spot and uses it.
  - The sample battle: the same but
    where Falling Star lands (it's
    named "→ the ground", everyone
    caught after; at [289] Gerald and
    Oswin are both caught, Oswin no
    longer stepping in for him).
  - Simulated (plain minds, open
    arena): one on one the same as
    0.0.94. Rosie in pairs 51% (was
    49%), in threes 57% (was 51%);
    the others within 3 points. At a
    radius of 1 m she won 54% and
    64%, over the 60% bound; at 50 cm
    50% and 52%, but the sample
    battle changed from [289] on,
    and many screens with it, so 75.
  - From Dot's review: the minds cast
    from where they stand, or after
    their walk, when a spot short of
    a foe they can't get in reach of
    still catches it, and try the
    nearest spot that catches each
    foe (in sight when a wall hides
    the foe); a foe's row no longer
    says "Rosie takes it instead"
    for a skill aimed at a spot;
    and a turn doesn't end by itself
    while one can still be aimed at
    the ground. The simulator's
    numbers didn't change.
  - Known limits: the walk into reach
    of a spot is straight (a spot
    hidden behind a wall says "Out
    of sight"; move by hand), and
    out of reach it says so without
    how far. A blast goes round
    walls: sight is from the user to
    the spot only. The target
    diamond floats over the unit on
    turn while one is planned.
    Bonus skills aimed at a spot
    aren't picked by the minds (no
    unit has one).
  - To check at the end: Rosie's
    Falling Star by hand (aim at the
    ground, at a unit, at reeds);
    whether 75 cm feels too small.

- **0.0.96, cones and lines** (PR 6 of
  [the plan][plan]).
  - The rules: two more ways to aim,
    both from the unit using the skill
    toward a spot, out to the skill's
    reach. A cone (`Aim.cone(spread:)`)
    lands on every foe in it that the
    unit sees; a line
    (`Aim.line(width:)`) on every foe
    within half its width of it, up
    to the first standing wall in its
    way, which stops it. Each caught
    takes a hit of its own (no
    bodyguard steps in, a dodge
    each), as a sweep. The spot only
    gives the way, so it needn't be
    in reach or in sight; with
    nobody caught it can't be used
    (out of reach).
  - A cone is set by how fast it
    widens, not by an angle: `spread`
    centimetres to each side for
    every 100 out (50 is a little
    over 50 degrees across). The plan
    said `Aim.cone(angle)`; an angle
    needs a cosine, and the rules
    have whole numbers only.
  - Tried on: Isolde's new Frost
    Breath, a cone 2.5 m out, spread
    50, 840 freeze for 30 mana, a
    spell; and Axiom's Photon Cannon,
    now a line 60 cm wide, at the
    same power, reach and price.
  - The price list: a cone is at 60%,
    as a skill aimed around; a line
    at full.
  - The minds: they aim either
    straight at each foe they would
    walk toward, and count everyone
    else it catches.
  - The app: with one picked, a tap on
    a unit aims it at the unit,
    walking into reach first; a tap
    on the ground only turns it that
    way. Its shape is drawn, shaded
    red: a fan, or a strip that ends
    at the wall that stops it.
    Everyone caught is previewed.
    Info says "A cone toward a spot:
    hits every foe in it, out to its
    reach" or "A line 0.6 m wide
    toward a spot: hits every foe in
    it, up to the first wall". A new
    screen, `battleBreath` (Isolde's
    Frost Breath on Wren beside her),
    and a UI test that uses it.
  - Simulated (plain minds, open
    arena): one on one the same as
    0.0.95. Axiom in pairs 55% (was
    52%), in threes 57% (was 53%);
    Isolde 47% and 49% (was 46% and
    48%); Wren 45% and 48% (was 47%
    and 50%); the others within 2
    points.
  - Known limits: the log and the
    preview say "The blast catches",
    as for a sweep. A cone or a line
    aimed at the ground doesn't walk
    into reach (no one spot to
    reach): move by hand, or tap a
    unit. A played one's swing flies
    to the spot tapped, which can be
    past its reach. The fan is drawn
    with nine spots across its far
    edge, and through walls, though
    a cone doesn't catch who it can't
    see. Isolde now has five skills
    in her list.
  - To check at the end: Frost Breath
    and Photon Cannon by hand (two
    foes in one cast, a wall
    stopping the line); how the
    shapes look on the tilted arena.

[plan]: #the-plan-to-010-proposed

- **0.0.73, Gerald's attacks**.
  - Feedback on 0.0.69: one attack read
    as a body swing. The holy effects
    were hard to see. Both short attacks
    shared the same torso movement.
  - Thrust levels the sword before a
    lunge. Dawn lifts the pommel before
    striking down. Check all three seals
    at battle size on both teams.
  - Turn portraits are still initials.

- **0.0.75, Gerald's portraits**.
  The turn header, order and unit card
  use the Oak study. Check the order at
  phone size and long press Gerald to
  see the shield on his card.

- **0.0.77, independent unit art**.
  Each fighter can load its own pack.
  Gerald moves into his own folder.
  Check his seals and portraits alongside
  tokens and in a mirror match.
- **0.0.78, Gerald**.
  Thrust and Dawn both read as lunges.
  Give Thrust a low windup and Dawn a
  jumping pommel strike. Align the rings
  with the blade and replace the stacked
  Vs on Holy Blade with sparks. Keep the
  mouse modest outside skills. The owner
  picked the open eyes and small smile.
  Check both crops and effects on device.

[way]: #the-way-there-proposed

- **0.0.87, title and menu**. The mouse
  and cliff stay fixed during the reveal.
  The cape ripples. On entry the camera
  zooms to the arena lights in 0.4 s.
  Accessibility sizes use stacked buttons.
  Reduce Motion skips the zoom and wave.
  The menu mix starts on tap and takes
  1.5 s. It fades the repeat impact and
  accents the camera landing at 0.4 s.
  Native iOS CI passed on e4ba227,
  including Glide, TitleBackdrop and Home.
  Check the live cape, zoom, hit targets,
  motion settings and sound on a phone.

- **0.0.89, Rosie**. Ashka becomes a
  fire spirit with a painted portrait
  and animated battle model. Preserve
  the original unit and skill keys.
  Molten Uppercut and Falling Star
  keep the old attacks' rules. Drop
  Rock Slide. Fireheart regrows as
  before. Try Fire Bob as a free,
  single-target cast at 350 cm with
  900 power per the ranged price list.
  Check on device whether this leaves
  enough reason to close for a punch.

## Decisions

- **Rosie’s v12 model is approved.**
  Keep the illustrated face mapped to
  the curved head during animation.
  See the [painted face notes][face].
  The approved studies cover idle,
  glide, both casts, the uppercut,
  Fireheart, hit and seated defeat.
  Portrait and native effects still
  need a phone check.

[face]:
  Packages/ArenaArt/Studies/Rosie/BRIEF.md#painted-face

- **Auto battle is the default**
  (owner's call, from 0.0.55): the
  party plays itself, and watching the
  battle unfold on free ground is the
  point, a selling point even. Playing
  by hand is a setting, for players
  who want every move. This reverses
  `brainstorm-2.md`'s "no unit runs on
  autopilot". The AI's choices are
  where tactics show; later, players
  may program them (gambits, in
  `brainstorm-3.md`).

- **The turn order is a row of
  portraits.** Picking a move shows where
  the unit's next turn lands in that row.
  Not ticks, and not written out as "you go
  3rd".
- **Ranges come from what you don't know**,
  not from dice. Every battle can bring
  foes you haven't met. Fighting one shows
  part of it (what it used on you, what you
  saw hit it); recruiting it shows
  everything. So ranges narrow over a run,
  and an unrecruited foe can still hold a
  surprise.
- **Movement, first cut** (PR A):
  - Centimetres, in an open 12 × 8 m
    arena; the sides start in two columns
    9 m apart.
  - Sizes are radii: small 25, medium 40,
    large 70, huge 120.
  - Melee reaches edge to edge (half a
    metre unless an ability says).
    Ranged reaches from the unit's middle
    to the target's edge, so a big target
    is easier to hit but a big caster
    doesn't shoot further.
  - Moves are straight lines. Two legs
    (before and after the action) add up
    exactly, with no rounding. Only where
    a unit stops has to be clear; walking
    through others waits for pathfinding
    (C).
  - A turn of only moving, or waiting,
    takes the usual wait.
  - Move: Gerald 350, Ashka 300, Oswin
    and Kestrel-9 250.
  - Smaller size joins the tie ladder,
    after Speed, as `brainstorm-2.md` has
    it.
  - The stand-in AI takes the biggest hit
    it can reach this turn, walking just
    into reach; if none, it walks toward
    the biggest hit.
  - Until B, the screen walks the unit
    toward a foe that's out of reach, and
    its preview says so.
  - Open: Oswin still guards from across
    the arena. A bodyguard should probably
    have to be near.
- **The arena screen, first cut** (PR B):
  - The turn order row and the arena stay
    on top; abilities, both sides and the
    log scroll under them.
  - Tap the arena to pick a spot (a dashed
    ghost); tap the unit to clear it. Then
    an ability: foes it reaches from there
    are ringed and show their preview.
    Tap one, in the arena or the list.
  - With no spot picked, tapping a foe out
    of reach still walks toward it.
  - "Wait" or "Move and end turn" ends the
    turn without acting.
  - The shaded range is a plain circle of
    Move; it doesn't yet leave out spots
    the unit can't stop on.
  - Moving after acting is in the rules
    but not on the screen yet.
  - No ticks on screen: the row shows the
    order after the planned move, with the
    unit on turn circled where it lands.
  - Ability rows say only "Light" or
    "Heavy" for weight; the row shows what
    it does. A downed unit's row keeps its
    empty gauges.

- **Turns in steps** (from 0.0.4):
  - Moving, general actions (wait, and
    later others) and skills are separate
    on screen.
  - Every turn the unit can walk its full
    Move, in as many steps as it likes,
    before and after acting. Later,
    skills or foes may cut what's left.
  - A planned move can be dragged,
    nudged and undone freely until it's
    committed. Committing walks it, and
    can't be undone: nothing happening on
    the way (no trap) is information.
    Acting, or an event on the way, also
    commits.
  - A skill can only be used on a foe it
    reaches; it no longer walks toward a
    foe out of reach.
- **The danger zone** (from 0.0.4): a
  toggle shades where foes could reach
  on their next turns, moving and
  attacking, ranged attacks too. It
  comes only from what each foe has
  shown: the furthest it has moved, and
  the abilities it has used. A foe that
  hasn't moved far yet may go further.
  This is the first piece of knowledge
  (see "Ranges come from what you don't
  know").
- **Balance** (from playing 0.0.4 and
  0.0.5): the foes were far too strong;
  the sample fight was lost however it
  was played. No unit is good or bad,
  and there are no fixed sides: every
  team of one to three (repeats
  allowed) fights every other of its
  size, both ways round, with plain
  choices on both sides, and each unit
  should win about half the battles
  it's in, at every size (40-60%;
  `BalanceTests`). Battles can have
  more than two units a side.
  - With tiers (owner's idea,
    `brainstorm-3.md`): units are
    balanced within their own tier;
    a higher tier is stronger.
- **Layers, not health** (owner's call):
  - No health. A unit wears layers,
    outermost first (plate; a tower
    shield over mail; an energy shield
    over plating), down to its body, a
    natural last layer (thin flesh; a
    fire demon's ember hide; a rock
    unit's stone).
  - Breaking the body, the last layer,
    knocks the unit out in the same hit
    (D3, from 0.0.49). A unit with Last
    stand (Oswin, Maren) is exposed
    instead: the next hit that does any
    damage knocks it out. (Until D3,
    every unit was exposed, and breaking
    the last layer never knocked out.)
  - Each layer takes damage on its own
    (owner's call, 0.0.48): a hit lands
    on the outermost layer left, or, with
    a depth, that many under it (Wren's
    Shadowstep Cut slips under the
    outermost); what breaks a layer may
    carry on to the next.
  - No physical/special split. A hit
    has a damage kind (slash, pierce,
    crush, burn, shock, …); a layer has
    a material (metal, wood, flesh,
    energy, ember, …). A table says how
    each kind meets each material (0
    immune, 50 resists, 150 weak), and
    a layer can override it (ember is
    immune to burn). Kinds and materials
    are open lists: poison and others
    join as units need them.
  - Carry-over is conditional: what's
    left of a hit that breaks a layer
    stops there, unless the table says
    that kind carries through that
    material, or the ability pierces.
    Some abilities skip a material.
  - Expertise instead of Attack and
    Magic: each unit has levels (1-5,
    untrained to master) in disciplines
    (blades, shields, fire, …), and an
    ability's discipline scales its
    power (60% to 140%). Disciplines are
    an open list too; expertise may do
    more than damage later.
  - Stats left: Speed and Move.

- **Pools** (from 0.0.5):
  - A unit has any number of pools
    (movement, stamina, mana, charge,
    fuel…), each with a maximum and a
    refill each turn. Some reset each
    turn (movement: standing still
    doesn't let you sprint later);
    others carry over up to the maximum,
    so a unit can save up for a bigger
    turn (charge over three turns for a
    big attack).
  - Moving spends the movement pool; a
    unit without one can't move. A skill
    can cost from several pools.
  - One main action a turn, plus bonus
    actions: each bonus skill is in a
    group with a number of uses a turn
    (a wizard's cantrips share one; a
    rogue's dagger throw and jump each
    have their own).
  - The timeline stays: Speed, and the
    main action's weight.
  - The stand-in AI uses its bonus
    actions after its main one, on the
    foe each hurts most (it should: a
    free action left unused is a waste).
- **Measures, not centimetres**: the
  rules keep whole centimetres, but the
  screen shows named measures, each a
  name and a length: a unit's movement
  in its own (steps for walkers, fuel
  for a mech), a skill's reach in its
  own. Names are placeholders until
  better ones come.
- **Height** (z): every spot has a
  height as well as x and y, and reach
  is measured in three dimensions, so a
  flier above is out of a sword's reach
  but not a spear's. Everyone is on the
  ground for now. With terrain (C):
  hills and walls give height; moving
  up costs by how a unit gets around
  (walkers pay to climb, climbers scale
  walls, heavy units can't, fliers
  change altitude freely and pass over
  ground obstacles); high ground
  lengthens ranged reach, and paths
  curve around what's in the way (the
  ghost's snap to the edge then follows
  the path).

- **AI levels** (owner's call): foes
  get harder by playing better, never
  by stronger numbers, so the units stay
  balanced and balance runs use the same
  AI on both sides. One interface, a
  level per way of choosing a turn:
  - Basic: today's stand-in.
  - Tactical: focuses fire, stays out of
    known danger, keeps range, saves
    pools for a big turn.
  - Planner: looks a few turns ahead,
    simulating likely replies (no dice,
    so lines play out exactly).
  - Omniscient: the planner, deeper,
    seeing everything.
  The first three only know what they've
  seen of the other side, as the player
  does (the danger zone's knowledge).
- **Usability** (from 0.0.6):
  - A skill picked against a foe out of
    reach places the ghost at the
    nearest spot in reach, to adjust,
    commit, then use.
  - The turn ends by itself once nothing
    is left to do (main action used, no
    usable bonus, no movement), as a
    setting, on by default.
  - So a settings screen comes, reached
    from home, saved with `@AppStorage`
    (test-owned `UserDefaults`, the
    privacy manifest's `CA92.1`, the
    privacy page).
- **Pan and zoom** the arena: pinch and
  two-finger drag, the one-finger drag
  still moving the ghost; with bigger
  arenas and terrain. (From 0.0.34: pan
  comes with D1c's full-screen arena;
  no zoom.)
- **Zones and percentages** (from
  0.0.6):
  - Each foe's danger zone toggles on
    its own (tap the foe); the party's
    units show their zones too, coloured
    by kind: harm in red, heals in
    green (a foe's heals once revealed).
  - Foe layers, and damage previews on
    them, show as percentages of the
    layer; the party's own stay exact.
  - A battle info sheet: intensity, the
    round, and weather once it exists.
  - As built (B3b): tapping a unit in
    the arena (with no skill picked, or
    a party unit) turns its zone on or
    off; the toggle, now "Zones" with a
    scope icon, turns every zone on or
    all off. The party's zones are all
    it knows: its full movement next
    turn plus its longest reach. Only
    harm exists yet, so every zone is
    red; a party zone has a dashed
    outline, a foe's a solid one. Heals
    in green come with healing (Units).
  - Foe percentages round down, but
    never to 0% while some is left; a
    preview's loss is the drop between
    the two, so the numbers add up.
  - The info sheet opens from an info
    button in the title bar: the round
    (from 1, 100 ticks each) and the
    intensity.
- **New units** (from 0.0.6), with
  healing in the rules: a cleric who
  heals; a rogue with a free dagger
  throw and jump each turn and a dodge;
  an archer (pierce, leather); a stone
  golem that resists pierce; an ice
  mage whose cantrips share one bonus,
  bringing a freeze kind. A simple
  picker for who fights, to try them
  (the real draft is a facility, in
  `brainstorm-3.md`).
- **Healing, as built** (Units, part
  one):
  - A heal is a kind, `mend`, so the
    matchup table says what it mends:
    flesh fully, metal, wood, cloth and
    ember by half, energy not at all
    (machines need repair, later).
  - It goes on an ally (or the healer)
    and mends the outermost worn layer
    it can, up to whole, without
    intensity. A broken layer stays
    broken, as with regrowing: otherwise
    two healers kept an exposed unit up
    forever, since breaking a layer
    never knocks out.
  - Maren, a war cleric: a padded
    gambeson (a new material, cloth:
    soaks blows, burns) over her body, a
    mace, Smite (holy light from afar, a
    new kind, radiant, that sears a
    demon's ember; owner's call: the
    cleric needs offense), and Mend
    Wounds as a bonus prayer each turn,
    sharing her mana with Smite. As a
    main action, healing cost her the
    hit and she lost; as a bonus she
    wins about half.
  - Rebalanced with her (`BalanceTests`,
    every unit 45-57% in teams): Ashka's
    hide 230 (was 250), Oswin's shield
    150 (140), Kestrel-9's plating 140
    (120) and Piston Fist 65 (60).
  - The stand-in AI weighs a heal by
    what it mends against a hit by what
    it wears off.
  - On screen: heal zones in green, an
    ally's row and token targetable with
    a heal, its preview exact ("Plate
    +18, now 25"). A picker, from home,
    chooses up to three units a side
    (repeats allowed).
- **From 0.0.10**:
  - The arrow pad stays put: the move
    text above it keeps its room.
  - The turn order always shows where
    the unit on turn lands, for any turn
    (just moving, or waiting) as well as
    acting.
  - The party's rows come first;
    knocked-out units' rows move to a
    collapsed section; the arena draws
    bigger.
  - Turns as events: the rules report a
    turn as steps (a turn starting, each
    passive at its start, each move leg,
    each action and what it did), and
    the screen plays foe turns step by
    step, so each can be animated later.
  - Curved nudges: at the edge of the
    range or against a unit, an arrow
    that would go out slides along the
    curve, and its icon turns curved.
  - Moving costs time (owner's call): the
    wait scales with the movement used
    this turn, smoothly, so a small
    adjustment barely counts: about 90%
    for not moving, 100% at half the
    range, 110% at all of it (to tune
    with `BalanceTests`). It stacks with
    the action's weight.
  - Ally effects are general: heals now,
    boons (buffs, wards, cleanses) later,
    all aimed at allies the same way.
  - Knocked-out units stay on the field,
    and will be targetable by abilities
    that use them (a necromancer's).
  - No App Store screenshots while
    iterating (owner's call): they come
    back from the template before the
    first App Store release.
- **Steps, moving and timing, as
  built**:
  - The pace: 90% of the wait for not
    moving, 1% more for each twentieth
    of the movement used, 110% for all
    of it; a unit that can't move waits
    as usual. It multiplies the action's
    weight (a heavy action unmoved:
    135%). Balance held (`BalanceTests`
    unchanged); the sample battle's
    timings shifted a little.
  - A planned spot that's out of range,
    past a wall or in someone is pulled
    back into range and the arena and
    pushed just clear of the unit, so
    dragging or nudging slides along the
    edge (`Battle.reachable(toward:)`).
  - An arrow that would slide shows a
    turning arrow (which way it bends);
    one that can't move dims.
  - Foe turns play a step at a time: the
    turn's start (with each layer that
    regrows or recharges logged), each
    move, each action, the end. The
    panel shows what the last step did,
    with "Next" and "Skip to your turn".
    Screens set up for tests skip
    through.
- **Taps by mode** (owner's call, from
  0.0.12): a tap on a unit does what's
  selected: with a skill picked, aims it
  (a foe in reach is struck; out of
  reach, the move just into reach is
  planned, as the stand-in AI walks);
  with zones on, turns that unit's zone
  on or off (the Zones toggle shows
  everyone's, then taps pick); with the
  move open, plans a straight walk to it
  (just touching, or to the edge of the
  range); otherwise nothing yet. Later,
  that plain tap shows the unit's
  portrait and what's known of it.
  - A tap within 30 cm of a unit counts
    as on it, so a near miss doesn't
    plan a move to the ground.
- **Circling** (from 0.0.12): when the
  planned spot touches a unit, arrows in
  the pad's corners circle round it,
  each in the corner its way round heads
  for, held like the others.
- **Circling, fixed** (from 0.0.13): the
  circling arrows sit in fixed corners,
  clockwise top right and the other way
  top left, so a held one stays under
  the finger; a hold with nothing to
  circle lets go by itself.
- **The archer, golem and ice mage, as
  built** (Units, part two, owner's call
  to bundle with the 0.0.13 fixes):
  - Tamsin, a longbow archer: leather (a
    new material: slash 75%, burn 125%,
    mended by half) over her body; a
    master of the bow (a new discipline)
    shooting 7 m, a knife up close; quick
    on her feet.
  - Gorrum, a stone golem: large and
    slow, a 340-point stone shell over a
    stone core (a new material: pierce,
    slash, burn and shock 50%, freeze
    75%, crush 150%; can't be mended);
    slams (heavy), or hurls a rock for
    stamina.
  - Isolde, an ice mage: robes over her
    body, a master of frost (a new
    discipline); a free frost bolt, a
    heavy ice lance for mana, and one
    cantrip a turn on top, an ice shard
    or a chill touch, sharing one bonus.
    Freeze, a new kind: flesh 125%, a
    demon's ember 150%, energy 50%,
    stone 75%. (At 200% on ember, Ashka
    fell behind.)
  - Kestrel-9 back a little: plating
    130 (was 140), Piston Fist 60 (65);
    it won too much against the new
    three. Every unit now wins 42-57%
    one on one, in pairs and in trios.
  - The balance runs (every team of up
    to three of eight units) take about
    three minutes in the rules tests.
- **Orbit arrows on the arena** (from
  0.0.14; replaces the circling corner
  arrows and the arrows that bent at the
  edge):
  - The pad is static: four plain
    chevrons that only ever go straight.
  - When the planned spot touches a unit,
    or sits on the edge of the range, a
    faint dashed circle shows what it
    rests on (round the unit, just clear
    of it; or the range), and two round
    arrow buttons sit on the arena either
    side of the ghost, on that circle.
  - A tap steps about 5 cm round it; a
    hold repeats and speeds up, like the
    pad. Touching a unit wins over the
    edge.
  - Gone: the pad's corners, its bending
    icons and the circling it decided.
- **The commander, as built** (owner's
  call to bundle with the orbit arrows):
  - A crown portrait in the turn order.
    Its turns come every 100 ticks (a
    speed of 100), the first at 100;
    a tie with a unit goes to the
    commander.
  - On its turn, one order: restore an
    ally (a quarter of its outermost
    standing layer's points, up to
    whole), ward an ally (the next 3
    hits it takes do nothing; once per
    unit a battle), or pass.
  - The ward is a count on the unit, not
    a real layer: a warded hit is soaked
    whole, and the row shows "Ward 3/3".
  - Foes have none yet; the plain order
    (for runs played plainly) restores
    the most worn ally that can be.
  - The sample stages keep no commander,
    so their timeline stays; real fights
    (Fight, and the picker's) have one,
    and so do its two screens.
- **A circling pad** (from 0.0.15,
  owner's idea; replaces the orbit
  arrows on the arena):
  - At the edge of the range, nothing
    new: the pad's arrows slide along
    it.
  - Touching a unit (within 2 cm), a
    second pad beside the first shows
    clockwise and counterclockwise; room
    is kept for it, so the pad never
    moves. A tap steps about 5 cm round;
    a hold repeats, like the pad.
  - A straight nudge into a unit it
    touches doesn't go (no more
    sliding round it, which shook); one
    away from it leaves it.
  - Where two units meet, circling goes
    on round whichever lets it, so a
    group (a figure 8, a cluster) is
    circled round its outside. It stops
    at the edge of the range.
  - Gone: the faint circle and the
    arrows on the arena.
- **Skills planned like moves** (from
  0.0.15):
  - With a skill picked, tapping a foe
    (in the arena or its row) plans it,
    moving just into reach first if
    needed; nothing happens yet. A "Use
    Sword Cut on Kestrel-9" button above
    the skills carries out the plan: the
    move, then the skill. It's off while
    the plan doesn't reach (the ghost
    moved away).
  - Ending the turn carries out the plan
    too (the skill only if it reaches),
    as it commits a planned move.
    Cancel (beside Use) drops it, as Undo
    drops a planned move; so does
    picking another skill. With nothing
    planned, ending the turn just ends
    it. The turn order shows the plan.
  - With the move open, tapping a foe
    stands off: the spot on the straight
    line through the two that keeps it
    at the edge of the picked skill's
    reach (or, with none, the longest
    reach among the unit's skills),
    backing away if nearer, closing in if
    further, within the range. Tapping
    an ally still walks to touch it.
  - With a skill planned, "Back away"
    (beside Use and Cancel) moves the
    planned spot to the edge of that
    skill's reach on its target, as far
    as the unit can go, the skill still
    planned (from 0.0.16).
  - So keeping close (the smallest move,
    so the next turn comes sooner) and
    keeping away (the longest reach) are
    each one tap.
- **Mending a broken body** (from
  0.0.16, owner's call): a heal can mend
  an exposed unit's body (its last
  layer) from 0, by its usual amount;
  other broken layers stay broken. (A
  half amount was tried and dropped:
  it changed no battle's outcome, and
  was one more thing to track.)
  Intensity keeps two healers from
  holding a unit up forever: every
  battle in the balance runs still ends.
  Maren then beat Tamsin one on one
  (Tamsin 25%), so Tamsin is a little
  quicker, speed 105 (was 100). Every
  unit wins 37-62% one on one and 41-57%
  in teams.
- **The commander's pass** (from 0.0.16,
  owner's call): passing waits 90 ticks,
  as a unit that doesn't move does; an
  order still waits 100.
- **From 0.0.18**:
  - Tapping a foe with the move open
    plans the walk up close at once; In
    range switches.
  - Zones on show the foes' only; a tap
    still turns any unit's on or off.
  - A nudge never lands further than its
    step from where it was
    (`Battle.nudged`): if pulling it back
    into range, or out of a unit, would
    throw it further, it stays put.
  - A turn still ends by itself only with
    no movement left (owner's call), so a
    unit can step away after acting.
- **From 0.0.19**:
  - Up close and In range grey out when
    they wouldn't change the planned
    spot.
  - Any tap on the arena drops the foe
    picked to walk toward, and a foe is
    picked only on a party unit's turn
    (not the commander's or a foe's).
  - The Zones button sits beside the
    turn order, off the arena.
  - **A bodyguard guards only nearby
    allies** (owner's call): within 100
    cm, edge to edge
    (`Battle.guardRange`), so Oswin has
    to stay beside who he protects.
    Units deploy further apart than
    that, so he walks over first.
    Basic minds: 37-62% one on one, 42-57%
    in teams (Oswin 43-45%).
- **From 0.0.20** (owner's call): a walk
  to the edge of the range spends it all
  (7 steps, never 6.9): a move that
  would leave less than a tenth of the
  unit's measure (5 cm of a step) costs
  everything left (`Battle.cost(to:)`),
  so no crumbs stay to plan with, and a
  turn can end by itself.
- **AI levels, as built** (0.0.19,
  bundled with the 0.0.18 fixes, owner's
  call): `Mind` in the rules, `basic`
  (the plain choice) or `tactical`
  (`Battle.choice(by:)`).
  - Tactical weighs every usable skill
    on every target, walking up close or
    to the edge of its reach, and takes,
    in order: a knockout; the most worn
    off or mended; the fewest foes whose
    known zones reach where it ends;
    the most worn target (focus fire).
    Its bonus actions are the plain ones.
    Saving pools for a big turn waits.
  - The fight picker has "Foes' AI"
    (Tactical by default); Home's Fight
    plays Tactical foes. The test stages
    stay Basic, so their snapshots hold.
  - Balance still runs Basic on both
    sides. `simulate.sh` takes
    `SIMULATE_PARTY_MIND` and
    `SIMULATE_FOES_MIND`. Tactical foes
    against a Basic party: the party wins
    47%, 42% and 42% (teams of 1, 2, 3).
    Tactical on both sides: 50% and 47%
    (1, 2), every unit within 33-66%.
- **Walking toward a foe, by choice**
  (from 0.0.17): with the move open, a
  tapped foe is picked, moving nothing
  yet; its name shows under the pad with
  "Up close" (straight at it, just
  touching, or as far as the range
  goes) and "In range" (the edge of the
  picked skill's reach, or the longest,
  backing away if nearer). Tapping an
  ally still walks to touch it.
- **Smaller fixes** (from 0.0.17):
  - Back away is off when the planned
    spot is already at the edge.
  - Tapping the picked skill again
    unpicks it (and its plan), so taps
    move again.
  - A turn ends by itself when no skill
    the unit can pay for reaches anyone
    from where it stands, and no
    movement is left (not only when it
    can pay for none).
- **Settings, as built** (B4):
  - A settings screen from home, kept
    on the phone (`@AppStorage`; the
    privacy manifest's `CA92.1`, the
    privacy page). A fight reads them as
    it starts.
  - End turns by themselves (on): once
    the unit on turn has no skill it can
    use and no movement left, after a
    skill is used or a move committed.
  - Foes' turns a step at a time (on):
    off, ending a turn plays the foes
    straight through to the party's.
  - Counterspells: ask (the default),
    always or never. Asking, "Skip to
    your turn" stops at the question.
  - The screens for tests keep turns
    ending by hand, so they stay as
    they were.
- **Reactions, as built** (with the
  rogue, Units part three):
  - At most one a round per unit, and
    only while up; a bodyguard stepping
    in counts as its unit's reaction.
  - Dodge (by itself): a weapon attack
    (anything not cast) aimed at the
    unit misses whole, for 40 stamina.
  - Counterspell (asked): a foe's spell
    (cast) from within 3 m, edge to edge,
    does nothing; the caster still
    spends its action and pools. Costs
    50 mana. On a foe's turn the party
    is asked first ("Counter" or "Let it
    through"); skipping to the party's
    turn counters. Foes always counter.
  - Previews say "Wren dodges it" or
    "Countered": nothing is random, so
    it's exact.
  - Wren, a halfling rogue: small and
    quick (speed 110), leathers 80 over
    a body of 50, a shortsword (45) and
    a free dagger throw (20, 3 m) on top
    each turn; 60 stamina, 10 back a
    turn, so a dodge every few rounds.
    Isolde gets the counterspell.
  - Tuning: with a 20-stamina dodge
    Wren won 87% one on one; with a 5 m
    counter range Isolde won 62%. Now
    every unit wins 37-62% one on one
    and 42-57% in teams.
  - Measured with the new simulator
    (`.github/scripts/simulate.sh`): with
    no commander the party wins 47-50%;
    with the party's commander, 67-73%
    (73% one on one, 70% in pairs, 67%
    in trios). Unit balance is checked
    without it, so the commander is the
    player's edge; boss foes' commanders
    would even it.
  - Later: the rogue's jump (a new kind
    of move), and a setting per
    reaction (ask, always or never)
    with the settings screen (B4).
- **A wedged plan stops short** (from
  0.0.13): when sliding can't find a
  clear spot, the plan stops at the
  furthest clear one on the straight way
  there (every 5 cm back), rather than
  planning nothing. Walks still pass
  through units; only the stop must be
  clear.
- **Every foe step shows something**
  (from 0.0.13): ending the party's turn
  shows the foe's turn beginning at once,
  and a turn's end goes with the next
  turn's start.
- **Foe steps say what they mean**: a
  turn's start reads "Kestrel-9's turn
  begins", not its tick. Stepping is
  the default; playing whole turns
  through is a setting for later, with
  animation.
- **The commander** (owner's call; the
  name is a placeholder): the player,
  off the field, gets a portrait in the
  turn order and acts from afar on its
  turns:
  - Restore 25% of what's left of a
    unit's outer layer.
  - Once per battle per unit, a ward:
    a new outer layer that soaks the
    next 3 hits.
  - Foes have one in boss battles
    (`brainstorm-3.md`).
- **Reactions** (owner's call): things
  units do out of turn, when something
  happens: being attacked, a foe moving
  by, a spell cast, an ally hit.
  - Passives react by themselves (a
    bodyguard stepping in, a rogue's
    dodge); others ask (a wizard's
    counterspell: "React? Yes / No").
  - One reaction a round; some cost
    pools.
  - Previews say "may be dodged" when
    a reaction could change the result.
  - A setting per reaction: ask, always
    or never.
- **Novarenas, the fields** (owner's
  call):
  - Biomes from Earth's ecosystems:
    forest, volcano, beach and more,
    each with its own ground (sand,
    water, burning vents) and weather.
  - Obstacles: walls of brick or steel,
    breakable, with a material and
    points like a layer, so the matchup
    table covers them (crush breaks
    brick; slash barely marks steel).
    They block movement and sight.
  - Towers with ladders: height, which
    walkers climb, heavy units can't
    and fliers skip.
  - The shape of a track-and-field
    oval: long straight top and bottom,
    curved ends, walled all round by
    impenetrable barriers. The sides
    deploy clear of the curves.
  - The camera can switch perspective
    (top-down and tilted). Open:
    `brainstorm-2.md` planned sprites at
    one fixed 3/4 angle with no 3D, so
    this needs real 3D or drawn angles;
    decide before the art.
  - Generated before each match from a
    seed: the biome, then its ground,
    then obstacles from its set. A
    whole-number generator in the rules,
    so the same seed is the same field
    and battles stay free of chance.
    Fields are fair (mirrored or
    balanced), always passable, nobody
    deploys in an obstacle, and
    `BalanceTests` runs over many seeds.
    Hand-made fields come first.
- **The oval, as built** (C1): the
  arena is 15 by 8 m, a 7 m straight
  between ends 4 m round (half its
  height), walled all round. A unit
  fits where its circle is within 4 m
  of the straight line down the
  middle; a plan past a curved wall is
  pulled in toward that line. The sides
  deploy where the curves meet the
  straight, 7 m apart as before, so
  the sample battle plays the same,
  150 cm to the right. The screen
  draws it as a capsule; a tap just
  past the wall still plans a move,
  pulled in. Drawn at a phone's width,
  the units are a fifth smaller than
  on the 12 m rectangle, until pan and
  zoom.
  - Balance, basic minds, unchanged:
    37-62% one on one, 42-57% in teams
    (the party 46-50%).
- **Walls and paths, as built** (C2):
  - Walls are rectangles no unit can
    stand in or walk through
    (unbreakable, and not yet blocking
    sight: C3). The pillars arena has
    four, a metre square, mirrored
    between where the sides deploy; the
    home screen's fight and the picker's
    use it.
  - Every unit up is in the way too, so
    walks no longer pass through units
    (from 0.0.18): a walk is straight if
    clear (2 cm of grace beside a unit,
    so hugging one goes straight), else
    found on a hidden 20 cm grid (A*,
    diagonal steps 14 to 10, never
    cutting a closed corner, looking no
    further than 3 m round its ends),
    then straightened: from each corner,
    on to the furthest spot in clear
    view. It costs its length, a few
    percent over the shortest. 20 cm,
    not the 10 of `brainstorm-2.md`:
    the balance runs' searches took a
    quarter of the steps, with the
    same results.
  - The AI looks for its way to each
    target once a turn, whatever the
    ability.
  - A plan past the range follows the
    path; a plan into a wall is pushed
    out its nearest side, like out of a
    unit. The ghost's dashed line shows
    the path.
  - The AI walks straight as before when
    it can; else along the path toward
    its target to the first spot it
    reaches from (every 5 cm), or as far
    as it gets.
  - Not yet: the move range is still
    drawn as a circle (paths make it
    smaller round walls), and the zones
    are circles too.
  - The sample battle changed from
    Gerald's third turn: he walks round
    Ashka to Kestrel-9 rather than
    through her, and the foes win.
  - Balance (the open arena, basic
    minds): 37-62% one on one, 43-56%
    in teams (the party 46-50%), much
    as before. `BalanceTests` doesn't
    play the pillars yet.
  - The rules tests take about twice as
    long (21 minutes here, from 11):
    the balance runs' detours. Searching
    each walk's blockers once, as plain
    circles, halved it from 29.
- **Sight, as built** (C3): a skill
  reaches a unit only in range and in
  sight: the straight line between the
  two middles passes no wall (touching
  a corner counts as passing it). Units
  don't block sight. In range behind a
  wall, the rules say unseen, and the
  preview "Out of sight"; aiming there
  plans a walk round, as for a unit out
  of reach. The AI doesn't walk
  straight in to a spot where a wall
  would hide its target (or stand in
  range unseen): it walks round, along
  its path, to the first spot it
  reaches from. Balance and the sample
  battle, on the open arena, don't
  change.
- **Breaking walls, as built** (C4):
  - A wall has a name, a material and
    points (the pillars: stone, 300).
    A skill aims at one by a target id
    after every unit's; it reaches the
    wall's nearest spot (melee from the
    unit's edge), in sight of it, and
    no heal can. Its damage, by the
    matchup table (crush 150% on stone,
    slash 50%), wears the wall down,
    without guards or dodges; at 0 it
    breaks, and stands in nobody's way
    or sight after.
  - On screen: with a skill picked, a
    tap on a wall aims at it (in reach:
    walking up to it is by hand); the
    plan says "Use Sword Cut on Pillar"
    and, under it, what it would do
    ("Pillar −15, 285 left", "Breaks").
    Walls fade as they wear, and go
    when broken. The log reads "Pillar
    -15 (285)", "Pillar breaks".
  - The AI doesn't aim at walls yet.
- **Move area, balance and Axiom, as
  built** (C5, owner's call on the
  order):
  - The move area: a search out from
    the unit over the hidden 20 cm grid,
    as far as its movement goes; a spot
    is in if it fits there and its walk
    (straight and exact if clear, else
    the grid's, a little long) costs no
    more than what's left. Shaded spot
    by spot, it dents round units and
    stops at walls. Zones are still
    circles.
  - Balance runs in both arenas, as its
    own CI job (`Balance`,
    `balance.sh`, an optimised build);
    the rules' coverage run skips it.
  - Axiom, an android: alloy shell 130
    over a core 70 (metal), speed 90,
    300 of fuel; Robo Hammer (crush 80,
    maces) and Laser Gun (burn 55,
    guns, 4.5 m, 40 charge; a straight
    line only, as sight is); Nano Swarm
    repairs 15 of its most worn layer
    (not a broken one) each turn.
  - Steady aim, a passive: ranged hits
    do more if the unit hasn't moved
    this turn. Tamsin's: +10%, her
    longbow down from 62 to 55 (at +25%
    she won 77% one on one).
  - Passives show in a unit's row; the
    skill list names its focus (the
    planned skill's target, else the
    last this turn, else the foe picked
    to walk toward) and says under each
    skill what it would do there, so a
    planned move's cost to a steady aim
    shows.
  - Balance, basic minds: open, 33-66%
    one on one, 42-56% in pairs, 44-57%
    in trios (Axiom 66%, 55%, 57%);
    pillars, 33-66%, 42-57%, 37-59% in
    trios at first (Gorrum 37%, so his
    speed went from 70 to 75).
- **1.0.0's units** (owner's goal):
  about 100 (or 92) hand-made units of
  quality for the first App Store
  release.
- **Terrain, as built** (C6): patches
  of ground units walk on, unlike
  walls; where a unit's middle is says
  what it stands on.
  - Rough ground (the bog): crossing it
    costs double movement. Paths,
    walks and the move area count it:
    the grid's steps cost by the ground
    at both ends, a straight walk by
    how much of it lies on each patch,
    and a path goes round a patch when
    that's cheaper.
  - Burning ground (the vents): a unit
    ending its turn on one takes a burn
    of 40 (by the round's intensity)
    through its layers, logged as
    burned by the vents. The AI stops
    on one only to strike from it.
  - The fen: the pillars, a bog between
    them, vents above and below, all
    mirrored. Home's fight is fought
    there, and balance runs there too.
    Battle info lists each kind of
    ground and what it does.
  - Balance in the fen, basic minds:
    33-66% one on one, 41-54% in pairs,
    40-57% in trios (Maren 40%, Wren
    57%). Its first run left two pairs
    undecided: Gerald and Oswin each
    waited beside the vents, the only
    spots to strike from being on them,
    so the AI now strikes from burning
    ground when nothing else reaches.
- **Balance in CI, as run** (from 0.0.29,
  owner's call, option A of three): it
  caught stalls (by the vents, on the
  ramparts) and lopsided units (Tamsin
  77%, Gorrum 37%), so it stays, but only
  when the rules change (app changes
  can't change who wins), each arena in
  four shards side by side, their counts
  added up and checked together (a unit
  at a bound can't fail on one shard's
  chance). One job an arena took 7
  minutes in the open, 12 on the
  ramparts, 29 among the pillars and 45
  in the fen; in shards, about 3, 4, 8
  and 15. Not chosen: teams of three
  only after merging (B), or dropping it
  from CI (C).
- **Height, as built** (C7): raised
  ground (a platform, a rampart) lifts
  those on it. A unit's height is its
  ground's, never stored, so places
  stay flat.
  - Climbing on costs the height in
    movement (walks, paths and the move
    area count it); large and bigger
    units can't climb at all.
  - Reach counts the difference in
    height. A ranged skill reaches as
    much further as the user is higher
    up. Melee reaches half a metre up
    or down as if on the level
    (`stretch`), and counts the rest:
    at a full metre, two melee units a
    level apart swapped places for
    ever, each just out of the other's
    reach.
  - The ramparts: two platforms, 2 by
    1.5 m and a metre up, between the
    sides by the top and bottom walls.
    Home's fight now draws its arena
    at random: the pillars, the fen or
    the ramparts. Balance runs in all
    four arenas.
  - Balance on the ramparts, basic
    minds: 33-66% one on one, 44-55% in
    pairs, 46-56% in trios. Before the
    AI walked round when a straight step
    fell short by height, a few battles
    never ended: a melee unit 128 cm
    from a foe a metre up took a 1 cm
    step, enough on the level, and
    still couldn't reach.

- **From 0.0.32** (owner's call): the
  battle system comes before more
  fields. Biomes, pan and zoom and the
  rest of C wait (see
  [Next](#next-the-turn-from-0032)).
  Balance stops being a check: it's
  slow, and win rates mean little
  while the system is still changing.
  The simulator stays for tuning by
  hand, and the check comes back when
  the system settles.

- **Visuals, from 0.0.34** (owner's
  call: quality over screen diffs). The
  whole game looks like a game, with no
  iOS-looking menus, lists or controls.
  - The arena is drawn in SpriteKit,
    shown in the screen as a
    `SpriteView`. It brings sprite
    sheets, particles, shaders, lighting,
    a camera for pan and zoom, and timed
    actions. It's built into iOS, so CI
    builds and signs it as now.
  - Menus and panels stay SwiftUI, drawn
    as game art: framed panels, game
    fonts, sprite buttons, no system
    controls. To the player it's one
    game. This is the usual way to build
    a SpriteKit game, since SpriteKit has
    no UI toolkit of its own.
  - Why not all SpriteKit: we'd build
    text layout, scrolling, buttons,
    translation and VoiceOver by hand,
    and lose the UI tests, translation
    checks and menu snapshots, at the
    stage where menus change every
    build.
  - Why not Unity or Godot: better
    editors, but the interface would be
    rebuilt, the Swift rules called
    across a bridge, and CI builds made
    much harder.
  - What it costs: two drawing systems
    to keep matched; effects crossing
    from arena to panel (a damage number
    flying to the turn order) need a thin
    overlay above both; which layer takes
    a touch must be clear; pixel-crisp
    text and art need care in SwiftUI.
  - One shared game style (fonts,
    colours, panel frames, button
    styles) used by both layers keeps
    them looking like one game.
  - Tests: the arena loses snapshot
    diffs, but the battle screens keep
    theirs. Each battle snapshot is the
    whole screen, so the first SpriteKit
    PR draws a still placeholder in the
    arena's place under snapshot tests
    (no SpriteKit drawn), and every
    battle screen state still pictures
    its panels: the turn order (open
    too), the plan and its preview, the
    skills, the sides and the log.
    (From D1c-1, the sides are units'
    cards and the log a panel, each
    pictured as screens of their own.) Menus
    keep their snapshots, and the rules
    tests, the sample battle's pinned
    log and the model tests don't
    change. An animation runs on a clock
    tests can set, if a still of the
    arena is ever wanted.
  - Open: frame-by-frame art (pixel or
    hand-drawn) or skeletal (rigged, as
    in Spine). It's decided with the art
    direction.
  - AGENTS.md changes with the first PR
    that draws game art, not before:
    system colors and text styles give
    way to the game style (text still
    scales where it matters), and light
    and dark mode go, so snapshots are
    one image per screen. Until then
    the battle stays placeholder shapes.

- **The battle's numbers, from 0.0.34**
  (talked through with the owner; what's
  settled says so, the rest is open):
  - **Intensity: settled.** Damage
    scales by the battle's intensity,
    92% in the first round and 1 more
    each round, uncapped, so fights end.
    Planned: skills and passives that
    raise or lower it for the whole
    battle (a calming aura, a frenzied
    roar), so it becomes a battle-wide
    value that rounds add to and skills
    push. From 0.0.84 it is: the rounds'
    share plus what's been added, with
    one passive that adds (Stoke).
    Nothing lowers it yet.
  - **Layers instead of health: kept.**
    They read better than hit points.
    The owner asked whether layers need
    points at all, since points must
    then be balanced against power.
    Ideas, none chosen:
    1. Toughness: each layer has one,
       and a hit's strength against it
       decides what happens: below it a
       scuff (or nothing), at it a
       crack, at twice it a break; two
       cracks break. A matchup moves the
       strength a step. The preview
       becomes a word ("cracks it").
    2. Pips: a layer is a few marks
       (Plate: 3), and a hit takes 0 to
       3 by how it meets the material.
       D3's boss bars, as rows of marks.
    3. Coverage: layers cover parts of
       the unit's circle, not amounts.
       Plate covers the front, the back
       is open, so where a blow lands
       (D4) decides what it meets. Goes
       with either of the others.

       Claude leans to toughness, with
       coverage once facing lands.
  - **Power on a scale: proposed.**
    Powers grew skill by skill (Sword
    Cut 80, Lunge 100 heavy, Fireball 90
    heavy). A scale like Pokémon's, but
    priced by time, since a heavy
    skill's wait is 150% and a light
    one's 75%: 100 is a normal skill
    with no cost or effect; a heavy one
    needs about 150 to break even, and
    more pays for the wait; a light one
    about 75. A cost or an extra effect
    (ranged, carrying through a layer,
    piercing, a cast no dodge stops) each
    take a set share off. Bonus actions
    get a small scale of their own.
    Tuning every skill to it is a rules
    PR. If toughness or pips replace
    layer points, the scale is set
    against those instead.
  - **Expertise as levels: questioned.**
    The owner asked why levels (1 to 5,
    60% to 140%) and not a multiplier.
    While every skill is made for one
    unit, expertise only scales its
    power, so it can fold into power. It
    matters once skills move between
    units (learned in a run, granted by
    a commander); then it comes back as
    a percentage per discipline, 100
    when not listed, with no level
    names.
  - **The wait after moving: as now,
    for now.** The owner expected the
    wait to follow the share of movement
    used. It does: 90% of the usual for
    no movement, 1 more per twentieth
    used, 110% for all of it. Only the
    ends (±10%) are a choice: the spread
    could widen, vary by unit, or start
    at 100% so resting gains nothing.

## Toward 0.1.0

0.1.0 is the battle system in place:
ready to tweak and iterate on, without
major overhauls (owner's call, from
0.0.57). This is where it stands, from a
read of the rules after 0.0.57.

### What makes it stand out (owner)

1. Layers instead of hit points, one or
   more a unit.
2. One or more pools a unit.
3. Auto battle.
4. Free movement, not squares or hexes.
5. Skills' power round 1000 as the
   neutral baseline (D2c).

### How it works now

- **Matchups.** A hit has a kind (slash,
  pierce, crush, burn, freeze, shock,
  radiant; mend heals) and a layer a
  material (metal, wood, flesh, leather,
  cloth, stone, energy, ember). A table
  gives each pair a percent: 0 immune,
  50-75 resists, 100 neutral (any pair
  not listed), 125-200 weak. Some pairs
  carry what's left of a breaking hit to
  the next layer. A layer can override
  the table (Ashka's hide and fire); an
  ability can pierce, skip a material or
  land under the outer layer.
  - Open to new things: a material or
    kind is one line, plus table entries
    only where it's unusual; a layer is
    data; walls share the table (blades
    can't chip stone); burning ground
    hits through it. Ground kinds
    (rough, burning, raised, tower) are
    a closed list: a new one touches the
    movement code. No absorb (a hit that
    heals).
  - `brainstorm-2.md` had each unit list
    its weaknesses; the table, with a
    layer's own exceptions, gets there
    and grows more easily.
- **Damage.** Power × intensity (92% in
  round 1, 1 more a round, plus what's
  been stoked, 0.0.84) × the facing
  extra (by the skill) × steady aim
  (ranged, unmoved); then, layer by
  layer, × the matchup, up to what the
  layer has. No Armor or Resistance:
  layers are the defence. A plain 1000
  hits 920 in round 1. (Until 0.0.61,
  also × expertise, 60% to 140%; 0.0.61
  put it in each skill's power, and
  0.0.62 set the powers by a price
  list, 450 to 1760.) Units carry
  2,260 to 7,100 points, most 3,600 to
  5,200: four or five plain neutral
  hits. Layer points are in terms of
  1000 (from 0.0.62), set by hand
  against the simulator (each unit
  winning 33-66% one on one).
- **Pools.** Movement refills each turn
  (200-400 cm). Stamina, mana and charge
  start at 100 and gain 10-25 a turn;
  costs run 25-50, so two strong skills
  up front, then one every two to five
  turns. Every unit has a free skill.
  Set by hand, checked by win rates;
  every kind refills the same way.

### Questions still open

- **Expertise.** Questioned in the talk
  after 0.0.32: while each skill is
  one unit's, expertise only scales its
  power, so it can fold into power. It
  comes back, as a percent per
  discipline (100 unless listed, no
  level names), once skills move
  between units. Done in 0.0.61: each
  skill's power is what it was times
  its unit's level, so every hit lands
  as before; levels are gone.
- **What a layer is.** Points were kept
  (0.0.32), with three ideas open:
  toughness (a hit scuffs, cracks or
  breaks), pips (a few marks a layer)
  and coverage (layers cover parts of
  the circle; goes with either). None
  chosen. It decides what power is
  balanced against. Decided for 0.1.0
  (0.0.62): a layer is points, in
  terms of a plain 1000 hit. The three
  ideas stay open for later.
- **A price list.** D2c set skills round
  1000: above it a cost or a slower turn,
  below it reach, a bonus action or a
  quicker turn. There's no rate for what
  a point of stamina or a heavy turn is
  worth in power. A first one came in
  0.0.62 (D5); effects (a pierce, a
  facing extra, an angle) have no
  price yet.

- **The review for 0.1.0: intensity.**
  The third pass (from 0.0.88), this
  time measured: scratch copies of the
  rules, basic minds, no commander,
  every pair against every other in the
  open arena (2,970 battles) unless
  said. No rule or formula bug found.
  - It nudges, as meant: without any
    rise the winner changes in 7% of
    battles, and the median fight ends
    in round 7 either way.
  - Every battle ended without it too.
    What it shortens is a commander's
    restoring: the longest pair battle
    went from 57 rounds to 27.
  - [x] **I1, start at 100%?** No: 92%
    stays (owner).
  - [x] **I2, what is Stoke for?** The
    faster damage rises, the faster it
    outpaces healing (owner). Stays as
    it is: heals, regrowth, repairs,
    recharges and restores don't grow
    with intensity, so Stoke brings
    that on sooner, for both sides.
  - Damage scales with intensity, and
    nothing else does (owner agreed):
    a hit, a status (burn, a later
    poison) or the ground, if it takes
    points off a layer, it scales.
    Stuns, slows, waits, drains and
    healing don't.
  - These reviews look at what a piece
    does and what feels off; they
    don't plan a redesign (owner).

- **The review for 0.1.0: damage.**
  The formula has no bug found. One
  thing to ask about:
  - [x] **DM1, is Wren's reach under
    armor meant to be this strong?**
    Yes: balanced and flavorful
    (owner). It stays as it is.
    Shadowstep Cut (free, every turn)
    lands a layer down, does 150% to
    flesh and up to 50% more from
    behind, and a broken body is a
    knockout whatever armor is left.
    In round 1, from behind, it takes
    an unhurt Isolde out in one hit.
    In pairs (2,970 battles, basic
    minds, open arena) 67% of the
    units Wren knocked out still had
    armor. Wren wins 49% there, so
    it's about feel, not balance.

- **The review for 0.1.0: layers and
  matchups.** No bug found. One thing
  to ask about:
  - [x] **LM1, is pierce meant to be
    good against nothing?** Yes: more
    materials and kinds come with more
    units, so not every kind needs one
    it's good against, and what carries
    on to the next layer sets kinds
    apart too (owner). Every other
    kind does 150% or more to some
    material; pierce never passes 100%.
    Its perk is carrying on through
    metal, but at 75%, where crush and
    shock carry on at 100%. Averaged
    over the ten units' layers: slash
    85%, pierce 88%, shock 97%, crush
    100%, burn 101%, radiant 105%,
    freeze 106%.

- **The review for 0.1.0: pools and
  prices.** No bug found. Two things
  to ask about:
  - [x] **PP1, what is Oswin's stamina
    for?** Skills to come: Oswin
    doesn't have a full list yet
    (owner). Until then nothing spends
    it: Bulwark Rush and stepping in
    for an ally are free.
  - [x] **PP2, is a heavy skill meant
    to be a burst, not better over
    time?** Not settled by design:
    heavy skills just haven't been
    balanced yet (owner). For the
    balance pass: they wait 150% for
    140% of the power, plus what their
    cost adds. Per 100 ticks, on a
    neutral layer and with the pommel
    each turn, Gerald does 1500 with
    the free Holy Blade and 1400 with
    Judgement Thrust (40 stamina); on
    metal, 1000 and 1133.

- **The review for 0.1.0: statuses.**
  No bug found. Two things to ask
  about, both checked by playing them:
  - [x] **ST1, should a burn use up a
    ward?** No: wards are for damage
    from attacks and skills, not damage
    over time or the ground's (owner).
    From 0.0.90 a burn and burning
    ground go past a ward, through the
    layers, and use none of it.
  - [x] **ST2, is Shrouded meant to be
    shorter on Axiom itself?** It lasted
    2 of its bearer's turns, and on
    itself the turn it was given on was
    one, so it covered the foes' turns
    once, but twice on an ally who had
    just acted. Decided (owner): it
    should last the same on Axiom. In
    0.0.90.

- **The review for 0.1.0: movement and
  ground.** No bug found. One thing to
  ask about:
  - [x] **MG1, should burning ground
    burn only at a turn's end?** So
    walking through it was free, and a
    foe pushed onto it walked off
    unhurt. In 228 simulated pairs in
    the fen, 23 pushes landed someone
    on the vents and 2 of them burned
    there. Decided (owner): it burns
    on coming onto it and at a turn's
    end. In 0.0.90.

- **The review for 0.1.0: reactions and
  the commander.** The rules work as
  written; simulated in the open arena,
  1,485 pairs, basic minds. Three things
  to ask about:
  - [x] **RC1, should Restore save an
    exposed unit?** Oswin exposed (body
    broken, last stand) got 700 back on
    his shield, but stayed exposed: a hit
    of 100 on that shield still knocked
    him out. So Restore did nothing for
    him then. Decided (owner): it should
    repair any layer, so on an exposed
    unit it mends the body first (275
    for Oswin). In 0.0.90.
  - [x] **RC2, is the commander too
    strong?** With only Restore (the
    plain orders never ward) the party
    wins 90% of pairs and 97% one on
    one. It was 70% and 73% when it was
    built. Decided (owner): no, it's
    there so the player wins most
    fights. Future battles may set the
    player against an opposing commander
    (an idea, not to build yet).
  - [x] **RC3, should walls stop a
    counterspell?** A spell needs a
    clear line to its target;
    countering one needs only 3 m, so
    Isolde counters through a pillar.
    Decided (owner): regular walls
    shouldn't stop it, so it stays.
    Future magical walls might (an
    idea, not to build yet).
  - What each is worth, win rate in
    pairs without it and with it:
    Wren's dodge 21% and 51%; Oswin's
    bodyguard 42% and 44%; Isolde's
    counterspell 50% and 48% (used 68
    times in all, as few spells are cast
    near her with 50 mana to spare).
  - Dodges mostly meet main attacks;
    34 of 793 went on a Dagger Throw.
  - Reactions and wards stop a whole hit,
    so they're worth more as intensity
    climbs; Restore's quarter of a layer
    is worth less. A quarter is about
    1,180 for Gorrum and 250 for Wren.

- **The review for 0.1.0: the timeline.**
  Works as written. Simulated: 990 pairs
  in the open arena, basic minds. One
  thing to ask about:
  - [x] **TL1, should passing be quicker
    than a light attack?** Standing still
    and doing nothing, Oswin waited 112
    ticks; Bulwark Rush (light) from the
    same spot, 84. Decided (owner): yes,
    doing nothing should always be
    better than doing something. In
    0.0.90.
  - Weight matters more than Speed:
    Oswin (80, all light) waits 98 on
    average, Gerald (105, often heavy)
    125, Gorrum (75, often heavy) 167.
    Part of the heavy skills' balance
    pass.
  - Acting first is no edge: that side
    won 43%. Ties are 6% of turns, and a
    unit gets two turns running 3% of
    the time.

- **The review for 0.1.0: the minds.** No
  bug found. The last piece. One thing to
  ask about:
  - [x] **AI1, should Tactical foes be
    clearly harder before 0.1.0?** In 918
    simulated pairs in the open arena a
    tactical party won 51% against basic
    foes, and 47% against tactical ones,
    so the picker's two settings play
    about the same. Decided (owner):
    difficulty can be refined later.
    After the balance pass suits it, as
    it chooses by numbers that pass will
    change.
  - Neither mind steps away after
    acting, passes on purpose, or weighs
    how long a skill holds it up: a
    heavy one it can use is picked 78%
    of the time (tactical). Weighing
    damage by the wait instead made no
    difference (48%), so that alone
    wouldn't make it harder.
  - The commander's plain order never
    wards; it matters once foes have a
    commander.

### Not built yet

Battle pieces from `brainstorm-2.md`
and this doc, roughly by how much they
shape the rest:

1. **Statuses**: enchantments, hexes,
   stances and conditions; fixed
   durations; a stun that delays on the
   timeline, a tax like Shocked that
   makes actions heavier; layers that
   stop a status (a ward stops a
   freeze). Four conditions came in
   0.0.64 (D5); kinds, a stance and an
   enchantment in 0.0.74 (D5).
2. **More than one target**: areas and
   splash, so size and spacing matter.
   A splash round the target came in
   0.0.67 (D5).
3. **Moving others**: shove, knockback,
   knockdown, grapple, steal. A
   knockback came in 0.0.68 (D5).
4. **Support**: buffs, haste, slow,
   delay, swap, teleport, walls or
   ground made mid-fight. Now: one heal
   (Grace) and the commander's Restore
   and Ward.
5. **Pools that differ**: stamina back
   faster after a light turn, charge in
   bursts, ammo with no refill; drains
   and locks (EMP, silence). Stamina
   that rests and one drain came in
   0.0.70 (D5).
6. **The arena**: traits (a ley line),
   weather, kinds meeting the ground
   (fire burns grass, frost freezes
   water), hazards on the clock. Fire
   on reeds came in 0.0.71 (D5).
7. **Items**: gear, pickups, one-shot
   charms.
8. **The commander**: Titan, Finisher, a
   change of form; actions chosen before
   a run.
9. **Rarer passives**: a damage-cap
   aura, rebirth, absorb.
10. **Stakes and other ways to win**:
    subduing blows, bargains, charm.

Built: the timeline (speed, weight,
pace), intensity, layers that recharge
or regrow, bodyguard, repair, steady
aim, last stand, dodge, counterspell,
free movement with height, rough,
burning and raised ground, towers,
walls that break and block sight,
hidden foe pools and layers, exact
previews, the commander's two actions,
auto battle.

### The way there (proposed)

What 0.1.0 can't do without is what
the rest builds on. Each is a pull
request or two, with a phone trial:

1. **Fold expertise into power** (done,
   0.0.61) and **settle what a layer
   is** (points, 0.0.62): the base
   every number sits on.
2. **A price list** for power against
   costs, weight and effects, with the
   units retuned to it (a first one,
   0.0.62; effects still to price).
3. **Statuses**: the kinds, durations,
   one of each on the units, and layers
   that stop them (conditions, 0.0.64;
   enchantments, hexes and stances to
   come).
4. **Areas**: one area skill or two (a
   splash on two, 0.0.67; cones, lines
   and aiming at the ground to come).
5. **Moving others**: shove and
   knockback (a knockback on two
   skills, 0.0.68; pulls, swaps and
   knockdowns to come).
6. **Pools that differ**, with one drain
   (stamina rests and one drain,
   0.0.70; ammo and locks to come).
7. **Ground that reacts**: an open list
   of ground kinds, and one kind meeting
   one (fire on grass). A burn on reeds
   came in 0.0.71; frost on water and
   the rest to come.

Agreed after 0.0.71 (owner), before
0.1.0:

8. **Skills with no target**: one
   that lands all round its user came
   in 0.0.72; cones, lines and aiming
   at the ground to come.
9. **Statuses that help**: buffs,
   haste and stances, on the unit or
   an ally (a stance and an
   enchantment, 0.0.74; haste, hexes
   and dispels to come).
10. **Minds that plan** with splash,
    pushes, drains, statuses and
    burning ground (0.0.72: they count
    everyone a hit catches; 0.0.76:
    the tactical mind weighs statuses,
    drains and burning ground, and
    takes a stance first). Then a
    balance pass, with the check back
    on.

Items, the commander's bigger actions,
rarer passives, stakes and the arena's
traits and weather fit in without
changing what's above, so they can
follow 0.1.0.

### The audit after 0.0.90

A read of `Packages/RuleSteward` at
0.0.90 against `brainstorm-2.md` and the
lists above (Claude). Read only: no
tests or simulator were run for it.

What's in place and needs no more
before 0.1.0: the timeline, the damage
formula, intensity and Stoke, layers
and the matchup table, knockback,
splash, skills all round their user,
drains, stances and enchantments, the
commander, previews and both minds.

What's missing, where adding it later
would change the rules' shapes, not
only their data:

- **A1, no hexes.** `Status.Kind` is a
  condition, an enchantment or a
  stance. A status reaches a foe only
  through a hit that wears a layer
  (`inflicts`); `grants` is for the
  user's own side. So a curse with no
  damage can't be written. Nothing
  takes a status off, and no skill
  reads what its target has on it.
- **A2, a closed list of effects.**
  `Effect` is tax, hobble, burn, stun,
  might and shelter. Damage over time
  is burn alone, so poison is a new
  case. No haste, no lock on a pool,
  no mending over time.
- **A3, no aiming at the ground.** An
  `Action` names a unit or a wall by
  id. Cones, lines, a blast at a spot,
  walls and ground laid mid-fight,
  teleports and charged spells all
  wait on a spot as a target.
- **A4, only turns sit on the
  timeline.** No charged skills, no
  delay or quicken, no cooldowns.
  Only a stun moves a turn.
- **A5, what a spell is.** Dodge and
  counterspell go by
  `measure == .cast`, which is how a
  screen says a reach. So Arc Lance
  (an arc) can be dodged and can't be
  countered. Their costs and the
  counter's range are constants on
  `Battle`, not the reaction's own.
- **A6, moving others.** Knockback
  only: no pull, swap or teleport.
- **A7, pools.** Mana and charge
  refill alike (stamina rests); ammo
  (a refill of 0) would work but no
  unit or test has it; nothing locks
  a pool.
- **A8, balance.** The price list has
  no price for a push, a drain, a
  splash, depth, an angle or a
  pierce; heavy skills aren't
  balanced (PP2); Oswin has one skill
  (PP1); the balance check is off CI.

Smaller things found in the code:

- **B1, stuns could lock.** `afflict`
  won't stun a unit that has the same
  status, not any stun. A second stun
  skill would stack its delay on the
  first, against "no locks".
- **B2, nothing caps stacking.** Taxes,
  might and shelter from different
  statuses multiply without limit.
- **B3, a reaction doesn't count as
  spending.** A dodge or counterspell
  pays with `spend`, which doesn't
  mark the pool spent, so stamina
  would still rest after a dodge.
  Nothing shows it today: Wren's
  stamina has no rest. Meant or not
  is the owner's to say.

### The plan to 0.1.0 (proposed)

From the audit: the pull requests, in
the order to open them, written for
whoever builds them. Proposed, not
agreed. The owner's answers go in
[Decisions open](#decisions-open)
below; a pull request that names one
still open doesn't start until it's
answered there (an unanswered question
isn't a yes; the recommendation beside
it is only that).

#### Every pull request

- One at a time, in order. The next
  starts once the last is merged.
  Owner's call, after 0.0.91: no
  TestFlight build and notes between
  them; feedback on the whole comes
  at the end (under Builds), and can
  still reorder or drop what's left:
  update this list in the same pull
  request as the change it causes.
- It bumps `MARKETING_VERSION` by one
  (`project.yml`) and adds its build
  under Builds, if it changes what
  reaches the phone.
- Rules first, in
  `Packages/RuleSteward`: whole
  numbers, no dice.
  `.github/rules/rules-tests.sh` must
  pass, every line and region of
  `Sources/` run.
- `SampleBattleTests`: if the pinned
  log changes, read the new lines and
  update them in the same pull
  request.
- The forecast (`Forecast.swift`) and
  both minds (`Mind.swift`,
  `Tactic.swift`, `Worth.swift`)
  learn the new piece in the same
  pull request, so a preview and a
  mind never disagree with the rules.
- A price for the piece in
  `Tests/RuleStewardTests/Price.swift`,
  with `PriceTests` naming any skill
  set off the list on purpose.
- The app shows it: a skill's info
  line (`SkillInfo.swift`), a status
  (`StatusSays.swift`), the log. A
  new screen state gets a `ScreenID`
  and a snapshot (the
  `record-snapshots` label), and new
  text goes in the string catalog.
- Each new piece goes on a unit, so
  it's played, not only tested. The
  units are hand-made and the
  owner's: the skill named under
  "Try it on" is a suggestion to
  confirm first (U1).
- Tick its box here when it merges.

#### The pull requests

- [x] **PR 1, hexes** (A1, B1).
  Needs H1, U1. Built in 0.0.91; the
  hex is a prayer (a bonus action)
  for 30 mana.
  - Rules: `Status.Kind.hex`. An
    ability can lay a status on a foe
    with no damage: `grants` takes a
    foe when the status is a hex
    (`canGrant`, `Battle.isTarget`,
    `Steps.use`), with a kind beside
    `boon` that doesn't heal, so it
    aims at foes. It lands unless
    stopped (H1). Different hexes
    stack; the same one starts
    afresh.
  - B1: the no-locks rule moves off
    the status and onto the unit. A
    `BattleUnit` remembers that its
    next turn was pushed back since
    it last acted: set as a stun's
    delay lands, cleared only as its
    own turn ends. While it's set,
    no stun's delay lands (`afflict`
    logs that it's held off), by
    any status and whether or not
    the first stun is still on it,
    so taking a stun off (PR 2)
    never opens the way to another.
    PR 8's delay sets and reads the
    same mark.
  - Minds: `Worth.swift` weighs a
    hex as it does a condition.
  - Tests: `StatusTests`,
    `GrantTests`, `WorthTests`; two
    different stuns don't stack; a
    stun whose status has gone
    before the unit acts (taken off
    by hand in the test, until PR 2)
    still holds off the next; after
    the unit's turn, one lands
    again.
  - Try it on: Maren, a hex that
    makes a foe take a quarter more
    (`shelter(125)`) for 2 turns,
    for mana.
  - Done when: a hex lands on a foe
    from a skill that does no
    damage, shows on its card, wears
    off on time, and is stopped as
    H1 says.
- [x] **PR 2, taking statuses off
  and reading them** (A1). Needs U1.
  Built in 0.0.92; the skill that
  does more to a hexed foe is
  Gerald's Judgement Thrust.
  - Rules: `Ability.strips`, a
    status kind and how many (one,
    the newest, or all). On a foe it
    takes enchantments and stances
    (a dispel); on an ally, hexes
    and conditions (a cleanse). A
    second field: a percent more
    damage against a target with a
    status of some kind.
  - Logged with a new `Event`; the
    forecast says what would come
    off.
  - Cleansing Stunned takes the
    status off, not the delay
    already served, and leaves PR
    1's mark set. Test: a stun, a
    cleanse, then a second stun
    before the unit acts doesn't
    delay it.
  - Try it on: Grace also cleanses
    one condition or hex; Isolde's
    Ice Shard dispels one
    enchantment; one skill does more
    to a hexed foe.
  - Done when: Shrouded can be
    dispelled, Burning cleansed, and
    a preview shows both before
    committing.
- [x] **PR 3, effects open up** (A2,
  B2). Needs S1, L1, U1. Built as
  0.0.93 (see Builds). Mending over
  time went on Tamsin, and the lock
  into Shocked.
  - Rules: `Effect.burn(Int)`
    becomes damage over time of any
    `Kind` (scaled by intensity,
    past a ward, as now), so poison
    is data. `tax` under 100 is
    haste: keep the one case, test
    both ways. New: a lock on a
    `PoolKind`, and mending over
    time (not scaled by intensity).
  - The lock stops every payment
    the unit chooses to make from
    that pool, through one check
    they all share: an ability's
    cost (`affords`), a reaction
    (`canReact`, which reads the
    pool itself today) and, if L1
    says movement can be locked,
    walking (`move`, which spends
    it apart). What's done to the
    unit is not a payment: a locked
    pool can still be drained
    (`lose`), and still refills and
    rests.
  - S1 decides any cap on stacking.
  - Tests: `StatusTests`,
    `BurnTests`, `PoolTests`,
    `ReactionTests`: with mana
    locked, no spell and no
    counterspell; with stamina
    locked, no dodge; a drain still
    takes from a locked pool; the
    forecast and `canUse` say the
    skill can't be paid for;
    movement by L1.
  - Try it on: a poison on Wren's
    Dagger Throw; a haste from
    Maren or the commander; a lock
    on Kestrel-9's Arc Lance
    (charge).
  - Done when: each new effect is
    on a unit, previewed, and weighed
    by the tactical mind.
- [x] **PR 4, what a spell is, and
  reactions as data** (A5, B3).
  Needs R1, R2. Built as 0.0.94 (see
  Builds).
  - Rules: `Ability.spell: Bool`;
    `dodge` and `counter`
    (`Reactions.swift`) read it, not
    `measure == .cast`. Every
    ability now measured in casts is
    a spell; Arc Lance by R2.
  - `Reaction` cases carry their
    cost, pool and range
    (`dodgeCost`, `counterCost` and
    `counterRange` leave `Battle`).
  - B3 by R1: if a reaction spends,
    it pays through the path that
    marks the pool spent.
  - Tests: `ReactionTests`; the
    sample battle's log unchanged
    unless R1 or R2 change it.
  - Done when: no rule reads a
    `Measure`, and the log is the
    same for today's units but
    where R1 and R2 say.
- [x] **PR 5, a spot as a target**
  (A3). Needs U1. The largest. Built
  as 0.0.95 (see Builds).
  - Rules: what an `Action` aims at
    becomes a unit, a wall or a
    spot (`Turn.swift`; today an id,
    walls after units). `check`,
    `use`, `reaches` and sight take
    a spot. `Aim.blast(radius)`: it
    lands on every foe within the
    radius of the spot, edge to
    edge, each a hit of its own (as
    `sweep` does: no bodyguard, a
    dodge each). Ground reacts to a
    blast on it with nobody there
    (`react(at:to:)`).
  - Minds: try spots on and between
    foes; count everyone caught.
  - App: aiming at a spot
    (`FightAim.swift`,
    `TargetPicker.swift`), the
    radius drawn, everyone caught
    previewed; a `ScreenID` for it.
  - Tests: `AreaTests`,
    `SweepTests`, `ReactTests`,
    `TacticTests`, a UI test that
    aims at a spot.
  - Try it on: Rosie's Falling Star
    aimed at a spot, in place of
    its splash.
  - Done when: a skill can be aimed
    at empty ground on the phone,
    and sets empty reeds alight.
- [x] **PR 6, cones and lines**
  (A3). Needs U1. After PR 5. Built
  as 0.0.96 (see Builds).
  - Rules: `Aim.cone(angle)` and
    `Aim.line(width)`, from the
    user toward a spot, out to the
    skill's reach; a wall stops a
    line.
  - App: the shape drawn while
    aiming.
  - Try it on: a cone for Isolde
    (a breath of frost); Axiom's
    Photon Cannon as a line.
  - Done when: both shapes preview
    everyone caught and land as
    previewed.
- [ ] **PR 7, moving others** (A6).
  Needs U1. After PR 5.
  - Rules: a pull (a push toward
    the user, by the same size rule
    in `Shove.swift`, stopping at
    its edge); a swap of two places
    if both fit; a teleport of the
    user to a spot it sees and fits
    at, costing no movement.
    Burning ground burns on
    arrival, as a push does.
  - Tests: `ShoveTests`,
    `FireTests`.
  - Try it on: a pull for
    Kestrel-9; a swap for Oswin
    with an ally; a teleport for
    Wren.
  - Done when: each is previewed
    with where everyone ends up.
- [ ] **PR 8, delay and quicken**
  (A4). Needs U1.
  - Rules: an ability moves its
    target's next turn by a fixed
    count of ticks: later for a
    foe, sooner for an ally, never
    before now. No locks: a delay
    sets and reads PR 1's mark on
    the unit, so one delayed or
    stunned can't be pushed back
    again, by either, until its
    own turn has ended. A quicken
    doesn't set it.
  - App: the turn order shows where
    the target would land.
  - Tests: `TimelineTests`.
  - Try it on: a delay on Isolde's
    Glacier Spear or a new skill; a
    quicken for Maren.
  - Done when: the previewed turn
    order is the one that follows.
- [ ] **PR 9, charged skills** (A4).
  Needs C1, U1. After PR 5.
  - Rules: `Ability.charge`, a
    count of ticks. Using it takes
    the turn's action and pools,
    then it lands that much later
    at its spot, as an entry in the
    turn order beside units and the
    commander (`queue`, `upcoming`).
    Foes can walk out of it;
    delaying the caster delays it;
    the caster knocked out, it
    never lands. Intensity is the
    landing tick's.
  - App: the entry in the turn
    order, its area on the arena
    until it lands.
  - Minds: foes step out of an
    area due before their next
    turn.
  - C1: cooldowns, only if wanted.
  - Try it on: one heavy spell, the
    owner's pick (a meteor for
    Rosie).
  - Done when: a charged spell can
    be seen coming, dodged by
    walking, and delayed.
- [ ] **PR 10, pools that differ**
  (A7). Needs P1, U1.
  - Rules: an ammo `PoolKind`; a
    pool with a refill of 0 already
    never refills. The minds count
    shots left. Charge in bursts by
    P1.
  - Tests: `PoolTests`.
  - Try it on: a limited shot for
    Tamsin or Axiom.
  - Done when: a skill runs out
    for the battle and the screen
    says how many are left.
- [ ] **PR 11, ground and walls
  made mid-fight.** Needs G1, U1.
  After PR 5.
  - Rules: a skill lays a patch
    (`Ground`, for a count of
    ticks, then what was there) or
    raises a wall at a spot, where
    nobody stands. Patches may
    overlap, the newest on top.
    Frost on water fits here.
  - Done when: a wall can be
    raised and broken, and a patch
    laid and seen to end.
- [ ] **PR 12, prices** (A8).
  - `Price.swift`: a push, a pull,
    a drain, a splash, a blast, a
    cone, a line, depth, an angle,
    a pierce, a hex, a strip, a
    delay and a charge time. Powers
    reset to the list; record the
    simulator's numbers here.
- [ ] **PR 13, heavy skills** (PP2).
  - Worth their wait over time,
    not only as a burst: weight's
    percent, its price, or both, by
    the simulator. Numbers recorded
    here.
- [ ] **PR 14, fuller skill lists**
  (PP1). Needs U1.
  - Oswin first (something to
    spend stamina on); then until
    every piece from PR 1 to 11 is
    on two units or more.
- [ ] **PR 15, the balance check
  back in CI** (0.0.32's call).
  - Tune until `BalanceTests`
    passes in every arena (33-66%
    one on one, 40-60% in teams),
    then add it to `ios-build.yml`
    and the gate's `needs`.
- [ ] **PR 16, the tactical mind,
  then 0.1.0** (AI1).
  - Clearly harder than basic by
    the simulator: stepping away
    after acting, passing on
    purpose, weighing a skill's
    wait. Then `MARKETING_VERSION`
    0.1.0, and the version scheme
    past it (`AGENTS.md`).

PR 1 to 4 stand alone. PR 5 opens 6,
7, 9 and 11. PR 12 to 16 come last,
once the pieces hold still.

#### Decisions open

The owner's to answer; tick and write
the answer in place, as the reviews
above do. Each names what it holds
up.

- [x] **O1, which pull requests are
  in 0.1.0?** Holds up all of them:
  nothing starts until the owner
  says which. Recommended: all but
  PR 11 (G1).
  - Owner: all 16.
- [x] **U1, who gets each new
  skill?** Asked again in each pull
  request that names it, before its
  unit changes. The "Try it on"
  lines are suggestions.
  - PR 1 (owner): Maren, as
    suggested.
  - Owner, after 0.0.91: as suggested
    for every pull request left; the
    builder picks names and prices,
    and the owner changes what they
    dislike at the end.
- [x] **H1, what stops a hex?**
  Holds up PR 1. Recommended: a
  ward soaks it (using one of its
  hits), and the status's
  `stoppedBy` against the outermost
  layer left, as a condition's.
  - Owner: as recommended. In
    0.0.91.
- [x] **S1, does anything cap
  stacked statuses?** (B2.) Holds
  up PR 3. Recommended: no cap yet;
  the same status never stacks, and
  the balance pass looks again.
  - Owner: as recommended, no cap
    yet.
- [x] **L1, can movement be
  locked?** Holds up only that part
  of PR 3. A lock on movement is a
  root: the unit can't walk, but
  can still be pushed. Recommended:
  yes, by the same shared check, so
  no pool is a special case; no
  unit gets a root in PR 3.
  - Owner: as recommended: yes, and
    no unit gets a root in PR 3.
- [x] **R1, does a reaction count
  as spending its pool?** (B3.)
  Holds up PR 4. Recommended: yes,
  a dodge is effort, so stamina
  doesn't rest after one.
  - Owner: as recommended, yes.
- [x] **R2, is Arc Lance a spell?**
  Holds up PR 4. Recommended: no (a
  machine's arc), so it stays
  dodgeable and can't be countered,
  as now.
  - Owner: as recommended, no.
- [x] **C1, cooldowns beside
  pools?** Holds up only that part
  of PR 9. Recommended: no; pools
  and weight already pace skills.
  - Owner: as recommended, no.
- [x] **P1, what is charge in
  bursts?** Holds up only that part
  of PR 10. Recommended: drop it;
  charge differs enough once it can
  be locked and drained.
  - Owner: as recommended, drop it.
- [x] **G1, does PR 11 wait until
  after 0.1.0?** Recommended: yes;
  it changes no shape once PR 5 is
  in.
  - Owner: no; it's in 0.1.0 (O1).
- [x] **W1, placing the party and
  other ways to win: before 0.1.0?**
  Both are fixed in code today
  (`Arena.deploy`, `Battle.winner`)
  and the games in `brainstorm-3.md`
  need them. Recommended: after;
  neither has a pull request above.
  - Owner: as recommended, after.

Still after 0.1.0, as nothing above
leans on them: items and pickups,
weather and arena traits, stealth,
reviving the fallen, rarer passives
(a damage cap, rebirth, absorb), the
commander's bigger actions and a
foes' commander, how a shot travels
and a minimum range.

## Next: the turn, from 0.0.32

Proposed order; the owner picks.
Each part is one pull request:

- **D0, Balance off CI** (10, #65): the
  `Balance` jobs leave `ios-build.yml`
  and `CI Gate`. `balance.sh` and
  `simulate.sh` stay for running by
  hand. AGENTS.md changes with it.
- **D1, one turn, plainly** (1, 2, 5,
  8; 0.0.33): no Move, Skills and
  Actions tabs.
  A turn is a list of what the unit can
  do: its skills, and Move for a walk
  with no skill.
  - Pick a skill, then tap a target.
    The ghost walks to the nearest spot
    in reach. A line under the arena,
    and a mark on the target, then say
    In reach, Out of reach (short by
    so many steps) or Not this turn.
  - The preview gives the damage and the
    share of the target it takes away,
    not power. Strength shows as pips
    or a short bar against the unit's
    other skills.
  - Moving is by dragging the ghost.
    It snaps to the edge of reach. The
    arrow pad and the circling control
    go.
  - Back away moves along the line from
    the target through the planned spot.
  - As built: the plan on top (Use, a
    line saying In reach, Out of reach:
    N short, or Out of reach this turn:
    N short, and the target's row), then
    Move and End turn in one row, the
    move's buttons while Move is on,
    then the skills, each with three
    dots for strength (its power against
    the unit's strongest, in thirds,
    rounded up; gone in D1b). A skill
    aims at a
    target out of reach too: Use greys,
    and the target gets a dashed red
    ring. With a skill picked, the move
    area shows and drags move the ghost;
    taps plan a walk only with Move on.
    The rules gained `shortfall` and a
    standoff through a planned spot.
- **D1b, calmer turn** (from 0.0.33's
  notes; 0.0.34):
  - The turn order shows the seats that
    fit in one row, then a "+N" seat,
    More, that opens the whole order over
    as many rows as it takes, with Less
    to fold it. Nothing scrolls, so
    nothing is cut.
  - No strength dots.
  - The plan is three rows: Use, one
    line saying In reach (and what the
    skill would do) or how far out of
    reach it is, then Back away and
    Cancel side by side. The target's
    layers stay in its row under Foes
    (or Party). The move's status is
    small text.
- **D1c, the full-screen arena and the
  turn card** (0.0.34's note 1, and the
  owner's call that the arena fills the
  screen, as in most tactics games):
  - The arena fills the screen behind
    everything, at one fixed scale with
    units big enough to tap. No zoom;
    the camera pans. It centres on the
    unit on turn, follows a foe as it
    acts, and moves to a picked target
    (D1d); a drag pans it by hand. A
    drag that starts on the unit on turn
    or its ghost moves the ghost; any
    other drag pans (owner's call, from
    0.0.34, over two-finger panning).
  - Drawn over it: the turn order
    across the top, the turn card across
    the bottom, the info button.
  - The list below the arena goes: a
    unit's row (layers, pools,
    passives) becomes a card opened by
    inspecting it, and the log a panel
    opened on demand, the subtitle lines
    staying.
  - Inspecting: the turn card shows the
    picked target (D1d; until then, the
    last unit tapped) by name, with an
    Info button that opens its card. A
    long press on a unit in the arena or
    its portrait in the turn order opens
    it too. With VoiceOver, each unit in
    the arena and the turn order has an
    Inspect action (the actions rotor),
    and Info is a plain button.
  - The bottom card belongs to whoever
    acts, so the other states keep a
    home there: on the commander's turn
    it shows the crown and the orders
    (today's command panel); on a foe's
    turn, the foe's portrait, what its
    step did, Next and Skip, and when a
    party unit can counter, the question
    with Counter and Let it through; at
    the end, the outcome and Fight
    again.

  The turn card: the unit on turn's
  portrait and name, its layers and
  pools, and its commands. The commands
  are a short tree:
  - Top level: Move, Skills, End turn.
  - Skills opens the list; picking one
    asks for a target (in the arena, in
    the turn order, or with the picker,
    D1d), and the plan shows on the card
    (Use, the reach line, Back away).
  - Move opens the move: drag or tap in
    the arena, Commit and Undo.
  - Back goes up a level; Cancel leaves
    the plan.
  - A tap on a unit in the arena works
    at any level (with a skill picked it
    aims; otherwise it picks the target),
    and the card remembers the last
    skill used, so a repeated attack
    skips the Skills step. Picking a
    skill against a foe out of reach
    still plans the walk into reach.

  All of it is placeholder shapes until
  the shared game style exists
  (Decisions: Visuals); the layout is
  built now so nothing is thrown away
  when the art comes.

  The move to SpriteKit happens here,
  in two pull requests:
  - **D1c-1, the arena in SpriteKit**
    (0.0.35): the arena a SpriteKit
    scene of placeholder shapes, its
    camera and the pan; the list goes;
    inspecting by Unit info, a long
    press and VoiceOver; the log a
    panel.
  - **D1c-2, the turn card**: the
    command tree on a card across the
    bottom, and the card's other
    states. From the owner's reference
    (a screenshot of Final Fantasy
    Tactics Advance's battle screen),
    after 0.0.34:
    - The map fills the screen and the
      panels are drawn over it, small,
      in the corners, so the middle (the
      unit on turn, where the camera
      centres) stays clear.
    - Bottom left, the unit on turn: a
      large portrait spilling over its
      frame, its name, its layers and
      pools as bars, and when it acts
      next.
    - Bottom right, a short menu: Move,
      Action, Wait, Status, the skills
      one level down under Action.
    - Ground info for the spot pointed
      at (FFTA shows the tile's height).
    - Status is a top-level command that
      opens the unit on turn's card; the
      Unit info toolbar button goes
      (owner's call: the better UX). Any
      other unit's card opens with a long
      press, or the target's Info.
    - End turn is called Wait (owner's
      call), which fits choosing a facing
      as the turn ends (D4).

  As built in D1c-1:
  - The screen is still stacked, not
    drawn over the arena: the turn
    order, the arena filling the middle
    (what the last tap showed and the
    subtitle under it), then the turn
    in a short list below. The overlays
    come with the turn card (D1c-2).
  - The arena draws what the fight
    gives it as plain values
    (`ArenaDrawing`), at 0.6 points a
    centimetre (a small unit is 30
    points across). The camera stays
    over the arena, up to half a metre
    past its edges; on an axis the
    arena doesn't fill, it shows the
    middle. A pan holds until the unit
    on turn moves or another's turn
    begins; then the camera follows it
    again and the pan is forgotten.
  - A drag from the unit on turn or its
    ghost (30 cm round them) moves the
    ghost while a move can be planned
    (Move on, or a skill picked); any
    other drag pans. Once a touch has
    moved 10 points it stays a drag,
    even if it ends where it began. A
    tap does what it did. A tap held
    half a second opens the card of the
    unit there (on
    lifting, for now): the unit whose
    circle it's in, before one only
    within 30 cm.
  - Unit info, in the toolbar beside
    Log and Battle info, opens the card
    of the unit last tapped (in the
    arena or the turn order), else the
    one on turn. A long press on a
    portrait opens it too, and with
    VoiceOver each portrait has an
    Inspect action. The card is the
    unit's old row, with what the
    picked skill would do to it.
  - Not yet: the arena's units as
    VoiceOver elements of their own,
    and the camera moving to a picked
    target (D1d).
  - Tests: snapshots draw a still
    placeholder for the arena (the
    `stillArena` environment value). In
    UI tests the arena says the spot
    its middle shows, so tests tap
    spots in centimetres and pan to
    those off the screen.

  As built in D1c-2 (0.0.36):
  - The arena fills the screen; the
    turn order (and the Zones toggle)
    is drawn over its top on a bar, the
    turn card over its foot, rounded,
    on a frosted background. The card
    grows with what it holds, up to
    half the screen, then scrolls. The
    camera centres the unit on turn in
    the part of the arena the two leave
    clear, measured as they change.
  - On the card: what the last tap
    showed and the subtitle, on top;
    then whose turn it is.
  - A party unit's turn opens on its
    commands: its initial, name and a
    bar per layer on the left; Move,
    Skills, Wait and Status on the
    right. Skills opens the plan and
    the skills, Move the move (Commit,
    Undo, up close and in range), each
    with Back. Back from the skills
    unpicks the skill picked; from the
    move, the move stays planned.
    Commit goes back to the commands; a
    skill used stays on the skills, so
    a second skill (Pommel Strike after
    a strike) is a tap away.
  - Wait ends the turn, as End turn
    did (a move planned is walked).
    Status opens the card of the unit
    on turn (the unit picked stays
    picked); the Unit info button is
    gone. The unit last picked, when
    it isn't the one on turn, is named
    on the card on any turn, over the
    rest, with Info for its card.
  - Back from the skills cancels the
    plan as Cancel does: a walk the aim
    planned is forgotten, a move
    planned by hand kept.
  - The commander's turn, a foe's
    (Next and Skip side by side, or the
    counter question) and the end (the
    outcome and Fight again) show on
    the same card.
  - Not yet: a large portrait, pools
    and when the unit acts next on the
    card; ground info for the spot
    pointed at; the panels in corners
    rather than across the foot.
  - Tests: the arena says the middle of
    its clear area and where that area
    is, so UI tests tap spots there.
- **D1c-3, the arena turned and full
  screen** (0.0.37; from 0.0.36's
  feedback, both in one pull request,
  owner's call):
  - The arena is drawn a quarter turn
    counter-clockwise: its length runs
    up the screen, its right end at the
    top, its left end (where the party
    starts) at the bottom, its top edge
    on the left. Only the drawing
    turns: the rules, the log and the
    positions stay as they were, and
    the units' letters are turned back
    upright. Taps, drags and the camera
    go through the same turn
    (`ArenaCamera`, `ArenaScale`).
    Facing (D4) and anything that says
    which way is up will need to say
    whether they mean the arena's or
    the screen's.
  - The arena runs under everything,
    edge to edge, with no navigation
    bar. Small frosted panels are drawn
    over it:
    - Top: Leave on the left; the log
      and the battle's info as round
      buttons on the right; the turn
      order under them, with Zones
      beside it as before; then what
      the last tap showed and, on the
      right, the unit picked with Info.
    - Foot, on a party unit's commands:
      the unit (initial, name, a bar
      per layer) bottom left, and Move,
      Skills, Wait and Status bottom
      right, the middle left clear, as
      in FFTA.
    - Foot, otherwise (the skills or
      the move, the commander's turn, a
      foe's, the end): one panel across
      it, only as high as it needs, up
      to half the screen, then
      scrolling.
  - The camera keeps the unit on turn
    in the middle of what the panels
    leave clear, measured on the
    screen as they change.
- **D1c-4, the arena at a slant**
  (0.0.38; from 0.0.37's feedback):
  - Isometric, as in FFTA: the floor
    turned an eighth of a turn
    counter-clockwise and squashed to
    half its height, so the arena's
    length runs up and to the right,
    the party's end at the bottom
    left. Only the drawing changes:
    positions stay in centimetres, and
    the rules don't know.
  - Units stand upright on their
    circles, a placeholder block in
    their side's color with their
    initial until sprites; the ring
    shows on the circle and the block.
    Drawn back to front, so the nearer
    stands in front.
  - A touch picks what's drawn there: a
    unit standing there (the front one,
    where two overlap), else the floor.
    A drag from where the unit on turn
    stands moves its ghost, the finger
    kept as far above it as it started.
  - Closer by default (a point a
    centimetre, from 0.6), and a pinch
    zooms from 0.4 to 2.5. The camera's
    middle stays on the arena.
  - Later: raised ground and towers
    drawn higher (only the look: the
    rules already have height).
- **D1c-4b, the arena holds still**
  (0.0.39; from 0.0.38's feedback):
  while the move or the skills are open,
  the arena stays where it was on the
  turn's commands, however the panels
  over it grow and shrink (the skills
  card, the picked unit's row), unless
  they'd come within a fifth of the
  clear area of the unit on turn: then
  it moves only that far, so the unit
  is never hidden. It follows them
  again back on the commands. A pan, a
  zoom or the unit moving still moves
  it.
- **D1c-5, the game's own look**
  (0.0.40; from 0.0.37's feedback,
  after D1c-4):
  - Panels, buttons and the cards in
    the game's own style, not iOS's:
    one button style for every command,
    one panel style, and the sheets
    (the battle's info, the log, a
    unit's card) as panels in the game.
    Text still scales, and VoiceOver
    still reads it all.
  - The game sets each screen's look,
    light or dark, not the phone; one
    snapshot a screen.
  - The picked unit's row gets room:
    Info no longer wraps.
  - The first take: dark stone panels
    edged in gold, gold buttons for the
    main thing to do and slate ones
    edged in gold for the rest, round
    ones for Leave, the log and the
    info. The log, the battle's info
    and a unit's card open as panels
    over the battle, which dims. Dark
    on every screen for now (the game
    can change a screen's look with
    what's on it later). The picker's
    and the settings' lists keep iOS's
    rows, on the game's ground.
- **D1d, a target picker** (0.0.34's
  note 2), in two pull requests: D1d-1
  the picker, Walk toward and Get in
  reach (0.0.41); D1d-2 Keep clear, a
  rules change, put off after D4
  (owner's call, from 0.0.41). Left
  and right arrows on the
  card step through targets: foes,
  allies and the knocked out, nearest
  first (from where the unit stood when
  the turn began, so the order holds
  still while the ghost moves), the one
  picked ringed in the arena and the
  camera moved to it. With VoiceOver
  they're one adjustable control (swipe
  up or down). With a target picked:
  - With a skill, the plan aims at it,
    as a tap does now.
  - Move offers Walk toward (up
    close) and Get in reach (of a skill
    picked from its list). Move's hint
    says a tap on a unit picks it too.
  - Back away stays as now: with a
    skill planned on the target, it
    walks back along the line from the
    target to the edge of that skill's
    reach (kiting).
  - Keep clear, a new move, is for
    several: the picker marks units
    still up (the knocked out can't be
    marked), and the walk leaves their
    threat. A unit's threat is its zone
    as the Zones toggle draws it: its
    movement plus its longest reach,
    from what it has shown. Of the spots
    the unit on turn can reach this
    turn, it takes the one outside every
    marked threat with the shortest
    walk, not the furthest, which would
    end in a corner (ties: the one
    furthest from the nearest marked
    unit, then the first found). If no
    reachable spot clears them all, it
    takes the one least deep inside the
    threat it is deepest in, and says
    "Can't clear all of them this
    turn". A rules change:
    threats and that search, in whole
    numbers, from the move area.
  - The knocked out are targets only
    for walking toward until a skill
    works on them (a revive).

  As built in D1d-1 (0.0.41, with
  0.0.40's three fixes):
  - The picker sits in the middle of
    the top bar, between Leave and the
    log, on a party unit's turn: a round
    arrow either side of the unit
    picked's name (which opens its
    card), or "No target". A row of its
    own under the turn order made the
    clear arena shorter, so the arena
    moved as a skill's plan opened.
    Next from none picks the nearest,
    back the furthest; both go round
    from either end. Off the party's
    turn the unit picked shows under
    the turn order as before, with
    Info.
  - The order is every other unit,
    nearest first from where the unit
    on turn stood as its turn began
    (list order on a tie), so it holds
    while the unit walks.
  - The unit picked is ringed gold in
    the arena (a tap picks too), and the
    camera moves to a unit the arrows
    pick, until the unit on turn moves.
  - With a skill picked, picking a unit
    aims it there, as a tap does; a
    unit it can't be used on drops the
    plan.
  - The move works on the unit picked
    (the foe "approached" is gone): Walk
    toward (up close; Up close before)
    and, under "Get in reach of", a
    button per skill that can be used
    on it, walking to the edge of its
    reach, greyed if it can't get there
    this turn (In range before, which
    took the longest reach). A tap on a
    unit with the move open still picks
    it and walks up close, an ally too.
    Undo forgets the walk, not the
    pick. The skills preview against
    the unit picked when no skill was
    used this turn.
  - VoiceOver reads the arrows as
    buttons, Previous and Next target,
    not one adjustable control: UI
    tests can't drive an adjustable
    action, and every line must run in
    tests.
  - Fixes from 0.0.40: Leave asks
    first while the battle is being
    fought (Stay, Leave), not once it's
    over; a tap off any unit drops the
    unit picked and the skill planned;
    the move's heading is small grey
    text ("Planning a move"), and
    Commit move is the gold button.
- **D2, a smooth move area** (3): walks
  still search the fine grid. The area
  is drawn as a smoothed outline, not
  cells, and the ghost stops anywhere
  inside it, to the centimetre.
  - The outline is only a guide. As
    now, `reachable(toward:)` places
    the ghost, and may pick a nearer
    spot than the one dragged to. The
    commit then walks to that exact
    spot with `move(to:)`, which checks
    the unit fits there and has the
    movement, and walks nowhere else.
  - Smoothed across a wall's corner,
    the outline can take in a spot the
    unit can't stand on or can't reach
    with its movement. A drag that ends
    there snaps the ghost, in the
    preview, to the nearest spot it can
    reach on the way, so the unit lands
    where the player saw it.

  As built (0.0.42, with 0.0.41's
  three fixes):
  - The rules already placed the ghost
    to the centimetre (`reachable`
    slides to the exact spot, or to
    the nearest it can reach), so only
    the drawing changed. The area's
    spots, every 20 cm, become cells;
    the edge round them is traced into
    loops (one round the area, one
    round each wall or unit inside),
    keeping only the corners, then
    each corner is cut three times
    (Chaikin's: each side keeps its
    middle half). Shaded inside, edged
    in blue (`ArenaOutline`).
  - Fixes from 0.0.41: the arena keeps
    clear of the top bar and the turn
    order only, so the line a tap shows
    and the unit picked are drawn over
    it without moving it; the picker
    moved onto the turn card, under
    Back, with the skills or the move
    open (on the commands, a unit
    picked shows at the top, with
    Info); the commands' icons share a
    column, so their words line up.
  - From Dot's review: where two holes
    (or two pieces of the area) touch
    corner to corner, each gets its own
    loop, so cutting the corners never
    bridges them.
- **D2b, fixes from 0.0.42** (0.0.43):
  - Next, on a foe's turn, on the
    right; Skip to your turn on the
    left.
  - The newest log line no longer
    floats under the turn order (the
    log has it); what a tap shows still
    does.
  - A skill picked aims at the unit
    picked, if it can, else at the last
    unit a skill hit this turn.
  - Once the skills or the move open,
    the arena holds for the rest of the
    turn, back on the commands too.
    Where the panels pushed it, it
    stays as they shrink. A new turn
    lets go.
- **D2c, power around 1000** (owner's
  call, from 0.0.42): skills balanced
  round a power of 1000, as a
  Pokémon's moves are round 100 (from
  120 they carry drawbacks, from 90
  they gain upsides). 1000 gives a
  Yu-Gi-Oh feel and room to tune
  later; 10000 is too much.
  - A plain, dependable skill is 1000.
    Above it, a skill pays: a cost, a
    slower turn, a harm to itself, a
    condition. Below it, it gains:
    cheaper, quicker, more reach, an
    extra effect. With no dice there's
    no accuracy to trade, so those are
    the knobs.
  - Now: powers run 12 to 100, and
    damage is power × expertise (60%
    to 140%) × intensity (92%, then 1%
    more a round). Moving to 1000
    scales layers, regeneration and the
    ground's power with it, so fights
    last as long; the simulator checks
    it. The sample battle's log
    changes.
  - To settle in the pull request:
    whether intensity stays as it is,
    and whether every number scales by
    ten or some are set afresh.
  - As built (0.0.44): every number
    scaled by ten (powers 120 to 1000,
    layers, regrowth, recharge,
    repairs, the fen's burn, walls
    3000), intensity as it was. Lunge
    is now the 1000. Setting each
    skill afresh round 1000, with what
    it pays or gains, goes with its new
    name and line (D2d), so they're
    tuned together.
  - Finer rounding (a hit rounds down
    by under a point in a thousand, not
    in a hundred) moves a few hits by a
    point: the sample battle now ends
    with the party winning, Gerald
    standing, where the foes won.
  - Simulator, plain choices, open
    arena, party win % before → after:

    | Unit      | 1v1     | Teams of 2 |
    |-----------|---------|------------|
    | Gerald    | 66 → 66 | 50 → 49    |
    | Ashka     | 44 → 44 | 43 → 43    |
    | Oswin     | 55 → 55 | 50 → 50    |
    | Kestrel-9 | 44 → 44 | 52 → 51    |
    | Maren     | 33 → 33 | 47 → 47    |
    | Tamsin    | 44 → 44 | 48 → 50    |
    | Gorrum    | 33 → 44 | 48 → 48    |
    | Isolde    | 55 → 44 | 46 → 45    |
    | Wren      | 55 → 55 | 56 → 57    |
    | Axiom     | 66 → 66 | 55 → 53    |

    Overall 50% and 48%, as before;
    a 1v1 is nine fights, so one fight
    is 11 points there. Teams moved 2
    points at most.
- **D2e, the commander's turn** (from
  0.0.43, in 0.0.44):
  - The target picker shows on it,
    stepping through the allies up in
    turn order; picking one aims the
    order picked, and an order picked
    aims at the ally picked.
  - The order's button is the game's
    main button, off while the order
    can't go to the ally picked.
  - Any ally up can be picked; the line
    under the button says what the
    order would do, naming the ally
    ("Soaks Gerald's next 3 hits"), or
    why it can't ("Gerald has nothing
    to restore", "Gerald was warded
    already this battle").
- **D2f, fixes from 0.0.44** (0.0.45):
  - Each turn starts with nothing
    picked, the commander's turn a turn
    of its own.
  - A skill previews against the unit
    picked when it's for that side (a
    heal for an ally, an attack for a
    foe), even one it can't be used on,
    so its row says why; else the last
    unit hit, if it can go there; else,
    for a heal, the most worn ally it
    can mend, one it can reach this turn
    first (Dot's review).
- **D2g, fixes from 0.0.45** (0.0.46):
  - The arena holds still on the
    commander's turn, as with the skills
    open.
  - A skill used, if none can be used
    any more, the skills close, back to
    the commands.
  - The target picker shows the unit
    picked's initial and a bar per
    layer, as the unit on turn's panel
    does.
  - Over, the outcome has Leave beside
    Fight again: back to the title, or
    to the picker if the battle was
    opened from there.
- **D2h, fixes from 0.0.46** (0.0.47):
  - A battle opens on the matchup, the
    party against the foes, with Begin
    (not the sample stages).
  - The turn order is one row of
    portraits, all the same size, with
    no names or heading. A tap picks a
    unit, a long press opens its card.
    What doesn't fit stays in the row:
    a button at its end moves the row
    along to the rest, then back to
    the start.
  - One menu button, by the turn order,
    holds the log, the battle's info,
    zones on or off, and Leave.
  - No Skip to your turn: Next steps
    through the foes' turns.
  - The log gives what's left of an
    ally's layer, in percent, once
    it's hit ("Gerald's Plate -1004
    (1556), 60% left").
  - A tap on a unit only picks it (no
    pop-up); a picked unit's card opens
    with Status, as the unit on turn's.
  - The unit on turn can pick itself:
    the picker's arrows reach it last,
    and a tap on it picks it. Grace
    then shows "Nothing to mend", or
    can be used on herself.
  - Restore gives back a quarter of the
    outermost worn layer (it was the
    most worn).
  - Allies walk through each other, but
    can't stop on one; foes still
    block. The AI walks round allies
    only when going through gives it
    nowhere to stand to strike, and
    keeps the walk through when the way
    round neither strikes nor moves
    (Dot's review).
  - The log picks out the unit hit by
    its id, so a foe with an ally's
    name gets no percentage (Dot's
    review).
  - Simulator, plain choices, open
    arena, party win %, 0.0.45 →
    0.0.47:

    | Unit      | 1v1     | Teams of 2 | Of 3    |
    |-----------|---------|------------|---------|
    | Gerald    | 55 → 55 | 46 → 45    | 44 → 43 |
    | Ashka     | 44 → 44 | 50 → 51    | 53 → 53 |
    | Oswin     | 55 → 55 | 51 → 50    | 50 → 50 |
    | Kestrel-9 | 44 → 44 | 54 → 54    | 51 → 51 |
    | Maren     | 33 → 33 | 49 → 49    | 47 → 48 |
    | Tamsin    | 44 → 44 | 51 → 52    | 50 → 51 |
    | Gorrum    | 44 → 44 | 45 → 45    | 46 → 46 |
    | Isolde    | 66 → 66 | 47 → 47    | 49 → 49 |
    | Wren      | 55 → 55 | 49 → 49    | 49 → 49 |
    | Axiom     | 55 → 55 | 54 → 54    | 55 → 55 |

    All in the balance bounds. In the
    sample battle Gerald, Oswin and
    Ashka walk a little differently,
    Ashka once no longer needing to; it
    ends the same.
- **D2i, fixes from 0.0.47** (0.0.48):
  - A unit picked, tapped again (in
    the arena or the turn order), is
    unpicked, with the plan on it; with
    zones on, its zone still turns on
    or off.
  - The move has Walk toward alone.
    The planned skill has Get in reach
    beside Back away: when it doesn't
    reach but a walk this turn gets it
    there, it plans that walk (as
    aiming does). Off when in reach, or
    out of reach this turn.
  - Under the layer bars, a bar per
    pool but movement, in its kind's
    color: stamina green, mana blue,
    charge orange.
  - A new turn forgets a pan: after
    the commander's turn, the camera is
    on the foe on turn at once.
  - A unit drawn in front of another,
    overlapping it, is see-through, so
    the one behind shows.
  - The menu button is a panel as tall
    as the turn order.
  - The unit picked shows its initial,
    name and bars; a tap on it opens
    its card (no Status button). The
    target picker shows it the same.
  - No rules change: the sample battle
    and the simulator's numbers stay.
  - Still open, for a later build:
    Fight again starts the battle
    without the matchup (0.0.47 shows
    it only when a battle opens). The
    arena is SpriteKit, which snapshots
    can't draw (`stillArena`), so zones
    and the see-through units show only
    on the phone: `battleZones` looks
    like `battleMiddle`.
- **D2d, skills over the top** (owner's
  call, from 0.0.42): skills are larger
  than life, as flavour and as balance.
  It's why a knight stands against
  machines from the future: Gerald is a
  paladin, and his blow isn't a sword
  cut but a holy blade strike, which is
  why it can hurt an energy shield.
  - Each skill gets a name and a line
    for what it really is, and its kind
    (now "slash · blades") says how it
    meets each layer.
  - Goes with D2c: the power says how
    big a skill is, the name says what.
  - Renames change the sample battle's
    log, the snapshots and the tests.
- **D2c and D2d as built** (0.0.45, to
  review on the pull request): 1000 is
  the pivot, every skill set afresh
  round it, with a larger name.
  - 1000 for a plain blow: melee, a
    normal turn, no cost. Above it, a
    heavy (slower) turn and a cost; below
    it, reach, a bonus action, a lighter
    (quicker) turn, or a light weapon.
    Heals sit on the same scale (Grace,
    a bonus action, at 500).
  - From Dot's review: Earthshaker,
    heavy at 1300, had no cost. It costs
    25 stamina, what Gorrum regains a
    turn, so it bites only when he also
    throws a boulder; 40 left him unable
    to strike most turns (26% in teams
    of two, a tenth of fights undecided).

    | Was             | Now              | Power      |
    |-----------------|------------------|------------|
    | Sword Cut       | Holy Blade       | 800 → 1000 |
    | Lunge           | Judgement Thrust | 1000 → 1300 |
    | Pommel Strike   | Hilt of Dawn     | 120 → 400  |
    | Claw            | Hellclaw         | 600 → 1000 |
    | Fireball        | Brimstone Comet  | 900 → 1400 |
    | Shield Bash     | Bulwark Rush     | 500 → 800  |
    | Piston Fist     | Hydraulic Ram    | 600 → 1000 |
    | Arc Beam        | Arc Lance        | 600 → 900  |
    | Mace Blow       | Sanctified Mace  | 850 → 1000 |
    | Smite           | Pillar of Light  | 600 → 900  |
    | Mend Wounds     | Grace            | 300 → 500  |
    | Longbow         | Skyfall Arrow    | 550 → 800  |
    | Knife           | Quickblade       | 400 → 800  |
    | Slam            | Earthshaker      | 900 → 1300 |
    | Hurl Rock       | Boulder Toss     | 500 → 800  |
    | Frost Bolt      | Frost Bolt       | 400 → 700  |
    | Ice Lance       | Glacier Spear    | 750 → 1300 |
    | Ice Shard       | Ice Shard        | 200 → 300  |
    | Chill Touch     | Chill Touch      | 300 → 400  |
    | Robo Hammer     | Tectonic Hammer  | 800 → 1000 |
    | Laser Gun       | Photon Cannon    | 550 → 900  |
    | Shortsword      | Shadowstep Cut   | 450 → 800  |
    | Dagger Throw    | Dagger Throw     | 200 → 300  |

  - Hits grew by half on average, and
    fights ran a fifth shorter. Layers,
    regrowth, recharge, repairs, the
    fen's burn and walls (4500) grew by
    half to match: a one on one lasts
    537 ticks on average (541 before),
    teams of two 626 (621).
  - Then each unit's layers by hand,
    against the simulator: Maren ×1.3,
    Ashka and Isolde ×1.1, Tamsin ×1.05,
    Gerald ×0.9, Wren ×0.85. The light
    blades (Quickblade, Shadowstep Cut)
    doubled, so Tamsin and Wren won too
    often; Ashka's regrowth hadn't kept
    up; Maren lost ground to everyone.
  - Simulator, plain choices, open
    arena, party win %, 0.0.44 → 0.0.45
    (teams of 3 new):

    | Unit      | 1v1     | Teams of 2 | Of 3 |
    |-----------|---------|------------|------|
    | Gerald    | 66 → 55 | 49 → 46    | 44   |
    | Ashka     | 44 → 44 | 43 → 50    | 53   |
    | Oswin     | 55 → 55 | 50 → 51    | 50   |
    | Kestrel-9 | 44 → 44 | 51 → 54    | 51   |
    | Maren     | 33 → 33 | 47 → 49    | 47   |
    | Tamsin    | 44 → 44 | 50 → 51    | 50   |
    | Gorrum    | 44 → 44 | 48 → 45    | 46   |
    | Isolde    | 44 → 66 | 45 → 47    | 49   |
    | Wren      | 55 → 55 | 57 → 49    | 49   |
    | Axiom     | 66 → 55 | 53 → 54    | 55   |

    All in the balance bounds (33-66% one
    on one, 40-60% in teams).
  - The sample battle is the foes' again
    (Gerald and Oswin knocked out).
  - Not yet: each skill's line of what
    it really is (a holy blade strike),
    shown on the skill list. (Its kind
    saying how it meets each layer came
    in 0.0.49, with D3.)
- **D3, layers like a boss's bars** (6,
  7): a foe shows the layer being worn
  down in full. The layers under it show
  as a count until reached, or until the
  party has seen them. Exposure becomes
  a passive for units where it makes
  sense. For the rest, losing the last
  layer knocks them out. The sample
  battle's log changes with it.
  - This replaces the exposure rule in
    "Layers, not health" (Decisions),
    where every unit is exposed and the
    hit that breaks the last layer
    never knocks out. Built in 0.0.49
    (below); that passage now says so.
- **D3 as built** (0.0.49, with
  0.0.48's three notes; to review on
  the pull request):
  - The body is the last layer. Breaking
    it knocks out in the same hit, unless
    the unit has Last stand, a new
    passive: then it's exposed, as every
    unit was before. Oswin (the shield
    holds on) and Maren (a healer kept on
    her feet) have it; the rest don't.
  - Layers take damage each on its own
    (owner's call): a skill's depth says
    how many layers under the outermost
    one left it lands on, missing those
    above, carrying on downward. Wren's
    Shadowstep Cut lands one under.
  - What a foe shows: its outermost
    layer from the start, then each
    layer hit or mended, and each that
    becomes the outermost. The rest are
    a count ("Unseen layers: 2") on its
    bars and its card. The party sees
    all of its own. (From 0.0.55, no
    count: see the D5 notes.)
  - The bars, on the unit picked: what
    it keeps in the tint, then, blinking,
    what the planned skill would take
    (red) or mend (green), on every layer
    it reaches, under the outermost too
    (a depth, a carry, a pierce). A layer
    it would break is edged in red, and
    "Knocked out" or "Exposed" blinks
    under the bars. Snapshots and UI
    tests hold the blink still
    (`stillBlink`). New screens:
    `battleFinishing` (Hilt of Dawn about
    to knock Ashka out) and
    `battleCardHidden` (Kestrel-9's card,
    two layers unseen).
  - The commands are four round
    buttons, two by two: an icon in a
    circle, its word under it. Status
    stays (Claude's call: it's the one
    tap to the unit on turn's card, and
    drops out easily if it's not
    missed).
  - Skills: reach in steps for every
    skill, as a move ("Melee, 1 step",
    "Range 10 steps"). Under the kind, a
    line each on how it meets the
    layers: "Strong on flesh", "Weak on
    leather, metal, and stone", "Carries
    on through metal", "Lands under the
    outermost layer", "Passes through
    cloth"; for a heal "Mends less" and
    "Can't mend".
  - Knocking out a broken body made the
    units without Last stand go down
    sooner, so their bodies grew by 800
    or so, then by hand against the
    simulator (points, 0.0.48 → 0.0.49):

    | Layer              | Was  | Now  |
    |--------------------|------|------|
    | Gerald's Plate     | 2560 | 2860 |
    | Gerald's Body      | 810  | 2310 |
    | Ashka's Ember Hide | 3800 | 4200 |
    | Kestrel-9's Frame  | 600  | 1400 |
    | Maren's Body       | 1170 | 1290 |
    | Tamsin's Body      | 950  | 1750 |
    | Gorrum's Core      | 1200 | 2000 |
    | Isolde's Body      | 990  | 1790 |
    | Wren's Body        | 640  | 1240 |
    | Axiom's Core       | 1050 | 1850 |

  - Simulator, plain choices, open
    arena, party win %, 0.0.48 → 0.0.49:

    | Unit      | 1v1     | Teams of 2 | Of 3    |
    |-----------|---------|------------|---------|
    | Gerald    | 55 → 44 | 45 → 49    | 43 → 43 |
    | Ashka     | 44 → 66 | 51 → 49    | 53 → 46 |
    | Oswin     | 55 → 55 | 50 → 52    | 50 → 52 |
    | Kestrel-9 | 44 → 44 | 54 → 53    | 51 → 50 |
    | Maren     | 33 → 33 | 49 → 54    | 48 → 54 |
    | Tamsin    | 44 → 44 | 52 → 46    | 51 → 50 |
    | Gorrum    | 44 → 44 | 45 → 44    | 46 → 45 |
    | Isolde    | 66 → 55 | 47 → 46    | 49 → 48 |
    | Wren      | 55 → 66 | 49 → 53    | 49 → 58 |
    | Axiom     | 55 → 44 | 54 → 51    | 55 → 50 |

    All in the balance bounds (33-66% one
    on one, 40-60% in teams). Ashka and
    Wren sit at the top one on one; Wren's
    body went from 1440 to 1240 when teams
    of three put her at 61%. The pillars
    arena, teams of 1 and 2, was checked
    with Wren at 1440: all in bounds,
    Tamsin the lowest (40% in teams of
    two).
  - The sample battle is the party's
    now: Gerald finishes Ashka with Hilt
    of Dawn, Oswin is exposed guarding
    Gerald, then knocked out, and Gerald
    knocks Kestrel-9 out with 1124 of his
    body left. The exposed screen is ten
    turns in, not eleven.
- **D4, facing** (4; owner's call, from
  0.0.32):
  - Each unit faces a way. A small
    arrow on each unit shows which.
  - Turning costs no movement and can
    happen at any point in a turn.
  - No fixed sides. Each skill says how
    the way the target faces changes
    what it does, by a formula over the
    spot on the target's circle that the
    blow lands on:
    - A sword swing does more the
      further that spot is from where
      the target faces, rising smoothly
      with no regions.
    - A backstab works out which part
      of the circle, opposite the
      target's facing, counts as its
      back, and needs to land there or
      does more there.
  - Still whole numbers only. Angles
    come from positions (as reach
    does), with no floating point.
    Previews show the difference, and
    the sample battle's log changes
    with it.
- **D4 as built** (0.0.53, with
  0.0.49's four notes; to review on
  the pull request):
  - Each unit faces a way, in the
    arena's terms (x across, y down),
    shown by a small arrow past its
    circle. Everyone starts facing the
    nearest foe up.
  - Turning is free and can happen at
    any point in a turn (`face`, or a
    turn's `face`). A unit that doesn't
    choose ends its turn facing the
    nearest foe up. On screen the
    choice comes at Wait: tap where to
    face, then Wait (with no tap, the
    nearest foe). New screen:
    `battleFacing`.
  - Where a blow lands on the target's
    circle is its rear, 0 ahead, 50 at
    the side, 100 behind, rising
    smoothly: (L − dot) × 50 / L, with
    L the product of the two lengths
    (one whole square root of their
    squares, rounded up). No floating
    point. A facing is kept as its
    smallest whole step that way, so
    a blow from one spot lands the
    same however far away the spot
    faced was (Dot's review).
  - A skill's angle says what that
    does. A sweep does up to its
    percent more, in step with the
    rear: Holy Blade and Quickblade,
    30% (15% from the side). A
    backstab does its percent more from
    75 on: Shadowstep Cut, 50%. A
    bodyguard's facing counts for the
    hit it takes. The log says "Off
    Ashka's front: +15%"; a chosen turn
    says "Gerald turns to face Ashka"
    (the nearest-foe turn isn't logged,
    or every turn would say it). The
    plain choices count the angle from
    where they'd stand.
  - Hidden layers (note 4): a foe's
    outermost layer shows from the
    start, and a layer shows once the
    one above it breaks. A hit or a mend
    on a layer still hidden doesn't
    show it, on the bars, in the
    preview ("A hidden layer is hit") or
    in the log ("Kestrel-9's hidden
    layer is hit", "Maren's hidden
    layer is mended": mends, regrowth,
    recharges and repairs say whose
    layer, so the log can tell; Dot's
    review); "Hits a hidden
    layer" blinks under the bars
    instead. Repaired, a layer stays
    shown. (From 0.0.55, none of these
    mention a hidden layer: see the D5
    notes.)
  - The matchup stays centred while
    it's up; the camera goes to the
    first unit once it's closed (note
    1). The pool bars are drawn like
    the layer bars, 5 points high
    (note 2). The "Strong on" and "Weak
    on" lines, and the new angle line,
    sit behind an info button by each
    skill (note 3).
  - Simulator, plain choices, open
    arena, party win %, 0.0.52 → 0.0.53:
    all as before but Gorrum in teams of
    two, 44 → 43. Units mostly meet face
    to face, so sweeps and backstabs
    seldom land off the front yet. All
    in the balance bounds (33-66% one on
    one, 40-60% in teams).
  - The sample battle plays out as
    before, its log unchanged.
### D5, many skills and passives (9)

Proposed order after D4. Revisit these
version targets after each phone trial.

- **0.0.54, steady targeting and skills.**
  - Use the turn-start camera easing when
    picking or cycling targets. Keep the
    view still when the target already
    fits. Rapid picks should pan from the
    current view to the latest pick.
    Preserve zoom and let a drag take over.
  - Give Skills a stable height for the
    available space and text size. Scroll
    the contents. Keep name, cost, target
    preview and Info on each row.
  - Info replaces the list inside the
    same panel. Show reach or range,
    weight, bonus status, damage kind,
    discipline, costs, strong and weak
    matchups, facing and special effects.
    Back restores scroll position, skill,
    target and planned move. Reading info
    must never commit or change a plan.
  - Reserve a footer for Back and Use.
    Keep Use disabled until the plan is
    legal. Keep the reason visible. Allow
    detail text to scroll independently.
  - On iPhone, try a long list at large
    text sizes. Switch targets, read Info,
    return and go in and out of reach.
    Check the panel edges, camera and
    button positions through every step.
  - As built (to review on the pull
    request):
    - The picker's arrows ease the
      camera over 0.4 s with the turn
      start's smoothstep, from wherever
      the view is, and only as far as
      keeps the target in view (none if
      it is). A pick still easing gives
      way to the next, which starts from
      where the view got to. A pan by
      hand is forgotten; zoom is kept;
      a drag takes over at once. Taps on
      a unit or its portrait don't move
      the camera, as before.
    - The skills keep one height: 380
      points at the usual text size,
      growing with it, up to half the
      screen. The level's name and the
      unit on turn, then the target
      picker, then the list, which
      scrolls; each row keeps its name,
      numbers, costs, target preview and
      Info. The planned skill's row says
      what the plan does, with Get in
      reach, Back away and Cancel under
      it.
    - Info opens in place of the list,
      scrolling on its own: reach or
      range, weight (and what it does to
      the next turn), main or bonus
      action, kind of damage,
      discipline, costs, then
      matchups, facing and special
      effects (what it carries through,
      where it lands, what it passes
      through, or "None"). Back closes
      it, the list scrolled as it was;
      the skill, target and planned move
      never change.
    - The foot holds Back and Use. Use
      names the plan once there is one
      and stays off until it reaches.
      Above them, in reach or how far
      short, or what to pick first.
- **0.0.55, commander targeting and
  layers** (0.0.54's phone notes, ahead
  of long lists).
  - Why the unseen layers still showed:
    #95 changed when a layer is seen
    (0.0.49's note 4) but kept the
    "Unseen layers: N" rows for those
    that weren't, on the bars, the card
    and the unit's row, and the "hidden
    layer" lines in the preview and log.
    The note was about the rows
    themselves.
  - As built (to review on the pull
    request):
    - A foe's layers not seen yet don't
      show at all: no row, no count. A
      layer shows once the one above it
      breaks, and stays shown, mended or
      not (as since 0.0.53).
    - A hit or mend on a layer not seen
      yet says nothing of a layer: the
      preview and the bars say "Lands a
      hit" when no shown layer changes;
      the log says "Kestrel-9 is hit" or
      "Maren is mended". Knocked out and
      exposed still say so.
    - On the commander's turn, picking
      an ally up (arrows, a tap, its
      portrait) eases the camera all the
      way to it, centred, a pan by hand
      forgotten. A unit's turn still
      eases only as far as keeps the
      target in view.
    - The commander's card keeps one
      height, as the skills do: its
      title and Pass, the picker, the
      orders (scrolling), and at the
      foot the button giving the order
      with what it would do, or how to
      pick the ally.
    - A gold diamond, edged dark, floats
      over the target in the arena: the
      planned skill's or order's target,
      else the unit picked. The rings
      stay as they were.
- **0.0.56, auto battle** (0.0.55's phone
  notes).
  - As built (to review on the pull
    request):
    - A setting, Units play themselves,
      on by default: the party's units
      take the tactical AI's choice,
      the foes their mind's, and the
      commander's turn waits for the
      player. Off, every unit's turn is
      played by hand, as before.
    - Watching, turns play by
      themselves, a step at a time, in
      the foes' panel ("Gerald's
      turn", what the last step did,
      Next to hurry): each step waits
      for what the arena still has to
      show (a walk, a swing, the
      camera), then 0.7 s to read it.
      The camera follows a party unit's
      walk as it does a foe's. It stops
      for the commander, a counterspell
      to answer, or the end.
    - A foe's pools don't show, on the
      bars or the card, until something
      reveals them (nothing does yet).
      The party's bars name each pool,
      small, beside its bar.
    - Wait: a tap is the floor under the
      finger, even over a figure (one
      over the unit's own faced its own
      spot). With a move planned, the
      planned circle gets the arrow of
      the way the turn would end
      facing; the unit keeps its own.
      Whether that was the cause the
      owner saw, the phone will tell.
    - Gerald's figure, at rest, turns
      the way the rules say he faces,
      while choosing too.
    - The unit on turn heads the turn
      order, in its panel: a larger
      portrait, its name, its bars
      (the crown on the commander's
      turn). The corner panel with the
      unit's bars is gone; the commands
      stay bottom right.
- **0.0.57, boxes and pause** (0.0.56's
  phone notes).
  - As built (to review on the pull
    request):
    - Top left, whose turn it is in a
      box of its own: a portrait (44
      points), the name and the bars,
      100 points wide (the crown on the
      commander's turn; none once
      over). Beside it, the turn order
      in its own box, its portraits
      smaller (30 points, 6 apart),
      More for the rest; the menu
      button on the right. All three
      line up at the top.
    - With auto battle, the turn panel
      has Pause beside Next. Paused,
      the turns wait and Next takes one
      step at a time; Play runs them on
      again. It holds for the rest of
      the battle.
- **0.0.58, speed and fixes** (0.0.57's
  phone notes): the top boxes at their
  own sizes, the menu button as tall as
  the turn order; Next only while
  paused; a speed (slow, medium, fast,
  instant) on the turn panel, kept as a
  setting; the arrow mid-turn on auto.
  - As built (to review on the pull
    request):
    - Whose turn it is keeps its own
      width; the turn order and the
      menu button share the rest, the
      button as tall as the order.
    - With auto battle the turn panel
      has a speed button (Slow, Medium,
      Fast, Instant; a tap moves on)
      beside Pause; Next shows only
      when the turns don't play on
      (paused, or by hand). The speed is
      kept for later fights and is in
      Settings too. It sets the pause
      after each step's motion (2.2,
      1.3 or 0.7 s); Instant pauses not
      at all and drops the motion, so
      the figures jump to where the
      rules put them, straight through
      to the commander. The motion
      itself plays at one pace for now.
      A new speed cuts short a wait
      begun at the old one (Dot's
      review).
    - The arrow: a move never turned a
      unit in the rules; only the
      turn's end did, toward the
      nearest foe. Now walking turns a
      unit the way its last leg goes
      (round a wall, not through it;
      Dot's review), and a
      skill turns it to the unit it's
      used on, unless it chose a way to
      face that turn. The turn still
      ends facing the nearest foe, so
      no fight plays differently (the
      sample battle's log is the same).
- **0.0.59, steadier panels** (0.0.58's
  phone notes): the picker and the turn
  panel at a steady height; icons for
  pools and layers; Restore with every
  layer gone; speed in the menu.
  - As built (to review on the pull
    request):
    - The target picker is as tall as
      the tallest unit, with room for a
      strike's outcome while a skill is
      picked, whoever is picked ("No
      target" too; foes count, as a tap
      picks them on the commander's
      turn: Dot's review).
    - Each layer and pool bar starts
      with a small symbol for what it
      is (metal a shield, flesh a
      heart, mana sparkles, stamina a
      runner...), in place of the
      pool's name.
    - Restore mends the outermost worn
      layer still standing; with none
      standing, the body (every layer
      gone, the deepest).
    - The turn panel's log is a box
      four lines tall that scrolls, so
      the panel, and the arena above
      it, stay still.
    - The battle menu has the speed
      too (it stays open, to tap round
      to the one wanted), so Instant
      can be turned off on the
      commander's turn.
- **0.0.60, very fast** (0.0.59's
  phone notes): Very fast in place of
  Instant; settings reach the next
  fight; exposed units marked.
  - As built (to review on the pull
    request):
    - Very fast plays every step's
      walks, swings and camera moves at
      twice the pace, then waits 0.3 s
      (Fast 0.7, Medium 1.3, Slow 2.2).
      Steps taken by hand play at the
      usual pace. A saved Instant reads
      as Fast.
    - Fight (home and picker) builds the
      battle as it's tapped, so it
      starts with the settings as they
      are then.
    - An exposed unit (up on its last
      stand, every layer gone) has a
      red ring round its circle in the
      arena.
- **0.0.61, expertise into power**
  (the first step [toward 0.1.0][way]).
  - As built (to review on the pull
    request):
    - A unit has no expertise levels:
      each skill's power is what it
      was times its unit's level (60%
      to 140%), exactly, so every hit
      lands as it did (the sample
      battle's log is the same). A
      skill keeps its discipline, for
      when skills move between units.
    - Powers no longer sit round 1000
      (Gerald's Holy Blade is 1200,
      Ashka's Brimstone Comet 1960): the
      price list, next, retunes them.
    - Once the fight is over, the turn
      order's box is gone; the menu
      button stays (0.0.60's notes).
- **0.0.62, round 1000 again** (the
  second step [toward 0.1.0][way]).
  - As built (to review on the pull
    request):
    - A price list (`Price.swift`,
      `Ability.listPower`, with the
      rules' tests until the app uses a
      price): a plain
      free skill is 1000; a light turn
      × 0.8, a heavy one × 1.4; ranged
      × 0.9; a bonus action × 0.5; then
      +5 a point of stamina or charge,
      +10 a point of mana.
      `PriceTests` holds every skill
      of every unit to it. Off the
      list, on purpose: Tamsin's
      Quickblade (650, not 1000; an
      archer's weak knife).
    - Powers, by the list: Holy Blade
      1000, Judgement Thrust 1600, Hilt
      of Dawn 500, Hellclaw 1000,
      Brimstone Comet 1660, Bulwark
      Rush 800, Hydraulic Ram 1000, Arc
      Lance 1150, Sanctified Mace 1000,
      Pillar of Light 1400, Grace 750,
      Skyfall Arrow 900, Earthshaker
      1525, Boulder Toss 1150, Frost
      Bolt 900, Glacier Spear 1760, Ice
      Shard 450, Chill Touch 500,
      Shadowstep Cut 1000, Dagger Throw
      450, Tectonic Hammer 1000, Photon
      Cannon 1100.
    - A layer stays points, in terms of
      1000: units carry 2,260 to 7,100,
      most 3,600 to 5,200 (four or five
      plain hits). Changed against the
      simulator: Oswin's Tower Shield
      2800, Mail 2000, Body 1100 (from
      2250, 1650, 900); Tamsin's
      Leather and Body 2100 each (from
      1730, 1750); Kestrel-9's Plating
      1750 (from 1950); Ashka's Ember
      Hide 4900 (from 4200).
    - Tamsin's steady aim is 25% (from
      10%): her arrows are 900 by the
      list, down from 1120 (unmoved,
      1125, down from 1232).
    - The sample battle's log changed
      with the numbers; the party wins
      it now. The app's sample stages
      moved with it: the finishing blow
      is Oswin's, nine turns in; Oswin
      is exposed against Ashka and
      Maren; Maren heals Gerald against
      Ashka and Oswin; the commander's
      second turn comes after Gerald
      walks east.
  - Win rates, in percent
    (`simulate.sh`, plain choices, no
    commander), before in the open
    arena, then after, one on one / in
    pairs, and in threes in the open
    arena (threes run too long
    elsewhere):

    | Unit | Before | Open | Threes | Pillars | Fen | Ramparts |
    |---|---|---|---|---|---|---|
    | Gerald | 44 / 49 | 66 / 49 | 43 | 66 / 50 | 33 / 48 | 66 / 46 |
    | Ashka | 66 / 49 | 33 / 43 | 41 | 33 / 53 | 55 / 55 | 33 / 42 |
    | Oswin | 55 / 52 | 33 / 49 | 49 | 33 / 50 | 33 / 46 | 33 / 50 |
    | Kestrel-9 | 44 / 53 | 55 / 53 | 50 | 55 / 51 | 66 / 49 | 55 / 54 |
    | Maren | 33 / 54 | 33 / 58 | 55 | 33 / 56 | 55 / 49 | 33 / 58 |
    | Tamsin | 44 / 46 | 55 / 47 | 51 | 55 / 45 | 55 / 52 | 55 / 48 |
    | Gorrum | 44 / 43 | 44 / 46 | 48 | 44 / 47 | 44 / 42 | 44 / 47 |
    | Isolde | 55 / 46 | 55 / 45 | 45 | 55 / 43 | 44 / 48 | 55 / 44 |
    | Wren | 66 / 54 | 55 / 53 | 57 | 55 / 44 | 44 / 49 | 55 / 52 |
    | Axiom | 44 / 51 | 66 / 53 | 55 | 66 / 57 | 66 / 57 | 66 / 53 |

    All within 33-66 one on one and
    40-60 in teams.
- **0.0.64, statuses** (the third step
  [toward 0.1.0][way]; conditions
  first).
  - As built (to review on the pull
    request):
    - A hit that wears a layer of a unit
      still up leaves its skill's
      status, unless that layer's
      material stops it (no dice). A
      status lasts a count of the
      unit's own turns; landing again
      starts the count afresh, never
      stacks. All four are conditions;
      the kinds (enchantment, hex,
      stance, condition) come with the
      first status of another kind.
    - Shocked (Kestrel-9's Arc Lance):
      waits 25% longer, 2 turns; stopped
      by wood, stone and energy.
    - Burning (Ashka's Brimstone Comet):
      150 burn as each turn ends, 2
      turns; stopped by metal, stone,
      ember and energy.
    - Stunned (Gorrum's Earthshaker):
      the next turn 30 ticks later,
      once; it can't land again until
      the unit has had its turn (no
      locks); stopped by metal, wood,
      stone and energy.
    - Chilled (Isolde's Glacier Spear):
      half the movement, 2 turns;
      stopped by ember and energy.
    - The price list: a skill that
      leaves a status is 90% of its
      power before costs. Arc Lance
      1060, Brimstone Comet 1534,
      Earthshaker 1385, Glacier Spear
      1634.
    - Retuned with them: Gerald's Plate
      2700 (from 2860), Maren's Gambeson
      2600 (from 2340).
    - On screen: the log says when a
      status lands, is stopped, hurts
      and runs out; a strike's preview
      says "Burning for 2 turns" or
      "Plate stops Stunned"; a skill's
      Info says what its status does
      and what stops it; a unit's card
      lists its statuses with the turns
      left. A foe's layer not seen yet
      keeps it to itself: the preview
      says only "Lands a hit", the log
      "shrugs off Stunned". Not yet: a
      mark on the unit in the arena,
      and the tactical mind weighing a
      status.
    - A unit knocked out by burning
      ground isn't burned again by its
      Burning (Dot's review).
  - Win rates, in percent
    (`simulate.sh`, plain choices, no
    commander), one on one / in pairs,
    and in threes in the open arena:

    | Unit | Open | Threes | Pillars | Fen | Ramparts |
    |---|---|---|---|---|---|
    | Gerald | 66 / 45 | 41 | 66 / 45 | 11 / 42 | 66 / 42 |
    | Ashka | 44 / 45 | 45 | 44 / 56 | 66 / 60 | 44 / 45 |
    | Oswin | 33 / 48 | 48 | 33 / 47 | 33 / 41 | 33 / 48 |
    | Kestrel-9 | 55 / 54 | 50 | 55 / 54 | 77 / 52 | 55 / 55 |
    | Maren | 50 / 59 | 56 | 50 / 55 | 66 / 52 | 50 / 61 |
    | Tamsin | 33 / 46 | 49 | 33 / 44 | 44 / 46 | 33 / 48 |
    | Gorrum | 44 / 47 | 47 | 44 / 48 | 44 / 44 | 44 / 47 |
    | Isolde | 50 / 44 | 47 | 50 / 46 | 55 / 50 | 50 / 44 |
    | Wren | 66 / 53 | 58 | 66 / 43 | 44 / 49 | 66 / 52 |
    | Axiom | 55 / 54 | 55 | 55 / 57 | 55 / 59 | 55 / 54 |

    Out of range: in the fen, one on
    one, Gerald (11) and Kestrel-9
    (77), and Maren in pairs on the
    ramparts (61). Gerald's fights are
    close to the edge either way: with
    his Plate at 2780 he won 77 in the
    open and 22 in the fen. Left for
    the next tuning.
- **0.0.63, title and menu.** On the
  phone the prompt flew to the corner
  and back. The crest rocked, the sky
  looked terrestrial and there was no
  way back to the title.
- **0.0.65, arena in space.** Keep the
  prompt still as it pulses. Turn the
  crest clockwise. Return to Title
  reverses the mix on the same clock.
  A floating platform replaces the
  colosseum. Bring the opening impact
  back on the title every 30 seconds.
  Check the first frame and quick
  returns on the phone.
- **0.0.66, fixes from 0.0.64.**
  - Restore gives back a quarter of the
    outermost layer that isn't whole,
    a broken one too (it passed over
    broken layers, from 0.0.46; with
    all broken it mended the body,
    now the outermost).
  - The commander's turn, restyled: a
    crowned gold heading; the orders as
    two tiles side by side, each with
    an icon, the picked one lit, one
    that can't go to the ally picked
    dimmed; a wide button to give the
    order; "Pick an order, then an
    ally" until one is picked.
  - [Statuses in the artwork
    plan][cues]: what plays when one
    lands, is stopped, lasts, acts and
    ends.
- **0.0.67, areas** (the fourth step
  [toward 0.1.0][way]; a splash first).
  - As built (to review on the pull
    request):
    - A skill can have a splash: its
      target takes the hit whole, and
      each other unit of the target's
      side within the radius (edge to
      edge, so big units are caught
      more) takes a share, as a hit of
      its own: a ward soaks it, its
      layer can stop the status.
    - Never the actor's own side: units
      fight by themselves and would
      burn their friends. Friendly fire
      can come with a mind that plans
      round it.
    - No splash from a hit dodged or
      countered. No one steps in for a
      splash, and it gets nothing from
      facing.
    - On the units: Ashka's Brimstone
      Comet and Gorrum's Earthshaker,
      half the damage within 1 m. Their
      powers are unchanged; a splash
      has no price on the list yet.
    - On screen: the log says "The
      blast catches Gerald"; a preview
      lists each unit caught and what
      it loses; a skill's Info says
      "Also hits foes within 1 m of the
      target for 50%". Not yet: the
      area drawn in the arena, and the
      minds aiming for the most caught.
  - Win rates, in percent
    (`simulate.sh`, plain choices, no
    commander, the open arena), in
    pairs / in threes; one on one a
    splash changes nothing:

    | Unit | Pairs | Threes |
    |---|---|---|
    | Gerald | 43 | 40 |
    | Ashka | 47 | 50 |
    | Oswin | 44 | 45 |
    | Kestrel-9 | 54 | 48 |
    | Maren | 58 | 55 |
    | Tamsin | 47 | 49 |
    | Gorrum | 51 | 51 |
    | Isolde | 44 | 47 |
    | Wren | 52 | 56 |
    | Axiom | 54 | 54 |

    All within 40-60. Ashka went from
    45 / 45 to 47 / 50, Gorrum from
    47 / 47 to 51 / 51; Gerald, at 40
    in threes, is on the edge.
  - The sample battle: the comet at
    tick 289 on Oswin also catches
    Gerald beside him, breaking his
    Plate, which stops the Burning; the
    rest plays as before.
  - The menu's button keeps its height
    once the battle is over (0.0.66's
    notes).
- **0.0.68, moving others** (the fifth
  step [toward 0.1.0][way]; a knockback
  first).
  - As built (to review on the pull
    request):
    - A skill can have a push, in
      centimetres: a hit that wears a
      layer of a unit still up knocks
      it straight back from the
      attacker. Not through a ward,
      nor if immune, dodged or
      countered. Whoever takes the hit
      is pushed (a bodyguard too); a
      splash pushes no one.
    - By size: the small go half as
      far again, the large half as
      far, the huge not at all.
    - It stops before the first spot it
      doesn't fit: the arena's edge, a
      wall, someone else, raised ground
      it can't climb, or any ground
      higher than the spot before. It
      can be knocked down off a ledge,
      and not back up the next one. It
      goes 10 cm at a time, then what's
      left: 75 cm is 75, not 70.
      No damage from hitting something,
      or from the fall, yet.
    - What it's for: out of an ally's
      reach or a bodyguard's range, onto
      burning or rough ground, and the
      attacker must walk to follow.
    - On the units: Oswin's Bulwark
      Rush (1 m) and Kestrel-9's
      Hydraulic Ram (1.5 m). Powers
      unchanged; a push has no price on
      the list yet.
    - On screen: the log says "Ashka is
      pushed to (953, 284)"; a preview
      says "Pushed back 1 m"; a skill's
      Info says how far; the unit
      slides there in the arena. Not
      yet: the minds pushing on
      purpose.
  - Win rates, in percent
    (`simulate.sh`, plain choices, no
    commander, the open arena), one on
    one / in pairs:

    | Unit | One on one | Pairs |
    |---|---|---|
    | Gerald | 66 | 43 |
    | Ashka | 44 | 47 |
    | Oswin | 33 | 43 |
    | Kestrel-9 | 66 | 54 |
    | Maren | 50 | 58 |
    | Tamsin | 33 | 48 |
    | Gorrum | 44 | 50 |
    | Isolde | 50 | 44 |
    | Wren | 55 | 52 |
    | Axiom | 55 | 55 |

    All within 33-66 one on one and
    40-60 in pairs. Kestrel-9 went from
    55 to 66 one on one, Wren from 66
    to 55; four units sit on an edge.
  - The sample battle: Oswin's rushes
    push Ashka, then Kestrel-9, away
    each time, so he and Gerald walk
    after them; the party still wins,
    at tick 685 (it was 646).
- **0.0.70, pools that differ** (the
  sixth step [toward 0.1.0][way]; one
  pool that rests and one drain, on
  the units).
  - As built:
    - A pool can rest: `rest` more at
      the start of a turn if none of it
      was paid since the turn before
      began. Stamina does, 25 on top of
      its 25 a turn (Gerald, Oswin,
      Gorrum): a light turn brings 50.
      Mana and charge gain as before.
      Wren's stamina doesn't rest: 10
      more took Wren to 77% one on one.
    - A skill can drain: a hit that
      wears a layer of a unit still up
      takes up to so much from one of
      its pools (not through a ward,
      nor if immune). What a foe takes
      isn't spent, so the pool still
      rests. Isolde's Glacier Spear
      drains up to 25 stamina. No price
      on the list yet.
    - On screen: the log says "Gerald
      loses 25 stamina"; a skill's Info
      and its preview say "Drains up to
      25 stamina" (the most, not what a
      foe holds). Not yet: a pool's
      refill and rest said on a unit's
      card; the minds resting or
      draining on purpose; ammo (a pool
      with no refill works in the
      rules, on no unit); locks.
  - Win rates, in percent
    (`simulate.sh`, plain choices, no
    commander, the open arena), one on
    one / in pairs: the same as 0.0.68
    for every unit but Isolde in pairs
    (45, from 44). The plain mind
    spends whenever it can, so stamina
    rests only once it runs dry.
  - The sample battle's log is
    unchanged.
  - The menu stays put (from 0.0.68's
    notes): it opens just under its
    button, over whatever is below,
    and no longer under the whole top
    row, where it moved as the box of
    whose turn it is grew and shrank.
- **0.0.71, ground that reacts** (the
  seventh step [toward 0.1.0][way]; one
  kind meeting one ground, in the fen).
  - As built:
    - A patch of ground can list what
      it turns into (`Ground.changes`):
      the kind of hit that starts it,
      its name and footing meanwhile,
      how long, and its name after. Any
      patch can react to any kind: an
      open list.
    - A hit of that kind landing on a
      unit standing on the patch
      changes it, the splash and a
      burning status's tick too, even
      through a ward. When its time is
      up by the next turn (checked as
      each turn ends, so whoever is up
      sees the ground as it is on their
      turn) it turns to plain ground
      that changes no more.
    - Only ground at ground level
      changes, and only into ground at
      ground level: never a platform or
      a tower (Dot's review: the arena
      works out what they block once).
    - A new footing, plain: ground that
      does nothing until it changes.
    - In the fen: Reeds either side of
      the bog (1.5 by 3 m each). A burn
      sets a patch alight: Burning
      reeds, 300 to whoever ends a turn
      there (the vents are 600), for
      three rounds, then Ash.
    - On screen: the log says "Ground:
      Reeds → Burning reeds"; the
      battle's info and a tap say what
      a burn does to them; reeds and
      ash draw green, burning reeds
      orange as the vents do. Not yet:
      a preview saying a hit would
      light them; the minds lighting
      them on purpose (they do keep off
      burning ground); ash drawn apart
      from reeds.
  - Win rates in the fen, in percent
    (`simulate.sh`, plain choices, no
    commander), one on one / in pairs,
    before → after where it moved:

    | Unit | One on one | Pairs |
    |---|---|---|
    | Gerald | 11 | 42 |
    | Ashka | 66 | 61 → 63 |
    | Oswin | 33 | 40 |
    | Kestrel-9 | 77 | 51 → 50 |
    | Maren | 66 | 51 → 50 |
    | Tamsin | 44 | 48 |
    | Gorrum | 44 | 45 |
    | Isolde | 55 | 50 → 51 |
    | Wren | 44 | 48 |
    | Axiom | 55 | 59 → 60 |

    The fen was out of range before
    (Gerald, Kestrel-9, Ashka in
    pairs) and still is: the reeds
    barely move it. The other arenas
    have no reacting ground, so their
    rates are unchanged.
  - The sample battle's log is
    unchanged (the open arena).
- **0.0.72, skills with no target**
  (the first of three gaps named after
  0.0.71; see [the way there][way]).
  - As built:
    - An ability says how it's aimed
      (`Aim`): at a unit or wall, as
      all were, or around: it lands on
      every foe up within its reach of
      the unit using it, in sight.
    - Its action names the unit
      itself, so a turn, a forecast and
      the Use button work as they did.
      It can't be used on a foe or a
      wall, and with no foe in reach
      it's out of reach.
    - Each foe caught takes it whole,
      as a hit of its own: a dodge, the
      angle off its front, the push and
      the drain all apply. A cast one
      can be countered, once. No
      bodyguard steps in front of it,
      and it has no splash.
    - Its forecast's strike, on the
      unit itself, shows nothing: what
      the rest of the turn does to the
      unit (ending on burning ground)
      isn't the skill's doing, so no
      mind or preview counts it (Dot's
      review).
    - Axiom gets one: Seismic Slam, a
      crush on every foe within 1.5 m
      for 50 charge, pushing each back
      1 m. On the price list a skill
      aimed around is 60% of the
      power, so it's 850.
    - The minds: both walk in to catch
      the nearest foe and use it when
      it wears away more in all than
      their other skills. The tactical
      mind now counts what a hit's area
      does too (a splash's as well),
      and every knockout.
    - On screen: picking it plans it at
      once (walking into reach of the
      nearest foe, as aiming does); the
      Use button says "Use Seismic
      Slam"; the preview lists each foe
      caught and what it loses; those
      foes get the in-reach ring and
      their bars show the loss; picking
      another unit keeps the plan; its
      Info says "No target: hits every
      foe in its reach". The reach
      circle already drawn round the
      planned spot is its area. Not
      yet: an animation (Codex), and
      Back away does nothing for it.
  - Win rates in the open arena, one
    on one and in pairs (`simulate.sh`,
    plain choices, no commander): the
    same as before but Tamsin in pairs,
    48 → 49. Axiom stays 55 and 55: two
    foes are seldom within 1.5 m of it
    in a fight of two. Threes and the
    other arenas not run.
  - The sample battle's log is
    unchanged (no Axiom in it).
- **0.0.74, statuses that help** (the
  second of the three gaps; see [the
  way there][way]).
  - As built:
    - A status has a kind. A condition
      is left by a hit, as all four
      were. An enchantment is given to
      an ally or oneself; different
      ones stack. A stance is only for
      the unit itself, one at a time: a
      new one ends the last.
    - An ability can give a status
      (`grants`) in place of a hit: it
      picks one of its side, in reach
      and in sight, who hasn't it
      already (no topping up while it
      lasts). Nothing stops it; a cast
      one can be countered.
    - It lasts the unit's own turns, as
      conditions do, so one taken on
      the unit's own turn counts that
      turn: Focused covers the rest of
      this turn and the next.
    - A forecast's strike on the unit
      itself (a status or heal it gives
      itself, or the placeholder of a
      skill aimed around) is what the
      skill did as it was used, not
      what the rest of the turn does
      to the unit, so a preview on
      burning ground says the skill
      alone (Dot's review). Nothing
      yet says what ending the turn
      there would do.
    - Two new effects: might (its hits
      do more) and shelter (it takes
      less of every hit, burn and
      scorch).
    - Tamsin's Hunter's Focus: a
      stance, Focused, hits a quarter
      harder for 2 turns; a bonus
      action for 40 stamina, of a new
      pool of 80 that gains 10 a turn.
    - Axiom's Nano Shroud: an
      enchantment, Shrouded, takes a
      quarter less for 2 turns, on an
      ally within 3 m or itself; a
      bonus action for 40 charge.
    - A new kind, boon, for skills that
      only give a status (it's for
      allies, as mend is), and a new
      discipline, machines.
    - The plain mind gives a status, as
      a bonus action after its main
      one, to the most worn of its
      side it can. The tactical mind
      does the same.
    - On screen: a skill's Info says
      "Gives Focused for 2 turns: hits
      25% harder" and who it's for; the
      preview says "Focused for 2
      turns", or why not ("Already
      Focused", "Only for itself"); a
      unit's row lists it with the
      turns left, as it does
      conditions. Not yet: a mark on
      the unit in the arena (Codex's
      cues, `ARTWORK.md`).
  - Win rates in the open arena, in
    percent (`simulate.sh`, plain
    choices, no commander), before →
    after where it moved:

    | Unit | One on one | Pairs |
    |---|---|---|
    | Gerald | 66 → 55 | 43 → 42 |
    | Ashka | 44 | 47 |
    | Oswin | 33 | 43 → 40 |
    | Kestrel-9 | 66 | 54 |
    | Maren | 50 | 58 → 56 |
    | Tamsin | 33 → 55 | 49 → 57 |
    | Gorrum | 44 → 33 | 50 → 48 |
    | Isolde | 50 | 45 → 47 |
    | Wren | 55 | 52 → 51 |
    | Axiom | 55 | 55 → 52 |

    All in range (33-66 and 40-60).
    Tamsin, the weakest one on one, now
    beats Gerald and Gorrum. Axiom's
    shroud costs it cannon shots, so
    it's no stronger; at 25 charge it
    kept the shroud up always and won
    88% one on one, so it stays at 40.
    Threes and the other arenas not
    run. With Gerald's three attacks
    (0.0.73) merged in, the after
    numbers are the same.
  - The sample battle's log is
    unchanged (neither unit is in it).
- **0.0.76, minds that plan** (the
  third of the three gaps; see [the
  way there][way]). 0.0.75 is Codex's
  portraits (#123).
  - As built:
    - The tactical mind (the foes', and
      auto battle's) chose by knockouts,
      then by layer points worn off or
      mended. It now adds, to those
      points, what else the turn is
      worth (`Worth.swift`):
      - a status left on a foe: a burn
        its power for each turn it
        lasts (Burning, 300); a tax 4
        a percent a turn (Shocked,
        200); a hobble 1 a percent a
        turn (Chilled, 100); a stun 5
        a tick (Stunned, 150). One a
        layer stops counts nothing;
      - a drain: 5 a point of what the
        foe holds in that pool, so
        nothing from an empty one
        (Dot's review);
      - burning ground: its power, for
        a foe the turn puts on it (a
        push onto the vents, reeds
        lit under it), against for an
        ally, and against for the
        mover wherever it ends its
        turn. A turn that knocks the
        mover out (fire, or a counter)
        counts as a knockout less
        (Dot's review).
    - A turn can open with bonus
      actions before its main one
      (`Turn.opens`). The tactical
      mind tries each turn with and
      without a stance that makes it
      hit harder taken first, so
      Tamsin takes Hunter's Focus,
      then shoots a quarter harder,
      where it used to shoot, then
      focus. If the stance leaves too
      little to pay for the shot, it
      shoots.
    - The plain mind is unchanged, as
      the one to measure against.
    - The weights are first guesses,
      to tune in the balance pass.
    - Not yet: it doesn't look for a
      spot to push from, weigh a
      shelter given before a foe's
      turn, or walk round burning
      ground on the way.
  - The tactical mind as the party
    against the plain mind, both ways
    round, in percent of battles won
    (`simulate.sh`, no commander),
    before → after:

    | Arena | One on one | Pairs |
    |---|---|---|
    | Open | 50 → 50 | 49 → 51 |
    | Fen | 50 → 50 | 51 → 53 |

    Tamsin gains most: 55 → 61 one on
    one and 57 → 60 in pairs in the
    open arena, 66 → 72 and 58 → 63 in
    the fen. The others move by 2 or
    less in pairs. Before this, the
    tactical mind was no better than
    the plain one in the open arena.
    Threes and the other arenas not
    run.
  - The plain mind's code isn't
    touched, and the sample battle's
    log is unchanged.
  them on the unit's own screen. Explain
  triggers, ongoing effects and duration
  where relevant. Distinguish always-on
  modifiers from triggered responses.
- **Later, more skills.** Add
  skills in small batches. For each one,
  record the intended animation, shared
  cue or fallback and the outcomes to
  test in the [unit brief][brief].
  Keep rules and presentation separate.
- **Later, long lists** (pushed back,
  owner's call, from 0.0.57: with auto
  battle the default, the list shows
  less). Group skills by kind and put
  affordable choices first within each
  group. Keep unavailable skills
  inspectable. Preserve selection when
  affordability changes.

[phone]: ARTWORK.md#phone-checks-for-0053
[cues]: ARTWORK.md#statuses
[brief]: ARTWORK.md#copy-into-each-unit-brief

## Next: movement

Free movement, as in `brainstorm-2.md`
(Movement), in pull requests:

- **A, rules** (done, #15).
  Whole-number positions,
  each unit a circle (a size radius) with a
  Move stat, and each ability a reach
  (melee, edge to edge) or a range. A turn
  is moving up to Move and one action,
  either order, movement split around it.
  The stand-in AI walks toward its target.
  An open arena (no obstacles yet). The
  forecast covers moves, and its turn order
  replaces tick talk.
  - With it, the sample battle is half as
    long (720 ticks, not 1404): Ashka and
    Kestrel-9 shoot from range while
    Gerald and Oswin spend turns walking.
- **B, the screen** (done, #16, 0.0.4):
  a top-down arena of placeholder circles;
  where the unit on turn can reach;
  picking a spot, then a foe in reach with
  its preview; the turn order as a row,
  showing where the unit lands.
- **B2, turns in steps** (done, #17,
  0.0.5): the
  rules take a turn a step at a time:
  move (any number of legs, up to Move
  in all), one action, end. The screen
  splits moving, actions and skills;
  hold and drag a ghost, nudge it with a
  directional pad, commit the walk. A
  skill only targets foes in reach.
- **B2b, layers** (done, #18, 0.0.6):
  layers,
  damage kinds, materials and expertise
  in the rules, the sample units remade
  and balanced, layer bars and previews
  on screen.
- **B2c, pools** (done, #19, 0.0.7):
  pools,
  bonus actions, named measures and
  height in the rules; on screen, pool
  bars, measures, the picked skill's
  reach as a ring, and the ghost
  snapping to the edge of the range.
- **B3, the danger zone** (done, #20,
  0.0.8): the
  rules record what each side has seen
  of the other (furthest move, abilities
  used); the screen shades the danger
  zone from that, behind a toggle.
- **B3b, zones and percentages**
  (done, #22, 0.0.9): per-foe and
  party zones by kind, percentages for
  foes, the battle info sheet.
- **Usability fixes** (done, #25,
  0.0.11): from 0.0.10, a steady arrow
  pad, the turn order for any turn, the
  party first, knocked-out units
  collapsed, a bigger arena.
- **Steps, moving and timing** (done,
  #26, 0.0.12; one PR, owner's call):
  foe turns played step by step,
  passives at a turn's start their own
  steps; the wait scaled by movement
  used; nudges that slide, with curved
  arrows.
- **Aiming and moving** (done, #27,
  0.0.13): from 0.0.12, taps by mode,
  aiming a skill at a foe out of reach
  (B4's first item), a walk to a unit,
  circling arrows, turn starts in
  words.
- **Circling and steps, fixed** (done,
  #28, 0.0.14): from 0.0.13, the circling
  arrows in fixed corners, a hold that
  lets go, no empty foe steps, a wedged
  plan stopping short.
- **Orbit arrows and the commander**
  (done, #30, 0.0.15): from 0.0.14, a
  static pad and orbit arrows on the
  arena; the commander's turn, restore
  and ward.
- **Units**, in parts:
  - **Healing and the cleric**
    (done, #24, 0.0.10): heals in the
    rules, Maren (mace, Smite, a bonus
    heal), heal zones and previews, the
    picker.
  - **The archer, golem and ice mage**
    (done, #28, 0.0.14, bundled with
    the circling and steps fixes), with
    the freeze kind.
  - **The rogue** (done, #31, 0.0.16,
    with Reactions): Wren and her dodge;
    her jump (a new kind of move) comes
    later.
- **The commander** (done, #30,
  0.0.15): its turn and actions.
- **Reactions** (done, #31, 0.0.16):
  automatic and asked, the one-a-round
  limit, the dodge and the counterspell;
  bundled with a circling pad in place
  of the orbit arrows and skills planned
  like moves (owner's call).
- **B4, usability** (done, #32,
  0.0.17): turns that end by
  themselves, and a settings screen with
  them, playing foes' turns through, and
  counterspells. Planning the approach
  to a far foe came with "Aiming and
  moving".
- **AI, basic and tactical** (done,
  #35, 0.0.19): the AI
  levels' interface, and the tactical
  level.
- **C.** Fields, in parts:
  - **C1, the oval** (done, #38,
    0.0.22): the arena the shape of a
    running track, deploying clear of
    the curves.
  - **C2, walls and paths** (done, #40,
    0.0.24): walls that block movement,
    and walks round them and units on
    the hidden fine grid.
  - **C3, sight** (done, #41, 0.0.25):
    walls block skills.
  - **C4, breaking walls** (done, #42,
    0.0.26): a material and points,
    like a layer, skills aimed at them.
  - **C5, ground truths** (done, #43,
    0.0.27): the move area as walks
    reach it, balance among the pillars
    too (its own CI job), Axiom and
    steady aim.
  - **C6, terrain** (done, #44, 0.0.28):
    the bog and the vents, the fen;
    with the 0.0.26 fixes (plans round
    pillars, the commander's log).
  - **C7, height** (done, #45, 0.0.29):
    platforms, the ramparts, a random
    arena at Home; with the 0.0.28
    fix (Undo drops the foe).
  - **Taps** (done, #46, 0.0.30, from
    0.0.29): the Move tab as the move's
    toggle, portraits pick units, a tap
    shows what's there, plans carried
    on past the grid.
  - **The commander and walls** (done,
    #47, 0.0.31): the commander's actions
    picked then aimed; restore on the
    most worn layer; walls' own
    matchups; Balance only on rules
    changes, in shards.
  - **C8, towers** (0.0.32): two lookout
    towers, one by each long side. A
    walker can climb from the left or
    right for a metre of movement on top
    of the walk. Going down costs only
    the walk. The other faces stop
    movement and leave sight clear.
    Large units walk around the towers.
    Home can deal this field; tapping
    the roof explains the ladders.
    With basic minds, all 51,240 battles
    finished. Unit win rates were 33-66%
    in duels, 42-56% in pairs and 45-56%
    in trios.
  - Waiting for D (from 0.0.32): biomes
    (pan and the camera move to D1c);
    then
    fields generated from a seed. Traps
    join here: an event on the way
    stops and commits a walk. Then the
    planner and omniscient AI.

## After that

Battle ideas from the brainstorms not
planned yet, roughly in order and
reordered by how each build feels:

- **Status effects** (`brainstorm-2.md`):
  kinds (boons, curses, stances,
  conditions), fixed durations, blocked
  by a matching layer (a ward stops a
  freeze), taxes not skips (a stun
  delays). The ice mage's freeze first.
- **Time magic and charged abilities**:
  haste, slow, delay, quicken; a
  charged spell sits in the turn order
  with its area drawn on the arena.
- **Ranges from unknown stats**
  (knowledge): previews as ranges for a
  foe not fully seen, narrowing as it
  shows more; `brainstorm.md` adds
  scanning, at a cost.
- **Traits**: always-visible passives
  (Small, Brave, immune to fire); an
  unrevealed one shows as "?".
- **Bodyguard range** (done, #36,
  0.0.20): guarding only allies within
  100 cm.
- **Shove, knockback, knockdown,
  grapple**: decided by size and
  strength, with where someone lands
  previewed.
- **Protections**: last stand, a
  phoenix's rebirth egg, a hit cap
  aura, repair over time.
- **Scout and deploy**: see the field
  and foes, then place the party in its
  starting zone.
- **Weather, arena traits and
  surfaces**: fire burns grass and melts
  ice, frost freezes water to floor,
  shock spreads through water; hazards
  on a schedule shown in advance.
- **Landscape** (from 0.0.41, owner's
  idea): turning the phone over shows
  the arena wider, the panels down the
  sides. Every battle screen would be
  laid out twice, and snapshot in both.
- **Large-text battle layout** (done,
  #66, 0.0.33): the battle screen was
  clipped on both sides at large text
  sizes, End turn too (Codex's review).
  The scaled turn-order portraits made
  the shared header wider than the
  screen; they now scroll sideways.
  Then, owner's call: no more time on
  large text sizes, and no large-text
  snapshots, while the battle is
  placeholder shapes (sprites will
  replace them), to iterate faster.
- **Minimum range**: some ranged attacks
  need a minimum distance as well as a
  maximum. Tamsin can't use her longbow
  at point-blank range. She has to step
  back or choose another action.
- **How a shot travels** (from 0.0.24,
  owner's call): each ranged skill says
  what it needs to reach. A straight
  line (a laser beam, a crossbow bolt:
  the sight of C3), a clear arc over
  low walls (a longbow, a lobbed spell;
  blocked by a roof or a tall wall), or
  nothing at all (a homing missile,
  round any barrier). Height and towers
  (C) decide what an arc clears.
- **Stealth and invisibility** (from
  0.0.24, owner's call), building on
  sight (C3) and what each side has
  seen (B3):
  - Stealth: a stance (a rogue's, like
    Wren's) that hides a unit. Foes
    can't target it, and their AI
    doesn't know where it stands, until
    it attacks, ends beside a foe, or is
    spotted.
  - Invisibility: stronger. Foes can't
    see it at all, only guess where it
    might be, until it acts or
    something reveals it (a detect
    spell, a scan).
- **Cooldowns** (from 0.0.10): skills
  unusable for some turns after use.
- **Area of effect** (from 0.0.10): a
  fireball hurting those near its
  target, by a formula that does less
  the further away; previewed for each
  unit it would hit.
- **Unit info and conditions** (from
  0.0.10): a screen per unit for its
  passives, equipment and conditions.
- **The fallen: reviving and corpses**
  (from 0.0.10 and 0.0.25, owner's
  call): skills (a cleric's revive, a
  necromancer's raise, a ghoul's feast)
  and commander actions aimed at
  knocked-out units: back on their feet
  with some layers, raised to fight for
  the other side, consumed for power,
  or left as cover. The rules keep a
  knocked-out unit on the field, at its
  spot, its layers at 0, never removed,
  so all of these stay open.
- **Walls restored and raised** (from
  0.0.25, owner's call): repairing a
  wall (or a broken one back up), and
  raising new ones mid-fight, conjured
  (an earth mage's wall, an ice wall)
  or generated (a field that changes on
  a schedule). Walls stay in the
  arena's list once broken, at 0, and
  new ones join its end, so each keeps
  its target id.
- **Ground conjured** (from 0.0.29,
  owner's call): patches laid mid-fight
  as walls are (a trail of flowery
  grass behind a unit, ice from a
  frost spell), some for a number of
  turns. Needs the arena's ground to
  change during a battle (it's fixed
  as it starts), a healing footing
  (whoever ends a turn on it mends,
  as vents burn), and patches that
  overlap (the newest on top).
- **Pickups**: items on the field with a
  number of uses; one-time charms
  (asked for again in 0.0.10).
- **A faster route search for the AI**
  (from Balance's slowness, 0.0.29):
  round a wall, the AI tries spots every
  5 cm along its way and runs a fresh
  grid search for each, which is why
  battles among walls play several times
  slower than in the open. One search
  reused for all of them would speed up
  every battle (and Balance) without
  changing a choice; check the balance
  numbers stay the same.
- **A picker for long ability lists**:
  grouped by kind, what's affordable
  first.
- **More commander powers** from the
  fork's gimmicks: Titan, Finisher, a
  transformation, a change of kind.

[open-0-1]: #questions-still-open
