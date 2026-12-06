# Driftlands: Game Design Document

## Overview

Driftlands is a single-player, top-down 2D game about gathering, crafting and automation, made in Godot 4.7. You start with nothing on a small island, gather by hand, build machines that take over that work, then unlock new islands and beat the boss.

- **Pitch:** every resource you collect by hand today becomes a machine doing it for you tomorrow.
- **Inspiration:** Forager's gather, craft and unlock-islands loop. Factorio-style automation, but casual.
- **Team:** Gert M. Eljas (producer), Tanel Metshein (programmer), Andre Olonen (game designer), Argo Luur (artist).
- **How to read this doc:** **Built** means it works in the prototype on `main` today. **Planned** means it is the design for the MVP and is not in the game yet.

## Rules & mechanics

The player moves on one grid of islands and does everything with one button: left click swings, opens or places, depending on what is held and what is under the cursor.

1. **Movement (Built).** W A S D, 70 px/s. Water blocks you. You stand still while a menu is open, but the game keeps running: skeletons still move and can hurt you, and machines keep working. This is a deliberate decision, not a bug (no pause).
2. **Gathering (Built).** Left click swings toward the cursor in 4 directions. The mouse is a small X with a dotted line from the player, and the target gets a white outline and L corners. Once damaged, trees, rocks and enemies show a health bar above them. Trees, rocks and enemies take 3 hits by hand, 2 with the matching stone tool. Iron rocks take 4 hits and gold rocks 5. Iron tools hit for 3: the iron pickaxe breaks a rock in 1 swing and an iron or gold rock in 2, and the iron sword kills a skeleton in 1.
   - A tree gives 3 wood. A rock gives 3 stone. An iron rock gives 2 iron ore. A gold rock gives 2 gold ore. A berry bush gives 2 berries in 1 swing.
   - **Tools:** the axe is strong against trees, the pickaxe against rocks and the sword against enemies. Anything else does 1 damage.
3. **Regrowth (Built).** Every 6 s a tree, rock, iron rock, berry bush or gold rock grows on a free cell, up to 14 per island (berry bushes only on island 1, gold rocks only on island 2, nothing on island 3). You can't run out.
4. **Inventory (Built).** 32 slots: 8 hotbar + 24 bag. Same items stack.
   - Drag to move, swap or merge. Shift+click sends a stack across. Right click splits it.
   - **Sort** orders the bag only, so your hotbar layout stays.
   - New tools, buildings and food go to the hotbar, resources to the bag.
5. **Crafting (Built).** Q opens a separate crafting screen with categories (Tools, Weapons, Buildings, Machines, Resources, Food), a search box and favorites. Pick a recipe to see what it needs; missing items show in red.
   - Ingredients are taken when you queue. Each item takes its craft time.
   - Cancelling a job gives the ingredients back.
6. **Buildings (Built).** Select a building in the hotbar and click a cell to place it. A green ghost means it can go there, red means it is blocked or too far.
   - Click a placed machine to open its screen. **Pick up** returns it with its contents.
7. **Furnace (Built).** Burns wood (8 s per piece) only while smelting. 2 iron ore make 1 iron ingot in 4 s. The screen says why it is idle.
8. **Automation (Built).** A drill next to a rock or iron rock mines 1 piece every 6 s, forever, without using the rock up. It pushes the piece into a machine next to it, otherwise keeps it in its own slot.
   - **The chain:** iron rock → drill → furnace → ingots. You only bring wood and collect ingots.
9. **Health, combat and food (Built).** 5 hearts. An enemy touching you takes 1 heart. Hold berries and click while you are missing hearts to eat one: +1 heart. At full hearts the click swings as usual.
10. **Respawn (Built).** At 0 hearts you respawn at your base on the starting island with full hearts and keep your inventory. Penalty: you lose 10% of your coins.
11. **Islands (Built for island 2).** You reach new islands by building a bridge to them. You craft bridge blocks in the crafting menu for coins (2 coins each, 1 s) and place them on water next to land, one block per cell, until the gap is closed (5 blocks to island 2, 5 more to island 3). Island 3 is the boss arena: nothing grows back there and no skeletons spawn.
12. **Coins and the Market (Built).** Enemies drop coins. The Market (10 wood + 10 stone) buys items: put a stack in its slot, pick an amount on the slider and press Sell. It pays wood 1, stone 1, iron ore 3, iron ingot 8, gold ore 10, gold ingot 25, berries 1 coin each.
13. **Droids (Built).** Place a droid on an island and it gathers there by itself: it flies to the nearest tree or rock on that island, hits it once a second, and once it carries 10 items it flies to you and hands them over. With nothing to do it hovers next to you. It flies, blocks nothing and can't be hurt; two droids never work the same tree or rock.
    - **No screen clutter:** the Droids menu (R) counts your droids per island, shows what they are doing, draws them all Normal, Small or Hidden (hidden ones keep working), and calls them all back into your inventory with what they carry.

