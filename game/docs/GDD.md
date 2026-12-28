# Chakra: Game Design Document

Version 1, 28 December 2026. Status of each part is marked **Built** (in the playable milestone 1) or **Planned** (designed here, not built yet).

## 1. The game in short

Chakra is an open-world action RPG for Roblox. You arrive in a land where the Great Wheel cracked, choose a bloodline and a force, and fight your way up six ranks. Fights are decided by timing and choices, not by level alone.

- **Players:** 13 and older, who like fighting games and long character growth. Up to 40 in a server.
- **Session:** one contract takes 5 to 10 minutes. A good evening is a rank trial or a boss.
- **Core loop:** take a contract, fight, earn points and marks, change your build, try something harder.

Four rules decide arguments:

1. **Skill first.** A level 5 player who parries well can beat a level 9 player who does not.
2. **Every choice costs something.** Rare blood costs starting points. Forbidden arts cost something for good.
3. **You always know what to do next.** The screen shows one useful next step at all times.
4. **Everything is ours.** No names, symbols, techniques or characters from any existing series.

## 2. What the reference videos taught us

The six CALAMITY videos were opened and studied as still frames, short frame sequences and transcripts. They were not watched continuously with sound, so nothing here claims how that game's combat *feels* or sounds. More detail is in [the video notes](../../sources/calamity-videos.md).

| What the videos show | The principle | What Chakra does with it |
|---|---|---|
| Creation in numbered steps with a point budget, a live body and a build summary | Limits make choices interesting | Seven steps, 10 points. Rare lineages cost up to 8 of them. **Built** |
| A "what next" panel on screen all the time | Never leave a player lost | The Next panel and one waypoint. **Built** |
| A skill tree as a constellation, with a list of what each skill needs | Show the goal before it is reachable | The art wheel, with each requirement in green or red. **Built** |
| Points in several stats, capped by grade | Rank matters more than grinding | Six stats, and each rank raises the cap. **Built** |
| Red shapes on the ground before a big attack, and a bright flash for a parry | A hit must be readable to be fair | Red shapes that fill up. Violet means it cannot be blocked. **Built** |
| Boss moves earned by beating a creature alone | Power with a story behind it | Echo arts, section 13. **Planned** |
| Vows: permanent costs for power | Drawbacks create identity | Forbidden arts, section 13. **Planned** |
| Raid cards with recommended grade, odds and rewards by wave | Tell people the risk before they start | Raid cards for group bosses. **Planned** |
| Contracts, jobs and bounties next to story quests | Different moods need different goals | Eight contract kinds. Five kinds plus the trial are **Built** |

## 3. World and story

**The Great Wheel.** Life, seasons and people once passed through one enormous wheel under the land. It cracked 212 years ago. Nobody agrees who did it.

**Chakra** is the turning that leaked out. Trained people can shape it into six forces. Those who take the oath to use it for others are called the **Sworn**.

**The Unturned** are dead who could not move on. They are not evil. They repeat the last thing that mattered to them, and it hurts people.

**The Lanternless** are outlaws who sell chakra taken from wheelstones. Each stolen stone makes more Unturned.

**The main question:** can the Wheel be mended, and who is spent to do it? Each settlement has a different answer, and the player's rank trials slowly show that all six are partly right.

**Mood:** dusk, wet stone, warm lanterns, tired people with dry humour. Dark, not cruel.

### Regions

| Region | Levels | What is there | Status |
|---|---|---|---|
| Lowmere Crossing | 1+ | Neutral hamlet: contract board, smith, Instructor Halvane, training yard, sparring ring, wheelstone | **Built** |
| The Drownwood | 1 to 6 | Dark forest, broken cart, second wheelstone, Mournlings | **Built** |
| Lake shore | 3 to 5 | Traces of the bell, Lantern Wretches | **Built** |
| The ruins | 6 to 10 | Husk Sentinels that went back to work | **Built** |
| Sunken chapel | 10 to 14 | Third wheelstone, Ossuin the first boss | **Built** |
| Ashlip Slopes | 14 to 22 | Lava fields and glass caves below Kaivara | Planned, M2 |
| The Tenfold Fen | 14 to 22 | Flooded forest around Thessimere | Planned, M2 |
| Rope Heights and Iron Steppe | 22 to 34 | Cliffs, storms, Oruun and Veyrhal | Planned, M3 |
| Orchard Deep and the Stair | 34 to 46 | Ilmarrow, Dunmarch, mines and hidden temples | Planned, M4 |
| The Axle | 50+ | Where the Wheel broke. World bosses | Planned, M5 |

