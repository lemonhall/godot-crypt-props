# Crypt & Graveyard Props Kit

A **procedural Godot 4 addon** for dark-fantasy crypts, graveyards and ruined dungeons: 34 original props built entirely from GDScript — no imported meshes, no `.tscn` prefabs, no third-party assets.

![Crypt & Graveyard Props Kit demo](screenshots/crypt-demo.png)

*The demo scene is assembled only with `CryptProps.spawn()`; everything visible (including the wall blocks) comes from the addon's code + its shipped procedural PBR textures.*

![All 34 assets with labels](screenshots/crypt-lineup.png)

## Contents

| Group | Asset IDs |
| --- | --- |
| **Graveyard** | `tombstone1`, `tombstone2`, `tombstone3`, `tombstone4`, `sarcophagus`, `grave_cluster`, `obelisk`, `cairn` |
| **Ruins** | `ruin_wall`, `ruin_arch`, `pillar1`, `pillar2`, `standing_stones`, `fallen_log` |
| **Light** | `torch`, `walltorch`, `campfire`, `waypoint` |
| **Dressing** | `wall_drape`, `wall_skull`, `banner`, `bones1`, `bones2`, `skull1`, `rubble1`, `rubble2`, `mushroom1`, `mushroom2` |
| **Containers** | `crate1`, `crate2`, `barrel1`, `barrel2`, `chest1`, `stash` |

Highlights:

- **Tombstones 1–4** — weathered slabs with a rounded arch, a dark cross and a base rock; four deterministic variants.
- **Sarcophagus** — stone coffin with a lid, a gold band and a sculpted top ornament.
- **Torches and campfire** — real `OmniLight3D` with organic flicker, GPU flame, embers and (for the campfire) smoke. Flicker lights are pure GDScript and need no setup.
- **Ruins** — a broken arch, fractured wall, pillars, standing stones; all merged into a handful of draw calls (one mesh per material).
- **Dressing** — skulls, bones, cobwebs-free rubble, mushrooms, wall skulls, drapes and a banner.
- **Containers** — crate, barrel, wooden chest and a gold "stash" chest; `stash` includes its own warm light.

## Requirements

- **Godot 4.7 or newer** (developed and tested with Godot 4.7.2 stable, Forward+ renderer).
- No other addons, no dependencies, no external downloads.

## Install

### From the Godot Asset Store

Install **Crypt & Graveyard Props Kit** from the editor's Asset Store tab, or download a release ZIP and extract it at the root of your Godot project so that `addons/crypt_props/` ends up next to your `project.godot`.

### Manual

Copy the `addons/crypt_props/` folder into your project. No plugin activation is required: global script classes are registered as soon as the folder exists (open the project once if the editor has not re-scanned files yet).

### Run the demo

Open this repository's `project.godot` in Godot 4.7+ and press **F5**, or from a terminal:

```powershell
godot --path E:\development\godot-crypt-props
```

`Space` pauses/resumes the slow camera orbit; `Esc` quits. To save a fixed screenshot:

```powershell
godot --path E:\development\godot-crypt-props --fixed-fps 60 -- --shot=E:/tmp/crypt.png --frames=100
godot --path E:\development\godot-crypt-props --fixed-fps 60 -- --layout=lineup --shot=E:/tmp/lineup.png --frames=100
```

## Quick start

```gdscript
extends Node3D

func _ready() -> void:
    # make() returns a new Node3D; you own it and add it where you like.
    var tomb := CryptProps.make("tombstone2", 3)     # 3 = variation seed
    tomb.position = Vector3(-1.5, 0, -2.0)
    tomb.rotation.y = 0.2
    add_child(tomb)

    # spawn() = make() + position/rotation/scale + add_child
    CryptProps.spawn(self, "sarcophagus", Vector3(1.5, 0, -2.0), deg_to_rad(15.0), 1)
    CryptProps.spawn(self, "walltorch", Vector3(0, 0, -3.0), 0.0)
    CryptProps.spawn(self, "campfire", Vector3.ZERO)

    for id in CryptProps.ids():
        print(id)
```

### API

| Call | Description |
| --- | --- |
| `CryptProps.make(id: String, seed: int = 0) -> Node3D` | Build (or return a duplicate of a cached template) a prop. Unknown ids `push_error` and return `null`. |
| `CryptProps.spawn(parent, id, pos = Vector3.ZERO, rot_y = 0.0, seed = 0, scale = 1.0) -> Node3D` | Build, place, add to `parent` and return the node. `rot_y` is in radians. |
| `CryptProps.ids() -> PackedStringArray` | All 34 asset ids. |
| `CryptProps.ALL_IDS` / `CryptProps.GROUPS` | Const arrays/dictionary by category. |
| `CryptProps.clear_cache()` | Drop cached templates (for example before leaving a level if you want to release resources). |

All props:

- Have their origin at **ground level (y = 0)** and use metres (roughly 1–4.5 m tall).
- Are built facing **+Z / front view**, except wall-mounted props (`walltorch`, `wall_drape`, `wall_skull`) whose back plate sits at **−Z** (local −Z points into the wall). Place them at the wall surface; no extra rotation is needed if the wall faces +Z.
- Are plain `Node3D` trees. There are **no collision shapes** — add a `StaticBody3D`/`CollisionShape3D` suited to your game if you need physics.
- `seed` selects a deterministic random variation. The same id + seed always produces the same node; different seeds vary stone proportions, scattered bones/rubble, cross tilts, etc.
- Torch/campfire/stash/waypoint/chest lights and particles are included and work immediately. The flicker light is `CryptFlickerLight` (an `OmniLight3D` script).
- Cached templates are stored per id+seed and returned as `.duplicate()`; call `clear_cache()` if you need a hard reset.

