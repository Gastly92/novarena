# Brainstorm 3: Beyond the battle

Ideas that came up while iterating on the
battle (`ITERATION.md`) but reach past it:
game modes, money, saving and sharing.
They build on `brainstorm-2.md`, which is
left as written. Ideas about the battle
itself go in `ITERATION.md` instead.
Nothing here is final, and every name is a
placeholder.

---

## How the docs grow

- **Each part of the game gets its own
  iteration doc** when work on it starts
  (the battle's is `ITERATION.md`; a
  facility or the party might be next).
- **Once the moving parts are playable**, a
  roadmap doc takes the game from there to
  1.0.0, the first App Store release.
- Until then, the brainstorms hold the
  ideas, and iteration docs hold what was
  tried and decided.

## Facilities

Like the Battle Frontier in the
`pokeemerald-expansion` fork: several places
to play, each with its own rules, all
paying out currency for victories. Names
are to be decided.

1. **Draft.** Units offered at random,
   swapped in from beaten teams (the
   Battle Factory).
   The first facility to build, once the
   battle is at a good point.
2. **Constructed.** You choose which units to
   bring. Foes always have a commander
   ("commander" is a placeholder name too).
3. **Auto.** You pick your units, with no
   commander, and they battle by themselves.
   You watch. It needs the AI levels to
   play your side.
4. **Dungeon.** A never-ending dive against
   overall weaker units, such as skeletons
   and goblins, with boss battles and loot of
   some kind.
5. **Games.** Not a death match, but a match
   with a goal:
   - **Capture the flag**: carry the foes'
     flag back to your side. Carrying it
     might cost movement or bonuses, and a
     carrier knocked out drops it.
   - **A soccer-like game**: a ball units
     move with hits (a crush hit knocks it
     further than a slash); score in the
     foes' goal; most goals after a set
     number of rounds wins.
   - **Escort**: walk your commander, now
     a fragile unit on the field, to the
     other side of the novarena unharmed.
     Bodyguards, wards and reactions matter
     most here.

   The rules need a battle's win condition
   to be part of its setup (not always
   "last side standing"), objects on the
   field (a flag, a ball, goal zones), and
   maybe a round limit with a score. All of
   it stays deterministic.

`brainstorm-2.md` has more (a party
gauntlet, a boss rush, trials, survival).

### The arena as a playground (0.0.55)

The owner's thoughts after 0.0.55, not
decided:

- The party nearly always beats the
  computer, thanks to the commander, and
  layered damage is maybe a quarter
  done. The one-team-against-another
  arena may be a testing playground
  for now, and a mode later, once
  drafting (the Draft facility) exists.
- The main game might set the party's
  named units against swarms of weaker
  foes, closer to the Dungeon above:
  a handful of heroes holding off many.
  Swarms would ask for cheap foe turns
  (grouped, or played fast), area
  skills mattering more, and a screen
  that copes with many units.

### Programming units (gambits)

Auto battle comes first, as a setting
(the AI plays the party; it already can,
`SIMULATE_PARTY_MIND`). Later, players
could "program" their units: an ordered
list of rules per unit, each a condition
and a skill ("an ally under half its
outer layer: heal it"; "a foe's back in
reach: backstab it"; else "attack the
nearest"), the first that holds is
played. It fits the Auto facility, and
could be something to unlock or tune
between runs. It stays deterministic:
the same rules, the same battle.
Auto battle is now the default (owner's
call after 0.0.55, in `ITERATION.md`),
so gambits are how players would shape
a battle without playing every turn by
hand.

## Runs and bosses

- **Every 10th battle is a boss battle**: the
  foes bring a commander of their own, with
  its own place in the turn order and its
  own commander actions (the commander
  itself is in `ITERATION.md`).
- Each facility keeps its own streak and
  record.

## Unit tiers

From the `pokeemerald-expansion` fork, a
tier for every unit (names are
placeholders):

- **Regular**: most units.
- **Pseudo**: a step above, rarer.
- **Legendary**: bosses' units.
- **Mythical**: the rarest of all.

Where they show up:

- **Draft**: a starting team is regular
  units, perhaps with one pseudo pick.
- **Boss battles** may bring a legendary
  unit.
- **The hardest fights** (the Frontier
  Brain's equivalent, a facility's head
  at set points in a streak) may add a
  mythical one.

Balance: units are balanced against
their own tier, so each should win about
half its battles against units of that
tier (`BalanceTests` per tier). A higher
tier is stronger than the one below.
Open:

- How much stronger each tier is.
- How a fight against a legendary or
  mythical stays winnable: the player's
  commander, a numbers edge, or
  something else.
- What a tier is made of: more layers,
  more abilities, rare mechanics.

## Currency

- **Earned by winning**, in every facility.
- **What it buys is open**: recruits,
  upgrades or items, cosmetics.
  `brainstorm-2.md` has the options.

## The commander's items (0.0.76's notes)

An idea for flavor (owner): the
commander doesn't cast, it uses items.

- **Orders are items.** Restore is a
  heal thrown into the arena. Ward is a
  capsule that throws a bubble up
  round a unit. More items follow.
- **The commander's turn** is looking
  through a suitcase: its inventory,
  and what each could do now.
- **Currency buys them**: fights in the
  Novarena earn it (see Currency).
- Open: whether an item is used up,
  how many fit in the case, and what
  the foes' master carries.

## Saving

The first time the game needs saved data:
runs, streaks, currency and the party must
survive closing the app. Per `CLAUDE.md`,
it starts from the template's SwiftData
with a frozen, versioned schema and
migration tests, so saved data is never
lost.

## Novarenas, shared

The fields themselves (biomes, obstacles,
the oval, the seed that generates them) are
part of the battle, in `ITERATION.md`.
Beyond it:

- **"Novarenas"** as the name for the
  fields.
- **A field is a seed**, a number, so it can
  be shared: a field of the day for
  everyone, or replaying a field you liked.
- **A replay is a seed plus the commands**
  (`brainstorm.md`'s replays): tiny, and
  exact, since nothing in a battle is left
  to chance.