Hidden places: every region holds one **sealed temple** (a puzzle and a duel, once for each character) and one **secret boss** that needs a strange condition. Example: Grandmother Heron appears on the lake only when a player stands there through a whole night without drawing a weapon.

## 4. Character creation (**Built**)

Seven steps with a live body on a stage. The server rolls three lineages, and checks every choice again.

| Step | Choices |
|---|---|
| Lineage | One of three rolled |
| Discipline | One of six |
| Origin | Ferryborn (marks and Grace), Foundling (Will), Deserter (starts with a blade), Apprentice (one more art point) |
| Appearance | 6 hairs, 8 hair colours, 4 faces, 6 eye colours, 6 skins, 3 outfits, 6 cloths, 4 accessories |
| Boons | 10 small advantages, 2 to 4 points each |
| Burdens | 5 weaknesses that give back 2 to 4 points, 6 at most |
| Name | 3 to 16 letters, checked by Roblox's text filter |

**The budget.** You have 10 points. A Common lineage costs 0, Uncommon 1, Rare 2, Epic 4, Legendary 6, Mythic 8. So a Mythic character starts with a stronger bloodline and almost no boons, while a Common one starts with three. This is how common lineages stay worth playing.

Planned: two more character slots (M2), more faces and clothes, body height.

## 5. Lineages (**Built**, awakenings planned for M4)

24 bloodlines in six rarities. Each has a permanent bonus, a combat trait, a visible sign, its own art (free at level 5) and an awakening. The roll odds are shown here and will be shown in the game before any reroll exists.

