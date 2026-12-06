# Driftlands

![Driftlands screenshot](docs/screenshot.png)

2D top-down sandbox about gathering, crafting and automation (see `Forager v2 (1).pdf` for the one-pager, and [`docs/game-design.md`](docs/game-design.md) for the full game design: rules, items, enemies, core loop and progression). This repo holds the first small prototype.

## What the prototype does
Walk around a small island, swing toward the mouse to fight skeletons, chop trees, mine rocks and pick berry bushes (1 swing, 2 berries). Hold berries and click while you are missing hearts to eat one: +1 heart. Wood and stone go into an inventory; craft a stone axe, pickaxe or sword from them in the crafting menu. A tool in the selected hotbar slot hits its own targets harder (axe: trees, pickaxe: rocks, sword: enemies). Craft a furnace, place it on the island, and smelt iron ore from the iron rocks into iron ingots, burning wood. With 3 ingots, craft a drill: put it next to a rock or iron rock and it mines it forever, feeding a furnace next to it, so iron ingots come out with no hands (the automation chain from the one-pager). Trees, rocks and iron rocks grow back over time. Skeletons wander, chase you within 5 cells and cost 1 heart on touch (5 hearts, 1 s grace, back to the base at 0 with 10% of your coins lost); killed, they drop 2-4 coins, and a new one appears every 20 s (max 2). They can appear on any island and on your bridges, and the first ones stand on island 2, so you can also earn coins at the Market: craft a Market (10 wood + 10 stone), put items in its Sell slot, pick an amount on the slider and press Sell (wood 1, stone 1, iron ore 3, iron ingot 8, gold ore 10, gold ingot 25, berries 1 coin each), craft bridge blocks for 2 coins each in the crafting menu and place them on the water next to land to build the bridge east (5 blocks). Island 2 has gold rocks (5 hits, 2 gold ore each). Craft a droid (2 iron ingots + 1 gold ingot, Machines tab) and place it like a building: it gathers on that island by itself, flying to the nearest tree or rock, hitting it once a second and bringing you its load every 10 items. The Droids menu (R) counts them, shows them Normal, Small or Hidden (they keep working) and calls them all back into your inventory. Smelt gold ore into gold ingots in the furnace (2 ore, 5 s; sells for 25 coins), and craft an iron pickaxe or iron sword from 3 iron ingots + 2 wood: iron tools hit for 3. Bridge on east from island 2 (5 more blocks) to island 3, the Golem's arena: nothing grows back there and no skeletons appear. The Stone Golem sleeps until you come close, then walks after you and takes turns between two attacks, both shown before they land: up close it raises its arms and a red circle fills under it for 1 s (2 hearts if you are still inside), further away it lobs a boulder at where you stand, with a shadow showing where it lands a second later (1 heart). Only the iron sword hurts it (30 health, 3 per hit; other hits just clink), and at half health it calls 2 skeletons, once. If you die or run off the island it heals, the skeletons it called go away, and it goes back to sleep. A bar at the top of the screen shows its health while it is awake. Beaten, it gives the Golem core and 50 coins and a "You beat Driftlands!" screen shows your play time; **Keep playing** closes it and the game goes on.

