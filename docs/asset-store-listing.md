# Godot Asset Store — submission pack

Status: **prepared, not submitted**. Uploading requires a logged-in Godot account at <https://store.godotengine.org/>. The store replaced the old Asset Library; the current process is **Upload Asset → fill metadata → upload version ZIP → Submit for review** ([official guide](https://docs.godotengine.org/en/latest/community/asset_store/submitting_to_asset_store.html), [guidelines](https://store.godotengine.org/guidelines/)).

## Fields to paste

- **Publisher**: lemonhall (create this publisher if it does not exist yet)
- **Publisher URL slug**: `lemonhall`
- **Asset Name**: `Crypt & Graveyard Props Kit`
- **Asset URL**: `crypt-graveyard-props-kit` (suggestion; any unique slug)
- **Asset type**: **Addon**
- **License**: MIT
- **Source code**: https://github.com/lemonhall/godot-crypt-props
- **Minimum Godot version**: 4.7 (tested on 4.7.2 stable, Windows 11, Forward+)
- **Version name**: `1.0.0`
- **Price**: Free

### Summary (one line, English)

> 34 procedural crypt and graveyard props for Godot 4 — tombstones, sarcophagi, torches, ruins and dungeon dressing, built entirely from GDScript with PBR textures.

### Description (English, Markdown)

```markdown
A procedural dark-fantasy prop kit for Godot 4. Every prop is generated at runtime from GDScript, using only the addon's own procedural PBR textures. No meshes, scenes or third-party assets are imported.

**34 original props in five groups**

- Graveyard: 4 tombstone variants, sarcophagus, grave cluster, obelisk, cairn.
- Ruins: broken arch, ruin wall, 2 pillars, standing stones, fallen log.
- Light: standing torch, wall torch, campfire (flickering OmniLight3D + GPU flame, embers and smoke), glowing waypoint.
- Dressing: wall drape, wall skull, banner, two bone piles, skull, rubble, mushrooms.
- Containers: crates, barrels, wooden chest and gold stash chest.

**Features**

- One-line spawning: `CryptProps.spawn(self, "tombstone2", Vector3(2, 0, -3))`
- Deterministic `seed` variations for repeated tombstones, crosses, rubble and bone piles.
- Materials, glow, additive particles and flicker lights included and working out of the box.
- Merged prop meshes (one mesh per material) for the larger ruins; cached templates are returned as duplicates.
- Built-in demo diorama and a labelled 34-asset line-up.
- Z-fighting regression test included: every asset × 3 seeds is audited for coplanar, same-facing overlapping triangles (current result: 0 hits).
- MIT licensed, no external downloads.

**Usage**

```gdscript
extends Node3D

func _ready() -> void:
    add_child(CryptProps.make("sarcophagus", 1))
    CryptProps.spawn(self, "walltorch", Vector3(0, 0, -3), 0.0)
    CryptProps.spawn(self, "campfire", Vector3(1, 0, 1))
```

Install by copying `addons/crypt_props/` into your project. No plugin activation is needed. Requires Godot 4.7+ (tested on 4.7.2 stable, Forward+). Props have no collision shapes; add a StaticBody3D if you need physics. See the repository README for the full API, folder layout, demo commands and audit instructions.
```

### Tags (pick from existing store tags; suggestions)

`3d`, `environment`, `props`, `procedural`, `gothic`, `dungeon`, `horror`, `dark fantasy`

The store asks not to add tags that duplicate an existing singular/plural form and not to use the asset name as a tag. Pick the ones already present on other environment/prop assets.

### Media

- **Thumbnail (16:9, required)**: `screenshots/crypt-demo.png` (1600×900). Direct raw URL once the repo is public:
  `https://raw.githubusercontent.com/lemonhall/godot-crypt-props/main/screenshots/crypt-demo.png`
- **Screenshot 2**: `screenshots/crypt-lineup.png` (1600×900, all 34 asset ids labelled).
- The same two images are in the root README.

### Version 1.0.0 changelog

> First release: 34 crypt/graveyard props, CryptProps API, procedural PBR textures, flicker lights, demo diorama/line-up, z-fighting audit test. Tested with Godot 4.7.2 stable.

### AI usage disclosure (required by the store when AI is used)

> AI-assisted development: the code, demo layout, tests and documentation were produced with AI assistance using DeepSeek Harness. All content was reviewed, run and tested by the publisher. All code and generated textures are original and released under the MIT license.

### Upload package

`dist/crypt_props-1.0.0.zip` contains exactly `addons/crypt_props/` (scripts, textures + their `.import` files, `plugin.cfg`, addon README and LICENSE). Keep the addon's `.gd.uid` files; the store installs the folder as-is. Do not put README/logs/demo into the uploaded addon folder unless you also want them downloaded; the demo remains in the source repo.

Zip check:

```powershell
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z=[IO.Compression.ZipFile]::OpenRead("E:\development\godot-crypt-props\dist\crypt_props-1.0.0.zip")
$z.Entries | Select-Object -First 10 FullName,Length
$z.Dispose()
```

## Submission checklist

- [x] Works on the stated Godot version (4.7.2 stable) — windowed demo renders, addon loads headless, audit exits 0.
- [x] Proper `.gitignore` and `.gitattributes` in the repository.
- [x] No submodules.
- [x] `LICENSE` at repository root with year + copyright holder; a copy inside `addons/crypt_props/`.
- [x] English name, summary, description, tags.
- [x] 16:9 thumbnail included, no exaggerated claims.
- [x] Addon lives under `addons/crypt_props/`; no references outside it at runtime.
- [x] No script warnings in the normal demo/audit logs (headless Dummy renderer exit leak lines are engine noise).
- [x] README copied into the addon folder.
- [x] AI usage disclosure prepared.
- [ ] Publisher logs in at <https://store.godotengine.org/>, creates the publisher, uploads version ZIP, and presses **Submit** for review.
- [ ] After approval: copy the public listing URL back into the root README.

Nothing has been submitted to the store from this workspace — the store needs the publisher's interactive login and review agreement.