| Lineage | Rarity | Roll | Who they are | Trait | Art | Awakening |
|---|---|---|---|---|---|---|
| Ostrel | Common | 7% | Ferry-folk who never stopped rowing | +12% damage for 1.5s after a dash. | Oar Stroke | The Last Crossing: Dashes leave a current that allies ride |
| Brannic | Common | 7% | Quarry families with stubborn backs | Take 12% less damage while two or more enemies are close. | Wedge and Hammer | Load-Bearing: Blocked damage is stored and released by heavy attacks |
| Quillon | Common | 7% | Bodyguards nobody remembers hiring | +18% weapon damage for 3s after a perfect block. | Second Sheath | Name on the Ledger: Perfect blocks refund a dash |
| Merrin | Common | 7% | Midwives, bone-setters, night nurses | Below 35% health, 8% of the damage you deal heals you. | Warm Hands | Nobody Tonight: Once a fight, a fatal hit on an ally lands on you at half strength |
| Fennick | Common | 7% | Lamplighters who know every roof | +14% damage from behind. | Wick and Run | Every Lamp Lit: Leaving combat for a moment makes you unseen |
| Dusker | Common | 7% | Haulers who only work after dark | +8% damage while exactly one enemy is near. | Late Shadow | Long Shift: Your last weapon hit repeats itself as a shadow |
| Veshar | Uncommon | 5.3% | Kiln-keepers of Kaivara | +12% damage to burning enemies. | Open the Kiln | Glass Heart: Burns you cause turn to glass and shatter when they end |
| Ilmoren | Uncommon | 5.3% | Divers who hear bells underwater | Arts deal 14% more damage to soaked enemies. | Held Breath | Deep Bell: Soaked enemies share a part of each hit |
| Corvane | Uncommon | 5.3% | Messengers who read the letters | +12% damage while above 80% health. | Unsent Letter | Read Aloud: You see enemy cooldowns |
| Thornwick | Uncommon | 5.3% | Hedge-witches with patient gardens | +20% damage to rooted enemies. | Hedge Wall | Garden Gate: Rooted enemies feed you health |
| Harrowen | Uncommon | 5.3% | Field-breakers from the wind terraces | +18% damage to enemies in the air. | Turn the Field | No Ground: Air combos no longer cost stamina |
| Sablewright | Rare | 3.4% | Scribes whose ink argues back | +12% weapon damage for 3s after using an art. | Struck Line | Second Draft: The first art in each fight is copied by ink |
| Orrin | Rare | 3.4% | Clockless people with perfect timing | Above 60 Flow, cooldowns started run 15% shorter. | Half Beat | The Rest Between: Four on-beat hits stop time for a blink |
| Calderis | Rare | 3.4% | Born during eruptions, calm since | Below 35% health, +20% damage. | Old Anger | Second Birth: Low health no longer slows guard recovery, and hits leave magma |
| Vantrel | Rare | 3.4% | Struck twice and proud of it | +13% damage to shocked enemies. | Third Strike | Standing Bolt: Your dash becomes a bolt that hits everyone between |
| Nyssara | Rare | 3.4% | Perfumers, poisoners, same shop | 7% of damage to bleeding enemies heals you. | Sweet Air | Last Note: Status effects jump to the next enemy on death |
| Cinderveil | Epic | 2.25% | Dancers who burned their stage | +18% art damage for 1.5s after a dash. | Seven Veils | Encore: Two dash charges, and dashes repeat your last art at a third |
| Hallowmere | Epic | 2.25% | Drowned once, came back polite | 10% of damage heals you while two or more enemies are near. | The Room Fills Up | Below: You fight inside a bubble of slow water |
| Ravelin | Epic | 2.25% | The wall that learned to walk | +30% damage for 3s after a perfect block. | Portcullis | Fifth Wall: Blocks raise a wall that allies can stand behind |
| Syrinthe | Epic | 2.25% | Singers hired for funerals | Above 60 Flow, +15% art damage. | Low Hymn | Choir of One: Allies share your Flow |
| Eidolaine | Legendary | 1.75% | Two people, one name | +16% damage for 3s after using an art. | The Other One | Introduce Us: Your double fights beside you for 20s |
| Torvahn | Legendary | 1.75% | Last grandchildren of the giants | +14% damage while two or more enemies are near. | Grandfather's Step | Full Height: Grow to twice your size; dodges become steps that shake the ground |
| Anavere | Mythic | 1% | Those the Wheel forgot to turn | Below 35% health, take 22% less damage. | Again, From Here | One More Turn: Once a day, return to where you stood ten seconds ago |
| Umbrecourt | Mythic | 1% | A royal house with no kingdom | +24% damage from behind. | Court Is Held | Coronation: Shadows of defeated enemies kneel, then fight |

**Lineage progress (M4).** Each lineage has five memories, found by doing what that family was known for. Ostrel players row strangers across the lake; Quillon players win duels. Each memory improves the lineage art. The fifth starts the awakening deed.

**Visual identity.** Today each lineage has its own colour on sash, scarf and name. The body signs in the data (glowing scars, a silver eyebrow, grey hands) come in M2.

## 6. Ranks and growth

| Rank | Level cap | Stat cap | How you get it | What it opens | Status |
|---|---|---|---|---|---|
| Kindled | 10 | 30 | Start | Basic arts, hamlet contracts | **Built** |
| Threaded | 20 | 55 | Level 8, 300 renown, beat Halvane | Ultimates, the Drowned Bell | **Built** |
| Sworn | 30 | 80 | Level 20, 1,200 renown, a settlement's oath trial | Faction, second discipline, vows | M2 |
| Bound | 40 | 105 | Level 30, 3,500 renown, a trial in pairs | Awakening deeds, faction war | M4 |
| Ascendant | 50 | 130 | Level 40, 8,000 renown, a trial alone against your own echo | Fusions, forbidden arts | M4 |
| Wheelborn | 60 | 150 | Level 50, 16,000 renown, 12 places in each server group, held by duels | The Axle, titles on the world map | M5 |

