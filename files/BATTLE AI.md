# Battle AI

How opposing trainers decide what to do each turn: which move to use, when to switch, which Pokémon to send in.

- **Trainers** (including Battle Tower and Grand Gauntlet opponents) use everything below. Every trainer class has the same AI.
- **Wild Pokémon** pick a random usable move. They skip moves that can't affect you as long as they have another move that can (see [Moves that can't hit you](#moves-that-cant-hit-you)).
- **Link battles** use no AI.

## What the AI knows
- It can see the moves, held items and abilities of your Pokémon that's out and of every Pokémon you've sent out this battle. Of the rest of your team it only knows how many are left and how healthy they are (what your party's balls show).
- It does **not** see what you pick this turn. It decides both its move and whether to switch before your menu opens, against the Pokémon you have out at the start of the turn, so it can't react to a move you pick or a switch you make that turn. It only knows the last move you used.
- It keeps count of how many times you switch out from the battle menu this battle.
- You can view the opponent's moves and items in the 'Info' tab during trainer battles.
- Before deciding, it works out:
  - how much damage its moves do to you, and yours to it, with the game's real damage formula. So every ability that changes damage counts automatically: Huge Power, Technician, Iron Fist, Strong Jaw, Sharpness, Sheer Force, Guts, Sand Force, Solar Power, Multiscale, Thick Fat, Tinted Lens, Solid Rock, Fur Coat, Unaware, Type Sync, weather, and so on
  - how many hits it needs to knock you out, and how many you need to knock it out
  - who is faster (counting paralysis, Trick Room, Choice Scarf, Stall, and weather speed abilities like Swift Swim, which double Speed in their weather)
  - which moves have no effect because of type matchups or abilities like Levitate
  - Hidden Power's real type, for its own Pokémon and yours (also for the Pokémon it plays out switching in)
  - each of its moves' chance to hit you, as the real accuracy check works it out: accuracy and evasion stages, Keen Eye, Unaware, No Guard, Wide Lens, Zoom Lens, BrightPowder, weather (Thunder, Hurricane, Blizzard), X Accuracy and the never-miss abilities. Working it out is silent: Keen Eye's popup and the lens and BrightPowder animations only show when a real move's hit or miss came down to them
  - how a one-on-one between its Pokémon and yours would play out (see [The 1-on-1 check](#the-1-on-1-check))
- **Neutralizing Gas** is always taken into account: while a Neutralizing Gas Pokémon is out, the AI treats the other Pokémon's ability as switched off, for its own Pokémon and for yours. When it weighs bringing in its own Neutralizing Gas Pokémon, it plays the fight out with your ability switched off.
- <a id="ultimate"></a>**Ultimate** (Mewtwo only) is always taken into account, from the start of the battle, for its own Mewtwo and for yours:
  - **Suppression:** Ultimate switches off the other Pokémon's ability like Neutralizing Gas does, and it also beats Neutralizing Gas and Mold Breaker. Two Ultimate Pokémon cancel each other's suppression out, but each keeps its own immunities.
  - **What fails against it:** any status or confusion, flinching, infatuation, Swagger (with no Attack raise), stat drops, Roar and Whirlwind, Counter and Mirror Coat, a Ghost type's Curse, Leech Seed, Disable, Encore, Taunt, Mean Look and Spider Web, Spite, Pain Split, Transform, Trick, Destiny Bond, Seismic Toss and Super Fang (and any fixed damage), and Explosion and Self-Destruct (the user doesn't faint). The opponent's Perish Song and Haze don't touch it.
  - **What still works:** damaging moves still hit, but their side effects never land (no status, flinch, stat drop or trapping). Knock Off and Thief / Bug Bite can't take its item (and Knock Off gets no damage boost). Entry hazards and sandstorm don't hurt it. It takes no recoil from recoil moves (Struggle's still hurts), no Life Orb cost, and its own Toxic Orb or Flame Orb doesn't status it; its own Rest works.
  - **Against your Mewtwo:** the AI never uses a move Ultimate blocks while another move would work (see [Moves that can't hit you](#moves-that-cant-hit-you)). Wild Pokémon skip them the same way. Its attacks' side effects get no tie-break value, its fixed-damage moves count as 0 damage, and it doesn't count trap, poison or sandstorm chip on your Mewtwo. Haze is only used to clear its own lowered stats, and it never uses Perish Song or Destiny Bond against it. Your Mewtwo isn't counted as a hazard victim, so hazards are worth less against a team with it.
  - **With its own Mewtwo:** it knows your status moves, Roar, Whirlwind, Haze, fixed damage, Leech Seed, Explosion, trapping, Perish Song and Destiny Bond can't touch it. So it sets up freely, stays in longer, and picks Mewtwo as a safe switch-in against them (the 1-on-1 plays out your status moves as failing). It ignores hazards and sandstorm coming in, and it attacks into Counter, Mirror Coat and Destiny Bond.

## A turn, step by step
1. **Pick a move.** Every move is scored (see below), then the most promising moves are played out to see which one actually wins (see [8. Playing out each move](#8-playing-out-each-move)). The AI also decides here whether it *should* switch out because something has gone wrong (see [Smart switching](#smart-switching)).
2. **Decide whether to switch** (still before your menu opens; the switch itself happens at the start of the turn).
   - If step 1 found a move that **wins** the fight, it stays in and uses it, unless it expects you to switch to a Pokémon that walls it (see "Switching ahead of you" in [The 1-on-1 check](#the-1-on-1-check)).
   - If step 1 asked for a switch, it switches (unless it's trapped, set up or alone, see [When it won't switch](#when-it-wont-switch)).
   - Otherwise it plays out the 1-on-1 and switches if it's losing and another Pokémon would do better (see [The 1-on-1 check](#the-1-on-1-check)).
   - A Pokémon that knows **Teleport** uses it instead of a plain switch most of the time, since Teleport always goes last (see [Teleport](#teleport)).
3. **Attack** with the chosen move if it didn't switch.

## How the AI picks a move
Every move starts at the same score. Each part of the AI below then makes moves more or less likely, and the AI uses the move it likes best. When several moves tie, it picks one of them at random. Moves that are out of PP or disabled are never picked while another move can be used.

The parts run in this order:

### 1. Basics: don't waste the turn
A move is strongly avoided when:
- it would fail or do nothing right now, for example:
  - Dream Eater on an awake target
  - healing at full HP
  - Rest for a Leaf Guard Pokémon in the sun
  - a screen, Mist, Safeguard, Substitute, Leech Seed, Spikes, weather or Perish Song that is already up
  - Encore, Disable, Mean Look, Attract or Foresight when they're already in effect or can't work
  - Sleep Talk while awake, or Snore unless it sleeps through this turn
  - Fake Out after its Pokémon's first turn out
  - Aqua Ring when it's already up
  - Teleport, unless it's the Teleport switch (see [Teleport](#teleport))
- it's a status move (no damage) and it's Taunted or holding an Assault Vest
- it only inflicts a status and you:
  - already have a status
  - have Serenity
  - have Hydration and it's raining
  - have Leaf Guard and it's sunny (unless its Pokémon has Mold Breaker)
- it's a status move and you have **Magic Bounce**: it would just bounce back
- it's a move **Ultimate** blocks and you have it (see [Ultimate](#ultimate))
- it's a powder move and you have Overcoat
- it lowers one of your stats and you have Contrary (it would raise it instead)
- it only raises its own stats and its Pokémon has **Contrary** (they would go down instead)
- you're behind a Substitute and the move only inflicts a status or lowers stats (sleep, poison, paralysis, burn, confusion, Leech Seed, stat drops, Transform, Swagger)
- your ability makes you immune to it (Levitate, Waterproof, Flame Ward, Grounded, Immunity, Oblivious)

If it's Encored, it sticks with the move it's locked into.

**Knock-out bonus:** a move that would knock you out (strongest roll) gets a bonus. The bonus depends on the move:
- **biggest:** a 100% accurate move (counting Keen Eye's 1.3x accuracy, unless your Neutralizing Gas switches it off)
- **smaller:** a recoil move (no recoil penalty with Rock Head, Magic Guard or Ultimate)
- **smaller still:** a less accurate move
- **smallest:** Explosion, or any attack when it's at 1/4 HP or less and has a healing move (so it still considers healing)

If it's faster and you're in the air (Fly), underground (Dig) or underwater (Dive), there's no KO bonus. Nor is there one through your intact Focus Sash or Sturdy, and moves that charge first (Fly, Dig, Dive, Solar Beam out of the sun) get the small one.

### 2. Smart switching
Decides whether it wants to switch out this turn (see [Smart switching](#smart-switching)).

### 3. Type matchups
Crystal Bolt counts as hitting Ground types for neutral damage, as it does in battle (here and wherever the AI weighs types).

- Super-effective moves are favoured, 4x ones twice as much
- Not very effective moves are avoided if it has a damaging move of another type that isn't resisted too
- Moves your type is immune to are strongly avoided

### 4. Smart play
Each kind of move gets its own check. The main ones:
- **Setting up** (Swords Dance, Nasty Plot, Calm Mind, Bulk Up, Dragon Dance, Quiver Dance, Growth, Work Up, Hone Claws, Belly Drum, Agility, Amnesia…):
  - Belly Drum never at half HP or less (it fails), nor while you could knock it out in two hits (paying half its HP would make that one)
  - only when you can't knock it out this turn
  - Agility only when it's slower
  - it won't boost while you can force it out (Roar, Whirlwind, Haze, Reset Stats) or when you're behind a Substitute
  - it stops boosting once it's at +2, or when it and you could each knock the other out in two hits
  - past +2 it only keeps going while you're boosting too (not while it's badly poisoned), and never once its attacking stat is at +6 (Calm Mind and Quiver Dance stop at +6 Sp. Atk, Bulk Up at +6 Attack) or it can already knock you out in two hits
  - it may set up while you're asleep for more turns than you'd need to hit it (one if it's faster, two if you are)
  - when you set up last turn (Swords Dance, Calm Mind, Substitute…) and it can't knock you out in two hits, it usually boosts back
  - never with Contrary
- **Status moves:**
  - Sleep, paralysis, burn, Toxic and confusion are avoided if you can't get that status (the same checks as the move itself: Serenity, Leaf Guard in the sun, your type, powder moves on Grass types) or are behind a Substitute or Safeguard (not with Infiltrator)
  - never poison on a Poison Heal Pokémon (it would heal), and never Trick a Toxic Orb onto one
  - Sleep is favoured if it has Dream Eater or Bad Dreams
  - Thunder Wave and Stun Spore are strongly favoured when it's slower than you
  - confusion is favoured when you're paralyzed
  - Leech Seed is never used on Grass types
  - Poison Fang counts as a poisoning attack
  - Tickle counts as an Attack drop (like Growl): not against Contrary, Mist or a Substitute, nor Magic Bounce or Ultimate
  - against Magic Bounce, attacks that may inflict a status (Flamethrower, Thunderbolt…) get no bonus for it, and are slightly avoided if the status would bounce back onto its own Pokémon (more so when the status is certain, like Kindle Flamethrower or Sure Shock Thunderbolt)
- **Weather:**
  - Rain Dance, Sunny Day, Sandstorm and Snow aren't used when that weather is already up
  - they're favoured when its own Pokémon gains from them: Swift Swim, Rain Dish and Hydration in rain; Chlorophyll, Solar Power, Photosynthesis, Leaf Guard (against a status user) and Harvest with a Berry in sun; Sand Rush and Sand Body in sand; Slush Rush, Ice Body, Snow Cloak (before its evasion boost has gone off), Blizzard and Ice types (+50% Defense) in snow. Snow does no damage, so it isn't used when its Pokémon gains nothing from it, nor against an Ice type or a Pokémon that gains from it
  - they're avoided when the weather would help **your** Pokémon instead (the same abilities on your side)
  - when the sun gives your Pokémon Leaf Guard and it has status moves, it uses another weather to end the sun
  - Solar Beam is favoured in sun and avoided in rain
  - Thunder and Hurricane are favoured in rain and avoided in sun
- **Hazards:**
  - Spikes, Stealth Rock, Toxic Spikes and Sticky Web aren't used when already up
  - they're avoided if you have Rapid Spin or Defog
  - Rapid Spin is favoured when it's trapped, seeded or has hazards on its side
  - Defog (it clears both sides) is favoured when you have Reflect, Light Screen or Safeguard up, or when hazards are on its side. It isn't used while its own Reflect, Light Screen or Safeguard is up, nor when it would also clear its hazards on your side while you have another Pokémon to switch in
- **Trick Room:** when it's slower than you (paralysis doesn't stop it) and you can't knock it out first; not while it's up.
- **Protect and King's Shield:** not used twice in a row. When it's slower and you could knock it out, it protects itself rather than chip you with a priority move (Bullet Punch); it uses the priority move when it can't protect (used it last turn, Taunted, or no such move). A **Speed Boost** Pokémon that's slower than you but would outspeed you after one boost uses Protect first for a free boost.
- **Haze, Roar and Whirlwind:** favoured when your stats are raised (see also [8. Playing out each move](#8-playing-out-each-move)). Roar and Whirlwind are strongly favoured when any of your stats is at +2 or more, and favoured with hazards on your side; they aren't used on your last Pokémon or on Suction Cups.
- **Items:**
  - Knock Off when it can take your item (anything but Mail, and not from Sticky Hold), or a Berry your Harvest Pokémon could regrow (Harvest only regrows a Berry that was eaten)
  - never Knock Off or steal (Thief) the item of your Unburden Pokémon: losing it would make it faster
  - Trick to pass on a Choice item or an Orb; an Unburden Pokémon also uses Trick on a Pokémon holding nothing, which leaves it empty-handed for a free Speed boost
  - Trick fails against Sticky Hold
- **Situational attacks:**
  - Facade when it has a status
  - Hex when you have a status
  - Venoshock when you're poisoned
  - Acrobatics with no held item
  - Brick Break after you set up a screen
  - Body Press at +1 Defense
  - Earthquake and Magnitude when you're underground and it's faster (when it's slower and you used Dig last, half the time it expects you to dig again)
  - Snore while it's fast asleep, and Fake Out on its first turn out (a free hit and a flinch)
  - Gust when you're flying (and it's faster)
- **Risky moves:**
  - Explosion and Seismic Toss are never used on Ghost types, unless its Pokémon has Scrappy (and it isn't switched off by your Neutralizing Gas)
  - Explosion is held back while you have Protect, except right after you protected yourself: Protect always fails twice in a row
  - a Ghost type's Curse costs half its max HP: it's avoided at half HP or less (it would faint), never used then by its last Pokémon, never through a Substitute, and favoured against your last Pokémon (it can't switch the curse away)
  - Close Combat, Superpower, Overheat, Leaf Storm and Draco Meteor are less likely above half HP, unless they knock you out
  - recoil moves (Double-Edge, Flare Blitz…) are slightly avoided at half HP or less, unless Rock Head, Magic Guard or Ultimate stops the recoil
  - Flail is held back until 1/4 HP; its damage estimates use its real power from its HP (up to 200)
  - Super Fang is avoided when you're low
  - Avalanche and Revenge are avoided when it's low, and favoured when it's slower and survives your attack (they double after being hit)
  - Sucker Punch may be avoided after you used a status move
- **Other:**
  - Recover and the like: never at full HP, while it's locked into a move by a Choice item, once bad poison takes 5/16 a turn or more, or when you could knock it out in two hits from full HP (healing can't keep up). Otherwise only below half HP, and then:
    - when it heals first (it's faster, or Slack Off's priority and you have no priority attack): favoured when you could knock it out now
    - when you hit first: avoided if your hit knocks it out (the heal never comes), favoured if you could knock it out in two hits
    - always favoured at 1/4 HP or less, unless you hit first and knock it out
  - Rest cures the poison, so only your three hits from full HP (one with Sleep Talk) hold it back. Lugia, Ho-Oh and Mewtwo heal whenever they're below half HP, and much more eagerly. At +2 evasion or more any Pokémon heals whenever it's below half HP (unless it's Choice-locked), whatever your hits
  - Sleep Talk only while asleep
  - Heal Bell only if a teammate has a status
  - Baton Pass only with a teammate to pass to
  - Pursuit is less likely against your last Pokémon, and favoured when you'll likely switch out (see **Your habits** in [9. After playing out](#9-after-playing-out), or you're locked by a Choice item or Encore into a status move or a move its Pokémon resists or is immune to)
  - Mean Look and Spider Web: not on your last Pokémon, when it shouldn't set up (you'd knock it out first) or below half HP; usually used when you're badly poisoned, infatuated, identified, in Rollout or have a Nightmare, otherwise only when none of your attacks hits it better than not very effectively
  - Counter and Mirror Coat are usually favoured right after you used a physical (Counter) or special (Mirror Coat) attack
  - Encore only when faster: favoured when your last move is resisted or does nothing to its Pokémon, never when it's super effective
  - Attract mostly on your Pokémon's first turn, never on Oblivious
  - U-turn, Flip Turn and other pivot moves are favoured when you could knock it out in two hits but it can't do the same to you
  - Aqua Ring (it heals 1/16 each turn but can't switch out) is avoided when you could knock it out, or when one of your Pokémon's moves hits it super effectively (it may want to switch out)
- **Rocky Helmet and Rough Skin:** a damaging move that makes contact against your Pokémon with a Rocky Helmet or Rough Skin is discouraged for each of them (once more when its Pokémon is at or below 1/4 HP). Magic Guard Pokémon and Protect Pads holders aren't discouraged, since they take no recoil. See "Playing around Rocky Helmet and Rough Skin" below.
- **Flinch moves:** only favoured when it's faster and you're paralyzed, or when it has Blessing (Serene Grace)
- **Thunderbolt, Flamethrower and similar attacks** aren't avoided just because you can't be paralyzed or burned
- **Priority from abilities:**
  - Blastoise's Iron Head and Drowzee's and Hypno's Zen Headbutt count as priority moves (Preempt)
  - **Gale Wings:** its Flying moves count as priority moves while it's at full HP, so it snipes knock-outs with them. When it's hurt in a close race and slower than you, it may heal back to full HP to get its priority back. It also knows your Gale Wings Pokémon has priority Flying moves at full HP.

### 5. Final attack
When you could knock it out this turn (your strongest roll), it strongly avoids stall moves, so it attacks while it still can: Leer, Growl, Disable, Counter, Leech Seed, Growth, Agility, Screech, Harden, Defense Curl, Light Screen, Haze, Reflect, Focus Energy, Amnesia, Transform, Splash and Substitute.

### 6. Aggressive
It finds its single most damaging move against you and slightly avoids every other attack, so it usually uses its strongest hit. It compares *expected* damage: a hit counts for no more than the HP you have left, times the move's accuracy. So a sure Thunderbolt beats a 70% Thunder, and of two moves that would knock you out it prefers the one that can't miss. It also counts the average gain from critical hits (1.5x), before capping the hit at your HP (a critical hit adds nothing to a knock-out), by the move's critical stage: 1/24 normally, 1/8 at +1, 1/2 at +2, always at +3 or more (Focus Energy +2, high-critical moves like Slash +1, Scope Lens +1, Super Luck +1; none against Crit Guard). Pursuit counts double when you'll likely switch out. These moves don't count as its strongest:
- Explosion
- moves your ability makes you immune to

Moves with fixed or variable damage (Seismic Toss, Counter…) are left alone. Return and Frustration count, by their power from happiness, and so do Grass Knot (by your weight), Gyro Ball (by both Speeds), Magnitude, Flail and Reversal (by its HP) and Foul Play (with your Attack).

### 7. Final checks
These run after everything above and can override it.
- **Knock-outs:** the AI only counts on a knock-out (in one hit or two) if even its weakest damage roll would do it. When judging whether *you* can knock *it* out, it assumes your strongest roll. A hit that leaves exactly 0 HP counts as a knock-out.
- **Priority KO:** if a priority move like ExtremeSpeed would knock you out for sure, it uses that, even if you could knock it out first.
- **Speed first, then KO:** if it can knock you out but is slower, it first uses a move that makes it faster, so it is also faster than your next Pokémon. That can be:
  - a speed-boosting move (Agility, Dragon Dance, Quiver Dance or Flame Charge), or
  - a weather move that turns on its weather speed ability: Rain Dance with Swift Swim, Sunny Day with Chlorophyll, Sandstorm with Sand Rush, or Snow with Slush Rush

  It only does this when:
  - the move would actually make it faster than you
  - it can survive your attack that turn
  - for weather moves: that weather isn't already up, twice its Speed is more than yours (counting your own weather ability too), and it can still knock you out in the new weather
- **Draining moves** (Absorb, Mega Drain, Giga Drain, Drain Punch, Drain Kiss, Leech Life, Aeroblast, Sacred Fire, and Dream Eater on a sleeping target) give back half the damage they deal:
  - **Finish and heal:** when it is at half HP or less, moves first (it is faster, or the move has priority) and a draining move would knock you out for sure, it always uses that move
  - **Drain to win:** if it would lose the one-on-one by just attacking, but wins it by using a draining move every turn and healing each time, it strongly favors that move. It plays this out with its weakest damage roll against your strongest
  - **Dream Eater while you sleep:** Dream Eater has priority, so it hits before you every turn you're asleep, including the turn you wake up. If those hits are enough to knock you out, it strongly favors Dream Eater, since you can't hit back. It counts one hit fewer if you have a move that would go first on your waking turn (like Protect), and doesn't do this at all if you know Sleep Talk
- <a id="moves-that-cant-hit-you"></a>**Moves that can't hit you:**
  - It never uses a move that can't affect you while another usable move would work. That covers your type (a Normal move into a Ghost, Ground into Flying), your ability (Levitate, Waterproof, Flame Ward, Grounded, Immunity, Oblivious, Overcoat for powder moves), Magic Bounce for status moves, and every move [Ultimate](#ultimate) blocks. Nothing the other parts of the AI favour can override this.
  - After Foresight (or with Scrappy), Normal and Fighting moves can hit Ghosts again, so it uses them. Ghost moves still can't hit Normal types.
  - If every move it can use would fail, it still picks one of them rather than a move that's out of PP or disabled.

### 8. Playing out each move
Last of all, the AI plays out every move it was seriously considering: any move whose score is close to its favourite's. It asks: "if I use this move now and then fight on as well as I can, do I win?" It uses the same simulation as [the 1-on-1 check](#the-1-on-1-check).
- **Attacks** hit with their own damage (weakest roll) and priority on the first turn. An attack that would do nothing now (Dream Eater while you're awake, or a move you're immune to) isn't played out, so it can't "win".
- **Choice items:** a Pokémon holding a Choice Band, Specs or Scarf that isn't locked into a move yet stays locked into the attack it plays out, so it keeps using that attack for the rest of the fight (a weak priority move or a resisted attack rarely wins that way). It never plays out a status move with a Choice item: it would be stuck with it.
- **Accuracy:** the hit chance is worked out as in battle: accuracy and evasion stages, Keen Eye, Wide / Zoom Lens, your Bright Powder. It can't miss against a sleeping target, with No Guard on either side, with Thunder or Hurricane in rain, Blizzard in snow, Toxic from a Poison type, or a move its ability makes sure (True Horn's Megahorn, Stormbound's Thunder, True Flame's Fire Blast, Frost Lock's Blizzard, Hydro Aim's Hydro Pump, Stonefall's Rock Slide, Stonebound's Stone Edge, Dream Gaze's Hypnosis, Dream Song's Sing, Astral Aim's Meteor Mash; not under Neutralizing Gas). An attack that can miss only wins if it also wins after missing on the first turn. Such wins (and those of a status move that can miss, like Hypnosis or Toxic) are ranked by the chance the move hits on every turn of its own winning fight, so a win that needs fewer risky hits comes first.
- **Sure critical hits:** a move that always lands a critical hit (Slash Crits' Slash, Leaf Blade Crits' Leaf Blade, or +3 critical stages such as Focus Energy with a high-critical move) is played out as one, on both sides (not against Crit Guard).
- **Fly, Dig and Dive:** while your Pokémon is in the air, underground or underwater, an attack that would hit it first this turn misses and isn't played out (Gust, Whirlwind, Thunder and Hurricane still reach a flyer, Earthquake a digger, Surf and Whirlpool a diver; No Guard hits anyway). A slower attack hits once you come back.
- **Hyper Beam and Giga Impact** cost the next turn: when it plays one out, its Pokémon does nothing the turn after (unless it has Overdrive). So it no longer thinks "Hyper Beam every turn" wins a fight it would lose, and it will often use a normal attack first and save Hyper Beam for the knock-out.
- **Boosting moves** start a set-up plan (see [Setting up](#the-1-on-1-check) below): it boosts once, twice or more before attacking, healing in between when it needs to, with you getting a hit every turn. If any number of boosts wins, the boosting move wins. A boost that raises nothing (its stats are all at +6), or any boost with Contrary, isn't played out.
- **Healing moves** heal on the first turn, but they're only tried when it actually needs to heal: it can't knock you out first, your next hit (two hits, if it's slower) would knock it out, and the heal is bigger than that hit. Otherwise healing early would just waste a turn. If just fighting on after the heal would lose, it also tries healing and then setting up, so a Pokémon that's in knock-out range can heal first and then boost its way to a win.
- **Status moves** inflict their status when it can work, and the rest of the fight plays out with it:
  - sleep (counted at its shortest: one skipped turn)
  - poison and bad poison
  - burn (halves your Attack)
  - paralysis (cuts your Speed to 1/4)
  - Leech Seed

  A status can't work if you already have one, are behind a Substitute or Safeguard (without Infiltrator), have Magic Bounce, Serenity, Leaf Guard in the sun, or Poison Heal (for poison), or your type is immune (Ground vs Thunder Wave, Poison and Steel vs poison, Fire vs burn, Grass vs Leech Seed and powder moves). Sleep moves work whatever their type. Your Speed and Attack change as they would in battle (not with Resilience; Guts raises Attack).
- **Haze, Roar and Whirlwind** are played out when they'd undo something: your raised stats (and, for Haze, its own lowered ones). You still get your hit that turn: boosted if you move first (always against Roar and Whirlwind, which go last), otherwise after your stats are back to normal. Then the fight goes on without your boosts. Roar and Whirlwind count as if the Pokémon you'd send in were the same one without its boosts. They aren't played out against your last Pokémon or Suction Cups.
- **Counter and Mirror Coat** go after your hit on the first turn and deal twice it back when it was physical (Counter) or special (Mirror Coat; judged by the attack your Pokémon hits hardest with), counted at its lowest roll. Ghost types are immune to Counter, Dark types to Mirror Coat.
- **Your Counter and Mirror Coat** are played out too: on a turn its Pokémon hits with an attack of that kind (physical for Counter, special for Mirror Coat: the one it's weighing up this turn, then its strongest) and yours lives it, yours goes last and deals twice the damage it took, when that beats your own hit. Not against a Ghost (Counter) or Dark type (Mirror Coat), its healing or recharge turns, or a multi-hit move.
- **Reflect and Light Screen** (not when already up): from the turn they go up, your hits of that kind are halved for 5 turns. Not against Infiltrator.
- **Stat-lowering moves** (Growl, Charm, Screech, Scary Face, Tickle (its Attack drop) and the like, 1 or 2 stages, down to -6): from the turn they land, your hits (Attack or Sp. Atk, whichever you hit with), its hits on you (Defense or Sp. Def, whichever it hits) or the turn order (Speed) change by the stage multipliers. Not through a Substitute or Mist, nor against Contrary or Magic Bounce.
- **Weather moves** (Rain Dance, Sunny Day, Sandstorm, Snow; not when that weather is up): the weather is set for 5 turns (16 with a Weather Rock), damage and speed are worked out again for it, and the fight goes on.
- **Substitute:** costs 1/4 of its max HP (fails at or below that) and takes your next hits until they add up to its HP (1 to 3 hits; Infiltrator goes through it). If fighting on behind it loses and its Pokémon has a boosting move, it also plays out putting the Substitute up and then setting up behind it. Your hit that turn lands on its Pokémon if you're faster, else on the Substitute.
- **Baton Pass:** when its Pokémon has raised stats and nothing wins, it plays out each teammate coming in with those stages (after your hit if you're faster; free if it's faster). If one wins, Baton Pass wins, and that teammate is the one it passes to. It also counts a passed Substitute (it takes your hit on the way in), Leech Seed, Curse, Taunt and the bad-poison flag. Focus Energy, confusion and being trapped are passed too, but the play-out leaves them out. Your Baton Pass passes the same things.
- **Trick Room** (not when it's up already): the turn order flips from the turn it goes up, for that turn and 4 more.
- **Taunt, Encore and Disable** (only when its Pokémon moves first, so they land before you act; not against Magic Bounce): it spends the first turn on the move, then the fight plays out with your Pokémon held back. They only count as a win if it wins before they wear off:
  - **Taunt** (not when you're Taunted already, nor against Oblivious): your set-up, healing and status moves stop working; it must win within 3 turns.
  - **Encore** (not when you're locked already): you're stuck with the last move you used for 3 turns (the shortest Encore). Only an attack, or a status move that changes nothing in the fight (hazards, Safeguard, Mist..., or a status move when its Pokémon has a status already). Not Recover and the like, Protect, Substitute, Counter, Mirror Coat or U-turn.
  - **Disable:** the last move you used can't be used. Disable lasts 1 to 7 of your turns; it counts on 2 (6 times in 7 it lasts at least that long).
- **Protect and King's Shield** (not used twice in a row: it would fail): your hit that turn does nothing, the end of the turn still happens (your poison, Leech Seed, sandstorm, its Speed Boost...), and the fight plays out. King's Shield also raises its Defense and Sp. Def by 2 (when its Sp. Def is below +2).
- **Trick** (only when it moves first; not through a Substitute, against Sticky Hold, or when neither holds an item): the items are swapped and the fight plays out with them: a Toxic or Flame Orb on your Pokémon, a Choice Scarf's Speed, and so on. A Choice item locks your Pokémon into attacking: it can't heal, set up or use a status move any more. It plays out Trick even when its own Choice item would otherwise stop it from trying a status move.
- **Explosion:** its Pokémon faints, so it never wins, but when nothing wins and Explosion knocks your Pokémon out before your Pokémon knocks it out, it counts like a knock-out while going down (a trade). Otherwise it counts as the damage it does. Not with its last Pokémon, nor through a Substitute.
- **Destiny Bond:** when it moves first and your hit would knock it out this turn (no Sturdy or Focus Sash), your Pokémon goes down with it.
- **Perish Song:** when your Pokémon can't switch out (its Mean Look or Wrap, or you have nothing to switch to) and isn't perishing already, its Pokémon can switch out (another Pokémon left, not trapped), and it lives through the next 3 turns: your Pokémon perishes.

  Both count like a knock-out while going down: used when nothing wins.

Attacks and healing moves are played out first. **Boosting, status and anti-boost moves are only played out if no attack wins**: when attacking already wins, setting up only gives you time to heal, switch or set up yourself.

**You setting up:** an attack, heal or status move only counts as a win if your Pokémon couldn't turn the fight around by using its boosting move (Swords Dance, Nasty Plot, Dragon Dance, Calm Mind, Bulk Up, Quiver Dance, Agility, Amnesia, Growth, Work Up, Hone Claws, Belly Drum (+6 Attack for half its HP), Mystic Dance or Fury Drive) once or twice first and then attacking. On those turns you boost instead of attacking (unless your hit would already knock it out, or you heal, sleep or recharge), and it hits you every turn, before the boost if it moves first. This also covers its own set-up plans: Swords Dance only wins if it still wins when you boost back. Each boost changes your hits, its hits on you and the turn order by the usual stat stage multipliers (worked out from your current stages, up to +6). It isn't checked when your Pokémon:
- is Taunted, Encored, locked into a move by a Choice item, in the middle of Outrage, Thrash, Rollout or a charging move, asleep for more than this turn, or recharging
- has Contrary
- faces its Pokémon with Unaware, which ignores your boosts


Then:
- **If any of those moves wins**, it uses the quickest win: the move whose fight knocks you out in the fewest turns (set-up and healing turns count too). An attack that can miss is counted as if it hits, but it still has to win after missing on the first turn. Among wins that are just as quick, it uses the one that leaves it with the most HP, preferring moves that can't miss. So a weaker or resisted attack that only wins a turn later loses to one that knocks you out now, even one that can miss; when both knock you out this turn, the one that can't miss wins. Fewer turns give you fewer chances to land a critical hit, heal or switch. Winners that are just as quick and within about 3% HP of the best (and in the same accuracy and critical-hit class) count as equal, and it picks one of them at random, so you can't script it. Boosting and status plans (only played out when no attack wins) are compared by HP left alone. This overrides everything above, and it stays in to use it (it won't switch away from a winning plan at the start of the turn).
- **If none of them wins**, the earlier scores decide, with a small push toward the move that would take the most HP off you and every attack within 1/32 of your max HP of it (so the added effect check below picks between them). Among those attacks that also take at least 7/8 as much off as the best one, one that the earlier scores put just one point behind the best of them is counted as tied with it 1 time in 4, so attacks that do about the same damage don't always come out the same way and you can't script it. Not when one of them would win if it hits (see below): a likely win isn't the same as a hit that loses. An attack that would win if it hits, but loses after a first-turn miss, counts as the chance that it hits every time (at most just short of a win): a 64% win beats a sure loss.
- **A lucky critical hit:** if nothing wins, an attack that would win if its first hit were a critical hit (a 1/8 chance or better: a high-critical move, Super Luck, Scope Lens, Focus Energy) is picked instead. Its last Pokémon also takes the 1/24 chance of a plain attack. Not when its best attack already knocks you out as it goes down.
- **Against a set-up sweeper:** if nothing wins, but you're at +2 or more in Attack, Sp. Atk, Speed or evasion and it can live long enough to Haze, Roar or Whirlwind you, it does that rather than throw away a losing attack, so its next Pokémon gets a fair fight. A move that knocks you out as it goes down counts the same.
- **Near wins:** when no move wins on its weakest rolls (and your strongest), but the move that does the most damage would leave your Pokémon with at most about 7.5% of its max HP, it counts it as a win: on average rolls it would knock you out first. A fight you win by setting up (see "You setting up" above) never counts as a near win.
- **Critical hits and your luck items:** for each winning attack, it also plays out the fight with your first hit a critical hit (1.5x), and, if you hold one, with your Quick Claw letting you move first on the first turn, your King's Rock making it flinch on the first turn (when you're faster), or your Focus Band letting your Pokémon live its knock-out hit at 1 HP. A win that holds against all of them ranks above one that one of them would turn (still below a 100%-accurate win of either kind, if the move can miss).
- **Speed ties:** when no move wins and its Pokémon ties yours in Speed (not under Trick Room), it plays out its strongest attack again with its Pokémon moving first. If that wins, it takes the coin flip (ranked below any sure win).

So it picks Toxic, Thunder Wave, Swords Dance, Recover or Haze because they *win the fight*, not just because a rule favours them. A Pokémon that needs three Swords Dances to win will use the first one, then keep boosting on the next turns until attacking wins (it plays the fight out again every turn), rather than settle for one boost and a Hyper Beam.

### 9. After playing out
A few more checks cover what the 1-on-1 doesn't:
- **Added effects:** among the moves tied for its best (several winning attacks, say), the ones whose added effect would work now win the tie, the bigger chance first: a status your Pokémon can get (not against Magic Bounce), a flinch when it moves first, or a stat drop (not through a Substitute). Blessing doubles the chance, as in battle.
- **Last turn:** when no move wins, it moves first but can't survive your next hit (your strongest roll; no Focus Sash or Sturdy, and you have no priority move), and its best attack would take less than a third of your HP, it spends its last move on something that outlasts its Pokémon: Spikes, Stealth Rock, Toxic Spikes or Sticky Web (not up yet, not against Magic Bounce, and you have another Pokémon), Reflect or Light Screen (not up yet), a status move (you have no status, Substitute or Safeguard) or Leech Seed (you aren't seeded or behind a Substitute). Not while Taunted.
- **Your likely switch-in:** when it has a winning move and you might switch out (you've switched out at least once this battle, or you're locked into a status move or a move its Pokémon resists), it works out which of your healthy benched Pokémon its best moves hit worst (by type). It only counts Pokémon you've sent out this battle: it doesn't know the rest of your team. Among the moves tied for its best, the attacks that would do less damage to that Pokémon (worked out with its real stats, types and ability, as it comes in) lose the tie. So with Thunderbolt and Surf both winning, it uses Surf if your Ground type is waiting, and Waterfall over Surf if your waiting Pokémon has high Sp. Def and low Defense.
- **Something that lasts, for free:** when a move wins anyway and its Pokémon would still win after spending its first turn doing nothing, it uses that turn on something that outlasts the fight: entry hazards (you have two or more other healthy Pokémon), Reflect or Light Screen (it has another Pokémon to pass them to) or a status move (you'll likely switch out: your Pokémon keeps the status when it comes back). Not against Magic Bounce or while Taunted.
- **Your Protect habit:** it remembers when your Pokémon protected itself (only a Protect that worked counts; a new Pokémon out starts fresh). If it protected two and four turns ago but not last turn (every other turn), it expects a Protect now: the turn is free, so it puts up entry hazards or a screen that's worth it (as above), whether or not a move wins. Not a status move, which Protect would block.
- **Moves that outlast the fight:** when no move wins and its best losing attack would take less off you than a lasting move is worth, it uses the lasting move instead. Each is worth, as a share of your Pokémon's HP: Spikes, Stealth Rock or Toxic Spikes (not up yet; not against Magic Bounce) 1/8 for each of your healthy Pokémon still to come in, Sticky Web 1/16; Reflect or Light Screen (not up, the kind you hit with) 1/8 for each of its other Pokémon (at most 2); Rain Dance, Sunny Day, Sandstorm or Snow (not up) 1/8 for each of its other Pokémon the weather helps (Swift Swim, Rain Dish, Hydration, Chlorophyll, Solar Power, Photosynthesis, Sand Rush, Sand Body, Slush Rush, Ice Body; at most 2); Trick Room (not up) 1/8 for each of its other Pokémon slower than yours (at most 2); Icy Wind, Rock Tomb, Bulldoze and other Speed-lowering attacks 1/8 for each of its other Pokémon the -1 Speed lets outspeed yours (at most 2) plus the attack's own damage (not when the drop does nothing: -6 Speed, Substitute, Mist, Resilience, Contrary; nor when you'll likely switch out or Trick Room is up); Toxic, Thunder Wave or a sleep move (when it would work on you) 1/8 for each of its other Pokémon (at most 2), Will-O-Wisp the same against a physical attacker (half against a special one), Poison half, all times the move's hit chance.
- **Your habits:** it remembers, this battle, whether you switch out of a 1-on-1 your Pokémon loses or stay in. If you stayed in 2 more times than you left, it stops expecting a switch; if you left at least twice and more often than you stayed, it expects one whenever your Pokémon loses the 1-on-1. Otherwise it expects one once you've switched out twice this battle. It only learns from what you did on earlier turns, never from this turn's choice.
- **Pursuit:** when you'll likely switch out (see [Your likely switch-in](#9-after-playing-out)) and have a healthy Pokémon to switch to, Pursuit hits your Pokémon as it leaves at double power. If that would knock it out (weakest roll; no Sturdy or Focus Sash at full HP), it uses Pursuit, even over a winning move.
- **Clearing hazards:** Rapid Spin clears the entry hazards on its own side, as the Spin Guard ability does; Defog clears them on both sides (and the screens and the weather). When hazards are on its side and it has other Pokémon to send in (for Defog, also when your side has none, or fewer of your Pokémon would walk into them), it clears them: first, when a move wins anyway and a free turn still wins; or when no move wins and its best attack would take less than a third of your HP. Not Defog while its own Reflect, Light Screen or Safeguard is up.

## Switching

### The 1-on-1 check
At the start of every turn, unless it's trapped, the AI plays out a one-on-one between the Pokémon that's out and yours, turn by turn, until one of them goes down.

**How a 1-on-1 is played out:**
- Each side uses its strongest attack every turn. **Hyper Beam and Giga Impact** are only used when they'd knock the other out and the strongest other attack wouldn't, or when they'd do more than twice its damage; the side that uses one then loses its next turn (not with Overdrive, unless Neutralizing Gas stops it). A Pokémon that's already recharging in the real battle loses its first turn too. If you're locked into one move (a Choice item, Encore, or the middle of Outrage, Thrash or Rollout), only that move counts for you, so it will bring in a Pokémon that's immune to it. It uses a priority move instead when that move would knock the other out for sure. Blastoise's Iron Head, Drowzee's and Hypno's Zen Headbutt, and Gale Wings Flying moves at full HP count as priority moves.
- **Damage:** worked out as in battle: Foul Play with your Attack, Grass Knot by your weight, Gyro Ball by both Speeds, Flail and Reversal from its HP at the time they're used, so they grow stronger as its user is hurt (they don't vary, and Solid Rock, Tinted Lens and Fur Coat don't apply to them, as in battle), Crystal Bolt neutral on Ground types. Snore only counts while its user sleeps through the turn. Fake Out only counts on its user's first turn out, but the play-out uses it every turn (it doesn't model the failure after that).
- Each fight is played out from scratch: abilities and items (Speed Boost, Poison Heal, Tenacity...) count only for the two Pokémon in it, never for one played out before.
- The AI's attacks use their **weakest** damage roll and yours your **strongest**, so it only counts on what's certain. There are no critical hits and every move hits (the move choice checks a first-turn miss: see [8. Playing out each move](#8-playing-out-each-move)).
- Turn order:
  - the higher priority goes first
  - otherwise the faster Pokémon (counting paralysis, Trick Room, Choice Scarf, Stall and weather speed abilities)
  - on a speed tie, you go first
  - **Speed Boost** raises its Pokémon's Speed at the end of every turn (not the turn it came in, up to +6), and the turn order is worked out again each turn. The same goes for an **Unburden** Pokémon each time it eats its Berry.
- **Healing moves** (Recover and similar 1/2, Slack Off 1/3 with priority, Healing Light by the weather, Rest to full HP plus 2 turns of sleep that also cure its status; not for a side locked into a move by Encore or a Choice item):
  - a side heals when it can't knock the other out first, the other's next hit (two hits, if it moves second) would knock it out, and the heal is bigger than that hit
  - this applies to both sides, so a Pokémon that can out-heal its attacker can't be worn down
  - a Taunted Pokémon can't heal (see Provocateur below), and Leaf Guard stops Rest in the sun
- **Rocky Helmet and Rough Skin:** when a side's strongest move makes contact, it loses 1/8 of its max HP after every hit on a Pokémon holding a Rocky Helmet or with Rough Skin (1/4 with both). This counts for both sides and for the hit your Pokémon takes as the AI's Pokémon comes in, and it can knock the attacker out. Magic Guard Pokémon take no recoil.
- **Draining moves** give back half the damage they deal. Dream Eater only works on a sleeping target. A hit that knocks the target out still drains, by the HP the target had left.
- **Multi-hit moves:** its own 2-5 hit moves (Rock Blast, Fury Strikes) count as 2 hits, yours as 3; two-hit moves (Iron Dukes, Twineedle) as 2 for both. They're played hit by hit, as in a battle: a hit that knocks the target out ends the move, a Pokémon knocked out by Rocky Helmet or Rough Skin mid-move deals no more hits, and a Focus Sash or Sturdy only saves from the first hit.
- **False Swipe** hits Ghost types and always leaves its target at least 1 HP, so it never counts as a knock-out.
- **Sucker Punch** does half damage when its target moves first or uses a status move (healing, setting up, a status move); a Dream Eater on an awake target fails but still moves at its priority (the same as Sucker Punch's: the faster mon first).
- **Super Fang** takes half the HP its target has when it lands, so its hits shrink as the fight goes on (it only knocks out a Pokémon at 1 HP).
- **Trapping moves** (Wrap, Fire Spin, Whirlpool, Sand Tomb): the trapped Pokémon loses 1/8 of its max HP at the end of each turn, for 2 turns when it traps you (the shortest trap) and 5 when you trap it (the longest; Grip Claw 7). Your Pokémon takes its trap damage first, then its Pokémon, as in battle. Not through a Substitute or with Magic Guard. Traps already in place count too.
- **Substitutes** already up, on either side, take hits until those add up to their HP (at most 3; not against Infiltrator).
- **Life Orb** costs its holder 1/10 of its max HP after each hit it deals, every hit of a multi-hit move too (counted as for Rocky Helmet below: 2 for two-hit moves; for Fury Strikes, Rock Blast and the like 5 when the AI uses one, 2 when your Pokémon does) (not with Magic Guard or Ultimate), which can knock it out, even after a hit that knocks the target out (then both are down). Its 1.3x boost is in the damage already. The costs come in the order the battle has them: the drain, the recoil move, Rocky Helmet / Rough Skin, then Life Orb. A hit that does nothing (the target is immune) costs nothing: no drain, recoil, Rocky Helmet or Life Orb. A Knock Off takes the Rocky Helmet before it can hurt, also when it knocks the holder out.
- **Toxic Orb and Flame Orb:** at the end of a turn, a holder with no status gets bad poison or a burn (not Poison or Steel types or Immunity for the Toxic Orb, not Fire types for the Flame Orb, not Serenity, Leaf Guard in the sun or Ultimate). The poison or burn damage follows; Poison Heal heals instead. A burn halves a physical attacker's hits (not with Resilience), and **Guts** makes them 1.5x with either Orb.
- **Recoil moves** (Double-Edge, Flare Blitz, Wild Charge, Wood Hammer...) cost their user 1/3 of the damage they deal (after a knock-out, of the HP the target had left), which can knock it out (not with Rock Head, Magic Guard or Ultimate; Struggle's recoil hurts a Magic Guard or Ultimate Pokémon too).
- **Aegislash** leaves Defense Mode with its first attack: its Defense and Sp. Def drop by 2, so hits on it get stronger for the rest of the fight.
- **Sleep:** a sleeping Pokémon skips its turns until it wakes, using the real sleep counter.
- **Infatuation** (Attract, Allure): an infatuated Pokémon's hits count for half, since it only attacks half the time.
- **Sturdy and Focus Sash:** a Pokémon at full HP survives a hit that would knock it out, with 1 HP (Mold Breaker gets through Sturdy). Saving its holder uses the Focus Sash up (Unburden then raises its Speed).
- **Out of PP:** a side with no move it can use (no PP left, or only its Disabled move has PP) uses Struggle.
- **Both go down in the same turn** (sandstorm, say): you win the fight, unless it was your last Pokémon with HP and it has another left: then it wins.
- **Damage over time:**
  - after each side moves: poison, burn and frostbite 1/16; bad poison 1/16 more each turn; Leech Seed 1/8, which goes to the other side (when it knocks the seeded Pokémon out, the other side gets what that Pokémon had left); Nightmare 1/8; Curse 1/4
  - **Poison Heal** heals 1/8 from poison instead (with bad poison, the amount it would have lost)
  - at the end of each turn: sandstorm 1/16 while it lasts (not for Rock, Ground and Steel types or Overcoat); snow does no damage in this game; Solar Power loses 1/8 in the sun
  - Magic Guard ignores all of this damage
- **Healing at the end of each turn:**
  - Leftovers 1/16; Aqua Ring 1/16 (with Leftovers too, it only counts once). Aqua Ring also keeps a Pokémon from switching out, so Perish Song counts it as stuck
  - Recovery 1/16; Rain Dish (rain), Ice Body (snow), Sand Body (sand) and Photosynthesis (sun) 1/16 while their weather lasts
  - Hydration cures its status in the rain
  - **Tenacity** (a 1/3 chance each turn) counts as curing its status on the third turn
- **Berries:** an HP Berry (Berry, Gold Berry, Silver Berry…) is eaten at the end of a turn below half HP, a status Berry when the Pokémon has its status. **Harvest** regrows the Berry, also one eaten before this fight: every turn in the sun, otherwise every other turn (it's a 50% chance).
- **Setting up:** if its Pokémon has a boosting move (Swords Dance, Nasty Plot, Dragon Dance, Calm Mind, Bulk Up, Quiver Dance, Agility, Amnesia, Growth, Work Up, Hone Claws, Belly Drum (+6 Attack for half its HP), Mystic Dance or Fury Drive), the AI also tries setting up before attacking (not with Contrary):
  - it plays out boosting 1, 2, 3… times (up to 6) and keeps the fewest boosts that win
  - on each set-up turn after the first it heals instead when the healing rule above says so, and it stops boosting early as soon as its attack would knock you out
  - you get a hit every set-up turn; if you're faster (or use priority) your hit lands before the boost, otherwise after it
  - it stops adding boosts when they'd raise nothing more, or when one more boost leaves you with no less HP at the end than the plan before (more set-up has stopped paying off)

  If attacking straight away or any of these plans wins, that counts as a win. It assumes *you* just attack, heal, set up (see below) or use a status move:
- **Your status moves:** a win only counts if it still holds when your Pokémon uses one of its status moves on its first action (it's assumed to hit): Will-O-Wisp (a burn halves a physical attacker's hits unless it has Guts, which makes them 1.5x, or Resilience, and takes 1/16 a turn), Thunder Wave and the like (its Speed drops to 1/4; full paralysis isn't counted), Toxic (bad poison; Poison Heal heals instead) or a sleep move (two turns lost). Only when the status would work: no status yet, no Substitute or Safeguard (without Infiltrator), Magic Bounce, Serenity or Leaf Guard in the sun, the move's type affects it (sleep moves work whatever their type), and the usual type and ability immunities (powder moves: Grass types and Overcoat; Resilience keeps its Speed when paralyzed). Not when your Pokémon is Taunted or locked into a move. Attacking straight away only counts as a win if it also holds when you set up first (see "You setting up" in [8. Playing out each move](#8-playing-out-each-move)), so it sends in a Pokémon that can handle your sweeper before you start boosting.
- A fight that lasts more than 32 turns (for example both sides out-healing each other) doesn't count as a win.

**Its other Pokémon** are played out as if they switched in right now:
- they take Spikes and Stealth Rock damage exactly as the battle would (not with Heavy Boots, Hazard Guard or Spin Guard; Spikes not on Flying types)
- Sticky Web lowers their Speed (Contrary raises it; not with Resilience or behind its side's Mist)
- Toxic Spikes poison them (not when they ignore hazards or don't touch the ground, are Poison or Steel types, already have a status, or have Safeguard, Leaf Guard in the sun, Serenity or Immunity)
- **their entry ability goes off** (see [Entry abilities](#entry-abilities))
- they take your strongest hit as they come in (Sturdy and a Focus Sash save them at full HP). If that hit is your Hyper Beam (when it's worth it, as above), you lose your first turn of the 1-on-1 recharging
- then the 1-on-1 starts, with their stat changes reset. A Pokémon that knows Haze, Roar or Whirlwind is also played out using it first against your boosted Pokémon.

**What it decides:**
- **Its Pokémon wins:** it stays in.
- **Its Pokémon loses badly** (you'd keep more than 1/4 of your HP, not counting what your Pokémon pays itself: its Life Orb and recoil costs aren't damage its Pokémon did): it switches to the Pokémon that wins **comfortably** (your attacks leave it at least 1/4 of its HP), picking the one that loses the smallest share of its HP to your attacks. What it pays itself (Life Orb, recoil) still decides whether it wins, but isn't counted as damage taken: it's certain, while your damage is a prediction.
- **Another Pokémon would win almost untouched** (losing at most 1/8 of its HP, like a Fairy type against your Pokémon locked into Outrage): it switches to it even if its Pokémon would only narrowly lose.
- **It switches to any Pokémon that wins**, even narrowly, when staying in to lose would cost extra:
  - your Pokémon has a knock-out ability that would go off (Moxie, Ignis, Flash Step, Blood Lust below +3; Life Drain when hurt; Renewal with a status): it won't hand you the boost
  - its Pokémon has **Regenerator** and is at 2/3 HP or less: switching out heals it a third
  - it has fewer healthy Pokémon than you: it can't afford to lose this one
- **Otherwise:** it only switches to a Pokémon that would take **at least 1/4 of your max HP more** off you than staying would (what it takes off counts only its own damage, not your Pokémon's Life Orb or recoil costs) (with more healthy Pokémon than you it needs 1/2 more: it can afford to trade), even if that one would lose too. A hurt Regenerator Pokémon only needs one that does as much as staying.
- **Nothing better:** it stays in.

When comparing Pokémon that win, one whose knock-out ability would go off counts as if it kept 1/8 more of its HP (it snowballs), Chaotic Boost as 1/16 more (its stat is random), and Magic Bounce as 1/8 more against your Pokémon with a status move it would bounce back (status moves, stat drops, hazards; not against Mold Breaker).

Two more rules stop it being exploited:
- On the turn after it switches a Pokémon in, that Pokémon goes out again only for one that wins: not just to do more damage, nor to get ahead of a switch it expects from you, so it won't switch back and forth.
- After that, it doesn't switch straight back to the Pokémon it just took out while the same Pokémon of yours is still in (it would only give you free turns).
- It stays in anyway 10% of the time, so it's never fully predictable.

**A free switch with U-turn or Volt Switch:** when its Pokémon is slower than yours, lives your best hit this turn and has U-turn or Volt Switch that can hit you, it plays out each other Pokémon coming in **without** your hit (it comes in after the pivot move, once you've moved). If that finds a Pokémon to switch to, it uses the pivot move to get there (always, not 90%).

**Sacrificing to keep the winner fresh:** when no Pokémon would win coming in to your hit, but one would win coming in for free (as it does after a knock-out), it stays in and fights to the end instead of dragging that Pokémon in to take a hit. Its winner then comes in for free when the losing Pokémon goes down.

**Keeping the only answer:** it won't spend a Pokémon that's its only answer to another of your Pokémon. Against one of yours at half HP or less, only a clean win counts (losing at most 1/8 of its HP), so it keeps its revenge killer for it. Before it switches in a Pokémon just to hit harder (one that doesn't win), and before it sends one in after a knock-out when none of its Pokémon win, it checks your other healthy Pokémon you've already sent out this battle: if that Pokémon is the only one of its team that beats one of them (each coming in for free), it keeps it back. It stays in instead, or sends in the next hardest hitter as fodder (if none does anything, the answer goes in after all). It plays out at most 6 of these fights per decision.

**Switching ahead of you:** when its Pokémon beats yours but you'll likely switch out (you switch a lot, or you're stuck with a weak move) to a healthy Pokémon you've already sent out this battle that resists every attack of its Pokémon and wins that 1-on-1, it switches at the same time to a Pokémon that beats both that switch-in and your Pokémon that's out now. It plays your switch-in out as if it had just come in (stat stages reset).

**Sending in a Pokémon ahead of your switch:** after a knock-out, when you'll likely switch out, the winner it picks should also beat your seen Pokémon that walls it (coming in for free). If it doesn't, it picks the next best winner that does (if any).

**Not played out:**
- critical hits (except that it prefers wins that hold against one, below) and added effects (paralysis chances, flinching, confusion), and the chance a trap lasts longer than the counted turns
- you switching (except as described above)
- Pursuit (only the move scoring counts it)
- the stat drops its own attacks cause (Superpower, Overheat, Hammer Arm, Ice Hammer, Draco Meteor, Leaf Storm), and Tickle's Defense drop (only its Attack drop counts)
- Poison Fang's bad poison chance counts as plain poison in its move scores
- held items other than Leftovers, Berries, Focus Sash, Life Orb, Toxic Orb and Flame Orb, beyond their effect on damage. **Focus Band** isn't counted (it's a 12% chance, like critical hits).

### Entry abilities and weather shards
When the AI plays out bringing a Pokémon in (switching, or picking one after a knock-out), that Pokémon's entry ability happens first, then its held weather shard, so it brings in the right Pokémon for the job:
- **Neutralizing Gas** and **Ultimate:** worked out for that pair (it switches off your ability, or yours switches off theirs). An Ultimate Pokémon ignores the hazards on its way in.
- **Weather:** Drizzle, Drought, Sand Stream, Snow Warning
- **Weather shards:** a Rain, Sun, Sand or Frost Shard in the Pokémon's hands sets its weather as it comes in, so the AI counts the extra damage (a Fire move in sun, a Water move in rain), the damage your own moves lose, and the abilities that need the weather (Swift Swim, Chlorophyll, Solar Power, Rain Dish and so on). It works like the real thing:
  - it lasts 4 turns, and the shard is used up (an Unburden Pokémon gets +2 Speed, unless your Neutralizing Gas switches the ability off)
  - the shard goes after the entry ability, so it replaces the weather an ability just set
  - if that weather is already up, the shard is kept and nothing changes
  - Neutralizing Gas doesn't stop a shard
- **Its own stats:** Download, Defense Mode, Fortify, Battle Stance, Battle Drive, Fade In (+1 evasion), and Snow Cloak (+1 evasion) when snow is up after its ability and shard
- **Your stats:** Intimidate, Menace, Stifling Aura and Infernal Howl lower them (not through a Substitute, Resilience or your Mist, and Scrappy or Oblivious keeps the Attack; Contrary raises them instead). Fog of War resets all your stat stages when one is raised, so it sends that Pokémon in against a set-up sweeper.
- **The field:** Light Barrier and Reflect Barrier put up screens, Siegebreaker breaks yours, Clean Sweep clears weather and screens, Chrono Shift sets up Trick Room
- **Other:** Natural Cure clears its status, Seedfall seeds you, True Sight lets its Normal and Fighting moves hit Ghosts, Disarm knocks off your item (and makes your Unburden Pokémon faster)
- **Imposter:** it becomes a copy of your Pokémon, boosts and all, so it can mirror a set-up sweeper (not of a Pokémon that has Transformed or is up in Fly / under in Dig or Dive, nor through your Substitute, unless it has Infiltrator)
- **Allure:** infatuates your Pokémon if it's the opposite gender and not Oblivious
- **Provocateur:** Taunts your Pokémon, so its healing moves stop working
- Chaotic Boost's stat is random, so it only counts as a small bonus

- **Sanctuary:** puts up Safeguard, so your status moves and Toxic Spikes don't land on it

**Your Pokémon coming in** (the ones it predicts you'll switch to) are played out the same way: their entry ability (weather, Natural Cure, Seedfall, their own stat boosts, Intimidate and the like on its Pokémon, Fog of War, Clean Sweep, the Barriers, Sanctuary, Siegebreaker, Chrono Shift, Provocateur), their weather shard, and the hazards on your side.

**Worth later in the battle:** some entry abilities don't change a one-on-one but help the Pokémon that come in after. When it picks a Pokémon, it counts these as a share of HP (as if that Pokémon took that much more off you and lost that much less):
- **Rock Snare, Caltropper, Venom Field, Silk Snare:** +1/8 when that hazard isn't on your side yet and you have 2 or more other healthy Pokémon.
- **Spin Guard** (it clears the hazards on its own side as it comes in; your side keeps yours): +1/8 when hazards are on its side and it has another Pokémon left, +1/8+1/16 with two or more kinds of hazard.
- **Stat drops on entry:** +1/16 when its Intimidate (against a physical attacker), Infernal Howl (against a special attacker), Stifling Aura or Menace (its Speed drop) lowers your Pokémon's stat as it comes in: the drop stays for its next Pokémon, and it can switch out and come back to do it again.
- **Weather wars:** +1/16 when the weather it brings (ability or shard) replaces weather that helps your Pokémon (a weather ability, or Water in rain, Fire in sun, Rock in sand, Ice in snow) with one that doesn't, -1/16 the other way round.

### Pivoting instead of switching
90% of the time, whenever it decides to switch (the 1-on-1 check above or [Smart switching](#smart-switching)), it first checks whether it can hit on the way out:
- it's faster than your Pokémon (counting paralysis, Trick Room and weather speed abilities; not on a speed tie)
- it knows U-turn or Volt Switch with PP left, and it isn't Disabled
- it isn't locked into another move (Encore or a Choice item)
- you aren't in the air or underground (it would miss, and not switch)
- the move can hit you: never Volt Switch into a Ground type or a Pokémon with Grounded, nor a move your ability makes you immune to

If so, it uses that move instead of switching. With both, it uses the one that does more damage. The Pokémon that comes in afterwards is picked the same way as after any U-turn.

### Teleport
In trainer battles Teleport switches the user out, and it always moves last (priority 0). A Pokémon that knows Teleport makes its switch decision (before your menu opens, like every switch decision) this way:
- if it would switch (the 1-on-1 check or smart switching) and a faster U-turn or Volt Switch can't do it, it uses Teleport 90% of the time and switches normally 10% of the time, so it isn't predictable
- otherwise it stays in

In the wild, Teleport escapes from a higher-level Pokémon, fails against a lower-level one, and works half the time at the same level.

### Smart switching
While picking its move, it also decides to switch out at the start of the turn when:
- it's locked into a move (Choice item or Encore) that:
  - is a status move
  - does nothing to your Pokémon (type or ability)
  - is not very effective
  - has no PP left
  - your likely switch-in resists or is immune to (by type): you'll likely switch out and have a healthy Pokémon it has seen that walls the move

  This applies at any HP.

These only apply when it has more than 1/4 of its HP. Otherwise it stays in and takes the hit:
- its Accuracy is at -2 or lower
- its main attacking stat (Attack for physical attackers, Sp. Atk for special ones; not a mixed attacker) is at -2 or lower and neither is boosted: 80% of the time
- it's cursed
- it's badly poisoned for 4+ turns: always below half HP, 50% of the time above
- it's seeded by Leech Seed: 30% each turn

For these five:
- It stays in if it can knock you out this turn. It still switches if you just used Protect or Substitute, or have an intact Focus Sash or Sturdy, because the knock-out isn't sure then.
- It stays in if it's already set up.
- Magic Guard Pokémon ignore curse, poison and Leech Seed.

The Pokémon it switches to is picked as below, counting your hit as it comes in. It has to win, or at least take more off your Pokémon than staying in would: it won't throw a Pokémon away just to leave.

### When it won't switch
It never switches out when:
- it's trapped:
  - Mean Look or Spider Web
  - Wrap, Fire Spin, Sand Tomb or Whirlpool
  - your Shadow Tag
  - your Arena Trap, unless it's a Flying type or has Levitate
  - your Magnet Pull, if it's a Steel type

  A Pokémon with Run Away escapes the three abilities, but not the moves.
- it has no other Pokémon left
- it's Smeargle: its moves (hazards, Fury Drive…) are what turn the battle, so it stays in and uses them. It's still replaced when it faints.
- it's a regular (non-boss) trainer who has already switched 5 times this battle (see [Boss and regular trainers](#boss-and-regular-trainers)).

Smart switching also doesn't happen at +2 or more in Attack, Sp. Atk, Defense or Sp. Def. The 1-on-1 check doesn't need this rule: it already counts its boosts.

### Boss and regular trainers
Every trainer uses the full AI described here. The only difference: a regular trainer (a class without `AI_BOSS_SWITCH` in `data/trainers/attributes.asm`) makes at most 5 voluntary switches per battle; bosses (and the Battle Tower) have no limit. Every trainer stays in anyway 10% of the time instead of a switch the 1-on-1 check wanted.

- The limit covers every switch the AI chooses (the 1-on-1 check, smart switching, and the 10% Teleport switch). After it, a regular trainer stays in and fights, and also won't use a pivot move or Teleport to leave.
- Pivot moves (U-turn, Volt Switch) and Teleport don't count toward the limit.
- Replacing a Pokémon that fainted is never limited.
- The chance and the limit are the constants `AI_BOSS_STAY_CHANCE` and `AI_NONBOSS_SWITCH_CAP` in `constants/battle_constants.asm`. To lift the limit for a trainer class, add `| AI_BOSS_SWITCH` to its line in `data/trainers/attributes.asm`.

### Which Pokémon it sends in
After a knock-out, U-turn, Volt Switch, Teleport, Baton Pass or a smart switch, it plays out the 1-on-1 for each Pokémon it could send in, after entry hazards and its entry ability. It picks:
1. the one that wins, losing the smallest share of its HP to your attacks (its own Life Orb and recoil costs left out; with the knock-out ability and Chaotic Boost bonuses above)
2. otherwise, the one that takes the biggest share of your HP off you (with its own hits: what your Pokémon pays for its hits, Life Orb and recoil, isn't counted, so one that faints before it moves takes nothing off)
3. if none of them can do anything to you:
   - the first Pokémon with a super-effective move against yours (skipping asleep ones)
   - otherwise, the first one that none of your Pokémon's moves hit super effectively (also skipping asleep ones)
   - otherwise, a random one

It won't send in a Pokémon whose entry ability would lower a stat your Contrary Pokémon would then raise to its benefit. Roar and Whirlwind bring in a random Pokémon.

### Playing around Rocky Helmet and Rough Skin
Your Pokémon punishes a contact move if it holds a Rocky Helmet or has Rough Skin (each hurts the attacker for 1/8 of its max HP, so both together 1/4). Neither works on a Magic Guard attacker or one holding Protect Pads. Contact means a physical move that touches the target, plus Drain Kiss; the exceptions are listed in `NonContactMoves` in `engine/battle/contact_recoil.asm`.

**Choosing a move:** a damaging contact move against your punisher gets a worse score for each punisher, and one more when its Pokémon is at or below 1/4 HP, where the recoil hurts most. So it prefers a special or non-contact move that does similar damage. Status moves and non-contact moves are never discouraged, and neither is anything from a Magic Guard Pokémon. It's a nudge, not a ban: other layers can still pick the move.

**The 1-on-1 check and switching:**
- Whenever a side's hit makes contact against a punisher, that side loses the recoil after it. This applies to both sides, so the AI also counts the recoil your Pokémon takes from its Rocky Helmet or Rough Skin.
- It checks the hit actually used that turn, not just the strongest move: a priority move that knocks out, a Gale Wings Flying move at full HP, a Hyper Beam or Giga Impact, and a forced first-turn move each count by whether that move makes contact. A strong non-contact move beside a weaker contact priority move only costs recoil on the turns it uses the contact one.
- Multi-hit moves take the recoil after every hit: Iron Dukes and two-hit moves count 2, and Multi Hit moves (Fury Strikes, Rock Blast) count the worst case for whoever takes the recoil, so the AI counts 5 hits when it uses one and 2 when your Pokémon does. This only changes the recoil and the Life Orb cost: the damage of a Multi Hit move is still counted as above (2 hits for the AI's, 3 for yours).
- The recoil can knock the attacker out, which ends the 1-on-1 for it. A Pokémon that would win with 1/8 HP to spare against a punisher loses to one with a Rocky Helmet *and* Rough Skin.
- The hit your Pokémon deals as the AI's Pokémon comes in counts too, so a punisher it switches into can hurt your Pokémon before the fight starts.
- So when it picks a Pokémon to send in or decides whether to switch, a Magic Guard Pokémon, or one whose strongest move doesn't make contact, loses less HP against your punisher and is preferred over a physical contact attacker. It can also be the reason a switch is worth it at all.

**Knock Off:** when a side's strongest move is Knock Off and the other Pokémon holds an item that can be taken (not Mail, no Sticky Hold), the 1-on-1 check takes that item on the first hit:
- a Rocky Helmet is gone before it can punish that hit, and for the rest of the fight
- Leftovers stops healing and a Focus Sash stops saving its holder
- the 1.5x Knock Off damage boost only counts on the first hit; later hits do about 2/3 of it
- a **Choice Band** or **Choice Specs** holder loses its 1.5x boost (when its strongest move is the physical or special one it boosts), so its hits do about 2/3. If it hasn't moved yet that turn, even that hit does
- a Pokémon **locked into one move by a Choice item** is freed when the item goes: it hits with its best move, worked out without the item. The check plays this out for both sides, so it can see that taking the item from a Pokémon stuck on a weak move frees it to hit harder
- a **Berry** that's taken can't be eaten
- a **Choice Scarf** holder loses its Speed boost, so the turn order is worked out again without it
- an **Unburden** Pokémon gets its +2 Speed when its item is taken, and the turn order is worked out again
- this works in both directions, so a Knock Off from your Pokémon also strips the AI's Pokémon

This is why a Knock Off user can win a fight against a Rocky Helmet or Focus Sash holder that other attackers lose, and it's picked as a switch-in for that reason. It's only modelled when Knock Off is that Pokémon's strongest move, and a forced first-turn Knock Off isn't. The move scoring still avoids Knock Off on an Unburden Pokémon, on top of this.

**What it doesn't model:** other items Knock Off takes (only the ones above count), and the freed Choice hit doesn't replace its priority, Gale Wings or recharge hits.

## Thinking time
All of this runs on the Game Boy at the start of the turn, behind the open battle menu: you can move the cursor meanwhile, and it never affects the choice. Fight opens the move list right away, and you can look through your moves there too. If you pick a move or another option before the AI is done, the cursor turns hollow and the game goes on once it is. (With Encore or no usable move, Fight waits as well.) (When your Pokémon is locked into its move there is no menu, so that turn just waits.) `tools/benchmark_ai.py` measures it over 55 fixed battles, chosen to be slow: full teams of six with four usable moves each and long stall matchups. There it takes about 41 frames (0.7 seconds) on average and 92 frames (1.5 seconds) at worst, when no move wins and it plays out set-up plans and every other Pokémon. It is much quicker when a move wins outright: then no switch is played out.

Those figures leave out the music and screen updates; with them the slowest of these turns takes 106 frames (1.8 seconds). `tools/benchmark_menu.py` measures what you wait after picking a move, with Fight pressed as soon as the menu opens: 46 frames on average and 103 at worst if you pick as soon as the list shows, 5 and 43 after one second in the list, and nothing you would notice after two.

Within one decision damage already worked out for the same situation is reused, each Pokémon's abilities are looked up once instead of on every hit, a longer set-up plan goes on from the shorter one, long fights with nothing special going on are played out in a quicker loop, and moves already known to fail aren't played out. None of this changes what the AI picks. The timings after each change, and the limit for new work, are in `docs/battle_audit.md`.