## Goals and end states

You win the prototype by defeating the boss on the third island. You cannot lose for good: dying only sends you back to your base.

- **Long-term goal:** grow from a stranded survivor into a builder whose islands run on machines and droids.
- **Short-term goals** lead you there:
  - Craft your first tools.
  - Get the drill → furnace chain running.
  - Earn coins for the bridges.
  - Build an iron sword strong enough for the boss.
- **Win (Built):** defeat the Stone Golem. A "You beat Driftlands!" screen shows your play time and the Golem core. **Keep playing** closes it, and your islands, machines and droids keep running.
- **Lose (Built):** there is no game over. At 0 hearts you respawn at your base on the starting island with full hearts. You keep your inventory, your machines and your islands, and lose 10% of your coins. Death costs a walk back and a few coins, never your progress (the one-pager's fair respawning).

## Game resources and objects/items

The prototype has 6 resources and 12 craftable items, all 12 built. Numbers for planned items are first proposals for Andre to balance.

**Resources**

| Resource | Where it comes from | Used for | Status |
| --- | --- | --- | --- |
| Wood | Trees, 3 per tree | Tools, furnace fuel (8 s each) | Built |
| Stone | Rocks, 3 per rock | Tools, furnace, drill | Built |
| Iron ore | Iron rocks, 2 per rock; a drill | Smelted into iron ingots | Built |
| Gold ore | Gold rocks on island 2, 2 per rock; a drill | Smelted into gold ingots | Built |
| Berries | Berry bushes on the starting island, 2 per bush; they grow back there | Food: restores 1 heart; sells for 1 coin | Built |
| Coins | Enemies; selling at the Market | Bridge blocks (crafted for coins) | Built |

**Craftable items**

| Item | Recipe | Made in | What it does | Status |
| --- | --- | --- | --- | --- |
| Stone axe | 3 wood + 2 stone | Hand | Chops trees in 2 hits | Built |
| Stone pickaxe | 3 wood + 3 stone | Hand | Mines rocks in 2 hits | Built |
| Stone sword | 2 wood + 3 stone | Hand | Kills skeletons in 2 hits | Built |
| Furnace | 8 stone + 2 wood, 5 s | Hand | Smelts ore into ingots, burns wood | Built |
| Iron ingot | 2 iron ore, 4 s | Furnace | Drill and iron gear | Built |
| Drill | 3 iron ingots + 6 stone, 6 s | Hand | Mines a rock next to it forever and feeds a machine next to it | Built |
| Gold ingot | 2 gold ore, 5 s | Furnace | Droid; sells for 25 coins, the most of anything | Built |
| Iron pickaxe | 3 iron ingots + 2 wood, 4 s | Hand | Rocks in 1 hit, iron and gold rocks in 2 | Built |
| Iron sword | 3 iron ingots + 2 wood, 4 s | Hand | Kills skeletons in 1 hit; needed to beat the boss | Built |
| Market | 10 wood + 10 stone, 5 s | Hand | Sells items for coins (slider and Sell button) | Built |
| Bridge block | 2 coins, 1 s | Hand | Placed on water next to land; 5 make the bridge to island 2 | Built |
| Droid | 2 iron ingots + 1 gold ingot, 6 s | Hand | Gathers on its own island and brings you the items | Built |

**World objects:** trees, rocks, iron rocks and gold rocks can be harvested and grow back. A drill turns any rock next to it into an endless deposit.

## NPCs and enemies

The prototype has one helper (the droid), one enemy (the skeleton) and one boss (the Stone Golem). All three are in the game.

| Character | Where | Behaviour | Health and damage | Drops | Status |
| --- | --- | --- | --- | --- | --- |
| Droid (helper) | Works on the island where you place it; idle, it hovers next to you | Flies to the nearest tree or rock on its island, hits it once a second, brings you 10 items at a time, repeats. Shrunk, hidden or called back from the Droids menu (R) | Can't be hurt | — | Built |
| Skeleton (enemy) | Spawns on any land, bridges included; starts on island 2 around the gold rocks | Wanders. Within 5 cells it chases you; touching you costs 1 heart, then it backs off 1 s | 3 hits by hand, 2 with a stone sword, 1 with an iron sword | 2–4 coins | Built |
| Stone Golem (boss) | Island 3, alone in an arena; asleep until you come within ~6 cells | Walks after you. Up close it slams: a red circle fills under it for 1 s, then 2 hearts to anyone inside. Further away it throws a boulder at where you stand; a shadow marks the spot 1 s ahead, 1 heart. 1.6 s between attacks. At half health it calls 2 skeletons, once. If you die or leave the island it heals, the skeletons it called go away, and it goes back to sleep. A boss bar shows its health while awake | 30 health; only the iron sword (3 per hit, 10 hits) hurts it, other hits clink | Golem core (the win) and 50 coins | Built |

- **Balanced combat curve:** skeletons on later islands get more health instead of new enemies being added. The Golem is tuned for a player with an iron sword and about 10 berries.
- **Optional NPCs** with quests and lore are in the one-pager but out of scope for the prototype.

## Unlockable abilities

In the prototype you unlock abilities through items, not skill points. Each new material opens the next tool, machine or island. The XP and skill trees from the one-pager come after the prototype.

| Ability | How you unlock it | What it lets you do | Status |
| --- | --- | --- | --- |
| Faster gathering | Craft a stone axe or pickaxe, then an iron pickaxe | Trees and rocks in 2 hits instead of 3; rocks in 1 with iron | Built |
| Building | Craft a furnace | Place buildings and smelt ore into ingots | Built |
| Automation | 3 iron ingots for a drill | Endless ore with no clicking | Built |
| Selling | Build a Market | Turn spare items into coins | Built |
| New island | Coins for a bridge | Reach island 2 (gold, skeletons), then island 3 (the boss) | Built |
| Helpers | A gold ingot for a droid | Gathering happens without you | Built |
| Boss fight | Craft an iron sword | Damage the Stone Golem | Built |
| Skill trees | XP from gathering and combat | Boost gathering, combat or automation | After the prototype |

## Core loop

![Core loop: 1 gather by hand, 2 craft, 3 automate, 4 earn coins, 5 unlock an island, 6 rarer resources, then repeat at a larger scale. At 0 hearts you respawn at base, keep your items, lose 10% of coins and go again.](core-loop.png)

Steps 1 to 6 repeat on every island, each time with rarer resources and more machines. Dying never breaks the loop: you respawn at your base and go again.

## Progression

Progression runs through 5 stages over 3 islands. Each stage adds one new mechanic, and one item or goal opens the next stage.

| Stage | Island | What's new | New items | Challenge | Unlocks the next stage |
| --- | --- | --- | --- | --- | --- |
| 1. Stranded | 1: Starting island | Gathering by hand, inventory, crafting | Stone axe, pickaxe, sword | Everything is slow by hand | 8 stone + 2 wood for a furnace |
| 2. Smelting | 1 | Placing buildings, fuel, smelting | Furnace, iron ingot | Keeping the furnace fed with ore and wood | 3 iron ingots for a drill |
| 3. Automation | 1 | Machines feeding machines | Drill, Market, coins | Laying out rock → drill → furnace; earning coins | Coins for the bridge to island 2 |
| 4. Expansion | 2: Gold island | Combat, health, respawn, a second resource | Gold ore, gold ingot, droid, iron pickaxe | Skeletons chase you; dying sends you home | Iron sword + coins for the bridge to island 3 |
| 5. The boss | 3: Golem island | Boss fight | Iron sword, berries for healing | Stone Golem: telegraphed slams, thrown rocks, summoned skeletons | Defeat it to win |

The resource you gather by hand in one stage is automated in the next. Iron ore is mined by hand in stage 2 and by drills from stage 3. Gold is mined by hand on island 2 until the droid takes over.

## Prototype status

All 7 MVP goals are done: the inventory, 5 resources and 12 craftables, the automation chain, 3 islands, the droid, the enemy and boss, and respawn.

| MVP goal (one-pager) | Status |
| --- | --- |
| Basic inventory with sorting and stacking | Done |
| 5–6 resources and about 10 craftables | Done: 5 resources (wood, stone, iron ore, gold ore, berries) and 12 craftables |
| One working automation chain (drill → furnace → ingots) | Done |
| 2–3 islands | Done: 3 islands, joined by bridges bought with coins |
| One droid with "no screen clutter" | Done |
| 1 basic enemy and 1 boss | Done: the skeleton and the Stone Golem |
| Respawn at base on death | Done |

**Next implementation steps,** in order, each one pull request:

- [x] Health, the skeleton chasing and hitting you, respawn at base
- [x] Coins, the Market and berries
- [x] Island 2 with gold rocks, the bridge and skeletons (gold ingot and iron gear done too)
- [x] The droid and the Droids menu
- [x] Island 3 and the Stone Golem, and the win screen

**Not built yet, carried over from the old build plan** (small gaps, not MVP goals):

- A chest, or any other way to move the furnace's ingots onward. The drill only feeds a machine next to it.
- Saving and loading. Inventory, favorites and placed buildings are lost on exit (items already have an `id` for this).
- Ground item drops. An item that does not fit in a full inventory is lost, with an "Inventory full!" message.
- More furnace recipes. There are two (iron ingot, gold ingot), and furnaces take one input.
- Audio, particles, screen shake, gamepad support and menus beyond inventory, crafting and machines.

**Known limits** (intended for now):

- Trees and rocks may regrow on bridge cells and block them, as in Forager. Revisit only if it annoys in play.
- Bridge cells are stored in island 1's Data layer, and every placed block repaints the whole ground. Fine at this size; make it incremental if the map grows.