- **Level** gives 8 stat points and 1 art point.
- **Stats:** Might (weapon damage), Vigor (health), Grace (stamina), Focus (art damage), Depth (chakra), Will (guard). At the first cap of 30, a stat gives about 20% damage or 60 health. That helps, but it does not replace a parry.
- **Mastery** grows only when an art hits. It opens stronger arts in the same discipline.
- **Renown** is your name in the world. It opens trials and cannot be spent.
- **Marks** are the currency.
- **Resets** are free until level 5, then cost marks.
- **Titles** are earned by deeds and worn over your name. The first is Bell-Breaker. **Built**
- **Achievements** (M2) are lists of deeds that give titles and clothes, never damage.
- **Training** (M2): five short exercises at trainers, such as parrying a bell rhythm. Each gives a daily first-time bonus and no more, so nobody has to grind them.

**Pace target:** level 8 in about 90 minutes, first boss in about 3 hours, Bound in about 40 hours. These are targets. Only the first steps were measured, by a test bot.

## 7. Disciplines (**Built**)

Six forces with five arts each. An art goes in one of five slots.

| Discipline | Basic | Defensive | Mobility | Advanced | Ultimate |
|---|---|---|---|---|---|
| **Flame**. Pressure. Burns keep working after you step away. | Cinder Fan: Sweep a sheet of embers in front of you. | Banked Coals: Take 25% less damage for 5s. Anyone who strikes you catches fire. | Spark Step: Rush through enemies and leave them burning. | Kiln Breath: Turn the ground ahead into a furnace for 5s. | Noon Without Shade: Everything near you sees noon at once. Cannot be blocked. |
| **Tide**. Control. Slow them, drag them, outlast them. | Undertow Line: A rope of water that drags what it hits to you. | Stillwater: Heal yourself and allies near you for 16% of health over 4s. | Slipstream: Glide a long way. Enemies you pass are soaked. | Drowning Ring: A closing ring of water that pulls everyone in. | The Sea Remembers: The old shoreline returns for 7s. Enemies in it are soaked and crushed. |
| **Gale**. Air. Launch first, answer questions later. | Paper Wind: Three folded blades of air in a narrow fan. | Empty Sleeve: The next 2 hits within 4s pass through you. | Long Breath: Leap up and forward, high enough to reach launched enemies. | Upturn: Throw everyone around you into the air. | Sky Comes Down: The whole weight of the air lands ahead of you. Cannot be blocked. |
| **Stone**. Weight. Break the guard, then the person. | Cairn Fist: A stacked blow that cracks guards. | Standing Stone: For 5s take 35% less damage and you cannot be staggered. You move slowly. | Landslide Shoulder: Charge with your shoulder and carry the hit through. | Fault Line: A long crack in the ground. Blocking does not help. | Mountain's Verdict: Drop the idea of a mountain on the ground in front of you. |
| **Storm**. Tempo. Short cooldowns, thin margins. | Needle Arc: A quick needle of lightning. | Static Coat: For 5s attackers are shocked and your cooldowns run 20% faster. | White Thread: Cross the gap in a blink. | Rod and Ground: Plant a rod. Lightning looks for it every second for 5s. | Veyr's Question: One line of light, asked once. Cannot be blocked. |
| **Nature**. Patience. Hold them still and take what they had. | Briar Cast: Briars run along the ground and hold feet still. | Barkskin: Heal 10% of health over 5s and take 15% less damage. | Vine Swing: A vine takes you up and over. | Gravebloom: Flowers that drink from enemies and feed you. | The Orchard Wakes: Roots rise from an orchard that is no longer there. |

**Learning order:** Basic at level 1, Defensive at 2, Mobility at 3, Advanced at 6 after the Basic one, Ultimate at 10 with rank Threaded and mastery 4. Ultimates also need 60 Flow, so they are earned inside a fight.

### Reactions (**Built**)

Effects from different players combine. This is why groups want mixed disciplines.

| Reaction | How | Result |
|---|---|---|
| Conduct | Storm on a soaked enemy | 30% more damage and shock |
| Scald | Flame on a soaked enemy | 45% more damage |
| Wildfire | Flame on a rooted enemy | 15% more damage and a long burn |
| Fan | Gale on a burning enemy | 20% more damage, and the fire spreads |
| Shatter | Stone on a fractured enemy | 20% more damage, and the guard breaks |
| Overgrow | Nature on a soaked enemy | 10% more damage and a root |

