## 1. Card and basic troop stats

A card can deploy multiple units, so **card count and elixir cost belong to the card**, while **HP, damage, and movement belong to each unit**. 

| Stat | What it controls |
| --- | --- |
| **Elixir cost** | What you pay to deploy the card. A cheap troop can be worth playing just to block one attack or pull a push off course. |
| **Card level** | Which level-scaled values apply, such as HP and damage. A small increase can let a troop survive an extra hit. |
| **Rarity and unlock arena** | Collection and progression information. |
| **Unit count and composition** | How many bodies spawn and which troop types they are. A group can surround a target, split lanes, or absorb several single-target attacks. |
| **Hitpoints** | How much damage the unit can take before dying. |
| **Shield hitpoints** | A separate pool on shielded units. 
| **Damage per hit** | How much damage one successful attack deals. A large single hit can remove a target before it attacks. |
| **Hit speed** | The time between attacks, measured in seconds. A lower number means faster attacks. |
| **Damage per second (DPS)** | For a simple repeated attack, `damage per hit ÷ hit interval`. Splash, bursts, ramping damage, and time spent moving can change actual damage output. |
| **Movement speed** | How fast the unit crosses the arena or closes a gap. The UI can show a label like *Fast* while the data has a numeric speed. |
| **Movement type** | Ground or air. This affects routing and which enemy attacks can target the unit. |
| **Targets** | Which enemies an attack can select, such as ground, air and ground, or buildings only. A flying troop can have a ground-only attack. |
| **Attack range** | How close the troop has to get to attack. Melee attacks have actual distances even when the UI uses Short, Medium, or Long. [Supercell melee range definitions][melee] |

## 2. Hidden and less visible combat stats

These values govern how a troop enters a fight, chooses a target, and delivers damage. Supercell balances them independently.

| Stat or rule | What it controls |
| --- | --- |
| **Deploy time** | The delay between playing the card and the troop becoming ready to act. This determines how late a defender can still intercept an attacker. |
| **Placement rules** | Where the card can be played. Some units, such as Miner, have special placement permissions. |
| **Spawn formation and offsets** | Where each body appears relative to the placement tile. Formation affects lane splits, surrounds, and how many bodies splash can hit. [RoyaleAPI pathfinding and formation notes][pathfinding] |
| **Sight range** | How far away the troop can acquire an eligible target. A unit can notice something outside its attack range and move toward it. A building-targeting troop can change course toward a building it detects. |
| **Target selection and retargeting** | Which eligible enemy the troop chooses and when it checks again. Public data exposes rules for checking after an attack, holding a target through a burst, and keeping a target through a transformation. |
| **Pathing** | How the troop reaches its target or advances while searching. Lane choice, arena geometry, and whether the troop can take a direct flying path all matter. [RoyaleAPI pathfinding notes][pathfinding] |
| **Collision radius** | The troop's physical footprint. This affects how bodies fit around each other and crowd at narrow crossings. |
| **Mass** | How easily the troop is displaced in body-to-body pushing. Supercell has increased mass specifically to make a unit harder to move. [Supercell mass example][mass] |
| **Knockback rules** | Which targets a particular hit can move and how far. Attacks can have different displacement values for heavy troops. Troop data also exposes pushback immunity flags. [Supercell heavy-troop knockback example][knockback] · [RoyaleAPI field reference][fields] |
| **First-hit delay and load time** | How quickly the first attack comes out after the troop reaches attack range. Some troops start with attack progress already loaded. |
| **Attack reset and reload rules** | What happens to attack progress after a target switch, interruption, or displacement. A documented example is knockback removing a Balloon's loaded attack progress. [RoyaleAPI attack timing][timing] |
| **Projectile speed and travel distance** | How long a shot takes to arrive and how far it can travel. Projectile travel distance can differ from the range at which the unit starts firing. |
| **Projectile width and splash radius** | Which nearby targets the shot can hit on its path or at impact. A troop can acquire one target and damage several. [Firecracker projectile attributes][firecracker-projectiles] |
| **Projectile pattern and hit rules** | How many shots fire, whether they spread, pierce, return, or chain, and whether a target can be hit again. Chain attacks can have their own jump range and target limit. |
| **Recoil** | How far the attacker moves itself when firing. That can move it out of retaliation range or change where it takes its next shot. [RoyaleTools Firecracker stats][firecracker] |

