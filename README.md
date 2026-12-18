# Build a Universe

**Imagine it. Build it. Bring it to life.**

Build a Universe is an original Roblox creative sandbox about claiming a floating universe pod, combining celestial pieces, and igniting the result into a shared light-and-particle celebration. Players can then morph into a vehicle and fly between the Nexus and their creations.

## Game loop

- Claim one of six persistent universe pods.
- Place any of nine celestial building pieces for free.
- Discover six synergies, including Star System, Nebula Bloom, and Rift Gate.
- Complete Nova's field quests and press **Ignite Universe** to earn Stardust.
- Unlock and upgrade four vehicles with Stardust, then morph and fly.
- Rename your universe and return to it after rejoining; builds and progression are saved through DataStores.

There are **no Robux purchases, game passes, pay-to-win building pieces, or in-game-cash shop** in this project. Building is free. Vehicle unlocks and upgrades use only Stardust earned through play.

## Controls

| Action | Keyboard / mouse | Touch |
| --- | --- | --- |
| Open the building catalog | **B** | **Build** button |
| Choose a piece | Click a catalog card | Tap a catalog card |
| Place a piece | Left click | Tap the world |
| Rotate a piece | **R** | Catalog selection resets rotation; keyboard recommended for building |
| Remove a piece | Right click or **Delete** | Use the building tools on a device with a mouse |
| Undo | Catalog **Undo Last** | Catalog **Undo Last** |
| Ignite | Catalog **Ignite Universe** | Catalog **Ignite Universe** |
| Open the garage | **M** | **Garage** button |
| Morph / return to human form | **V** | **Fly** or **Exit Flight** |
| Fly | **W/S** thrust, **A/D** steer, **Space/Ctrl** altitude, **Shift** boost | Hold the on-screen flight buttons |
| Travel | Catalog **Travel: Nexus** / **Travel: My Pod** | Same buttons |

## Vehicles

| Vehicle | Unlock | Role |
| --- | ---: | --- |
| UFO | Free | Balanced starter saucer |
| Spaceship | 150 Stardust | Fast cruiser with twin engines |
| Comet Board | 300 Stardust | Agile board with a blazing trail |
| Nebula Manta | 500 Stardust | High-speed star glider |

Each vehicle has three paid-in-Stardust upgrade levels. The server validates unlocks, prices, upgrade levels, morph requests, and normalized flight input. Vehicle models are generated in `src/shared/VehicleFactory.lua` from Roblox parts, welds, glass, Neon materials, lights, and particle emitters.

## Graphics approach

Roblox does not support arbitrary custom shader programs in this project. The visual direction uses **Future lighting, Atmosphere, Bloom, ColorCorrection, SunRays, MaterialVariants, PBR-ready source maps, emissive Neon parts, transparent glass, particles, and tweened effects** instead of pretending to ship unsupported shader code.

The files in `assets/textures` are optional source maps. They are deliberately not assigned fake Roblox asset IDs. Upload them to Roblox, then put the resulting IDs in `Config.MaterialAssets` in `src/shared/Config.lua` to enable the corresponding MaterialVariants.

## Project layout

- `src/shared` — catalog, progression, math, materials, world/vehicle factories, and configuration.
- `src/server` — DataStores, universe ownership/building, world lighting, vehicle morphing, and flight physics.
- `src/client` — building tools, HUD, garage, touch/keyboard flight input, and effects.
- `assets/promotional` — original game-page banner and square icon.
- `assets/icons` — original vehicle and Stardust thumbnails.
- `assets/textures` — optional color, normal, and roughness source maps.
- `tests/run.lua` — deterministic progression, synergy, bounds, and vehicle-stat checks.

## Build and validate

Install [Rojo](https://rojo.space/), [Luau](https://github.com/luau-lang/luau), and [StyLua](https://github.com/JohnnyMorganz/StyLua), then run:

```bash
luau tests/run.lua
stylua --check src tests
rojo build default.project.json --output build-a-universe.rbxlx
```

For live Studio development, run `rojo serve default.project.json` and connect Studio with the Rojo plugin.

## Publish to Roblox

1. Build the place file with the Rojo command above, or connect Rojo Studio to the project.
2. Open the place in Roblox Studio and verify the Nexus, a universe pod, building, ignition, and vehicle flight in **Test** mode.
3. Choose **File → Publish to Roblox** and select the intended game or create a new place under your group.
4. Configure the game's name, description, icon, and banner using the files in `assets/promotional`.
5. Enable **Game Settings → Security → Enable Studio Access to API Services** only for the appropriate testing workflow, and verify DataStore saving in a published test before opening the game to players.

DataStore saves use the `BuildAUniverse_V1` namespace. Do not change that name after launch unless you also provide a migration.

## License

This project is released under the [Unlicense](LICENSE). The generated promotional images and texture sources are original to this repository.