### Fusion disciplines (M4)

From rank Sworn you hold a second discipline. At Ascendant, two mastered forces can become one new one. You keep both, but the fusion takes your ultimate slot.

| Fusion | From | Idea |
|---|---|---|
| Glass | Flame + Stone | Walls that cut whoever breaks them |
| Steam | Flame + Tide | Fog that hides you and scalds others |
| Ash | Flame + Nature | Burn your own summons to heal |
| Ice | Tide + Gale | Slow, then stop, then shatter |
| Thunderhead | Storm + Gale | A cloud that follows you and strikes on the beat |
| Magnet | Storm + Stone | Pull weapons and armour |
| Mire | Tide + Stone | Ground that swallows dashes |
| Bloom | Storm + Nature | Seeds that grow each time something is shocked |

## 8. Combat (**Built**)

| Action | Key | What it does | Risk |
|---|---|---|---|
| Strike | Left mouse | 3 to 5 hits in a chain, by weapon | The pause after the last hit |
| Heavy | R | Slow, drains guard | Easy to parry |
| Launcher | Space + strike, from the second hit | Throws the enemy up; follow and strike in the air | Ends your chain |
| Block | F | Takes guard, not health, from the front | Guard can break: 1.6 s stunned |
| Feint | Right mouse during the raise of a swing | Calls the swing off and baits a perfect block | 12 stamina |
| Perfect block | F at most 0.22 s before the hit | Stuns the attacker for 0.95 s, gives 18 Flow | Mashing does not work: a second press within 0.65 s cannot parry |
| Dash | Q | 17 studs, cannot be hit for 0.24 s | 20 stamina, 1.1 s wait |
| Sprint | Shift | Faster running | Stamina |
| Arts | 1 to 5 | Section 7 | Chakra and cooldown |

**The beat.** Each strike has a moment when the next one is ready. Press in that moment (0.13 s) and the chain builds up to four stacks, each with 8% more damage and more Flow. A small ring on screen closes on the moment. Pressing late is still fine, so beginners lose nothing.

**Weight.** Both fighters stand still for a moment when a blow lands: 0.08 s for a light one, 0.16 s for a heavy one. The blow that ends a fight turns the picture grey for an instant. All camera effects can be turned off.

**Flow** is the wheel in the corner. It fills when you hit, parry and keep the beat, and drains when you do nothing or get hit. It pays for ultimates.

**Fairness:** a stun cannot be chained for ever. After 3.2 seconds of stun you are protected for a moment. At most two normal enemies attack one player at once, with a second between attacks. Violet shapes cannot be blocked, only dodged.

**Player against player** is on only in the sparring ring today, at 60% damage. Open areas with bounties come in M3.

**Numbers for tuning** live in one file, `src/shared/Config.luau`.

## 9. Weapons

| Weapon | Style | Status |
|---|---|---|
| Bare hands | 5 fast hits, every third drains guard | **Built** |
| Ferryman's Blade | Even, last cut opens a wound | **Built** |
| Reed Spear | Long and narrow | **Built** |
| Heron Edge (katana) | Many quick cuts, some of them double | **Built** |
| Gravewarden (great blade) | Slow and wide, breaks guards | **Built** |
| Twin hooks (dual) | Fast; heavy pulls you to the enemy | M2 |
| Bell staff | Wide sweeps that give allies Flow | M2 |
| Reed bow (ranged) | Weak up close; a held shot on the beat pierces | M2 |

Weapons change moves, not only numbers. Better weapons in later milestones add one new behaviour and at most 15% damage over the starting set.

## 10. Builds

Stats, lineage, boons, weapon and five art slots make the build. Seven that work with this design:

