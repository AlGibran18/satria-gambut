<p align="right"><strong>English</strong> | <a href="README.id.md">Bahasa Indonesia</a></p>

<p align="center">
  <img src="assets/textures/satria_gambut_logo.jpg" alt="Satria Gambut logo" width="200" />
</p>

<h1 align="center">Satria Gambut</h1>

<p align="center">A 3D educational game about fighting peatland fires, both the flames you can see and the embers you can't.</p>

<p align="center">
  <img src="https://img.shields.io/badge/Engine-Godot%204.7.2-478CBF?style=flat-square&logo=godotengine&logoColor=white" alt="Godot 4.7.2" />
  <img src="https://img.shields.io/badge/Language-GDScript-355570?style=flat-square" alt="GDScript" />
  <img src="https://img.shields.io/badge/Renderer-Forward%2B-558B2F?style=flat-square" alt="Forward+" />
  <img src="https://img.shields.io/badge/Platform-Windows-0078D6?style=flat-square" alt="Windows" />
  <img src="https://img.shields.io/badge/Mode-Offline-2E7D32?style=flat-square" alt="Offline" />
</p>

<p align="center">
  <a href="https://github.com/AlGibran18/satria-gambut/releases/latest"><img src="https://img.shields.io/github/v/release/AlGibran18/satria-gambut?style=for-the-badge&amp;label=Download%20for%20Windows&amp;color=2E7D32" alt="Download Satria Gambut for Windows" height="42" /></a>
  <br />
  <sub>Free, no installation needed. Extract the ZIP and run <code>SatriaGambut.exe</code>.</sub>
</p>

<p align="center">
  <img src="docs/images/gameplay-third-person.webp" alt="Third-person view of a firefighter in a yellow helmet facing burning trees, with a minimap, water gauge and tool icons on screen" width="100%" />
  <br />
  <sub>Third-person view of a spreading fire. This scene and the first-person and thermal views below were set up with a script.</sub>
</p>

## About

Peat fires are hard to put out because they can keep smouldering underground after the surface flames are gone. In Satria Gambut, the player studies a risk map, places water wells, then enters the forest to put out surface fires, find hidden embers and protect an observation post.

This is a four-person final project for a Computer Graphics course. The in-game text is in Indonesian.

## Highlights

- **Two-layer fire model:** surface flames and underground embers spread by different rules on a 16 × 16 grid.
- **Tools with different jobs:** firebreaks block spread, the water spray stops flames, and the peat lance injects water into embers.
- **Risk planning:** a Peat Fire Vulnerability Index (PFVI) map helps the player place a limited number of wells.
- **Crew and air support:** direct AI firefighters from the operations map and call one helicopter drop per mission.
- **Changing weather:** wind, rain and heat change during a mission and affect how fire spreads.
- **Mission analytics:** review a chart of the mission and export the data as CSV and JSON.

## Screenshots

| | |
| :---: | :---: |
| <img src="docs/images/water-spray-first-person.webp" alt="First-person view of a hose spraying water at a highlighted ground cell, with its moisture and water table shown" /><br />**First-person view:** spraying a burning cell | <img src="docs/images/thermal-peat-injection.webp" alt="Orange thermal view of the peat lance injecting water into a highlighted cell with underground embers" /><br />**Thermal view:** injecting water into hidden embers |
| <img src="docs/images/helicopter-water-drop.webp" alt="Red helicopter releasing water over a smoky forest with flames between the trees" /><br />**Helicopter:** water drop, taken with a separate documentation camera | <img src="docs/images/pfvi-planning-map.webp" alt="Planning screen with a grid of yellow, orange and red risk cells and two placed wells" /><br />**PFVI planning:** risk map and well placement |
| <img src="docs/images/operations-map.webp" alt="Operations map with burning cells, two wells, the observation post and a selected target area" /><br />**Operations map:** choosing a target for the crew or helicopter | <img src="docs/images/mission-analytics.webp" alt="Line chart of active hotspots and water used during a mission, with an export button" /><br />**Mission analytics:** chart data comes from a scripted demo |

## How the fire simulation works

The world is a cellular automaton: a grid of 256 peat cells, each 3 m × 3 m. Every cell stores its water table, soil moisture, temperature, rainfall, peat depth, surface fire and underground ember level. The grid updates every 2.4 seconds, and fire can move to the four cells directly beside it.