### How first-hit timing works

RoyaleAPI documents the loaded first attack as **first-hit delay = hit interval − loaded time**. If a troop attacks every **1.2 seconds** and starts with **0.8 seconds** loaded, it can release its first attack **0.4 seconds** after getting into range. Its next attack takes the full **1.2 seconds**. The unit first has to deploy, and a ranged shot can still take time to travel after it fires. Some troops have special initial-load rules. [RoyaleAPI attack timing][timing]

**Firecracker** has **8 tiles of sight range**, **6 tiles of attack range**, a **0.65-second first-hit delay**, and a **3-second interval between shots**. She also recoils **1 tile** when she fires. She can notice an enemy from farther away than she can shoot, fire relatively quickly once in range, then move backward and take longer to fire again. [RoyaleTools Firecracker stats][firecracker]

## 3. Stats tied to special mechanics

| Mechanic | Stats and rules it adds |
| --- | --- |
| **Splash, piercing, and chains** | Radius, width, travel length, target limit, jump distance, repeat-hit rules, and any distance-based damage. Evolved Executioner, for example, can deal different damage at close range. [Supercell Evolved Executioner announcement][executioner] · [Supercell Evolved Electro Dragon announcement][electro-dragon] |
| **Damage against towers** | Some attacks or abilities have separate Crown Tower damage. This lets them remain effective against defenders while dealing less damage to towers. Miner is a documented example. [Supercell Miner balance changes][miner] · [December 2026 balance changes][december] |
| **Charge, dash, or jump** | Distance needed to charge, minimum and maximum trigger ranges, travel speed, impact damage or radius, and what interrupts the move. Some moves grant invulnerability during travel. [Supercell charge and jump examples][jump] · [Supercell Boss Bandit announcement][executioner] |
| **Burst, reload, or ramping damage** | Shots per burst, time between shots, reload delay, damage stages, time to reach each stage, and when progress carries over or resets. Inferno Dragon Evolution can carry damage buildup across targets. [Supercell Inferno Dragon Evolution announcement][inferno-dragon] |
| **Periodic summons** | What spawns, how many per wave, first spawn delay, time between waves, and spawn positions. Witch has separate first-spawn and recurring spawn timings. [Witch attributes][witch] · [RoyaleAPI field reference][fields] |
| **On-deploy and on-death effects** | Trigger timing, damage, radius, knockback, target filters, and any units spawned. A deployment hit or death explosion can have its own damage rules. [Supercell spawn and jump examples][jump] · [Supercell death-damage example][death] |
| **Status effects, buffs, and healing** | Effect strength, duration, radius, tick interval for periodic effects, and which targets qualify. A slow can affect movement, attacks, or both. Supercell explicitly distinguished Ram Rider's movement snare from slowing attacks. [Supercell Ram Rider snare clarification][mass] · [Supercell healing and slow examples][august] |
| **Transformation or temporary form** | The trigger, replacement form, lifetime where applicable, and whether the unit keeps its target or heals on transition. [Cannon Cart reference][cannon-cart] · [RoyaleAPI field reference][fields] |
| **Manual Hero or Champion ability** | Activation cost, valid targets, damage or effect strength, range, duration, and whether it uses a cooldown or use limit. Supercell has used once-per-deployment abilities. [Supercell Hero ability rules][heroes] · [Supercell ability changes][august] |
| **Evolution** | How many card plays the evolution requires in battle, what stats change, and what passive or attack mechanic the evolved form gains. [Supercell Card Evolution guide][evolution] |