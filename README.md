# Noni's Shaders

A lightweight, great-looking shaderpack for **Minecraft Java Edition** built for
**Iris + Sodium** (Fabric / Quilt / NeoForge with Iris). Designed to look
spectacular while staying smooth on mid-range hardware — tuned for **AMD RX
Polaris and newer, modern Intel iGPU / Arc, and NVIDIA Maxwell and newer**.

> Works on any server type (Paper, Spigot, Fabric, vanilla). Shaders run 100%
> client-side through Iris, so the server software/version does not matter.

---

## Features

- **Directional sun & moon shadows** with distortion (sharper near the player),
  soft Vogel-disk PCF, normal-offset bias and a clean distance fade.
- **Coherent analytic sky** — one palette drives the sky dome, fog, water
  reflections and surface ambient light, so everything matches at any time of day.
- **Forward HDR lighting**: hemispheric sky ambient, warm block light with
  quadratic falloff, and a minimum-light floor so caves are never pure black.
- **Waving foliage** (grass, crops, flowers, leaves, vines) anchored at the
  block base via `at_midBlock`, plus **waving water** with procedural normals,
  fresnel sky reflection and a sharp sun/moon glint.
- **Post-processing**: bloom (mip-based), ACES / Lottes / Reinhard tonemapping,
  contrast / saturation / vibrance / white-balance grading, vignette, dithering,
  optional auto-exposure, and underwater / lava fog.
- **Fully configurable in-game** through the Iris/OptiFine "Shader Packs"
  settings screen, with **POTATO / LOW / MEDIUM / HIGH** quality profiles.
- English and Spanish settings labels.

## Requirements

- Minecraft Java Edition **1.21.x**
- **Iris** (or OptiFine) — recommended together with **Sodium** for performance
- A GPU supporting OpenGL 4.x (AMD RX Polaris+ / Intel HD 500-series+ / NVIDIA
  Maxwell+)

## Installation

1. Install Fabric (or Quilt/NeoForge) + the **Iris** and **Sodium** mods.
2. Put `Noni's Shaders.zip` into your `.minecraft/shaderpacks` folder.
3. In game: **Options → Video Settings → Shader Packs**, select **Noni's Shaders**,
   then **Apply**.
4. Open the pack's settings button to switch quality profiles or tweak any
   feature live.

## Performance tips

- Start on **MEDIUM**. Drop to **LOW** or **POTATO** on weaker GPUs.
- The heaviest settings are `SHADOW_RESOLUTION` and `SHADOW_SOFTNESS`; lower them
  first if you need more FPS.
- `AUTO_EXPOSURE` is off by default for maximum stability; enable it if you want
  dynamic eye adaption.

## Credits / License

Created by **Noni** (lenscain). See `LICENSE.txt`.

If you enjoy it, a credit link back to the Modrinth page is appreciated.