| Input | Action |
|---|---|
| W A S D | Move |
| Left click | Swing toward the cursor (4 directions) |
| 1-8 / mouse wheel | Pick a hotbar slot |
| Tab or I | Open / close the inventory |
| Q | Open / close the crafting menu |
| R | Open / close the Droids menu |
| Holding food (berries) while hurt: left click | Eat one, +1 heart (at full hearts the click swings as usual) |
| Esc | Close whichever menu is open |
| In the inventory: drag | Move or swap a stack, or merge it onto the same item |
| Shift + click | Send a stack between hotbar and bag |
| Right click | Split a stack in half |
| In crafting: categories, search | Filter the recipe grid (search looks through every category) |
| Click a recipe, -/+ or type an amount, Craft | Queue it. Ingredients are taken right away, each item takes its craft time |
| Click a queued item (bottom right) | Cancel it and get the ingredients back (refused, with "Inventory full!", if they would not fit) |
| With a building (furnace) selected: left click | Place it on the highlighted cell (green = OK, red = blocked or too far) |
| Left click next to a machine | Open its screen (furnace, drill) instead of swinging |
| In a machine screen: drag or Shift + click | Move items in and out. Shift+click puts fuel and ore in the right slot by itself |
| Pick up (machine screen) | Get the machine and everything in it back (refused if it doesn't all fit) |

The mouse is a small X with a dotted line from the player, and the object a swing would hit gets a white outline and L corners (the system cursor comes back while a menu is open). Trees, rocks and skeletons show a health bar above them once damaged. Trees, rocks and the skeleton take 3 hits by hand, 2 with the matching stone tool, 1 with the iron pickaxe or iron sword. A tree gives 3 wood, a rock 3 stone. Recipes you can't afford are dimmed, and the ingredient table shows the missing ones in red. If the inventory is full when a craft finishes, it waits in the queue until there is room. The player stands still while a menu is open. The furnace burns fuel only while it is smelting (wood lasts 8 s, 2 iron ore make 1 ingot in 4 s, 2 gold ore make 1 gold ingot in 5 s) and its screen says why it is idle. Iron rocks take 4 hits and give 2 iron ore (2 hits with the iron pickaxe). A drill (3 iron ingots + 6 stone) mines 1 piece every 6 s from a rock or iron rock on a cell next to it (right, down, left, up) without using the rock up, and puts it into a machine next to it that takes it, otherwise into its own slot. Every 6 s a new tree, rock, iron rock or berry bush (on island 2: rock, iron rock or gold rock) appears on a free cell, up to 14 on the island. New tools, buildings and food go to the hotbar, resources to the bag, and **Sort** only reorders the bag, so the hotbar stays the way you set it up.

## Setup
1. Install **Godot 4.7 or newer** (https://godotengine.org/download). The standard build is enough; the .NET/mono build is not needed, the game is pure GDScript.
2. Clone the repo:
   ```bash
   git clone https://github.com/W1ttyRat/Driftlands.git
   ```
3. Open Godot, click **Import**, choose `project.godot`. The first open imports the assets (a short wait; Godot creates the git-ignored `.godot/` folder).
4. Press **F5**. The main scene is `scenes/world.tscn`.

Windows note: the project is set to Direct3D 12 (`project.godot`, `rendering_device/driver.windows`). If your GPU doesn't support it, change that setting under Project Settings > Rendering > Rendering Device > Driver.

## Building a Windows version
For playtests without Godot: the project has a **Windows Desktop** export preset (`export_presets.cfg`). Install Godot's export templates once (**Editor > Manage Export Templates > Download and Install**), then use **Project > Export > Windows Desktop > Export Project**, or from the project folder:
```
Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-release "Windows Desktop" build/Driftlands/Driftlands.exe
```
It makes one `Driftlands.exe` with the game inside (tests, docs and addons left out). `build/` is git-ignored. Windows may warn about the unsigned exe the first time: **More info > Run anyway**.

## Project layout
| Path | What |
|---|---|
| `scenes/` | `world` (the level), `player`, `tree` (small pine), `rock`, `iron_rock`, `gold_rock`, `berry_bush`, `bridge_block`, `skeleton`, `droid`, `golem` (the boss), `hud`; `buildings/furnace`, `buildings/drill`, `buildings/market` |
| `scripts/` | `mob.gd` (skeleton AI), `coin.gd` (coin pickup), `world.gd` (island tiles, grid helpers), `island.gd` (one island: its Data and Objects layers), `player.gd` (move, attack, hover), `hittable.gd` (hits, drops), `droid.gd` (a droid: find, gather, carry, deliver, recall), `golem.gd` (the Stone Golem: sleep, chase, slam, throw, summon, reset, win), `boulder.gd` (a thrown boulder and its landing shadow), `hud.gd` (hotbar, pickup messages, opens the inventory), `player_data.gd` (autoload `PlayerData`: the player's inventory and hotbar selection), `crafting.gd` (autoload `Crafting`: recipe list, favorites, crafting queue), `placer.gd` (building placement and its ghost), `spawner.gd` (resources growing back), `highlight.gd` (the hover outline), `health_bar.gd` (bar over damaged objects), `reticle.gd` (the X cursor, dotted line and corners) |
| `scripts/buildings/` | `Building` (base: open, pick up, contents, what the machine screen shows), `furnace.gd` (fuel, smelting), `drill.gd` (mining, feeding machines next to it) |
| `scripts/items/` | `ItemData`, `Recipe`, `RecipeBook` (resource types), `Inventory` and `ItemStack` (slot logic, reusable for chests and machines later) |
| `scripts/ui/`, `scenes/ui/` | Slot, slot grid, inventory screen, crafting screen, crafting queue, machine screen (shared by all machines), the Droids menu, the win screen, and `theme.tres` (all UI colours and fonts) |
| `data/items/`, `data/recipes/`, `data/recipe_book.tres` | One `.tres` per item and per recipe; the book lists which recipes the crafting menu shows |
| `art/` | `icons/` 16x16 item icons (gold ore and gold rock are recolors of the pack rocks; gold ingot, iron pickaxe and iron sword are recolors of the iron ingot and stone tool icons; the Golem core and berries are drawn in code), `buildings/` (furnace and drill strips: off + 2 working frames), `resources/` (iron and gold rock, and the berry bush: the pack's bush with berries added), `units/` (the droid: 2 rotor frames; the Golem: 2 idle frames + arms up). All of these are placeholders except the stone and sword icons, which come from the pack |
| `tests/` | Automated checks (see below) |
| `shaders/outline.gdshader` | Hover highlight |
| `tileset.tres` | Ground tiles with water collision, plus the scene tiles: 1 tree, 2 rock, 3 iron rock, 4 gold rock, 5 berry bush |
| `Tiny Adventure Pack Plus/` | Third-party art (no license file included, check its terms) |
| `docs/` | `game-design.md` (the game design document) and its core loop picture |
| `addons/godot_mcp_toolkit/` | Optional editor plugin for AI assistants; disabled by default |

## Editing the island
Open `scenes/world.tscn`. Each island is its own node (`Island1`, `Island2`, `Island3`) with its own `Data` and `Objects` layers, so you can edit, move or hide one without touching the other. Paint **land** on the island's `Data` layer with any ground tile (atlas 2,0); the `Ground` layer is filled automatically when the scene loads, with the shoreline edges and water collision. Avoid shapes where land touches only at a corner (no tile exists for that). Trees, rocks and iron rocks are painted on the `Objects` layer as scene tiles from the tileset's scenes collection. Placed buildings go under the `Buildings` node. An island with **Arena** ticked (island 3) gets no regrowth and no skeletons.

## Adding a harvestable
Make a `StaticBody2D` scene with a sprite (origin at its base), a collision shape, and `scripts/hittable.gd`. Set `Hits`, `Drop` (an item from `data/items/`), `Drop Count` and `Weak To` (`axe`, `pickaxe` or `sword`) in the inspector. To let it grow back, add the scene to the tileset's scenes collection and give its tile id a weight in the `Spawner` node of `world.tscn` (`Weights`; `Interval` and `Max Resources` are there too).

## Adding a building
1. Make a scene under `scenes/buildings/`: a `StaticBody2D` with a script that extends `Building` (`scripts/buildings/building.gd`), a sprite whose base sits on the node's origin, and a small collision shape at the base. It takes one grid cell. Give it an `inventory` if it stores items: clicking it then opens the machine screen, and its items come back with Pick up. Override `slot_labels()`, `progress()`, `status()`, `working_text()` and `info()` (and `fuel_slot()` / `fuel_left()` if it burns fuel) to fill that screen; see `furnace.gd` and `drill.gd`. Slot rules (`inventory.filters`) decide what goes where, also when another machine feeds it. Override `interact()` for something else on click.
2. Make its item: kind **Building**, and set **Building** (under the Building group) to the scene.
3. Add a recipe for it (category Buildings) and put it in the recipe book.

## Adding an item or a recipe
All in the editor, no code:
1. **Item:** in `data/items/`, right-click > New Resource > `ItemData`. Set id, name, a 16x16 icon, kind (Tool / Building / Resource / Food) and max stack (1 for tools). Tools also get a tool type and power (damage per swing against targets weak to that tool type). Food gets **Heals** (hearts per bite).
2. **Recipe:** in `data/recipes/`, New Resource > `Recipe`. Set the output, the output count, the inputs (item > amount), the category (the crafting menu tab) and the craft time in seconds. Leave station empty for crafting by hand. For a furnace recipe set station to `furnace` and give it exactly one input; it then smelts in the furnace and shows in the crafting menu as "Needs a Furnace". An item burns as fuel when its **Fuel Time** is above 0.
3. Open `data/recipe_book.tres` and add the recipe to the list. The crafting menu shows recipes in that order.

New categories go at the end of the `Category` list in `scripts/items/recipe.gd`, so existing recipes keep theirs.

## Tests
From the project folder (use your own path to the Godot console exe):
```
Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/tests.tscn
```
It prints `N/N checks passed`, or a `FAIL:` line per broken check, and the exit code is the number of failures. It covers the inventory rules (stacking, moving, splitting, sorting), the crafting queue (timing, cancel and refund, waiting when full) and a scripted play-through in the real world scene (chop, mine, use the crafting menu's categories, search and amount, queue an axe, drag it, select it, chop faster), the furnace (fuel, smelting, idle and full output, pick up), gold ingots and iron gear (smelting gold, the iron recipes, iron tool damage), droids (craft and place two, they gather and deliver, never share a target, the menu counts them, Small and Hidden, call back refused while full then done), a building play-through (mine iron, regrowth, craft and place a furnace with the invalid spots, open it, shift+click ore and wood in, smelt an ingot, pick it up) the market and island 2 (selling with the slider and Sell button, crafting bridge blocks for coins, placing them, walking across, gold rocks, skeletons) and the automation chain (craft a drill, place it next to an iron rock, ore stays in it, place a furnace next to it, ingots come out by themselves, the drill screen, the rock removed) and the Golem (the arena stays empty, it sleeps and wakes with the boss bar, the stone sword clinks, the iron sword hurts, the slam's wind-up, hit and dodge, a boulder hitting and missing, the half-health summon happening once, healing on your death and when you leave, the win: core, coins, win screen, Keep playing, only once) and berries (bushes on island 1 and in regrowth, picking, eating only while hurt and holding food, the click swinging at full hearts, Sort). Without `--headless` and with `-- --shots=<folder>` added at the end, it also saves screenshots of the hotbar, the inventory, the crafting menu, the island with machines, the furnace and drill screens, the droids at work with the Droids menu, the Golem's slam and throw, the win screen, and berries.

## Git
Commit the `.uid` and `.import` files Godot generates (they keep resource references stable). Never commit `.godot/`.