### Example: random graveyard scatter

```gdscript
var rng := RandomNumberGenerator.new()
rng.seed = 12345
for i in 14:
    var id: String = "tombstone%d" % rng.randi_range(1, 4)
    var p := Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-8, 4))
    CryptProps.spawn(self, id, p, rng.randf_range(-0.25, 0.25), rng.randi_range(0, 99))
```

## Folder layout

```
addons/crypt_props/
  crypt_props.gd        CryptProps — public factory (make/spawn/ids/clear_cache) + trimmed recipes
  mesh_kit.gd           CryptMeshKit — box/sphere/cylinder/loft/sweep/rock/torus primitives
  mat_lib.gd            CryptMatLib — PBR/detail/solid/glow/additive/particle material factory
  fx3d.gd               CryptFx — fire, embers, smoke, light helpers
  flicker_light.gd      CryptFlickerLight — flickering OmniLight3D
  assets/tex/           24 PNG textures (albedo + normal, plus p_ember/p_glow_blue)
  plugin.cfg, plugin.gd optional no-op editor plugin marker
  README.md, LICENSE    copy shipped with the addon folder
demo/
  demo.tscn, demo.gd    crypt diorama + `--layout=lineup` catalogue + screenshot mode
tests/
  zfight_audit.tscn/.gd headless coplanar-triangle audit (see below)
screenshots/            demo and line-up renders
docs/                   asset-store listing copy and QA notes
tools/pack_addon.py     builds dist/crypt_props-1.0.0.zip from addons/crypt_props/
```

The addon is self-contained: it does not reference the source game, any `res://assets/...` path outside `addons/crypt_props/`, or any autoload. The demo is not needed at runtime.

## Materials and textures

- Procedural PBR materials: `CryptMatLib.pbr(name, uv_scale, tint, rough, metallic, normal_scale, …)`, `detail()`, `solid()`, `glow()`, `additive()`, `particle()`.
- Textures needed by the 34 props are included (24 files, about 8.6 MB): `rock`, `wood`, `stone_floor`, `brick_crypt`, `brick_sand`, `dirt`, `bark`, `mat_bone`, `mat_metal`, `mat_cloth`, `mat_gold`, plus `p_ember.png` and `p_glow_blue.png`.
- `CryptMatLib.pbr()` caches materials; the kit keeps a template cache per id+seed. No per-frame allocations.
- The low-poly, stylised look is intentional. Lighting drives the mood: the demo uses a cool directional moon light, ACES tonemapping, glow, fog and SSAO. Your own project can use any environment — the props are plain PBR materials.

## Z-fighting audit (already clean)

These are code-built stacked boxes/cylinders, so coplanar faces are the classic risk. The kit was repaired and is regression-tested with a **coplanar-triangle audit** that checks every asset id × seeds 0/1/2 for same-facing coplanar triangles with positive overlap area (2D SAT):

```powershell
$Godot = "E:\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
& $Godot --headless --fixed-fps 60 --path E:\development\godot-crypt-props res://tests/zfight_audit.tscn
# -> ZFIGHT_AUDIT START props=34
#    ZFIGHT_AUDIT DONE prop_hits=0 pairs=0 printed=0   (exit code 0)
```

Fixed coplanar cases include tombstone body/arch/cross (front and back), sarcophagus gold band vs lid top, barrel inner/outer caps, crate corner braces vs lid, cart edges, walltorch backplate vs bars, ruin arch lintels, grave cluster crosses, obelisk loft bottom vs pedestal, wall drape strips, and more. The same audit is available in the `godot-procedural-arpg` skill (`references/zfighting-audit.md`) with the method and pitfalls.

> Headless Godot prints `RID allocations … leaked at exit` / Dummy renderer cleanup warnings. They are harmless headless-only exit noise; no `SCRIPT ERROR` or `Parse Error` appears.

## Asset inventory / quality notes

- 34 asset ids, 24 textures, ~11 MB addon folder (uncompressed), ≈1,200 lines of GDScript incl. primitives.
- 100% original: recipes + procedural textures were written for this kit (extracted from the author's `diablo2-reborn` project, then trimmed of all game-specific dependencies). MIT-licensed.
- Verified on Godot 4.7.2 stable (Forward+, Windows 11). Not tested on Godot 4.0–4.6 or mobile/Web exports.
- Light counts: each torch/campfire/stash adds one OmniLight3D. If you place dozens, turn off some `GPUParticles3D.emitting` / lights or raise `omni_range` instead of duplicating extra lights.
- No LODs or collision meshes (low-poly props are already light: most props are a few hundred triangles; merged props are one mesh per material).

## License

MIT © 2026 lemonhall. See [LICENSE](LICENSE). The addon folder carries its own copy at `addons/crypt_props/LICENSE`. No external art, fonts or audio are bundled.

## Godot Asset Store

The repository is structured for the [Godot Asset Store](https://store.godotengine.org/): plugin under `addons/crypt_props/`, MIT license, English metadata, a 16:9 thumbnail and screenshot. Ready-to-paste listing text, tags, AI-usage disclosure and the upload ZIP are prepared in [docs/asset-store-listing.md](docs/asset-store-listing.md) and `dist/`. Submitting requires the publisher's logged-in Godot account (Upload Asset → Addon → choose version ZIP → Submit for review).

## Credits

Created by **lemonhall**. Extracted from the procedural prop recipes of `diablo2-reborn` and made standalone with independent class names and assets.
