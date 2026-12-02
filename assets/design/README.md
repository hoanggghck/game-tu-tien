# Design previews

Self-contained HTML prototypes made while exploring the game's look and mechanics.
Open any file directly in a browser. They are design references only: the game does not load them.

| File | What it shows | Published copy |
|---|---|---|
| `tu-do.html` | 10 outfits and 10 weapons as 16x16 pixel art, dressing room with floating weapon | https://claude.ai/artifact/Nk6wUXkmxX6gP3ZD2P1zqd |
| `kiem-quyet.html` | 5 sword skills (weak to strong), animated at game resolution | https://claude.ai/artifact/GdFqfuN5PiKeVG7L8jK5iU |
| `phu-phap.html` | 5 axe skills, animated | https://claude.ai/artifact/VJUxgK5sHtTvMkFnR42fQa |
| `cung-phap.html` | 5 bow skills, animated | https://claude.ai/artifact/XGxrGeMhB13DhfQo1CfCJW |
| `dao-phap.html` | 5 broadsword (dai dao) skills, animated | https://claude.ai/artifact/QeXDazdrxuxRyBPgePao3a |
| `ngu-hanh-dia-do.html` | Five-element map mixing rules, extended palette, ground art, 163 props (small / medium / large) | https://claude.ai/artifact/9aXzvU1ZaM8iELAQ8vXPxr |
| `dai-dia.html` | Playable big open-field survival map: per-player world seed, regions and maps, natural borders, kill quota, extraction portals, giant, sealed final-boss gate | https://claude.ai/artifact/FFHWkR27xS1QfCMAZtZtXS |

## Notes

- Sprite data in `tu-do.html` and the skill pages uses the game's 21-colour palette (`src/core/palette.lua`) and the same text format as `src/data/sprites.lua`.
- `ngu-hanh-dia-do.html` and `dai-dia.html` use a proposed extended palette (about 70 colours). Adopting it in the game means changing `palette.lua`; this is not decided yet.
- `dai-dia.html` reuses the art and prop code from `ngu-hanh-dia-do.html`; if one is changed, the other may need the same change.