| Build | Example |
|---|---|
| Aggressive | Calderis, Flame, blade. Stay under 35% health on purpose |
| Defensive | Ravelin, Stone, spear, high Will. Block, parry, answer |
| Mobility | Ostrel, Storm, bare hands, Light Feet. Damage comes after each dash |
| Combo | Orrin, Gale, bare hands. Keep the beat, launch, stay in the air |
| Support | Merrin, Tide or Nature, high Depth. Heal and soak targets for others |
| Ranged | Ilmoren, Tide, high Focus. Soak first, then arts |
| Burst | Sablewright, Flame, blade. Fill Flow, then ultimate and heavy |

No trait or boon gives more than 30% damage, and most need a condition. Mixing many small bonuses is worth less than playing one condition well.

## 11. Contracts and events

You hold one contract at a time. A contract that is not among your last three pays 40% more, so variety pays better than repeating the best one. Everyone who did at least 5% of an enemy's damage gets full credit.

| Kind | Example | Status |
|---|---|---|
| Elimination | Quiet the Wood, Empty Armour | **Built** |
| Retrieval | Lamp Oil | **Built** |
| Investigation | Who Rang It? Find three traces, press J to sense them | **Built** |
| Survival | Hold the Stone, four waves | **Built** |
| Boss | The Drowned Bell | **Built** |
| Trial | Trial of the Thread, a duel for rank | **Built** |
| Escort | Walk a ferryman's children home; they stop at everything | M2 |
| Protection | Keep three lamps lit through the night | M2 |
| Exploration | Draw a map of a cave from memory for the Archive | M2 |

**World events (M3).** *The Unlit Hour:* every 40 minutes one region goes dark and the Unturned there get stronger and pay double. *Wheelquake:* a crack opens and everybody on the server can close it together. *Caravan:* two rival settlements need opposite outcomes from the same wagon.

**Secret missions (M3)** are never on the board. They start from odd actions, such as ringing the chapel bell with no weapon in your hands.

## 12. Settlements, factions and politics (M2 to M5)

Lowmere Crossing is neutral and built. The six settlements exist today as entries in the World menu.

| Settlement | Force | Look and culture | Leader | Economy | Trains | Rival / ally |
|---|---|---|---|---|---|---|
| Kaivara | Flame | Glass city on a volcano's lip. Judges by craft | Potter-General Ishka Renn | Glass and weapons | Heavy attacks | Thessimere / Oruun |
| Thessimere | Tide | Stilt library over a flooded forest. Remembers every debt | The Tenth Archivist | Maps, loans, secrets | Healing and control | Kaivara / Ilmarrow |
| Oruun | Gale | Rope bridges and kites. Gossip is a trade | Rope-Mother Sael | News and transport | Air combos | Veyrhal / Kaivara |
| Veyrhal | Storm | Iron spires. Every quarrel ends in a duel | Justice Marrek Doan | Bounties and duels | Parry and tempo | Oruun / Dunmarch |
| Ilmarrow | Nature | A grown city. Heals anyone, forgives nobody | Gardener Wen Asper | Medicine and food | Support | Dunmarch / Thessimere |
| Dunmarch | Stone | Halls down into a mountain. Counts in centuries | The Stair Council | Ore and banking | Guard | Ilmarrow / Veyrhal |

- **Oath.** At rank Sworn you may swear to one settlement. You can leave, but half your standing there is gone.
- **Standing** goes from -3 to +5 with each settlement. Helping one lowers its rival by a third as much. It changes prices, contracts, how guards act and who will teach you.
- **Border war (M4).** Each weekend two rivals fight over a region through contracts, duels and one battle with 20 on each side. The winner sets the tax and the flags there for a week.
- **Votes (M4).** Sworn members choose one of two laws each week, such as open or closed gates.
- **Tournaments (M3).** *The Quarrel* in Veyrhal: 16 players, best of three, stats set equal for everyone. Rewards are titles and looks.

## 13. Bosses, awakenings and forbidden arts

### Bosses

Every boss has a trick you learn, at least three phases, and a reason to be there.

- **Ossuin, Keeper of the Drowned Bell (Built).** A wide arm swing, a pull towards him, and the Toll: a ring that crosses the room and must be dashed through. At 66% he calls three Mournlings and throws water. At 33% he speeds up, calls two Lantern Wretches and floods the ground under you.
- **The Kiln Bride (M2).** Her glass armour can only be cracked by her own fire.
- **Rope-Eater (M3).** Fought on a bridge that gets shorter.
- **The Eleventh Archivist (M3).** Copies the last art each player used.
- **Your own echo (M4).** Uses your saved build against you.
- **The Hub (M5).** A world boss with 40 players and three places to hold at once.

