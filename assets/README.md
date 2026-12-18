# Build a Universe art assets

All images in this folder are original, locally generated promotional or texture-source assets for Build a Universe.

## Promotional images

- `promotional/BuildAUniverse_Banner.png` — 1280×720 game-page banner.
- `promotional/BuildAUniverse_Icon.png` — 512×512 square game icon.

Upload these through the Roblox game's configure page. Roblox may crop previews differently by device, so review the uploaded result before publishing.

## Garage and currency thumbnails

- `icons/UFO.png`
- `icons/Spaceship.png`
- `icons/Comet.png`
- `icons/Manta.png`
- `icons/Stardust.png`

These are 256×256 source thumbnails for garage/press materials. They are not game-pass products: this game has no Robux monetization.

## Optional PBR source maps

`textures` contains color, normal, and roughness maps for `NebulaRock`, `StarMetal`, and `PlanetSurface`. The normal maps are intentionally neutral starting points, not scanned production assets.

The game does not reference these files directly and does not invent asset IDs. To use them:

1. Upload the desired PNGs to Roblox as decals or images.
2. Copy the resulting numeric asset IDs into `Config.MaterialAssets` in `src/shared/Config.lua`.
3. Keep the normal map ID in `Normal`, roughness in `Roughness`, and color in `Color`; add a metalness map later if desired.
4. Run the Rojo build and inspect the materials under Future lighting in Studio.

Until IDs are configured, `MaterialLibrary` safely falls back to built-in Roblox materials.