```mermaid
flowchart TD
    A[New tick: wells add moisture nearby] --> B{Surface fire or embers in this cell?}
    B -- Surface fire --> C[Cell gets drier]
    C --> D{Strong enough to spread?}
    D -- Yes --> E{Is the neighbour damp?}
    E -- Yes --> F[Neighbour dries out]
    E -- No --> G[Chance to ignite based on wind, PFVI, rain and fire strength]
    B -- Embers --> H[Soil gets drier]
    H --> I[Chance to relight the surface if it is dry and flames are out]
    H --> J[Chance to spread underground to dry, high-risk neighbours]
    F --> K[Apply a limited number of new fires and embers]
    G --> K
    I --> K
    J --> K
    K --> L[Check win and loss conditions]
```

A cell can have surface fire and embers at the same time, so both branches can run in one tick. Firebreaks and well cells stop both kinds of spread.

**Surface fire and embers.** Spraying water removes surface fire but leaves embers in place. If the soil is dry enough, those embers can relight the surface. New fires can also create embers when the peat is deep or the risk is high. The peat lance is the player's tool for clearing embers.

**Weather.** Neighbours downwind are more likely to ignite, and stronger wind increases the effect. Rain lowers the chance of spread. Every 40 seconds of play, the game picks a wind shift, rain or a heat wave, then updates the risk of every cell.

**PFVI.** The game combines four values into one score. The weights below are the ones used in this game.

| Factor | Maximum points |
| :--- | ---: |
| Low soil moisture | 110 |
| Deep water table | 90 |
| High temperature | 60 |
| Low rainfall | 40 |

**Winning and losing.** The player wins when no flames or embers remain. The mission fails if the observation post burns, or if more than half of the land is burning or burnt.

The code is in [`grid_simulator.gd`](simulation/model/grid_simulator.gd), [`peat_cell_data.gd`](simulation/model/peat_cell_data.gd) and [`pfvi_calculator.gd`](simulation/model/pfvi_calculator.gd). The weather events are in [`mission_director.gd`](simulation/mission_director.gd).

## Architecture

Simulation rules are kept apart from the 3D view. When a cell changes, the simulator sends a signal through `EventBus`, and the view and interface react to it.

```text
satria-gambut/
├── core/              # Event bus, game state, audio
├── simulation/
│   ├── model/         # Fire grid, peat cells, PFVI
│   ├── view/          # Terrain, vegetation, shaders
│   ├── player/        # Movement, cameras, avatar, held tools
│   └── npc/           # AI firefighters
├── environment/       # Props, ambient audio, fire and weather effects
├── tools/             # Tool types and selection
├── ui/                # Menu, planning, HUD, pause, evaluation
├── scenes/            # Main scene that connects the systems
├── tests/             # Headless smoke test and UI preview scripts
├── assets/            # Models, textures, fonts, sounds
└── docs/              # README images and archived notes
```

## Getting started

### Play the game