**Echo arts (M3).** Beat a boss alone at your level and you may take one weaker version of its move. You can hold one echo.

### Awakenings (M4)

At rank Bound a lineage can wake. Each has a deed, not a drop, so luck plays no part. An awakened form lasts 25 seconds, needs full Flow, and leaves you with no Flow gain for 60 seconds after it.

### Forbidden arts (M4)

Taught by the Lanternless. Each has a price that stays until you give the art up in a temple.

| Art | Power | Price |
|---|---|---|
| Borrowed Hour | Undo the last 4 seconds of your own life | Your maximum health is 12% lower |
| Hollow Hand | Your heavy ignores guard | You can no longer parry |
| Lamp of Others | Take an ally's cooldowns as your own | You cannot be healed by others |
| Unspoken Name | Ten seconds unseen by anyone | Your name turns red, and anyone may hunt you |
| Wheelbreaker | An ultimate that needs no Flow | Every use removes 1 point from a random stat until you rest a day |

You can carry one. Settlements with standing +3 or higher react when they learn of it.

## 14. Interface

Dark ink panels, bone text, thin gold lines, and one symbol everywhere: the wheel. Built for 1280 x 720 and scaled to the window.

| Screen | Contents | Status |
|---|---|---|
| Combat HUD | Health, chakra, stamina, guard, Flow wheel, five arts with cooldowns, experience, effects, combo, beat ring | **Built** |
| Next panel and waypoint | The one or two best next steps, with distance | **Built** |
| Character | Six stats, results in numbers, next rank | **Built** |
| Arts | The wheel of arts, needs, slots | **Built** |
| Contracts | Steps, rewards, why something is locked, Locate | **Built** |
| World | Wheelstone travel, places, settlements | **Built** as a list. A drawn map comes in M2 |
| Lineage | Bonus, trait, sign, awakening, your boons | **Built** |
| Weapons | Your weapons and the smith | **Built**. Becomes a full inventory in M2 |
| Settings | Shake, numbers, beat ring, delete character | **Built**. Volume and key changes in M2 |
| Notifications | Toasts, banners for level, rank and contracts, spoken lines | **Built** |

Access: the game follows the device's reduced motion setting. Warnings differ in shape and brightness as well as colour. Touch and gamepad controls exist but were not tested on real devices.

## 15. Economy and money

- **Marks come in** from contracts and enemies. **They go out** through weapons and resets, later through travel, taxes, clothes and homes. Target: a player spends about 80% of what they earn.
- **No trading** until M3, then only looks and materials, with a log of each trade.
- **What we will sell:** clothes, weapon looks, extra character slots, emotes.
- **What we will never sell:** stats, arts, marks, or lineage rolls. Paid random rolls also bring extra platform rules on showing odds and age limits, and they would break the promise that skill comes first.

## 16. Roadmap

| Milestone | Contents | Done when |
|---|---|---|
| **M1 Foundation (this one)** | Creation, combat, 6 disciplines, 24 lineages, 5 weapons, 8 contracts, 4 enemies, 1 boss, first rank trial, saving, menus | A new player can go from creation to beating Ossuin |
| M2 First settlements | Kaivara and Thessimere, rank Sworn, second discipline, three weapons, escort, protection and exploration, inventory, drawn map | 20 testers, and 40% come back the next day |
| M3 The living world | Oruun and Veyrhal, events, tournaments, echo arts, open player fights, secret missions | 40 players in a server at a steady 60 updates a second |
| M4 Awakening | Ilmarrow and Dunmarch, awakenings, fusions, forbidden arts, border war | Every lineage wins 45 to 55% of equal duels |
| M5 The Axle | Wheelborn, world bosses, story end | |

**Biggest risks.** Balance across 24 lineages needs real players. The art budget for six settlements is the largest cost in the plan.
