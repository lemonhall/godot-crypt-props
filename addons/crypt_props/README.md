# Crypt & Graveyard Props Kit

34 procedural crypt and graveyard props for **Godot 4.7+** (tested on 4.7.2 stable, Forward+). Pure GDScript + the 24 PNG textures in `assets/tex/`; no imported meshes or other addons.

## Install

Copy this `crypt_props/` folder into your project's `addons/` directory. No plugin activation is needed — the `CryptProps` script class registers automatically (reopen the project if the editor has not scanned the new files yet).

Source, demo and screenshots: https://github.com/lemonhall/godot-crypt-props

## Usage

```gdscript
extends Node3D

func _ready() -> void:
    add_child(CryptProps.make("sarcophagus", 1))               # node at origin, seed = 1
    CryptProps.spawn(self, "tombstone2", Vector3(2, 0, -3), 0.2, 3)
    CryptProps.spawn(self, "walltorch", Vector3(0, 0, -3), 0.0)  # back plate faces -Z
    CryptProps.spawn(self, "campfire", Vector3.ZERO)

    for id in CryptProps.ids():                                # all 34 asset ids
        print(id)
```

- `CryptProps.make(id: String, seed: int = 0) -> Node3D` — new prop (cached template return a duplicate). Unknown id → `push_error` + `null`.
- `CryptProps.spawn(parent, id, pos = Vector3.ZERO, rot_y = 0.0, seed = 0, scale = 1.0) -> Node3D` — build + place + `add_child`.
- `CryptProps.ids() -> PackedStringArray`, `CryptProps.ALL_IDS`, `CryptProps.GROUPS` (by category: graveyard, ruins, light, dressing, containers).
- `CryptProps.clear_cache()` — drop cached templates.
- Origin is on the ground (y = 0). Wall props (`walltorch`, `wall_drape`, `wall_skull`) face -Z into the wall. No collision shapes. Torch/campfire/stash/waypoint include their own light/particles (flicker script `CryptFlickerLight`).

## Assets

| Group | IDs |
| --- | --- |
| Graveyard | `tombstone1..4`, `sarcophagus`, `grave_cluster`, `obelisk`, `cairn` |
| Ruins | `ruin_wall`, `ruin_arch`, `pillar1`, `pillar2`, `standing_stones`, `fallen_log` |
| Light | `torch`, `walltorch`, `campfire`, `waypoint` |
| Dressing | `wall_drape`, `wall_skull`, `banner`, `bones1`, `bones2`, `skull1`, `rubble1`, `rubble2`, `mushroom1`, `mushroom2` |
| Containers | `crate1`, `crate2`, `barrel1`, `barrel2`, `chest1`, `stash` |

Materials: `CryptMatLib` (PBR/detail/solid/glow/additive/particle); primitives: `CryptMeshKit`; fire/lights: `CryptFx` + `CryptFlickerLight`. The demo project also adds a ground plane and back wall itself (see root README).

## Verification

The source repository ships `tests/zfight_audit.tscn`: every asset id × seeds 0/1/2 is checked for coplanar, same-facing overlapping triangles. Expected summary: `ZFIGHT_AUDIT DONE prop_hits=0 pairs=0 printed=0`, exit code 0. The demo diorama/lineup screenshots are in the repository's `screenshots/` folder.

Headless Godot's Dummy renderer may print `RID allocations ... leaked at exit` / `Leaked instance dependency` at shutdown; this is harmless headless-only exit noise.

## License

MIT © 2026 lemonhall. See [LICENSE](LICENSE).