Download the ZIP from the [latest release](https://github.com/AlGibran18/satria-gambut/releases/latest), extract it and run `SatriaGambut.exe` on 64-bit Windows. SmartScreen may show a warning because the file is not code-signed.

### Open the project

You need [Godot 4.7.2 Standard](https://godotengine.org/) on Windows.

1. Clone the repository:

   ```bash
   git clone https://github.com/AlGibran18/satria-gambut.git
   ```

2. In the Godot Project Manager, choose **Import** and open `project.godot`.
3. Wait for the assets to import, then press **F5**.

The game runs offline once the project is on your computer.

<details>
<summary>Export a Windows build</summary>

1. Install the export templates for your Godot version.
2. Open **Project → Export** and choose the included **Windows Desktop** preset.
3. Export the project. The result is a single `.exe` in `build/windows/`.

GitHub Actions also tests and builds every push. Pushing a tag such as `v1.0.0` creates a draft release with the Windows ZIP attached.

</details>

## Controls

Move with `W` `A` `S` `D`, aim with the mouse, and hold left click to use a tool. Keys `1`, `2` and `3` choose a tool, and `Tab` turns on thermal view.

<details>
<summary>All controls</summary>

| Key | Action |
| :--- | :--- |
| `W` `A` `S` `D` | Move |
| `Shift` | Run |
| `Space` | Jump |
| Mouse | Look and aim |
| Left click (click or hold) | Use the selected tool |
| `1` / `2` / `3` | Firebreak / water spray / peat lance |
| `Tab` | Thermal view on or off |
| `E` | Refill water near a well |
| `V` | Switch between first and third person |
| `M` | Open or close the operations map |
| `H` | Change navigation target: hotspot, well, observation post or off |
| `Esc` | Pause, or close the map |
| `F9` | Preview lightning |
| `F10` | Cinematic mode without the HUD |
| `F11` | Fullscreen |
| `F12` | Save a PNG screenshot |

</details>

## Testing

After a fresh clone, import the assets once:

```bash
godot --headless --path . --import
```

Then run the smoke test:

```bash
godot --headless --path . res://tests/gameplay_smoke_test.tscn
```

It checks the tutorial, surface fire and ember handling, crew spraying, the helicopter unlock, finite well water, and win and loss states across the three scenarios. A successful run prints `ALL SMOKE TESTS PASSED`. It does not test graphics or frame rate.

## Limitations

- The PFVI score and fire simulation are for education. They have not been validated and cannot predict real fires.
- Carbon figures, scores and mission reports are game values, not field measurements.
- Fire spread and weather use random events, so two runs of the same scenario can differ.

## Team

Konoha group, Computer Graphics class TIF-F:

- **Muhammad Fakhri Aldiansyah** (team lead): team documentation
- **Mochammad Fani Al Gibran**: main feature developer from V1 to V8.6 and later updates. Work includes missions and weather, audio, storms, telemetry, cameras and navigation, the firefighter model and shaders, AI crew, helicopter support and the smoke test
- **Erza Hanif Pramudita Hanggara**: documentation and in-game credits
- **Muhammad Sulthon Aulia Wijaya**: first playable version, including the core fire simulation and PFVI model, plus the forest-themed interface and fire balancing

## Credits

- **Engine:** [Godot Engine](https://godotengine.org/) 4.7.2
- **3D nature assets:** *Stylized Nature MegaKit* by Quaternius and *Nature Kit* by Kenney (CC0 1.0)
- **PBR textures, HDR panorama and menu background:** Poly Haven (CC0 1.0), with a [full source list](assets/textures/field/SOURCES.txt)
- **Fonts:** [Lilita One](assets/fonts/LilitaOne-OFL.txt) and [Barlow Condensed](assets/fonts/BarlowCondensed-OFL.txt) (SIL OFL 1.1)
- **Music:** original procedural tracks made for this project
- **PFVI reference:** peat fire risk research by the University of Nottingham, ITB and IPB, as listed on the in-game credits screen

<details>
<summary>Version history (V1 to V8.6)</summary>

| Version | Main changes |
| :--- | :--- |
| V1–V2 | Gameplay, interaction, navigation, scoring and local records ([notes](docs/history/GAMEPLAY_ENHANCEMENT.md)) |
| V3–V3.1 | Livelier forest and plants that move in the wind |
| V4–V4.3 | Better fire effects, fullscreen, input focus and window resizing |
| V5 | Forest, rain, wind and fire sounds |
| V6 | Lightning, thunder, rain splashes and wet peat ([notes](docs/history/GAMEPLAY_V6_STORM.md)) |
| V7 | Cinematic mode and PNG screenshots ([notes](docs/history/GAMEPLAY_V7_CINEMATIC.md)) |
| V8 | Mission analytics with CSV and JSON export ([notes](docs/history/GAMEPLAY_V8_ANALYTICS.md)) |
| V8.1 | End a mission early and see partial results ([notes](docs/history/GAMEPLAY_V8_1_VOLUNTARY_STOP.md)) |
| V8.2 | First and third-person cameras, radar and large map ([notes](docs/history/GAMEPLAY_V8_2_CAMERA_MAP.md)) |
| V8.3 | Tool animations, outfits and an outpost you can enter ([notes](docs/history/GAMEPLAY_V8_3_TPP_CUSTOM_OUTPOST.md)) |
| V8.4 | Outpost fixes, original music and tools that follow the aim ([notes](docs/history/GAMEPLAY_V8_4_OUTPOST_MUSIC_AIM.md)) |
| V8.5 | New tactical HUD and navigation guide ([notes](docs/history/GAMEPLAY_V8_5_HUD_NAVIGATION.md)) |
| V8.6 | Cinematic menu and automatic outpost door ([notes](docs/history/GAMEPLAY_V8_6_MENU_DOOR_ARROW.md)) |

Later updates added the forest-themed HUD ([notes](docs/history/UI_V9_JUNGLE_HUD.md)), firefighting crew, helicopter support, Ultra graphics and storm shelter at the outpost.

</details>
